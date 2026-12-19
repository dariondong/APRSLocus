import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/result.dart';
import '../../../domain/repositories/cloud_sync_repository.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import 'sync_cards_view_model.dart';

class CloudSyncCards extends StatelessWidget {
  final CloudSyncCardsViewModel? viewModel;

  const CloudSyncCards({super.key, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<CloudSyncCardsViewModel>.value(
        value: vm,
        child: const _CloudSyncCardsView(),
      );
    }
    return ChangeNotifierProvider<CloudSyncCardsViewModel>(
      create: (ctx) =>
          CloudSyncCardsViewModel(sync: ctx.read<CloudSyncRepository>()),
      child: const _CloudSyncCardsView(),
    );
  }
}

class _CloudSyncCardsView extends StatefulWidget {
  const _CloudSyncCardsView();

  @override
  State<_CloudSyncCardsView> createState() => _CloudSyncCardsViewState();
}

class _CloudSyncCardsViewState extends State<_CloudSyncCardsView> {
  final _account = TextEditingController();
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    final vm = context.read<CloudSyncCardsViewModel>();
    _account.text = vm.state.syncAccount;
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

  String _lastText(S s, CloudSyncCardsState st) {
    final stamps = [st.syncMsgAt, st.syncPullAt, st.syncTrackAt]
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

  String _short(String iso) {
    if (iso.length < 16) return '';
    return '${iso.substring(5, 10)} ${iso.substring(11, 16)}';
  }

  Future<void> _login(CloudSyncCardsViewModel vm) async {
    await vm.loginCommand.execute(_account.text, _password.text);
    if (!mounted) return;
    final res = vm.loginCommand.result;
    if (res is Ok<bool> && res.value) {
      _password.clear();
    }
  }

  Future<void> _runNow(S s, CloudSyncCardsViewModel vm) async {
    await vm.runNowCommand.execute();
    if (!mounted) return;
    final res = vm.runNowCommand.result;
    if (res is Ok<bool> && res.value) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(s.syncRunDone), behavior: SnackBarBehavior.floating),
      );
    }
  }

  Future<void> _clearCloud(S s, CloudSyncCardsViewModel vm) async {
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
    await vm.clearCloudCommand.execute();
    if (!mounted) return;
    final res = vm.clearCloudCommand.result;
    if (res is Ok<bool> && res.value) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.syncClearDone),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _removeDevice(
    S s,
    CloudSyncCardsViewModel vm,
    String id,
  ) async {
    await vm.removeDeviceCommand.execute(id);
    if (!mounted) return;
    final res = vm.removeDeviceCommand.result;
    if (res is Ok<bool> && res.value) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.syncDeviceRemoved),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.watch<CloudSyncCardsViewModel>();
    final st = vm.state;
    return Column(children: [
      _syncCard(s, vm, st),
      const SizedBox(height: 16),
      _dataCard(s, vm, st),
      if (st.loggedIn) ...[
        const SizedBox(height: 16),
        _devicesCard(s, vm, st),
      ],
    ]);
  }

  Widget _syncCard(S s, CloudSyncCardsViewModel vm, CloudSyncCardsState st) {
    final logged = st.loggedIn;
    return SettingsSectionCard(
      title: s.syncTitle,
      subtitle: s.syncLead,
      icon: Icons.cloud_sync_rounded,
      color: C.blue,
      children: [
        SettingsRow2(
          s.syncServer,
          st.syncBase.isEmpty ? s.oobeDoneUnset : st.syncBase,
        ),
        SettingsHint(s.syncPlainHint, color: C.orange),
        if (logged)
          SettingsRow2(
            s.syncAccount,
            st.syncCall.isEmpty ? s.syncLoggedIn('-') : s.syncLoggedIn(st.syncCall),
          )
        else ...[
          SettingsInput(
            s.syncAccount,
            _account,
            onChanged: vm.setSyncAccount,
            hint: s.syncAccount,
          ),
          _passwordRow(s),
          SettingsHint(s.syncAccountHint),
        ],
        _loginRow(s, vm, st, logged: logged),
        SettingsChoice<String>(
          s.syncMode,
          value: st.syncMode,
          options: const ['off', 'manual', 'auto'],
          labelOf: (v) => switch (v) {
            'auto' => s.syncModeAuto,
            'manual' => s.syncModeManual,
            _ => s.syncModeOff,
          },
          onChanged: vm.setSyncMode,
        ),
        if (st.syncMode == 'auto')
          SettingsChoice<int>(
            s.syncAutoEvery,
            value: st.syncAutoMinutes,
            options: CloudSyncCardsViewModel.syncAutoChoices,
            labelOf: (v) => s.syncEveryMin('$v'),
            onChanged: vm.setSyncAutoMinutes,
          ),
        SettingsHint(s.syncModeAutoHint),
        SettingsSwitch(
          s.syncMessages,
          value: st.syncMessagesOn,
          onChanged: vm.setSyncMessagesOn,
        ),
        SettingsSwitch(
          s.syncTracks,
          value: st.syncTracksOn,
          onChanged: vm.setSyncTracksOn,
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

  Widget _loginRow(
    S s,
    CloudSyncCardsViewModel vm,
    CloudSyncCardsState st, {
    required bool logged,
  }) {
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
              onPressed: st.busy
                  ? null
                  : (logged
                        ? () => unawaited(vm.logoutCommand.execute())
                        : () => unawaited(_login(vm))),
              child: Text(logged ? s.syncLogout : s.syncLogin, style: ts(13)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dataCard(S s, CloudSyncCardsViewModel vm, CloudSyncCardsState st) {
    final ready = st.loggedIn;
    return SettingsSectionCard(
      title: s.syncCloudData,
      icon: Icons.cloud_done_rounded,
      color: C.blue,
      children: [
        SettingsRow2(
          s.syncMessages,
          ready ? s.syncMsgSummary('${st.remoteMsgCount}') : '—',
        ),
        SettingsRow2(
          s.syncTracks,
          ready
              ? s.syncTrackSummary(
                  '${st.remoteTrackDays}',
                  '${st.remoteTrackPoints}',
                )
              : '—',
        ),
        SettingsRow2(
          s.syncBackups,
          ready ? s.syncBackupsCount('${st.remoteBackupsCount}') : '—',
        ),
        SettingsRow2(s.syncLastAt, _lastText(s, st)),
        if (st.errorCode.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 2),
            child: Text(
              _errText(s, st.errorCode),
              style: ts(12, c: C.red, h: 1.4),
            ),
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
                  onPressed: (st.busy || !st.syncReady)
                      ? null
                      : () => unawaited(_runNow(s, vm)),
                  icon: st.busy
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
                  onPressed: (st.busy || !ready)
                      ? null
                      : () => unawaited(_clearCloud(s, vm)),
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

  Widget _devicesCard(
    S s,
    CloudSyncCardsViewModel vm,
    CloudSyncCardsState st,
  ) {
    return SettingsSectionCard(
      title: s.syncDevicesTitle,
      icon: Icons.devices_rounded,
      color: C.purple,
      children: [
        SettingsHint(s.syncDeviceHint),
        for (final row in st.remoteDevices) _deviceRow(s, vm, st, row),
      ],
    );
  }

  Widget _deviceRow(
    S s,
    CloudSyncCardsViewModel vm,
    CloudSyncCardsState st,
    CloudSyncDeviceItem row,
  ) {
    final id = row.device;
    final last = _short(row.last);
    final mine = id.isNotEmpty && id == st.syncDeviceId;
    final bits = [row.platform, row.ver].where((x) => x.isNotEmpty).join(' ');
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
              onPressed: st.busy
                  ? null
                  : () => unawaited(_removeDevice(s, vm, id)),
              child: Text(s.syncDeviceRemove, style: ts(12, c: C.orange)),
            ),
        ],
      ),
    );
  }
}
