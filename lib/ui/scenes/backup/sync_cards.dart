import 'package:flutter/material.dart';


import '../../widgets/settings_widgets.dart';
import 'package:provider/provider.dart';
import '../../../domain/system/cloud_sync_service.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../../model/cloud_sync.dart';

class CloudSyncCards extends StatefulWidget {
  const CloudSyncCards({super.key});

  @override
  State<CloudSyncCards> createState() => _CloudSyncCardsState();
}

class _CloudSyncCardsState extends State<CloudSyncCards> {
  final _account = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String _err = '';
  Map<String, dynamic>? _remote;

  late final CloudSyncService _sync;

  @override
  void initState() {
    super.initState();
    _sync = context.read<CloudSyncService>();
    _account.text = _sync.syncAccount;
    if (_sync.syncToken.isNotEmpty) _refresh();
  }

  @override
  void dispose() {
    _account.dispose();
    _password.dispose();
    super.dispose();
  }

  String _errText(S s, String code) {
    if (code == 'need-login') return s.syncNeedLogin;
    if (code == 'no-http') return s.syncNoWeb;
    if (code == 'no-server') return s.syncNoServer;
    if (code == 'busy') return s.syncBusy;
    if (code == 'missing-account') return '${s.syncAccount} / ${s.syncPassword}';
    return '${s.syncFailed}（$code）';
  }

  String _lastText(S s) {
    final stamps = [_sync.syncMsgAt, _sync.syncPullAt, _sync.syncTrackAt]
        .where((v) => v > 0)
        .toList();
    if (stamps.isEmpty) return s.syncNever;
    final at = DateTime.fromMillisecondsSinceEpoch(
        stamps.reduce((a, b) => a > b ? a : b));
    final now = DateTime.now();
    final hm =
        '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
    if (at.year == now.year && at.month == now.month && at.day == now.day) {
      return hm;
    }
    return '${at.month.toString().padLeft(2, '0')}-'
        '${at.day.toString().padLeft(2, '0')} $hm';
  }

  String _short(String? iso) {
    if (iso == null || iso.length < 16) return '';
    return '${iso.substring(5, 10)} ${iso.substring(11, 16)}';
  }

  Future<void> _refresh() async {
    if (_sync.syncToken.isEmpty) return;
    try {
      final data = await _sync.syncState();
      if (mounted) setState(() => _remote = data);
    } on SyncException catch (error) {
      if (mounted) setState(() => _err = error.code);
    } catch (_) {
      if (mounted) setState(() => _err = 'network');
    }
  }

  Future<void> _login() async {
    setState(() {
      _busy = true;
      _err = '';
    });
    _sync.setSyncAccount(_account.text);
    _sync.setSyncPassword(_password.text);
    final code = await _sync.syncLogin();
    if (!mounted) return;
    setState(() => _busy = false);
    if (code.isNotEmpty) {
      setState(() => _err = code);
      return;
    }
    _password.clear();
    await _refresh();
  }

