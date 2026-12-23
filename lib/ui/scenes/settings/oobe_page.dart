import 'dart:async';
import '../../../model/terms_version.dart';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform, kIsWeb;
import 'package:flutter/services.dart' show Clipboard, SystemNavigator;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../model/aprsdroid_import.dart';

import '../../../data/platform/backup_io.dart' if (dart.library.html) '../../../data/platform/backup_io_web.dart' as backup_io;
import '../../../domain/device/device_sources.dart';
import '../../../domain/repositories/acn_repository.dart';
import '../../../domain/repositories/aprs_is_repository.dart';
import '../../../domain/repositories/backup_repository.dart';
import '../../../domain/repositories/feature_settings_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/map_settings_repository.dart';
import '../../../domain/repositories/oobe_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/system_ui_repository.dart';
import '../../../domain/station/station_coordinator.dart';
import '../../theme/theme.dart';
import '../../../model/aprs_symbol_meta.dart';
import '../../../utils/features.dart';
import '../../../utils/ssid.dart';
import '../../widgets/common_widgets.dart';
import 'terms_page.dart';
import '../../widgets/settings_widgets.dart';
import '../../../model/backup.dart';
import '../../../data/sources/backup_store.dart';
import 'oobe_view_model.dart';

OobeViewModel _createOobeViewModel(BuildContext ctx) => OobeViewModel(
      oobe: ctx.read<OobeRepository>(),
      identity: ctx.read<IdentityRepository>(),
      systemUi: ctx.read<SystemUiRepository>(),
      aprs: ctx.read<AprsIsRepository>(),
      acn: ctx.read<AcnRepository>(),
      feature: ctx.read<FeatureSettingsRepository>(),
      mapSettings: ctx.read<MapSettingsRepository>(),
      stats: ctx.read<StationStatsRepository>(),
      linkSource: ctx.read<LinkSourceRepository>(),
      backup: ctx.read<BackupRepository>(),
    );

class OobePage extends StatelessWidget {
  final OobeViewModel? viewModel;

  const OobePage({super.key, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<OobeViewModel>.value(
        value: vm,
        child: const _OobeView(),
      );
    }
    return ChangeNotifierProvider<OobeViewModel>(
      create: _createOobeViewModel,
      child: const _OobeView(),
    );
  }
}

class _OobeView extends StatefulWidget {
  const _OobeView();

  @override
  State<_OobeView> createState() => _OobePageState();
}

class _OobePageState extends State<_OobeView> {
  static const int _total = 9;

  int _step = 0;
  bool _busy = false;

  bool _restoring = false;
  final PageController _pc = PageController();
  late final TextEditingController _call;
  late final TextEditingController _server;
  late final TextEditingController _port;
  late final TextEditingController _pass;
  String _symbol = '>';
  String _link = DeviceSources.aprsIs;
  String _ssid = '';
  String _lang = '';
  List<String> _filterCountries = [];
  bool _receiveOthers = false;
  bool _agreed = false;

  OobeViewModel get _vm => context.read<OobeViewModel>();

  static const _syms = [
    ('>', '汽车', Icons.directions_car_rounded),
    ('-', '房屋', Icons.home_rounded),
    ('[', '人', Icons.man_rounded),
    ('k', '卡车', Icons.local_shipping_rounded),
    ('b', '自行车', Icons.directions_bike_rounded),
    ('R', '房车', Icons.airport_shuttle_rounded),
    ('W', '气象站', Icons.cloud_rounded),
    ('!', '警局', Icons.local_police_rounded),
  ];

  @override
  void initState() {
    super.initState();
    final st = _vm.state;
    final rerun = st.oobeDone;
    _call = TextEditingController(text: st.myCall);
    _server = TextEditingController(text: rerun ? st.aprsServer : '');
    _port = TextEditingController(text: rerun ? '${st.aprsPort}' : '');
    _pass = TextEditingController(text: rerun ? st.aprsPasscode : '');
    _symbol = st.mySymbol;
    _ssid = st.mySsid;
    _lang = st.locale;
  }

