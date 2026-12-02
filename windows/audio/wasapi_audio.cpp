// Minimal WASAPI capture/render helper for APRSLocus.
//
// Why a DLL instead of talking COM from Dart:
//   * IAudioClient/IMMDeviceEnumerator are COM interfaces with vtable calls;
//     hand-writing that in dart:ffi is brittle and hard to debug.
//   * The project already avoids audio plugins; this keeps the dependency at
//     "one small C++ file compiled by the existing Windows CMake build".
//
// The design mirrors lib/net/audio_winmm.dart:
//   * native threads own the COM objects and fill a ring buffer;
//   * Dart polls al_read() from a Timer, so no Dart callbacks cross threads;
//   * requested format is PCM16 mono at the app's AFSK rate. WASAPI's
//     AUTOCONVERTPCM does the device-format conversion when possible; loopback
//     and stubborn drivers fall back to a small float/downmix/resample path.
#include "wasapi_audio.h"

#include <windows.h>
#include <audioclient.h>
#include <propkeydef.h>
#include <functiondiscoverykeys_devpkey.h>
#include <ksmedia.h>
#include <mmdeviceapi.h>
#include <wrl/client.h>

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cmath>
#include <condition_variable>
#include <cstdarg>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <future>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

using Microsoft::WRL::ComPtr;

namespace {

constexpr int kAbiVersion = 1;
constexpr REFERENCE_TIME kBufferDuration = 2000000;  // 200 ms

std::mutex g_errorMutex;
std::string g_errorText;

int fail(const char* fmt, ...) {
  char buf[512];
  va_list ap;
  va_start(ap, fmt);
  vsnprintf(buf, sizeof(buf), fmt, ap);
  va_end(ap);
  {
    std::lock_guard<std::mutex> lock(g_errorMutex);
    g_errorText = buf;
  }
  return -1;
}

int failHr(const char* what, HRESULT hr) {
  return fail("%s failed (HRESULT 0x%08lX)", what,
              static_cast<unsigned long>(hr));
}

std::string wideToUtf8(const wchar_t* w) {
  if (w == nullptr) return {};
  const int n = WideCharToMultiByte(CP_UTF8, 0, w, -1, nullptr, 0, nullptr,
                                    nullptr);
  if (n <= 1) return {};
  std::string out(static_cast<size_t>(n - 1), '\0');
  WideCharToMultiByte(CP_UTF8, 0, w, -1, out.data(), n, nullptr, nullptr);
  return out;
}

// COM initialization scoped to one exported call. Flutter may already have
// initialized the UI thread with a different apartment; RPC_E_CHANGED_MODE is
// harmless here because we only create STA-safe objects.
class ComScope {
 public:
  ComScope() {
    hr_ = CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);
    owns_ = SUCCEEDED(hr_) && hr_ != RPC_E_CHANGED_MODE;
  }
  ~ComScope() {
    if (owns_) CoUninitialize();
  }
  bool ok() const { return SUCCEEDED(hr_) || hr_ == RPC_E_CHANGED_MODE; }
  HRESULT hr() const { return hr_; }

 private:
  HRESULT hr_ = E_FAIL;
  bool owns_ = false;
};

std::string deviceFriendlyName(IMMDevice* device) {
  ComPtr<IPropertyStore> store;
  if (FAILED(device->OpenPropertyStore(STGM_READ, &store))) return {};
  PROPVARIANT value;
  PropVariantInit(&value);
  std::string out;
  if (SUCCEEDED(store->GetValue(PKEY_Device_FriendlyName, &value)) &&
      value.vt == VT_LPWSTR) {
    out = wideToUtf8(value.pwszVal);
  }
  PropVariantClear(&value);
  return out;
}

HRESULT pickDevice(IMMDeviceEnumerator* enumerator, int flow, int index,
                   IMMDevice** out) {
  const EDataFlow dataFlow = flow == 1 ? eRender : eCapture;
  if (index < 0) {
    return enumerator->GetDefaultAudioEndpoint(dataFlow, eConsole, out);
  }
  ComPtr<IMMDeviceCollection> collection;
  HRESULT hr = enumerator->EnumAudioEndpoints(dataFlow, DEVICE_STATE_ACTIVE,
                                              &collection);
  if (FAILED(hr)) return hr;
  UINT32 count = 0;
  hr = collection->GetCount(&count);
  if (FAILED(hr)) return hr;
  if (static_cast<UINT32>(index) >= count) return E_INVALIDARG;
  return collection->Item(static_cast<UINT32>(index), out);
}

