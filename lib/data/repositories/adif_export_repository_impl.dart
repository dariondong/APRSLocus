import 'package:flutter/foundation.dart';
import '../../domain/repositories/adif_export_repository.dart';
import '../../domain/contracts/persistable_section.dart';
import '../../model/adif.dart';
import '../../model/aprs_message.dart';
import '../../model/chat_group.dart';
import '../../model/station.dart';
import '../../domain/contracts/pref_reader.dart';
import '../../domain/contracts/pref_writer.dart';

class AdifExportRepositoryImpl extends ChangeNotifier
    implements AdifExportRepository, PersistableSection {
  AdifExportRepositoryImpl({
    required List<AprsMsg> Function() messages,
    required List<ChatGroup> Function() chatGroups,
    required List<Station> Function() stations,
    required void Function() onPersist,
  })  : _messages = messages,
        _chatGroups = chatGroups,
        _stations = stations,
        _onPersist = onPersist;

  final List<AprsMsg> Function() _messages;
  final List<ChatGroup> Function() _chatGroups;
  final List<Station> Function() _stations;
  final void Function() _onPersist;
  String _mode = 'PKT';
  bool _subModeAprs = true;
  String _band = '';
  String _freq = '';
  bool _stripSsid = false;

  @override
  AdifOptions get adifOptions => AdifOptions(
        mode: _mode.isEmpty ? null : _mode,
        subModeAprs: _subModeAprs,
        band: _band.isEmpty ? null : _band,
        freq: _freq.isEmpty ? null : _freq,
        stripSsid: _stripSsid,
      );

  @override
  void setAdifOptions(AdifOptions o) {
    _mode = o.mode ?? '';
    _subModeAprs = o.subModeAprs;
    _band = o.band ?? '';
    _freq = o.freq ?? '';
    _stripSsid = o.stripSsid;
    _onPersist();
    notifyListeners();
  }

  @override
  List<AprsMsg> get messages => _messages();

  @override
  List<ChatGroup> get chatGroups => _chatGroups();

  @override
  List<Station> get stations => _stations();

  @override
  Set<String> get prefKeys => const {
        'adifMode',
        'adifSubMode',
        'adifBand',
        'adifFreq',
        'adifStripSsid',
      };

  @override
  Future<void> load(PrefReader prefs) async {
    loadMode(prefs.getString('adifMode'));
    loadSubMode(prefs.getBool('adifSubMode'));
    loadBand(prefs.getString('adifBand'));
    loadFreq(prefs.getString('adifFreq'));
    loadStripSsid(prefs.getBool('adifStripSsid'));
  }

  @override
  Future<void> save(PrefWriter writer) async {
    await writer.setString('adifMode', _mode);
    await writer.setBool('adifSubMode', _subModeAprs);
    await writer.setString('adifBand', _band);
    await writer.setString('adifFreq', _freq);
    await writer.setBool('adifStripSsid', _stripSsid);
  }

  @override
  Future<void> resetToDefaults() async {
    reset();
  }

  void loadMode(String? v) {
    if (v != null) _mode = v;
  }

  void loadSubMode(bool? v) {
    if (v != null) _subModeAprs = v;
  }

  void loadBand(String? v) {
    if (v != null) _band = v;
  }

  void loadFreq(String? v) {
    if (v != null) _freq = v;
  }

  void loadStripSsid(bool? v) {
    if (v != null) _stripSsid = v;
  }

  void reset() {
    _mode = 'PKT';
    _subModeAprs = true;
    _band = '';
    _freq = '';
    _stripSsid = false;
  }
}
