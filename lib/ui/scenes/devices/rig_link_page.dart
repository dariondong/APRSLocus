import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/radio/rig/rig_daemon_base.dart';
import '../../../domain/repositories/rig_repository.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import 'rig_link_view_model.dart';

class RigLinkPage extends StatelessWidget {
  final RigLinkViewModel? viewModel;

  const RigLinkPage({super.key, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<RigLinkViewModel>.value(
        value: vm,
        child: const _RigLinkView(),
      );
    }
    return ChangeNotifierProvider<RigLinkViewModel>(
      create: (ctx) => RigLinkViewModel(rig: ctx.read<RigRepository>()),
      child: const _RigLinkView(),
    );
  }
}

class _RigLinkView extends StatelessWidget {
  const _RigLinkView();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SettingsPageShell(
      title: s.rigLinkTitle,
      subtitle: s.rigLinkLead,
      icon: Icons.tune_rounded,
      color: C.blue,
      body: Column(children: [
        const RigCards(),
        const SizedBox(height: 24),
      ]),
    );
  }
}

class RigCards extends StatefulWidget {
  const RigCards({super.key});

  @override
  State<RigCards> createState() => _RigCardsState();
}

class _RigCardsState extends State<RigCards> {
  late final TextEditingController _host;
  late final TextEditingController _port;
  late final TextEditingController _freq;
  late final TextEditingController _txFreq;
  late final TextEditingController _model;
  late final TextEditingController _device;
  late final TextEditingController _baud;
  late final TextEditingController _localPort;
  String _mode = 'FM';
  Timer? _pttTimer;
  bool _showLog = false;
  bool _showAdvanced = false;

  static const _modes = <String>[
    'FM',
    'NFM',
    'AM',
    'USB',
    'LSB',
    'CW',
    'PKTFM',
    'PKTUSB',
    'PKTLSB',
  ];

  @override
  void initState() {
    super.initState();
    final vm = context.read<RigLinkViewModel>();
    final st = vm.state;
    _host = TextEditingController(text: st.rigHost);
    _port = TextEditingController(text: st.rigPort > 0 ? '${st.rigPort}' : '');
    _freq = TextEditingController(
        text: st.rigFreqHz == null
            ? ''
            : (st.rigFreqHz! / 1000000).toStringAsFixed(3));
    _txFreq = TextEditingController(
        text: st.rigTxFreqHz <= 0
            ? ''
            : (st.rigTxFreqHz / 1000000).toStringAsFixed(3));
    _model = TextEditingController(
        text: st.rigLocalModel > 0 ? '${st.rigLocalModel}' : '');
    _device = TextEditingController(text: st.rigLocalDevice);
    _baud = TextEditingController(
        text: st.rigLocalBaud > 0 ? '${st.rigLocalBaud}' : '');
    _localPort = TextEditingController(
        text: st.rigLocalPort > 0 ? '${st.rigLocalPort}' : '');
    unawaited(vm.locateDaemon());
    if (_modes.contains(st.rigMode)) _mode = st.rigMode;
  }

  @override
  void dispose() {
    _pttTimer?.cancel();
    _host.dispose();
    _port.dispose();
    _freq.dispose();
    _txFreq.dispose();
    _model.dispose();
    _device.dispose();
    _baud.dispose();
    _localPort.dispose();
    super.dispose();
  }

  void _applyFreq(RigLinkViewModel vm) {
    final mhz = double.tryParse(_freq.text.trim().replaceAll(',', '.'));
    if (mhz == null || mhz <= 0) return;
    unawaited(vm.rigSetFreq((mhz * 1000000).round()));
  }

  void _pttOnce(RigLinkViewModel vm) {
    unawaited(vm.rigSetPtt(true));
    _pttTimer?.cancel();
    _pttTimer = Timer(const Duration(seconds: 3), () {
      unawaited(vm.rigSetPtt(false));
    });
  }

  void _applyTxFreq(RigLinkViewModel vm) {
    final txt = _txFreq.text.trim().replaceAll(',', '.');
    if (txt.isEmpty) {
      vm.setRigTxFreq(0);
      return;
    }
    final mhz = double.tryParse(txt);
    if (mhz == null || mhz <= 0) return;
    vm.setRigTxFreq((mhz * 1000000).round());
  }