bool isFloatFormat(const WAVEFORMATEX* format) {
  if (format == nullptr) return false;
  if (format->wFormatTag == WAVE_FORMAT_IEEE_FLOAT) return true;
  if (format->wFormatTag == WAVE_FORMAT_EXTENSIBLE &&
      format->cbSize >= 22) {
    const auto* ext = reinterpret_cast<const WAVEFORMATEXTENSIBLE*>(format);
    return IsEqualGUID(ext->SubFormat, KSDATAFORMAT_SUBTYPE_IEEE_FLOAT) != 0;
  }
  return false;
}

// ─── Ring buffer shared by the native audio thread and Dart's al_read ───
class RingBuffer {
 public:
  void reset(size_t capacity) {
    std::lock_guard<std::mutex> lock(mutex_);
    capacity_ = std::max<size_t>(capacity, 1024);
    data_.assign(capacity_, 0);
    read_ = write_ = size_ = 0;
    closed_ = false;
  }

  void push(const int16_t* src, size_t count) {
    if (src == nullptr || count == 0) return;
    std::lock_guard<std::mutex> lock(mutex_);
    if (closed_) return;
    if (count >= capacity_) {
      src += count - capacity_;
      count = capacity_;
      read_ = write_ = size_ = 0;
    }
    if (size_ + count > capacity_) {
      const size_t drop = size_ + count - capacity_;
      read_ = (read_ + drop) % capacity_;
      size_ -= drop;
    }
    for (size_t i = 0; i < count; ++i) {
      data_[write_] = src[i];
      write_ = (write_ + 1) % capacity_;
    }
    size_ += count;
    cv_.notify_all();
  }

  size_t pop(int16_t* dst, size_t count, int timeoutMs) {
    if (dst == nullptr || count == 0) return 0;
    std::unique_lock<std::mutex> lock(mutex_);
    if (size_ == 0 && !closed_) {
      if (timeoutMs <= 0) return 0;
      cv_.wait_for(lock, std::chrono::milliseconds(timeoutMs),
                   [&] { return size_ > 0 || closed_; });
    }
    const size_t take = std::min(count, size_);
    for (size_t i = 0; i < take; ++i) {
      dst[i] = data_[read_];
      read_ = (read_ + 1) % capacity_;
    }
    size_ -= take;
    return take;
  }

  size_t available() {
    std::lock_guard<std::mutex> lock(mutex_);
    return size_;
  }

  void close() {
    std::lock_guard<std::mutex> lock(mutex_);
    closed_ = true;
    cv_.notify_all();
  }

  bool closed() {
    std::lock_guard<std::mutex> lock(mutex_);
    return closed_;
  }

 private:
  std::mutex mutex_;
  std::condition_variable cv_;
  std::vector<int16_t> data_;
  size_t capacity_ = 0;
  size_t read_ = 0;
  size_t write_ = 0;
  size_t size_ = 0;
  bool closed_ = false;
};

// Convert arbitrary WASAPI mix formats to mono PCM16 at the AFSK rate.
class SampleConverter {
 public:
  void configure(bool convert, const WAVEFORMATEX* format, int dstRate) {
    convert_ = convert;
    dstRate_ = dstRate;
    if (format != nullptr) {
      srcRate_ = static_cast<int>(format->nSamplesPerSec);
      channels_ = std::max<int>(1, format->nChannels);
      bits_ = format->wBitsPerSample;
      isFloat_ = isFloatFormat(format);
      blockAlign_ = format->nBlockAlign;
    }
    phase_ = 0.0;
    last_ = 0.0f;
  }