  @override
  void dispose() {
    _pc.dispose();
    _call.dispose();
    _server.dispose();
    _port.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _next() {
    if (_busy) return;
    switch (_step) {
      case 0:
        _vm.setLocale(_lang);
        break;
      case 1:
        if (!_agreed) {
          _toast(S.of(context).oobeAgreeNeed);
          return;
        }
        break;
      case 2:
        break;
      case 3:
        final res = _vm.submitCallsign(_call.text, _ssid);
        switch (res.error) {
          case OobeCallError.empty:
            _toast(S.of(context).enterCallsign);
            return;
          case OobeCallError.invalidCall:
            _toast(S.of(context).oobeCallInvalid);
            return;
          case OobeCallError.invalidSsid:
            _toast(S.of(context).oobeSsidInvalid);
            return;
          case OobeCallError.none:
            break;
        }
        _ssid = res.ssid;
        _call.text = res.base;
        break;
      case 4:
        _vm.applySymbol(_symbol);
        break;
      case 5:
        _vm.applyReceiveFilter(_filterCountries, _receiveOthers);
        break;
      case 6:
        _vm.applyTrackLogOn();
        break;
      case 7:
        _vm.saveServerConfig(
          acn: _link == DeviceSources.acn,
          serverInput: _server.text,
          portInput: _port.text,
          passInput: _pass.text,
        );
        break;
    }
    if (_step >= _total - 1) {
      unawaited(_vm.finish(
        acn: _link == DeviceSources.acn,
        serverInput: _server.text,
      ));
      return;
    }
    final target = _step + 1;
    setState(() => _step = target);
    _goTo(target);
  }

  void _setBusy(bool v) {
    if (_busy == v) return;
    _busy = v;
    if (mounted) setState(() {});
  }

  void _goTo(int target) {
    _setBusy(true);
    try {
      _pc
          .animateToPage(
            target,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() => _setBusy(false));
    } catch (_) {
      try {
        _pc.jumpToPage(target);
      } catch (_) {}
      _setBusy(false);
    }
    Timer(const Duration(milliseconds: 500), () => _setBusy(false));
  }

  void _back() {
    if (_busy || _step == 0) return;
    final target = _step - 1;
    setState(() => _step = target);
    _goTo(target);
  }

  void _pickLink(String link) {
    setState(() => _link = link);
    final st = _vm.state;
    final isAcn = link == DeviceSources.acn;
    _server.text = st.oobeDone
        ? (isAcn ? st.acnServer : st.aprsServer)
        : '';
    _port.text = st.oobeDone
        ? '${isAcn ? st.acnPort : st.aprsPort}'
        : '';
    _pass.text = st.oobeDone
        ? (isAcn ? st.acnPasscode : st.aprsPasscode)
        : '';
  }


  String _restoreErrText(S s, BackupErrorCode code) {
    switch (code) {
      case BackupErrorCode.notJson:
        return s.backupErrNotJson;
      case BackupErrorCode.notBackup:
        return s.backupErrNotBackup;
      case BackupErrorCode.schemaNewer:
        return s.backupErrSchemaNewer;
      case BackupErrorCode.empty:
        return s.backupErrEmpty;
    }
  }

  Future<String?> _backupFromClipboard(S s) async {
    Object? text;
    try {
      final d = await Clipboard.getData('text/plain');
      text = d?.text;
    } catch (_) {}
    if (!mounted) return null;
    final t = (text ?? '').toString();
    if (t.trim().isEmpty) {
      _toast(s.backupPasteEmpty);
      return null;
    }
    return t;
  }

  Future<String?> _pickBackupText(S s) async {
    backup_io.BackupPickResult r;
    try {
      r = await backup_io.pickBackupFile();
    } catch (_) {
      r = const backup_io.BackupPickResult.fail(
        backup_io.BackupPickError.readFailed,
      );
    }
    if (!mounted) return null;
    final t = r.file?.content;
    if (t != null) return t;
    switch (r.error) {
      case backup_io.BackupPickError.cancelled:
        return null;
      case backup_io.BackupPickError.tooLarge:
        _toast(s.backupErrTooLarge);
        return null;
      case backup_io.BackupPickError.unsupported:
        return _backupFromClipboard(s);
      default:
        _toast(s.backupErrRead);
        return null;
    }
  }

  Future<void> _restoreFromBackup() async {
    if (_restoring) return;
    final s = S.of(context);
    setState(() => _restoring = true);
    final content = await _pickBackupText(s);
    if (!mounted) return;
    if (content == null) {
      setState(() => _restoring = false);
      return;
    }
    BackupData data;
    try {
      data = await parseBackupJsonAsync(content);
    } on BackupException catch (e) {
      if (!mounted) return;
      setState(() => _restoring = false);
      _toast(_restoreErrText(s, e.code));
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() => _restoring = false);
      _toast(s.backupErrRead);
      return;
    }
    if (!mounted) return;
    final cats = data.categories.toSet();
    if (cats.isEmpty) {
      setState(() => _restoring = false);
      _toast(s.backupErrEmpty);
      return;
    }
    BackupApplyResult? res;
    var days = 0;
    try {
      res = await applyBackup(data, cats);
      if (cats.contains(BackupCategory.settings) && data.trackDays.isNotEmpty) {
        try {
          days = await backup_io.applyTrackDays(data.trackDays);
        } catch (_) {}
      }
      if (res.applied > 0 || days > 0) await _vm.reloadFromPrefs();
    } catch (_) {}
    if (!mounted) return;
    setState(() => _restoring = false);
    if (res == null) {
      _toast(s.backupErrRead);
      return;
    }
    if (_vm.state.oobeDone) return;
    _adoptRestored();
    _toast(s.backupImported(res.applied));
  }