  Future<void> _pickModel(S s) async {
    final vm = context.read<RigLinkViewModel>();
    final models = await vm.listModels();
    if (!mounted) return;
    if (models.isEmpty) {
      _toast(s.rigDaemonNoModels);
      return;
    }
    final ctrl = TextEditingController();
    final pick = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: C.surfaceFill,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final q = ctrl.text.trim().toLowerCase();
          final list = q.isEmpty
              ? models
              : models
                  .where((m) =>
                      '${m.id} ${m.name}'.toLowerCase().contains(q))
                  .toList();
          return SafeArea(
            top: false,
            child: Padding(
              padding:
                  EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                    child: Row(children: [
                      Text(s.rigDaemonPickModel,
                          style: ts(14, w: FontWeight.w700)),
                      const Spacer(),
                      Text('${list.length}', style: ts(11, c: C.grey)),
                    ]),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                    child: TextField(
                      controller: ctrl,
                      onChanged: (_) => setSheet(() {}),
                      style: ts(13),
                      decoration: InputDecoration(
                        hintText: s.search,
                        hintStyle: ts(13, c: C.greyLight),
                        prefixIcon:
                            Icon(Icons.search_rounded, size: 18, color: C.grey),
                        isDense: true,
                        filled: true,
                        fillColor: C.bgSoft,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final m in list)
                          ListTile(
                            dense: true,
                            title: Text('${m.id}  ${m.name}', style: ts(12.5)),
                            trailing: vm.state.rigLocalModel == m.id
                                ? Icon(Icons.check_rounded,
                                    size: 16, color: C.blue)
                                : null,
                            onTap: () => Navigator.pop(ctx, m.id),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    ctrl.dispose();
    if (pick != null && mounted) {
      vm.setRigLocalModel(pick);
      _model.text = '$pick';
      setState(() {});
    }
  }

  Future<void> _pickPort(S s) async {
    final vm = context.read<RigLinkViewModel>();
    final ports = await vm.listPorts();
    if (!mounted) return;
    if (ports.isEmpty) {
      _toast(s.rigNoPorts);
      return;
    }
    final pick = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: C.surfaceFill,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
              child: Text(s.rigScanPorts, style: ts(14, w: FontWeight.w700)),
            ),
            for (final p in ports)
              ListTile(
                dense: true,
                leading: Icon(Icons.usb_rounded, size: 18, color: C.blue),
                title: Text(p, style: ts(13)),
                trailing: vm.state.rigLocalDevice == p
                    ? Icon(Icons.check_rounded, size: 16, color: C.blue)
                    : null,
                onTap: () => Navigator.pop(ctx, p),
              ),
          ],
        ),
      ),
    );
    if (pick != null && mounted) {
      vm.setRigLocalDevice(pick);
      _device.text = pick;
      setState(() {});
    }
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  Widget _desktopOnlyCard(S s) {
    return Column(children: [
      SettingsSectionCard(
        title: s.rigDaemonCard,
        icon: Icons.memory_rounded,
        color: C.blue,
        children: [SettingsHint(s.rigDesktopOnlyHint)],
      ),
      const SizedBox(height: 16),
    ]);
  }