  void process(const BYTE* data, UINT32 frames, RingBuffer& ring) {
    if (data == nullptr || frames == 0) return;
    if (!convert_) {
      // WASAPI already produced the requested PCM16 mono stream.
      ring.push(reinterpret_cast<const int16_t*>(data),
                static_cast<size_t>(frames));
      return;
    }
    std::vector<float> mono(frames);
    for (UINT32 i = 0; i < frames; ++i) {
      float sum = 0.0f;
      for (int ch = 0; ch < channels_; ++ch) {
        const BYTE* p =
            data + static_cast<size_t>(i) * blockAlign_ +
            static_cast<size_t>(ch) * (bits_ / 8);
        sum += readSample(p);
      }
      mono[i] = channels_ > 0 ? sum / channels_ : 0.0f;
    }
    if (srcRate_ <= 0 || dstRate_ <= 0 || srcRate_ == dstRate_) {
      std::vector<int16_t> out(frames);
      for (UINT32 i = 0; i < frames; ++i) out[i] = toPcm16(mono[i]);
      ring.push(out.data(), out.size());
      return;
    }
    // Linear resampler with one-sample history so buffers join smoothly.
    const double step = static_cast<double>(srcRate_) / dstRate_;
    std::vector<int16_t> out;
    out.reserve(static_cast<size_t>(frames * dstRate_ / srcRate_) + 2);
    while (phase_ < static_cast<double>(frames)) {
      const int i = static_cast<int>(std::floor(phase_));
      const float a = i < 0 ? last_ : mono[static_cast<size_t>(i)];
      const float b = (i + 1 < static_cast<int>(frames))
                          ? mono[static_cast<size_t>(i + 1)]
                          : mono.back();
      const float frac = static_cast<float>(phase_ - i);
      out.push_back(toPcm16(a + (b - a) * frac));
      phase_ += step;
    }
    phase_ -= frames;
    last_ = mono.back();
    if (!out.empty()) ring.push(out.data(), out.size());
  }

 private:
  static int16_t toPcm16(float v) {
    v = std::max(-1.0f, std::min(1.0f, v));
    return static_cast<int16_t>(std::lround(v * 32767.0f));
  }

  float readSample(const BYTE* p) const {
    if (isFloat_ && bits_ == 32) {
      float v = 0.0f;
      std::memcpy(&v, p, sizeof(v));
      return v;
    }
    if (bits_ == 16) {
      int16_t v = 0;
      std::memcpy(&v, p, sizeof(v));
      return static_cast<float>(v) / 32768.0f;
    }
    if (bits_ == 24) {
      int32_t v = static_cast<int32_t>(p[0]) |
                  (static_cast<int32_t>(p[1]) << 8) |
                  (static_cast<int32_t>(p[2]) << 16);
      if ((v & 0x00800000) != 0) v |= static_cast<int32_t>(0xFF000000);
      return static_cast<float>(v) / 8388608.0f;
    }
    if (bits_ == 32) {
      int32_t v = 0;
      std::memcpy(&v, p, sizeof(v));
      return static_cast<float>(v) / 2147483648.0f;
    }
    return 0.0f;
  }

  bool convert_ = false;
  int srcRate_ = 0;
  int dstRate_ = 22050;
  int channels_ = 1;
  int bits_ = 16;
  int blockAlign_ = 2;
  bool isFloat_ = false;
  double phase_ = 0.0;
  float last_ = 0.0f;
};

struct CaptureState {
  std::mutex mutex;
  std::thread thread;
  std::atomic<bool> running{false};
  std::atomic<HANDLE> event{nullptr};
  RingBuffer ring;
  std::atomic<int> rate{0};
  std::atomic<int> channels{0};
};

struct RenderState {
  std::mutex mutex;
  std::thread thread;
  std::atomic<bool> running{false};
  std::atomic<HANDLE> event{nullptr};
  RingBuffer ring;
};

CaptureState g_capture;
RenderState g_render;

void stopCaptureLocked() {
  const bool wasRunning = g_capture.running.exchange(false);
  HANDLE event = g_capture.event.exchange(nullptr);
  if (event != nullptr) SetEvent(event);
  if (g_capture.thread.joinable()) g_capture.thread.join();
  if (event != nullptr) CloseHandle(event);
  g_capture.ring.close();
}

void stopRenderLocked() {
  const bool wasRunning = g_render.running.exchange(false);
  HANDLE event = g_render.event.exchange(nullptr);
  if (event != nullptr) SetEvent(event);
  if (g_render.thread.joinable()) g_render.thread.join();
  if (event != nullptr) CloseHandle(event);
  g_render.ring.close();
  (void)wasRunning;
}