  void _adoptRestored() {
    final st = _vm.state;
    final acn = st.acnOn;
    setState(() {
      _call.text = st.myCall;
      _ssid = st.mySsid;
      _symbol = st.mySymbol;
      _lang = st.locale;
      _link = acn ? DeviceSources.acn : DeviceSources.aprsIs;
      _filterCountries = List<String>.from(st.receiveCountries);
      _receiveOthers = st.receiveOthers;
      _server.text = acn ? st.acnServer : st.aprsServer;
      _port.text = '${acn ? st.acnPort : st.aprsPort}';
      _pass.text = acn ? st.acnPasscode : st.aprsPasscode;
    });
  }

  Future<String?> _pickAprsdroidText(S s) async {
    backup_io.BackupPickResult r;
    try {
      r = await backup_io.pickBackupFile();
    } catch (_) {
      r = const backup_io.BackupPickResult.fail(
        backup_io.BackupPickError.readFailed,
      );
    }
    if (!mounted) return null;
    final t = r.file?.content;
    if (t != null) return t;
    switch (r.error) {
      case backup_io.BackupPickError.cancelled:
        return null;
      case backup_io.BackupPickError.unsupported:
        Object? text;
        try {
          final d = await Clipboard.getData('text/plain');
          text = d?.text;
        } catch (_) {}
        if (!mounted) return null;
        final raw = (text ?? '').toString();
        return raw.trim().isEmpty ? null : raw;
      default:
        _toast(s.oobeAdImportRead);
        return null;
    }
  }

