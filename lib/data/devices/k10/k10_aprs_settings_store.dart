import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../domain/radio/tnc/tnc_base.dart';
import '../../../model/device/k10_config.dart';

class K10AprsSettingsStore {
  static const _kConfig = 'k10ConfigJson';
  static const _kDevice = 'k10DeviceJson';

  Future<K10Config?> loadConfig() async {
    final p = await SharedPreferences.getInstance();
    final c = p.getString(_kConfig);
    if (c == null || c.isEmpty) return null;
    return K10Config.fromJson(jsonDecode(c));
  }

  Future<TncDevice?> loadDevice() async {
    final p = await SharedPreferences.getInstance();
    final d = p.getString(_kDevice);
    if (d == null || d.isEmpty) return null;
    return TncDevice.fromJson(jsonDecode(d));
  }

  Future<void> persistConfig(K10Config config) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kConfig, jsonEncode(config.toJson()));
  }

  Future<void> persistDevice(TncDevice? device) async {
    final p = await SharedPreferences.getInstance();
    if (device == null) {
      await p.remove(_kDevice);
    } else {
      await p.setString(_kDevice, jsonEncode(device.toJson()));
    }
  }
}
