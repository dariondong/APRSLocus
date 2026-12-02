// C ABI for the small WASAPI helper used by lib/net/audio_wasapi.dart.
//
// The Dart side only needs flat functions and a POD device struct; all COM
// objects stay inside this DLL. Keeping the boundary this small means the
// Flutter/FFI code never has to understand IUnknown vtables.
#ifndef APRSLOCUS_WASAPI_AUDIO_H
#define APRSLOCUS_WASAPI_AUDIO_H

#ifdef _WIN32
#define AL_EXPORT __declspec(dllexport)
#else
#define AL_EXPORT
#endif

#ifdef __cplusplus
extern "C" {
#endif

#define AL_MAX_NAME 256
#define AL_MAX_ID 512

typedef struct AlDeviceInfo {
  int index;
  int flow;  // 0 = capture endpoint, 1 = render endpoint
  char name[AL_MAX_NAME];
  char id[AL_MAX_ID];
} AlDeviceInfo;

// Returns a small ABI version so Dart can detect a stale DLL next to the exe.
AL_EXPORT int al_version(void);

// Fills up to `cap` entries. Returns the number written, or a negative error.
AL_EXPORT int al_enum_devices(int flow, AlDeviceInfo* out, int cap);

// Starts capture. `index` is from al_enum_devices (flow=0); -1 means default.
// `loopback` captures the render endpoint at `index` (pass a render index).
// Returns 0 on success, negative on failure (see al_last_error).
AL_EXPORT int al_start_capture(int index, int sample_rate, int loopback);
AL_EXPORT int al_read(short* buf, int frames, int timeout_ms);
AL_EXPORT int al_stop_capture(void);
AL_EXPORT int al_capture_rate(void);
AL_EXPORT int al_capture_channels(void);

// Render path (used only when Dart chooses WASAPI playback).
AL_EXPORT int al_start_render(int index, int sample_rate);
AL_EXPORT int al_write(const short* buf, int frames);
AL_EXPORT int al_render_pending(void);
AL_EXPORT int al_stop_render(void);

// UTF-8 error text for the most recent failing call on this thread.
AL_EXPORT const char* al_last_error(void);

#ifdef __cplusplus
}
#endif

#endif  // APRSLOCUS_WASAPI_AUDIO_H