  Future<void> _importAprsdroid() async {
    if (_restoring) return;
    final s = S.of(context);
    setState(() => _restoring = true);
    final content = await _pickAprsdroidText(s);
    if (!mounted) return;
    setState(() => _restoring = false);
    if (content == null) return;
    final p = parseAprsdroidProfile(content);
    if (p == null) {
      _toast(s.oobeAdImportBad);
      return;
    }
    if (!mounted) return;
    setState(() {
      _call.text = p.callsign;
      _ssid = normalizeSsid(p.ssid) ?? '';
      if (p.passcode.isNotEmpty) {
        _pass.text = p.passcode;
      } else {
        _pass.clear();
      }
      if (p.symbol.isNotEmpty && _syms.any((x) => x.$1 == p.symbol)) {
        _symbol = p.symbol;
      }
      if (p.server.isNotEmpty) {
        _server.text = p.server;
        _port.text = '${p.port}';
      }
      _link = DeviceSources.aprsIs;
      _step = 3;
    });
    _toast('${s.oobeAdImportOk} ${p.fullCall}');
    _goTo(3);
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final last = _step >= _total - 1;
    return Scaffold(
      backgroundColor: C.pageFill,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 8),
              child: Row(
                children: [
                  AppLogo(size: 36),
                  SizedBox(width: 10),
                  Text(
                    S.of(context).wizard,
                    style: ts(16, w: FontWeight.w800, ls: -0.3),
                  ),
                  Spacer(),
                  Text('${_step + 1} / $_total', style: ts(12, c: C.grey)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  for (var i = 0; i < _total; i++) ...[
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 4,
                        decoration: BoxDecoration(
                          color: i <= _step ? C.blue : C.greyLight,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    if (i < _total - 1) const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
            SizedBox(height: 6),
            Expanded(
              child: PageView(
                controller: _pc,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _languagePick(),
                  _agreement(),
                  _welcome(),
                  _callsign(),
                  _symbolPick(),
                  _filterPick(),
                  _featuresPage(),
                  _serverPage(),
                  _done(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: Row(
                children: [
                  if (_step > 0)
                    OutlinedButton.icon(
                      onPressed: _back,
                      icon: Icon(Icons.arrow_back_rounded, size: 16),
                      label: Text(S.of(context).previous),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: C.slate,
                        side: BorderSide(color: C.borderStrong),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        textStyle: ts(13, w: FontWeight.w600),
                      ),
                    )
                  else
                    SizedBox(width: 96),
                  Spacer(),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _server,
                    builder: (_, v, __) {
                      final filled = v.text.trim().isNotEmpty;
                      return FilledButton.icon(
                        onPressed: _next,
                        icon: Icon(
                          last
                              ? Icons.check_rounded
                              : Icons.arrow_forward_rounded,
                          size: 16,
                        ),
                        label: Text(
                          last
                              ? (filled
                                    ? S.of(context).finish
                                    : S.of(context).oobeFinishLocal)
                              : S.of(context).next,
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: C.blue,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 12,
                          ),
                          textStyle: ts(13, w: FontWeight.w700),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _languagePick() {
    final options = <(String, String)>[
      ('', S.of(context).languageSystem),
      ('zh', S.of(context).languageZh),
      ('zh_TW', S.of(context).languageZhTw),
      ('en', S.of(context).languageEn),
      ('ja', S.of(context).languageJa),
      ('id', S.of(context).languageId),
      ('es', S.of(context).languageEs),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      child: Column(
        children: [
          SizedBox(height: 16),
          Icon(Icons.language_rounded, color: C.blue, size: 52),
          SizedBox(height: 16),
          Text(
            S.of(context).language,
            style: ts(20, w: FontWeight.w800, ls: -0.4),
          ),
          SizedBox(height: 8),
          Text(
            'Select your language',
            textAlign: TextAlign.center,
            style: ts(12, c: C.slate),
          ),
          SizedBox(height: 24),
          ...options.map((opt) {
            final on = _lang == opt.$1;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _lang = opt.$1;
                });
                _vm.setLocale(opt.$1);
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: on ? C.blueBg : C.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: on ? C.blue : C.border,
                    width: on ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.language_rounded,
                      size: 18,
                      color: on ? C.blue : C.greyLight,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        opt.$2,
                        style: ts(
                          15,
                          w: on ? FontWeight.w700 : FontWeight.w500,
                          c: on ? C.blue : C.ink,
                        ),
                      ),
                    ),
                    if (on)
                      Icon(Icons.check_circle_rounded, size: 20, color: C.blue),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _agreement() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      child: Column(
        children: [
          SizedBox(height: 10),
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              color: C.blueBg,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(Icons.description_rounded, size: 36, color: C.blue),
          ),
          SizedBox(height: 18),
          Text(
            S.of(context).oobeAgreeTitle,
            style: ts(20, w: FontWeight.w800, ls: -0.4),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10),
          Text(
            S.of(context).oobeAgreeBody,
            style: ts(13, c: C.slate, h: 1.7),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 18),
          SoftCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _agreeLink(
                  Icons.assignment_rounded,
                  S.of(context).userAgreement,
                  kTermsVersion,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TermsPage()),
                  ),
                ),
                _agreeLink(
                  Icons.gavel_rounded,
                  S.of(context).licenseText,
                  'GPL-3.0',
                  () => launchUrl(
                    Uri.parse(
                      'https://github.com/dariondong/APRSLocus/blob/main/LICENSE',
                    ),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: C.greyBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => setState(() => _agreed = !_agreed),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(
                      _agreed
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: _agreed ? C.blue : C.grey,
                      size: 22,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        S.of(context).oobeAgreeCheck,
                        style: ts(12, c: _agreed ? C.ink : C.slate, h: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 10),
          TextButton(
            onPressed: _exitOobe,
            style: TextButton.styleFrom(foregroundColor: C.red),
            child: Text(
              S.of(context).oobeDeclineExit,
              style: ts(12, w: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _agreeLink(
    IconData icon,
    String label,
    String value,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 15, color: C.blue),
            SizedBox(width: 8),
            Text(label, style: ts(12, c: C.slate)),
            Spacer(),
            Text(value, style: ts(12, c: C.blue, w: FontWeight.w600)),
            SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 16, color: C.grey),
          ],
        ),
      ),
    );
  }

  void _exitOobe() {
    if (kIsWeb) {
      _toast(S.of(context).oobeAgreeNeed);
      return;
    }
    try {
      SystemNavigator.pop();
    } catch (_) {
    }
  }

  Widget _welcome() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      child: Column(
        children: [
          SizedBox(height: 12),
          AppLogo(size: 88),
          SizedBox(height: 22),
          Text(
            S.of(context).oobeWelcomeTitle,
            style: ts(26, w: FontWeight.w800, ls: -0.5),
          ),
          SizedBox(height: 10),
          Text(S.of(context).aboutSubtitle, style: ts(13, c: C.slate, ls: 1)),
          SizedBox(height: 28),
          _feature(
            Icons.map_rounded,
            S.of(context).oobeWelcomeRealMap,
            S.of(context).oobeMapFeatureDesc,
          ),
          SizedBox(height: 12),
          _feature(
            Icons.gps_fixed_rounded,
            S.of(context).oobeWelcomeGps,
            S.of(context).oobeGpsFeatureDesc,
          ),
          SizedBox(height: 12),
          _feature(
            Icons.chat_bubble_rounded,
            S.of(context).oobeWelcomeMsg,
            S.of(context).oobeMsgFeatureDesc,
          ),
          SizedBox(height: 12),
          _feature(
            Icons.wifi_rounded,
            S.of(context).oobeWelcomeIs,
            S.of(context).oobeIsFeatureDesc,
          ),
          SizedBox(height: 20),
          if (defaultTargetPlatform != TargetPlatform.windows) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: C.orangeBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: C.orange.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.lock_clock_rounded, color: C.orange, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      S.of(context).oobeBackgroundTip,
                      style: ts(11, c: C.orange, w: FontWeight.w600, h: 1.5),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
          ],
          Text(S.of(context).oobeNextSteps, style: ts(11, c: C.grey, h: 1.5)),
          SizedBox(height: 4),
          TextButton.icon(
            onPressed: _restoring ? null : _restoreFromBackup,
            icon: const Icon(Icons.settings_backup_restore_rounded, size: 16),
            label: Text(
              S.of(context).oobeRestore,
              style: ts(12, w: FontWeight.w600),
            ),
            style: TextButton.styleFrom(foregroundColor: C.blue),
          ),
          TextButton.icon(
            onPressed: _restoring ? null : _importAprsdroid,
            icon: const Icon(Icons.file_download_rounded, size: 16),
            label: Text(
              S.of(context).oobeAdImport,
              style: ts(12, w: FontWeight.w600),
            ),
            style: TextButton.styleFrom(foregroundColor: C.blue),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              S.of(context).oobeAdImportHint,
              textAlign: TextAlign.center,
              style: ts(10.5, c: C.grey, h: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickSsid(BuildContext context) async {
    final v = await showSsidPicker(context, current: _ssid);
    if (v == null || !mounted) return;
    setState(() => _ssid = v);
  }

  Widget _symIcon(String sym, IconData fallback, {required bool active}) {
    final png = AprsSym.iconAsset('/', sym);
    final color = active ? C.blue : C.slate;
    if (png != null) {
      return Image.asset(
        png,
        width: 30,
        height: 30,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Icon(fallback, color: color, size: 26),
      );
    }
    return Icon(fallback, color: color, size: 26);
  }

  Widget _feature(IconData icon, String title, String desc) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: C.surfaceFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: C.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: C.blueBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: C.blue, size: 20),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: ts(13, w: FontWeight.w700)),
                SizedBox(height: 2),
                Text(desc, style: ts(11, c: C.slate)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _callsign() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      child: Column(
        children: [
          SizedBox(height: 16),
          Icon(Icons.badge_rounded, color: C.blue, size: 52),
          SizedBox(height: 16),
          Text(
            S.of(context).oobeCallTitle,
            style: ts(20, w: FontWeight.w800, ls: -0.4),
          ),
          SizedBox(height: 8),
          Text(
            S.of(context).oobeCallDesc,
            textAlign: TextAlign.center,
            style: ts(12, c: C.slate, h: 1.6),
          ),
          SizedBox(height: 24),
          TextField(
            controller: _call,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.characters,
            style: ts(20, w: FontWeight.w800, ls: 2),
            decoration: InputDecoration(
              hintText: S.of(context).callsign,
              hintStyle: ts(20, c: C.greyLight, w: FontWeight.w800),
              filled: true,
              fillColor: C.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: C.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: C.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: C.blue, width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
            ),
            onSubmitted: (_) => _next(),
          ),
          SizedBox(height: 12),
          Text(S.of(context).ssidOptional, style: ts(13, w: FontWeight.w700)),
          SizedBox(height: 6),
          GestureDetector(
            onTap: () => _pickSsid(context),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: C.surfaceFill,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: C.border),
              ),
              child: Row(
                children: [
                  Icon(Icons.tag_rounded, size: 18, color: C.blue),
                  SizedBox(width: 8),
                  Text(
                    _ssid.isEmpty ? S.of(context).noSsid : '-$_ssid',
                    style: ts(13, c: C.blue, w: FontWeight.w700),
                  ),
                  Spacer(),
                  Icon(Icons.chevron_right_rounded, size: 20, color: C.grey),
                ],
              ),
            ),
          ),
          SizedBox(height: 6),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _call,
            builder: (_, v, __) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: C.blueBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                S.of(context).fullCallsign(
                  '${v.text.trim().toUpperCase()}${_ssid.isEmpty ? '' : '-$_ssid'}',
                ),
                style: ts(12, c: C.blue, w: FontWeight.w600),
              ),
            ),
          ),
          SizedBox(height: 14),
        ],
      ),
    );
  }

  Widget _symbolPick() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      child: Column(
        children: [
          SizedBox(height: 16),
          Icon(Icons.interests_rounded, color: C.blue, size: 52),
          SizedBox(height: 16),
          Text(
            S.of(context).oobeSymbolTitle,
            style: ts(20, w: FontWeight.w800, ls: -0.4),
          ),
          SizedBox(height: 8),
          Text(S.of(context).oobeSymbolDesc, style: ts(12, c: C.slate)),
          SizedBox(height: 24),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              for (final s in _syms)
                GestureDetector(
                  onTap: () => setState(() => _symbol = s.$1),
                  child: Container(
                    width: 92,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: _symbol == s.$1 ? C.blueBg : C.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _symbol == s.$1 ? C.blue : C.border,
                        width: _symbol == s.$1 ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        _symIcon(s.$1, s.$3, active: _symbol == s.$1),
                        SizedBox(height: 8),
                        Text(
                          localizedAprsSymbolName(context, s.$1),
                          style: ts(
                            11,
                            c: _symbol == s.$1 ? C.blue : C.slate,
                            w: _symbol == s.$1
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _filterPick() {
    final entries = StationCoordinator.countryNames.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      child: Column(
        children: [
          SizedBox(height: 16),
          Icon(Icons.public_rounded, color: C.blue, size: 52),
          SizedBox(height: 16),
          Text(
            S.of(context).oobeFilterTitle,
            style: ts(20, w: FontWeight.w800, ls: -0.4),
          ),
          SizedBox(height: 8),
          Text(
            S.of(context).oobeFilterDesc,
            textAlign: TextAlign.center,
            style: ts(12, c: C.slate, h: 1.6),
          ),
          SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: C.purpleBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: C.purple.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.blur_circular_rounded, size: 18, color: C.purple),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.of(context).receiveOthers,
                        style: ts(13, w: FontWeight.w700),
                      ),
                      SizedBox(height: 2),
                      Text(
                        S.of(context).receiveOthersDesc,
                        style: ts(11, c: C.slate),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _receiveOthers,
                  activeColor: C.purple,
                  onChanged: (v) => setState(() => _receiveOthers = v),
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          ...entries.map((e) {
            final on = _filterCountries.contains(e.key);
            return GestureDetector(
              onTap: () => setState(() {
                if (on) {
                  _filterCountries.remove(e.key);
                } else {
                  _filterCountries.add(e.key);
                }
              }),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: on ? C.blueBg : C.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: on ? C.blue : C.border,
                    width: on ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.radio_button_checked_rounded,
                      size: 18,
                      color: on ? C.blue : C.greyLight,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        S.of(context).countryName(e.key),
                        style: ts(
                          13,
                          w: on ? FontWeight.w700 : FontWeight.w500,
                          c: on ? C.blue : C.ink,
                        ),
                      ),
                    ),
                    Text(e.key, style: ts(11, c: C.grey)),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _featuresPage() {
    final s = S.of(context);
    final vmState = context.select<OobeViewModel, OobeState>((vm) => vm.state);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      child: Column(
        children: [
          SizedBox(height: 16),
          Icon(Icons.widgets_rounded, color: C.purple, size: 52),
          SizedBox(height: 16),
          Text(
            s.oobeFeatureTitle,
            style: ts(20, w: FontWeight.w800, ls: -0.4),
          ),
          SizedBox(height: 8),
          Text(
            s.oobeFeatureDesc,
            textAlign: TextAlign.center,
            style: ts(12, c: C.slate, h: 1.6),
          ),
          SizedBox(height: 16),
          SoftCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SettingsSwitch(
                  s.featureWeather,
                  value: vmState.weatherEnabled,
                  color: C.purple,
                  onChanged: (v) => _vm.setWeatherEnabled(v),
                ),
                for (final f in AppFeature.values)
                  SettingsSwitch(
                    _featureLabel(f, s),
                    value: !vmState.featuresOff.contains(f.id),
                    color: C.purple,
                    onChanged: (v) => _vm.setFeature(f.id, v),
                  ),
              ],
            ),
          ),
          SizedBox(height: 12),
        ],
      ),
    );
  }

  String _featureLabel(AppFeature f, S s) {
    switch (f) {
      case AppFeature.rank:
        return s.sportRank;
      case AppFeature.honor:
        return s.honorWall;
      case AppFeature.sponsor:
        return s.sponsorEntry;
      case AppFeature.lifeGuard:
        return s.lifeGuard;
      case AppFeature.translate:
        return s.featureTranslate;
      case AppFeature.tracks:
        return s.historyTracks;
      case AppFeature.adif:
        return s.exportAdif;
      case AppFeature.cloudSync:
        return s.syncTitle;
    }
  }

  Widget _serverPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      child: Column(
        children: [
          SizedBox(height: 16),
          Icon(Icons.wifi_rounded, color: C.blue, size: 52),
          SizedBox(height: 16),
          Text(
            S.of(context).oobeServerTitle,
            style: ts(20, w: FontWeight.w800, ls: -0.4),
          ),
          SizedBox(height: 8),
          Text(
            S.of(context).oobeServerDesc,
            textAlign: TextAlign.center,
            style: ts(12, c: C.slate, h: 1.6),
          ),
          SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _linkCard(
                  title: S.of(context).dataSourceAprsIs,
                  desc: S.of(context).dataSourceAprsIsDesc,
                  icon: Icons.cloud_rounded,
                  on: _link == DeviceSources.aprsIs,
                  onTap: () => _pickLink(DeviceSources.aprsIs),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _linkCard(
                  title: S.of(context).acnCardTitle,
                  desc: S.of(context).acnCardSubtitle,
                  icon: Icons.hub_rounded,
                  on: _link == DeviceSources.acn,
                  onTap: () => _pickLink(DeviceSources.acn),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          _field(S.of(context).server, _server, ''),
          SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _field(S.of(context).port, _port, '14580')),
              SizedBox(width: 10),
              Expanded(
                child: _field(
                  S.of(context).passcode,
                  _pass,
                  '-1',
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: C.redBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, size: 16, color: C.red),
                    SizedBox(width: 6),
                    Text(
                      S.of(context).passcodeImportant,
                      style: ts(12, c: C.red, w: FontWeight.w700),
                    ),
                  ],
                ),
                SizedBox(height: 6),
                Text(
                  S.of(context).passcodeImportantDesc,
                  style: ts(11, c: C.red, w: FontWeight.w500, h: 1.4),
                ),
              ],
            ),
          ),
          SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: _skipServer,
              style: OutlinedButton.styleFrom(
                foregroundColor: C.slate,
                side: BorderSide(color: C.borderStrong),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: ts(13.5, w: FontWeight.w700),
              ),
              child: Text(S.of(context).oobeServerSkip),
            ),
          ),
        ],
      ),
    );
  }

  void _skipServer() {
    _server.clear();
    _port.clear();
    _pass.clear();
    _next();
  }

  Widget _linkCard({
    required String title,
    required String desc,
    required IconData icon,
    required bool on,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: on ? C.blueBg : C.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: on ? C.blue : C.border,
            width: on ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: on ? C.blue : C.grey),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: ts(
                      12.5,
                      w: FontWeight.w700,
                      c: on ? C.blue : C.ink,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  on
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 15,
                  color: on ? C.blue : C.greyLight,
                ),
              ],
            ),
            SizedBox(height: 4),
            Text(
              desc,
              style: ts(10.5, c: C.slate, h: 1.35),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _done() {
    final s = S.of(context);
    final acnLink = _link == DeviceSources.acn;
    final call =
        '${_call.text.trim().toUpperCase()}${_ssid.isEmpty ? '' : '-$_ssid'}';
    final server = _server.text.trim();
    final linkName = acnLink ? s.acnCardTitle : s.dataSourceAprsIs;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      child: Column(
        children: [
          SizedBox(height: 16),
          Icon(Icons.check_circle_rounded, color: C.green, size: 52),
          SizedBox(height: 16),
          Text(s.oobeDoneTitle, style: ts(20, w: FontWeight.w800, ls: -0.4)),
          SizedBox(height: 8),
          Text(
            server.isEmpty
                ? s.oobeDoneLocalNote
                : s.oobeDoneConnectNote(linkName),
            textAlign: TextAlign.center,
            style: ts(12, c: C.slate, h: 1.6),
          ),
          SizedBox(height: 20),
          SoftCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _sumRow(s.callsign, call.isEmpty ? '—' : call),
                _sumRow(
                  s.oobeDoneSymbolLabel,
                  localizedAprsSymbolName(context, _symbol),
                ),
                _sumRow(
                  s.server,
                  server.isEmpty ? s.oobeDoneUnset : '$linkName · $server',
                ),
              ],
            ),
          ),
          SizedBox(height: 18),
          _feature(Icons.public_rounded, s.oobeDoneMap, s.oobeDoneMapDesc),
          SizedBox(height: 12),
          _feature(Icons.send_rounded, s.oobeDoneBeacon, s.oobeDoneBeaconDesc),
          SizedBox(height: 12),
          _feature(
            Icons.menu_book_rounded,
            s.manualTitle,
            s.oobeDoneManualDesc,
          ),
        ],
      ),
    );
  }

  Widget _sumRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
      ),
      child: Row(
        children: [
          Text(label, style: ts(12, c: C.slate)),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ts(12.5, c: C.ink, w: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, String hint,
      {ValueChanged<String>? onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: ts(11, c: C.slate, w: FontWeight.w600),
        ),
        SizedBox(height: 6),
        TextField(
          controller: ctrl,
          style: ts(13, w: FontWeight.w600),
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: ts(13, c: C.greyLight),
            isDense: true,
            filled: true,
            fillColor: C.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: C.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: C.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: C.blue, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }
}