  Future<void> _logout() async {
    setState(() => _busy = true);
    await _sync.syncLogout();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _remote = null;
    });
  }

  Future<void> _runNow() async {
    final s = S.of(context);
    setState(() {
      _busy = true;
      _err = '';
    });
    final code = await _sync.syncNow();
    if (!mounted) return;
    setState(() => _busy = false);
    if (code.isNotEmpty) {
      setState(() => _err = code);
      return;
    }
    await _refresh();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.syncRunDone), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _clearCloud() async {
    final s = S.of(context);
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.syncClear, style: T.h2),
        content: Text(s.syncClearAsk, style: ts(12, c: C.slate, h: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel, style: ts(13, c: C.slate)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.orange),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.syncClear, style: ts(13)),
          ),
        ],
      ),
    );
    if (go != true || !mounted) return;
    setState(() => _busy = true);
    final code = await _sync.syncClearCloud();
    if (!mounted) return;
    setState(() => _busy = false);
    if (code.isNotEmpty) {
      setState(() => _err = code);
      return;
    }
    await _refresh();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.syncClearDone), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _removeDevice(S s, String id) async {
    if (id.isEmpty) return;
    setState(() => _busy = true);
    try {
      await _sync.syncApi.dropDevice(id);
      if (!mounted) return;
      setState(() => _busy = false);
      await _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(s.syncDeviceRemoved),
            behavior: SnackBarBehavior.floating),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _err = 'network';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListenableBuilder(
      listenable: _sync,
      builder: (context, _) => Column(children: [
        _syncCard(s),
        const SizedBox(height: 16),
        _dataCard(s),
        if (_sync.syncToken.isNotEmpty) ...[
          const SizedBox(height: 16),
          _devicesCard(s),
        ],
      ]),
    );
  }

  Widget _syncCard(S s) {
    final logged = _sync.syncToken.isNotEmpty;
    return SettingsSectionCard(
      title: s.syncTitle,
      subtitle: s.syncLead,
      icon: Icons.cloud_sync_rounded,
      color: C.blue,
      children: [
        SettingsRow2(
          s.syncServer,
          _sync.syncBase.isEmpty ? s.oobeDoneUnset : _sync.syncBase,
        ),
        SettingsHint(s.syncPlainHint, color: C.orange),
        if (logged)
          SettingsRow2(
            s.syncAccount,
            _sync.syncCall.isEmpty ? s.syncLoggedIn('-') : s.syncLoggedIn(_sync.syncCall),
          )
        else ...[
          SettingsInput(
            s.syncAccount,
            _account,
            onChanged: _sync.setSyncAccount,
            hint: s.syncAccount,
          ),
          _passwordRow(s),
          SettingsHint(s.syncAccountHint),
        ],
        _loginRow(s, logged: logged),
        SettingsChoice<String>(
          s.syncMode,
          value: _sync.syncMode,
          options: const ['off', 'manual', 'auto'],
          labelOf: (v) => switch (v) {
            'auto' => s.syncModeAuto,
            'manual' => s.syncModeManual,
            _ => s.syncModeOff,
          },
          onChanged: _sync.setSyncMode,
        ),
        if (_sync.syncMode == 'auto')
          SettingsChoice<int>(
            s.syncAutoEvery,
            value: _sync.syncAutoMinutes,
            options: CloudSyncService.syncAutoChoices,
            labelOf: (v) => s.syncEveryMin('$v'),
            onChanged: _sync.setSyncAutoMinutes,
          ),
        SettingsHint(s.syncModeAutoHint),
        SettingsSwitch(
          s.syncMessages,
          value: _sync.syncMessagesOn,
          onChanged: _sync.setSyncMessagesOn,
        ),
        SettingsSwitch(
          s.syncTracks,
          value: _sync.syncTracksOn,
          onChanged: _sync.setSyncTracksOn,
        ),
        SettingsHint(s.syncContentHint),
      ],
    );
  }

  Widget _passwordRow(S s) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: C.border, width: 0.4))),
        child: Row(
          children: [
            Text(s.syncPassword, style: ts(12, c: C.slate)),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: TextField(
                controller: _password,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                textAlign: TextAlign.right,
                style: ts(13, w: FontWeight.w600),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  hintText: '••••••',
                  hintStyle: ts(12, c: C.greyLight, w: FontWeight.w400),
                  filled: true,
                  fillColor: C.bgSoft,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: C.border, width: 0.4),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: C.border, width: 0.4),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: C.blue, width: 0.8),
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _loginRow(S s, {required bool logged}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      child: Row(
        children: [
          Expanded(
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: logged ? C.slate : C.blue,
                disabledBackgroundColor: C.greyBg,
                padding: const EdgeInsets.symmetric(vertical: 11),
              ),
              onPressed: _busy ? null : (logged ? _logout : _login),
              child: Text(logged ? s.syncLogout : s.syncLogin, style: ts(13)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dataCard(S s) {
    final ready = _sync.syncToken.isNotEmpty;
    final msgs = (_remote?['messages'] as Map?) ?? const {};
    final tracks = (_remote?['tracks'] as Map?) ?? const {};
    final backups = (_remote?['backups'] as List?) ?? const [];
    final msgCount = (msgs['count'] as num?)?.toInt() ?? 0;
    final days = (tracks['days'] as num?)?.toInt() ?? 0;
    final points = (tracks['points'] as num?)?.toInt() ?? 0;
    return SettingsSectionCard(
      title: s.syncCloudData,
      icon: Icons.cloud_done_rounded,
      color: C.blue,
      children: [
        SettingsRow2(
          s.syncMessages,
          ready ? s.syncMsgSummary('$msgCount') : '—',
        ),
        SettingsRow2(
          s.syncTracks,
          ready ? s.syncTrackSummary('$days', '$points') : '—',
        ),
        SettingsRow2(
          s.syncBackups,
          ready ? s.syncBackupsCount('${backups.length}') : '—',
        ),
        SettingsRow2(s.syncLastAt, _lastText(s)),
        if (_err.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 2),
            child: Text(_errText(s, _err), style: ts(12, c: C.red, h: 1.4)),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: C.blue,
                    disabledBackgroundColor: C.greyBg,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                  onPressed: (_busy || !_sync.syncReady) ? null : _runNow,
                  icon: _busy
                      ? SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: C.white,
                          ),
                        )
                      : const Icon(Icons.sync_rounded, size: 16),
                  label: Text(s.syncNow, style: ts(12)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    side: BorderSide(color: C.orange.withValues(alpha: 0.4)),
                  ),
                  onPressed: (_busy || !ready) ? null : _clearCloud,
                  icon: Icon(Icons.delete_outline_rounded, size: 16, color: C.orange),
                  label: Text(s.syncClear, style: ts(12, c: C.orange)),
                ),
              ),
            ],
          ),
        ),
        SettingsHint(s.syncClearHint),
        SettingsHint(s.syncBackupElsewhere),
      ],
    );
  }

  Widget _devicesCard(S s) {
    final list = (_remote?['devices'] as List?) ?? const [];
    return SettingsSectionCard(
      title: s.syncDevicesTitle,
      icon: Icons.devices_rounded,
      color: C.purple,
      children: [
        SettingsHint(s.syncDeviceHint),
        for (final row in list)
          if (row is Map) _deviceRow(s, Map<String, dynamic>.from(row)),
      ],
    );
  }

  Widget _deviceRow(S s, Map<String, dynamic> row) {
    final id = (row['device'] as String?) ?? '';
    final ver = (row['ver'] as String?) ?? '';
    final plat = (row['platform'] as String?) ?? '';
    final last = _short(row['last'] as String?);
    final mine = id.isNotEmpty && id == _sync.syncDeviceId;
    final bits = [plat, ver].where((x) => x.isNotEmpty).join(' ');
    final title = mine
        ? '${bits.isEmpty ? id : bits} · ${s.syncDeviceThis}'
        : (bits.isEmpty ? id : bits);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: ts(12, w: FontWeight.w600)),
                if (last.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(last, style: ts(11, c: C.slate)),
                  ),
              ],
            ),
          ),
          if (!mine)
            TextButton(
              onPressed: _busy ? null : () => _removeDevice(s, id),
              child: Text(s.syncDeviceRemove, style: ts(12, c: C.orange)),
            ),
        ],
      ),
    );
  }
}
