import 'dart:async';

import 'package:camera/camera.dart';
import 'package:camera_macos/camera_macos.dart' as mac;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../model/custom_map_source.dart';
import '../../../model/ovital_map_import.dart';
import 'map_qr_image.dart';

class MapQrCamera extends StatefulWidget {
  const MapQrCamera({super.key});

  static bool get supported =>
      kIsWeb ||
      const {
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }.contains(defaultTargetPlatform);

  @override
  State<MapQrCamera> createState() => _MapQrCameraState();
}

class _MapQrCameraState extends State<MapQrCamera> with WidgetsBindingObserver {
  CameraController? _camera;
  mac.CameraMacOSArguments? _macCamera;
  static Future<void> _cameraTask = Future.value();
  final _scanClock = Stopwatch()..start();
  int _generation = 0;
  int _lastFrame = -350;
  bool _decoding = false;
  bool _finished = false;
  bool _invalid = false;
  bool _cameraError = false;
  bool _cameraRequested = false;

  late final bool _isMac =
      !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _configureCamera(true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _configureCamera(state == AppLifecycleState.resumed && !_finished);
  }

  void _configureCamera(bool running) {
    if (running == _cameraRequested && (!running || !_cameraError)) return;
    _cameraRequested = running;
    final generation = ++_generation;
    _cameraTask = _cameraTask.then((_) async {
      if (_isMac) {
        await _configureMacCamera(running, generation);
        return;
      }
      final old = _camera;
      if (old != null) {
        if (mounted) {
          setState(() => _camera = null);
        } else {
          _camera = null;
        }
        await _close(old);
      }
      if (!running || !_cameraCurrent(generation)) {
        return;
      }
      CameraController? camera;
      try {
        final devices = await availableCameras();
        if (devices.isEmpty) throw const FormatException();
        if (!_cameraCurrent(generation)) return;
        final device =
            devices
                .where(
                  (entry) => entry.lensDirection == CameraLensDirection.back,
                )
                .firstOrNull ??
            devices.first;
        camera = CameraController(
          device,
          ResolutionPreset.medium,
          enableAudio: false,
          imageFormatGroup: kIsWeb ? null : ImageFormatGroup.yuv420,
        );
        await camera.initialize();
        if (!_cameraCurrent(generation)) return;
        await camera.startImageStream((image) {
          if (generation != _generation || image.planes.isEmpty) return;
          final plane = image.planes.first;
          _readFrame(
            plane.bytes,
            image.width,
            image.height,
            plane.bytesPerRow,
            plane.bytesPerPixel ??
                (image.format.group == ImageFormatGroup.bgra8888 ? 4 : 1),
          );
        });
        if (!_cameraCurrent(generation)) return;
        setState(() {
          _camera = camera;
          _cameraError = false;
        });
      } on Exception {
        _showCameraError(generation);
      } finally {
        if (camera != null && !identical(_camera, camera)) await _close(camera);
      }
    });
  }

  bool _cameraCurrent(int generation) =>
      mounted && !_finished && generation == _generation;

  void _showCameraError(int generation) {
    if (!_cameraCurrent(generation)) return;
    setState(() => _cameraError = true);
    _configureCamera(false);
  }

  Future<void> _close(CameraController camera) async {
    try {
      await camera.dispose();
    } on CameraException {
      return;
    }
  }

  Future<void> _readFrame(
    Uint8List bytes,
    int width,
    int height,
    int rowStride,
    int pixelStride,
  ) async {
    final now = _scanClock.elapsedMilliseconds;
    if (!mounted || _finished || _decoding || now - _lastFrame < 350) return;
    _lastFrame = now;
    _decoding = true;
    final generation = _generation;
    try {
      final String text;
      try {
        text = await readMapQrFrame(
          bytes,
          width,
          height,
          rowStride: rowStride,
          pixelStride: pixelStride,
        );
      } on Exception {
        return;
      }
      if (!mounted ||
          generation != _generation ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      try {
        final source = importOvitalMap(text);
        _finished = true;
        Navigator.of(context).pop(source);
      } on CustomMapError {
        if (!_invalid) setState(() => _invalid = true);
      }
    } finally {
      _decoding = false;
    }
  }

  Future<void> _configureMacCamera(bool running, int generation) async {
    if (_macCamera != null) {
      if (mounted) {
        setState(() => _macCamera = null);
      } else {
        _macCamera = null;
      }
      await _closeMac();
    }
    if (!running || !_cameraCurrent(generation)) return;
    final platform = mac.CameraMacOSPlatform.instance;
    try {
      final camera = await platform.initialize(
        cameraMacOSMode: mac.CameraMacOSMode.video,
        resolution: mac.PictureResolution.high,
        enableAudio: false,
        isVideoMirrored: false,
      );
      if (!_cameraCurrent(generation)) return;
      if (camera == null || camera.textureId == null || camera.size.isEmpty) {
        throw const FormatException();
      }
      await platform.startImageStream((data) {
        if (data != null && _cameraCurrent(generation)) {
          _readFrame(data.bytes, data.width, data.height, data.bytesPerRow, 4);
        }
      }, onError: (_) => _showCameraError(generation));
      if (!_cameraCurrent(generation)) return;
      setState(() {
        _macCamera = camera;
        _cameraError = false;
      });
    } catch (_) {
      _showCameraError(generation);
    } finally {
      if (_macCamera == null) await _closeMac();
    }
  }

  Future<void> _closeMac() async {
    final platform = mac.CameraMacOSPlatform.instance;
    try {
      try {
        await platform.stopImageStream();
      } finally {
        await platform.destroy();
      }
    } on Exception {
      return;
    }
  }

  @override
  void dispose() {
    _finished = true;
    WidgetsBinding.instance.removeObserver(this);
    _configureCamera(false);
    super.dispose();
  }

  Widget _status(BuildContext context, {required bool failed}) => Center(
    child: failed
        ? Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              AppLocalizations.of(context).customMapCameraError,
              textAlign: TextAlign.center,
            ),
          )
        : const CircularProgressIndicator(),
  );

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final camera = _camera;
    final macCamera = _macCamera;
    return PopScope<CustomMapSource>(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          _finished = true;
          _configureCamera(false);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(s.customMapScanQr)),
        body: Column(
          children: [
            Expanded(
              child: _cameraError
                  ? _status(context, failed: true)
                  : macCamera != null
                  ? Center(
                      child: AspectRatio(
                        aspectRatio: macCamera.size.aspectRatio,
                        child: Texture(textureId: macCamera.textureId!),
                      ),
                    )
                  : camera != null
                  ? Center(child: CameraPreview(camera))
                  : _status(context, failed: false),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _invalid ? s.customMapInvalidQr : s.customMapScanHint,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
