import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;


bool get isIOSPlatform =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

bool get tncPlatformSupported => !isIOSPlatform;

bool get k10PlatformSupported =>
    !kIsWeb && const {
      TargetPlatform.android,
      TargetPlatform.linux,
      TargetPlatform.windows,
    }.contains(defaultTargetPlatform);

bool get tcpLinkPlatformSupported => !kIsWeb;

bool get bleHrPlatformSupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

bool get motionPlatformSupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

bool get gpsSamplingPlatformSupported =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
