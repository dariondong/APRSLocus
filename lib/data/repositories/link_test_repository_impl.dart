import 'package:flutter/foundation.dart';
import '../../domain/device/device_sources.dart';
import '../../domain/repositories/link_test_repository.dart';
import '../../model/app_info.dart';
import '../devices/audio_link.dart';
import '../devices/tnc_link.dart';
import '../platform/link_diag.dart';

class LinkTestRepositoryImpl extends ChangeNotifier
    implements LinkTestRepository {
  LinkTestRepositoryImpl({
    required this.audio,
    required this.tnc,
    required bool Function() connected,
    required bool Function() usingK10,
    required String Function() myFullCall,
    required String Function() txPath,
    required String Function() dataSource,
    required String? Function(String src, String raw) sendVia,
    required void Function(String raw, String src) onSent,
  })  : _connected = connected,
        _usingK10 = usingK10,
        _myFullCall = myFullCall,
        _txPath = txPath,
        _dataSource = dataSource,
        _sendVia = sendVia,
        _onSent = onSent;

  @override
  final AudioLink audio;

  @override
  final TncLink tnc;

  final bool Function() _connected;
  final bool Function() _usingK10;
  final String Function() _myFullCall;
  final String Function() _txPath;
  final String Function() _dataSource;
  final String? Function(String src, String raw) _sendVia;
  final void Function(String raw, String src) _onSent;

  @override
  bool get connected => _connected();

  @override
  String? sendTestFrame() {
    if (!connected) return 'not-connected';
    final raw = LinkDiag.testFrame(_myFullCall(), _txPath(), AppInfo.version);
    if (_usingK10()) return _sendVia(DeviceSources.k10, raw);
    final src = _dataSource();
    final err = _sendVia(src, raw);
    if (err != null) return err;
    _onSent(raw, src);
    return null;
  }
}