int captureThread(int index, int sampleRate, bool loopback,
                  std::shared_ptr<std::promise<int>> promise) {
  ComScope com;
  if (!com.ok()) {
    const int rc = failHr("CoInitializeEx", com.hr());
    promise->set_value(rc);
    return rc;
  }

  ComPtr<IMMDeviceEnumerator> enumerator;
  HRESULT hr = CoCreateInstance(__uuidof(MMDeviceEnumerator), nullptr,
                                CLSCTX_ALL,
                                IID_PPV_ARGS(enumerator.GetAddressOf()));
  if (FAILED(hr)) {
    const int rc = failHr("CoCreateInstance(MMDeviceEnumerator)", hr);
    promise->set_value(rc);
    return rc;
  }

  ComPtr<IMMDevice> device;
  hr = pickDevice(enumerator.Get(), loopback ? 1 : 0, index,
                  device.GetAddressOf());
  if (FAILED(hr)) {
    const int rc = failHr("Open capture endpoint", hr);
    promise->set_value(rc);
    return rc;
  }

  ComPtr<IAudioClient> client;
  hr = device->Activate(__uuidof(IAudioClient), CLSCTX_ALL, nullptr,
                        reinterpret_cast<void**>(client.GetAddressOf()));
  if (FAILED(hr)) {
    const int rc = failHr("Activate(IAudioClient)", hr);
    promise->set_value(rc);
    return rc;
  }

  WAVEFORMATEX* mix = nullptr;
  hr = client->GetMixFormat(&mix);
  if (FAILED(hr)) {
    const int rc = failHr("GetMixFormat", hr);
    promise->set_value(rc);
    return rc;
  }

  WAVEFORMATEX requested = {};
  requested.wFormatTag = WAVE_FORMAT_PCM;
  requested.nChannels = 1;
  requested.nSamplesPerSec = static_cast<DWORD>(sampleRate);
  requested.wBitsPerSample = 16;
  requested.nBlockAlign = 2;
  requested.nAvgBytesPerSec = static_cast<DWORD>(sampleRate) * 2;
  requested.cbSize = 0;

  const DWORD baseFlags = AUDCLNT_STREAMFLAGS_EVENTCALLBACK;
  const DWORD convertFlags = AUDCLNT_STREAMFLAGS_AUTOCONVERTPCM |
                             AUDCLNT_STREAMFLAGS_SRC_DEFAULT_QUALITY;
  const WAVEFORMATEX* use = mix;
  bool convert = true;

  if (!loopback) {
    hr = client->Initialize(AUDCLNT_SHAREMODE_SHARED, baseFlags | convertFlags,
                            kBufferDuration, 0, &requested, nullptr);
    if (SUCCEEDED(hr)) {
      use = &requested;
      convert = false;
    } else {
      hr = client->Initialize(AUDCLNT_SHAREMODE_SHARED, baseFlags,
                              kBufferDuration, 0, mix, nullptr);
    }
  } else {
    hr = client->Initialize(
        AUDCLNT_SHAREMODE_SHARED,
        baseFlags | AUDCLNT_STREAMFLAGS_LOOPBACK, kBufferDuration, 0, mix,
        nullptr);
  }
  if (FAILED(hr)) {
    CoTaskMemFree(mix);
    const int rc = failHr("IAudioClient::Initialize", hr);
    promise->set_value(rc);
    return rc;
  }

  HANDLE event = CreateEvent(nullptr, FALSE, FALSE, nullptr);
  if (event == nullptr) {
    CoTaskMemFree(mix);
    const int rc = fail("CreateEvent failed");
    promise->set_value(rc);
    return rc;
  }
  hr = client->SetEventHandle(event);
  if (FAILED(hr)) {
    CloseHandle(event);
    CoTaskMemFree(mix);
    const int rc = failHr("SetEventHandle", hr);
    promise->set_value(rc);
    return rc;
  }

  ComPtr<IAudioCaptureClient> capture;
  hr = client->GetService(__uuidof(IAudioCaptureClient),
                          reinterpret_cast<void**>(capture.GetAddressOf()));
  if (FAILED(hr)) {
    CloseHandle(event);
    CoTaskMemFree(mix);
    const int rc = failHr("GetService(IAudioCaptureClient)", hr);
    promise->set_value(rc);
    return rc;
  }

  SampleConverter converter;
  converter.configure(convert, use, sampleRate);
  g_capture.rate.store(static_cast<int>(use->nSamplesPerSec));
  g_capture.channels.store(static_cast<int>(use->nChannels));

  hr = client->Start();
  if (FAILED(hr)) {
    CloseHandle(event);
    CoTaskMemFree(mix);
    const int rc = failHr("IAudioClient::Start", hr);
    promise->set_value(rc);
    return rc;
  }

  CoTaskMemFree(mix);
  g_capture.event.store(event);
  promise->set_value(0);

  while (g_capture.running.load()) {
    const DWORD wait = WaitForSingleObject(event, 200);
    if (wait == WAIT_TIMEOUT) continue;
    if (wait != WAIT_OBJECT_0) break;
    UINT32 packetFrames = 0;
    while (SUCCEEDED(capture->GetNextPacketSize(&packetFrames)) &&
           packetFrames > 0) {
      BYTE* data = nullptr;
      UINT32 frames = 0;
      DWORD flags = 0;
      UINT64 devicePosition = 0;
      UINT64 qpcPosition = 0;
      hr = capture->GetBuffer(&data, &frames, &flags, &devicePosition,
                              &qpcPosition);
      if (FAILED(hr)) {
        failHr("IAudioCaptureClient::GetBuffer", hr);
        g_capture.running.store(false);
        break;
      }
      if (frames > 0) {
        if ((flags & AUDCLNT_BUFFERFLAGS_SILENT) != 0) {
          std::vector<BYTE> silence(frames * use->nBlockAlign, 0);
          converter.process(silence.data(), frames, g_capture.ring);
        } else if (data != nullptr) {
          converter.process(data, frames, g_capture.ring);
        }
      }
      capture->ReleaseBuffer(frames);
    }
  }

  client->Stop();
  g_capture.ring.close();
  return 0;
}