  Widget _localCard(S s, RigLinkViewModel vm) {
    final st = vm.state;
    final err = _daemonErrorText(s, st.rigDaemonError);
    return Column(children: [
      SettingsSectionCard(
        title: s.rigDaemonCard,
        icon: Icons.memory_rounded,
        color: C.blue,
        children: [
          SettingsSwitch(
            s.rigDaemonSwitch,
            value: st.rigLocalOn,
            color: C.blue,
            enabled: st.daemonSupported,
            onChanged: (v) => unawaited(vm.setRigLocalOn(v)),
          ),
          if (st.rigLocalOn)
            SettingsSwitch(
              s.rigDaemonReuse,
              value: st.rigReuseExisting,
              color: C.blue,
              onChanged: (v) => unawaited(vm.setRigReuseExisting(v)),
            ),
          if (st.rigLocalOn && st.rigReuseExisting)
            SettingsHint(s.rigDaemonReuseHint, color: C.blue),
          if (!st.rigLocalOn)
            SettingsHint(s.rigDaemonEnableHint),
          if (st.rigLocalOn) ...[
          SettingsInput(
            s.rigDaemonModel,
            _model,
            hint: '3085 = IC-705',
            badge: st.rigLocalModel <= 0 ? s.oobeDoneUnset : null,
            onChanged: (v) => vm.setRigLocalModel(int.tryParse(v.trim()) ?? 0),
          ),
          SettingsHint(
            'IC-705 3085 · IC-7300 3073 · FT-891 1036 · dummy 1',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 32),
                ),
                onPressed: () => _pickModel(s),
                icon: Icon(Icons.list_alt_rounded, size: 15, color: C.blue),
                label: Text(s.rigDaemonPickModel,
                    style: ts(11.5, c: C.blue, w: FontWeight.w700)),
              ),
            ),
          ),
          SettingsInput(
            s.rigDaemonDevice,
            _device,
            hint: 'COM3 / /dev/ttyUSB0',
            onChanged: vm.setRigLocalDevice,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 32),
                ),
                onPressed: () => _pickPort(s),
                icon: Icon(Icons.usb_rounded, size: 15, color: C.blue),
                label: Text(s.rigScanPorts,
                    style: ts(11.5, c: C.blue, w: FontWeight.w700)),
              ),
            ),
          ),
          InkWell(
            onTap: () => setState(() => _showAdvanced = !_showAdvanced),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
              child: Row(children: [
                Icon(Icons.tune_rounded, size: 16, color: C.slate),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(s.rigAdvanced,
                      style: ts(12.5, c: C.slate, w: FontWeight.w600)),
                ),
                Icon(
                  _showAdvanced
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  size: 18,
                  color: C.grey,
                ),
              ]),
            ),
          ),
          if (_showAdvanced) ...[
          SettingsInput(
            s.rigDaemonBaud,
            _baud,
            hint: '38400',
            onChanged: (v) => vm.setRigLocalBaud(int.tryParse(v.trim()) ?? 0),
          ),
          SettingsChoice<String>(
            s.rigDaemonPtt,
            value: st.rigLocalPttType,
            options: const ['RIG', 'RTS', 'DTR', 'NONE'],
            labelOf: (v) => v == 'RIG' ? 'RIG (CAT)' : v,
            onChanged: (v) {
              vm.setRigLocalPttType(v);
              if (st.rigLocalOn) {
                unawaited(vm.startRigDaemon(connect: false));
              }
            },
          ),
          SettingsInput(
            s.rigDaemonPort,
            _localPort,
            hint: '$rigDefaultPort',
            onChanged: (v) => vm.setRigLocalPort(int.tryParse(v.trim()) ?? 0),
          ),
          ],
          ],
          SettingsRow2(
            s.rigDaemonState,
            st.rigDaemonBusy
                ? s.rigDaemonStarting
                : (st.daemonRunning
                    ? (st.daemonReused
                        ? s.rigDaemonReused
                        : s.rigDaemonRunning)
                    : s.rigDaemonStopped),
            valueColor: st.daemonRunning ? C.green : C.slate,
          ),
          SettingsRow2(
            s.rigDaemonExe,
            st.daemonExe.isEmpty ? '—' : st.daemonExe,
          ),
          if (err != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
              child: Row(children: [
                Icon(Icons.error_outline_rounded, size: 14, color: C.red),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(err,
                      style: ts(10.5, c: C.red),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                ),
              ]),
            ),
          InkWell(
            onTap: () => setState(() => _showLog = !_showLog),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
              child: Row(children: [
                Icon(Icons.terminal_rounded, size: 15, color: C.slate),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(s.rigDaemonLog,
                      style: ts(12, c: C.slate)),
                ),
                Text('${st.daemonLogLineCount}',
                    style: ts(10, c: C.grey)),
                const SizedBox(width: 4),
                Icon(
                  _showLog
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  size: 18,
                  color: C.grey,
                ),
              ]),
            ),
          ),
          if (_showLog)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: C.bgSoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                st.daemonLog.trim().isEmpty
                    ? s.rigDaemonLogEmpty
                    : st.daemonLog.trim(),
                style: ts(9.5, c: C.slate, h: 1.35),
                maxLines: 12,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          if (st.rigLocalOn)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(40),
                  side: BorderSide(color: C.blue.withValues(alpha: 0.35)),
                ),
                onPressed: st.rigDaemonBusy
                    ? null
                    : () => unawaited(vm.restartRigDaemon()),
                child: Text(s.rigDaemonRestart, style: ts(13, c: C.blue)),
              ),
            ),
        ],
      ),
      const SizedBox(height: 16),
    ]);
  }

  String? _daemonErrorText(S s, RigDaemonError error) {
    switch (error) {
      case RigDaemonError.none:
        return null;
      case RigDaemonError.unsupported:
        return s.rigDaemonUnsupported;
      case RigDaemonError.noBinary:
        return s.rigDaemonNoBinary;
      case RigDaemonError.noModel:
        return s.rigDaemonNoModel;
      case RigDaemonError.inUse:
        return s.rigDaemonInUse;
      case RigDaemonError.portBusy:
        return s.rigDaemonPortBusy;
      case RigDaemonError.exited:
        return s.rigDaemonExited;
      case RigDaemonError.timeout:
        return s.rigDaemonTimeout;
      case RigDaemonError.startFailed:
        return s.rigDaemonFailed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.read<RigLinkViewModel>();
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final st = vm.state;
        final txModes = <String>['', ..._modes];
        if (st.rigTxMode.isNotEmpty && !txModes.contains(st.rigTxMode)) {
          txModes.add(st.rigTxMode);
        }
        return Column(children: [
          if (st.daemonSupported) _localCard(s, vm) else _desktopOnlyCard(s),
          SettingsSectionCard(
            title: s.rigConnection,
            icon: Icons.cable_rounded,
            color: C.blue,
            children: [
              if (st.rigLocalOn)
                SettingsRow2(s.rigAddr, st.rigAddr)
              else ...[
                SettingsInput(
                  s.rigAddr,
                  _host,
                  hint: s.rigAddrHint,
                  badge: st.rigHost.trim().isEmpty ? s.oobeDoneUnset : null,
                  onChanged: vm.setRigHost,
                ),
                SettingsInput(
                  s.port,
                  _port,
                  onChanged: (v) => vm.setRigPort(int.tryParse(v.trim()) ?? 0),
                ),
              ],
              SettingsRow2(
                s.rigStatus,
                st.rigBusy
                    ? '…'
                    : (st.rigConnected ? s.connected : s.disconnected),
                valueColor: st.rigConnected ? C.green : C.slate,
              ),
              SettingsRow2(s.radioCat, st.rigInfo.isEmpty ? '—' : st.rigInfo),
              SettingsRow2(s.rigFreqMhz, st.rigFreqText),
              SettingsRow2(s.rigMode, st.rigMode.isEmpty ? '—' : st.rigMode),
              if (st.rigError.isNotEmpty && st.rigError != 'no-address')
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                  child: Row(children: [
                    Icon(Icons.error_outline_rounded, size: 14, color: C.red),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(st.rigError,
                          style: ts(10.5, c: C.red),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ),
                  ]),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        side: BorderSide(color: C.blue.withValues(alpha: 0.35)),
                      ),
                      onPressed: () => unawaited(vm.reconnectRig()),
                      child: Text(s.reconnect, style: ts(13, c: C.blue)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: C.blue,
                        disabledBackgroundColor: C.greyBg,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                      onPressed: () => unawaited(vm.setRigOn(!st.rigOn)),
                      child: Text(st.rigOn ? s.disconnect : s.rigConnectNow,
                          style: ts(13)),
                    ),
                  ),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SettingsSectionCard(
            title: s.rigControl,
            icon: Icons.radio_rounded,
            color: C.blue,
            children: [
              SettingsInput(s.rigFreqMhz, _freq, hint: '144.640'),
              SettingsChoice<String>(
                s.rigMode,
                value: _mode,
                options: _modes,
                labelOf: (m) => m,
                onChanged: (v) {
                  setState(() => _mode = v);
                  unawaited(vm.rigSetMode(v));
                },
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(children: [
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: C.blue,
                        disabledBackgroundColor: C.greyBg,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                      onPressed: st.rigConnected ? () => _applyFreq(vm) : null,
                      child: Text(s.rigApply, style: ts(13)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        side: BorderSide(color: C.orange.withValues(alpha: 0.45)),
                      ),
                      onPressed: st.rigConnected ? () => _pttOnce(vm) : null,
                      child: Text(s.rigPttTest, style: ts(13, c: C.orange)),
                    ),
                  ),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SettingsSectionCard(
            title: s.rigTxLink,
            icon: Icons.settings_input_antenna_rounded,
            color: C.blue,
            children: [
              SettingsSwitch(
                s.rigKeyTxTitle,
                value: st.rigKeyTx,
                color: C.blue,
                onChanged: vm.setRigKeyTx,
              ),
              SettingsChoice<String>(
                s.rigTxMode,
                value: st.rigTxMode,
                options: txModes,
                labelOf: (v) => v.isEmpty ? s.rigTxModeKeep : v,
                onChanged: vm.setRigTxMode,
              ),
              SettingsInput(
                s.rigTxFreq,
                _txFreq,
                hint: 'MHz',
                onChanged: (_) => _applyTxFreq(vm),
              ),
            ],
          ),
        ]);
      },
    );
  }
}
