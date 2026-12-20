
library;

import 'dart:io';
import 'package:flutter/services.dart';

class IcomLanAndroidNetworkInfo {
  const IcomLanAndroidNetworkInfo({
    required this.status,
    this.networkHandle,
    this.ipv4Address,
  });

  final String status;
  final int? networkHandle;
  final String? ipv4Address;

  bool get isAvailable => status == 'AVAILABLE';

  @override
  String toString() =>
      'IcomLanAndroidNetworkInfo(status=$status, networkHandle=$networkHandle, ipv4=$ipv4Address)';
}

class IcomLanAndroidNetwork {
  IcomLanAndroidNetwork._();

  static const MethodChannel channel =
      MethodChannel('com.aprslocus/ic705_network');

  static Future<IcomLanAndroidNetworkInfo?> findRadioNetwork({
    MethodChannel? overrideChannel,
  }) async {
    final activeChannel = overrideChannel ?? channel;
    if (!Platform.isAndroid && overrideChannel == null) return null;
    try {
      final res =
          await activeChannel.invokeMapMethod<String, dynamic>('findRadioNetwork');
      if (res == null) return null;
      return IcomLanAndroidNetworkInfo(
        status: res['status'] as String? ?? 'UNKNOWN',
        networkHandle: (res['networkHandle'] as num?)?.toInt(),
        ipv4Address: res['ipv4Address'] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> requestRadioNetwork({MethodChannel? overrideChannel}) async {
    final activeChannel = overrideChannel ?? channel;
    if (!Platform.isAndroid && overrideChannel == null) return;
    try {
      await activeChannel.invokeMethod('requestRadioNetwork');
    } catch (_) {}
  }

  static Future<void> releaseRadioNetwork({MethodChannel? overrideChannel}) async {
    final activeChannel = overrideChannel ?? channel;
    if (!Platform.isAndroid && overrideChannel == null) return;
    try {
      await activeChannel.invokeMethod('releaseRadioNetwork');
    } catch (_) {}
  }

  static Future<Map<String, dynamic>?> status({MethodChannel? overrideChannel}) async {
    final activeChannel = overrideChannel ?? channel;
    if (!Platform.isAndroid && overrideChannel == null) return null;
    try {
      return await activeChannel.invokeMapMethod<String, dynamic>('status');
    } catch (_) {
      return null;
    }
  }
}