int renderThread(int index, int sampleRate,
                 std::shared_ptr<std::promise<int>> promise) {
  ComScope com;
  if (!com.ok()) {
    const int rc = failHr("CoInitializeEx", com.hr());
    promise->set_value(rc);
    return rc;
  }

  ComPtr<IMMDeviceEnumerator> enumerator;
  HRESULT hr = CoCreateInstance(__uuidof(MMDeviceEnumerator), nullptr,
                                CLSCTX_ALL,
                                IID_PPV_ARGS(enumerator.GetAddressOf()));
  if (FAILED(hr)) {
    const int rc = failHr("CoCreateInstance(MMDeviceEnumerator)", hr);
    promise->set_value(rc);
    return rc;
  }

  ComPtr<IMMDevice> device;
  hr = pickDevice(enumerator.Get(), 1, index, device.GetAddressOf());
  if (FAILED(hr)) {
    const int rc = failHr("Open render endpoint", hr);
    promise->set_value(rc);
    return rc;
  }

  ComPtr<IAudioClient> client;
  hr = device->Activate(__uuidof(IAudioClient), CLSCTX_ALL, nullptr,
                        reinterpret_cast<void**>(client.GetAddressOf()));
  if (FAILED(hr)) {
    const int rc = failHr("Activate(IAudioClient)", hr);
    promise->set_value(rc);
    return rc;
  }

  WAVEFORMATEX requested = {};
  requested.wFormatTag = WAVE_FORMAT_PCM;
  requested.nChannels = 1;
  requested.nSamplesPerSec = static_cast<DWORD>(sampleRate);
  requested.wBitsPerSample = 16;
  requested.nBlockAlign = 2;
  requested.nAvgBytesPerSec = static_cast<DWORD>(sampleRate) * 2;

  hr = client->Initialize(
      AUDCLNT_SHAREMODE_SHARED,
      AUDCLNT_STREAMFLAGS_EVENTCALLBACK | AUDCLNT_STREAMFLAGS_AUTOCONVERTPCM |
          AUDCLNT_STREAMFLAGS_SRC_DEFAULT_QUALITY,
      kBufferDuration, 0, &requested, nullptr);
  if (FAILED(hr)) {
    const int rc = failHr("IAudioClient::Initialize(render)", hr);
    promise->set_value(rc);
    return rc;
  }

  HANDLE event = CreateEvent(nullptr, FALSE, FALSE, nullptr);
  if (event == nullptr) {
    const int rc = fail("CreateEvent failed");
    promise->set_value(rc);
    return rc;
  }
  hr = client->SetEventHandle(event);
  if (FAILED(hr)) {
    CloseHandle(event);
    const int rc = failHr("SetEventHandle(render)", hr);
    promise->set_value(rc);
    return rc;
  }

  ComPtr<IAudioRenderClient> render;
  hr = client->GetService(__uuidof(IAudioRenderClient),
                          reinterpret_cast<void**>(render.GetAddressOf()));
  if (FAILED(hr)) {
    CloseHandle(event);
    const int rc = failHr("GetService(IAudioRenderClient)", hr);
    promise->set_value(rc);
    return rc;
  }

  UINT32 bufferFrames = 0;
  hr = client->GetBufferSize(&bufferFrames);
  if (FAILED(hr)) {
    CloseHandle(event);
    const int rc = failHr("GetBufferSize", hr);
    promise->set_value(rc);
    return rc;
  }

  hr = client->Start();
  if (FAILED(hr)) {
    CloseHandle(event);
    const int rc = failHr("IAudioClient::Start(render)", hr);
    promise->set_value(rc);
    return rc;
  }

  g_render.event.store(event);
  promise->set_value(0);

  while (g_render.running.load()) {
    UINT32 padding = 0;
    hr = client->GetCurrentPadding(&padding);
    if (FAILED(hr)) {
      failHr("GetCurrentPadding", hr);
      break;
    }
    const UINT32 available = bufferFrames - padding;
    if (available == 0) {
      WaitForSingleObject(event, 20);
      continue;
    }
    BYTE* data = nullptr;
    hr = render->GetBuffer(available, &data);
    if (FAILED(hr)) {
      failHr("IAudioRenderClient::GetBuffer", hr);
      break;
    }
    const size_t got =
        g_render.ring.pop(reinterpret_cast<int16_t*>(data), available, 5);
    if (got < available) {
      std::memset(data + got * 2, 0, (available - got) * 2);
    }
    render->ReleaseBuffer(available, 0);
    WaitForSingleObject(event, 10);
  }

  client->Stop();
  g_render.ring.close();
  return 0;
}

}  // namespace

extern "C" {

int al_version(void) { return kAbiVersion; }

int al_enum_devices(int flow, AlDeviceInfo* out, int cap) {
  if (out == nullptr || cap <= 0) return fail("bad device buffer");
  ComScope com;
  if (!com.ok()) return failHr("CoInitializeEx", com.hr());

  ComPtr<IMMDeviceEnumerator> enumerator;
  HRESULT hr = CoCreateInstance(__uuidof(MMDeviceEnumerator), nullptr,
                                CLSCTX_ALL,
                                IID_PPV_ARGS(enumerator.GetAddressOf()));
  if (FAILED(hr)) return failHr("CoCreateInstance(MMDeviceEnumerator)", hr);

  ComPtr<IMMDeviceCollection> collection;
  hr = enumerator->EnumAudioEndpoints(flow == 1 ? eRender : eCapture,
                                     DEVICE_STATE_ACTIVE, &collection);
  if (FAILED(hr)) return failHr("EnumAudioEndpoints", hr);

  UINT32 count = 0;
  hr = collection->GetCount(&count);
  if (FAILED(hr)) return failHr("IMMDeviceCollection::GetCount", hr);

  int written = 0;
  for (UINT32 i = 0; i < count && written < cap; ++i) {
    ComPtr<IMMDevice> device;
    if (FAILED(collection->Item(i, device.GetAddressOf()))) continue;
    LPWSTR id = nullptr;
    if (FAILED(device->GetId(&id))) continue;
    AlDeviceInfo info = {};
    info.index = static_cast<int>(i);
    info.flow = flow;
    const std::string name = deviceFriendlyName(device.Get());
    const std::string idUtf8 = wideToUtf8(id);
    CoTaskMemFree(id);
    snprintf(info.name, sizeof(info.name), "%s",
             name.empty() ? "Audio device" : name.c_str());
    snprintf(info.id, sizeof(info.id), "%s", idUtf8.c_str());
    out[written++] = info;
  }
  return written;
}

int al_start_capture(int index, int sampleRate, int loopback) {
  if (sampleRate < 8000 || sampleRate > 192000) {
    return fail("unsupported sample rate: %d", sampleRate);
  }
  std::lock_guard<std::mutex> lock(g_capture.mutex);
  stopCaptureLocked();
  g_capture.ring.reset(static_cast<size_t>(sampleRate) * 2);
  g_capture.rate.store(0);
  g_capture.channels.store(0);
  g_capture.running.store(true);
  auto promise = std::make_shared<std::promise<int>>();
  auto future = promise->get_future();
  const bool useLoopback = loopback != 0;
  g_capture.thread = std::thread([index, sampleRate, useLoopback, promise]() {
    const int rc = captureThread(index, sampleRate, useLoopback, promise);
    if (rc != 0) {
      g_capture.running.store(false);
      g_capture.ring.close();
    }
  });
  if (future.wait_for(std::chrono::seconds(5)) != std::future_status::ready) {
    g_capture.running.store(false);
    HANDLE event = g_capture.event.exchange(nullptr);
    if (event != nullptr) SetEvent(event);
    if (g_capture.thread.joinable()) g_capture.thread.join();
    return fail("WASAPI capture start timed out");
  }
  const int rc = future.get();
  if (rc != 0) {
    g_capture.running.store(false);
    if (g_capture.thread.joinable()) g_capture.thread.join();
    return rc;
  }
  return 0;
}

int al_read(short* buf, int frames, int timeoutMs) {
  if (buf == nullptr || frames <= 0) return 0;
  const size_t got =
      g_capture.ring.pop(reinterpret_cast<int16_t*>(buf),
                         static_cast<size_t>(frames), timeoutMs);
  if (got == 0 && !g_capture.running.load() && g_capture.ring.closed()) {
    return -1;
  }
  return static_cast<int>(got);
}

int al_stop_capture(void) {
  std::lock_guard<std::mutex> lock(g_capture.mutex);
  stopCaptureLocked();
  g_capture.rate.store(0);
  g_capture.channels.store(0);
  return 0;
}

int al_capture_rate(void) { return g_capture.rate.load(); }

int al_capture_channels(void) { return g_capture.channels.load(); }

int al_start_render(int index, int sampleRate) {
  if (sampleRate < 8000 || sampleRate > 192000) {
    return fail("unsupported sample rate: %d", sampleRate);
  }
  std::lock_guard<std::mutex> lock(g_render.mutex);
  stopRenderLocked();
  g_render.ring.reset(static_cast<size_t>(sampleRate) * 2);
  g_render.running.store(true);
  auto promise = std::make_shared<std::promise<int>>();
  auto future = promise->get_future();
  g_render.thread = std::thread([index, sampleRate, promise]() {
    const int rc = renderThread(index, sampleRate, promise);
    if (rc != 0) {
      g_render.running.store(false);
      g_render.ring.close();
    }
  });
  if (future.wait_for(std::chrono::seconds(5)) != std::future_status::ready) {
    g_render.running.store(false);
    HANDLE event = g_render.event.exchange(nullptr);
    if (event != nullptr) SetEvent(event);
    if (g_render.thread.joinable()) g_render.thread.join();
    return fail("WASAPI render start timed out");
  }
  const int rc = future.get();
  if (rc != 0) {
    g_render.running.store(false);
    if (g_render.thread.joinable()) g_render.thread.join();
    return rc;
  }
  return 0;
}

int al_write(const short* buf, int frames) {
  if (buf == nullptr || frames <= 0) return 0;
  if (!g_render.running.load()) return -1;
  g_render.ring.push(reinterpret_cast<const int16_t*>(buf),
                     static_cast<size_t>(frames));
  return frames;
}

int al_render_pending(void) {
  return static_cast<int>(g_render.ring.available());
}

int al_stop_render(void) {
  std::lock_guard<std::mutex> lock(g_render.mutex);
  stopRenderLocked();
  return 0;
}

const char* al_last_error(void) {
  std::lock_guard<std::mutex> lock(g_errorMutex);
  return g_errorText.c_str();
}

}  // extern "C"
