import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/device/k10_setup.dart';
import '../../../domain/device/k10_work_mode.dart';
import '../../../domain/radio/k10/k10_aprs_types.dart';
import '../../../domain/radio/tnc/tnc_base.dart';
import '../../../domain/repositories/gate_repository.dart';
import '../../../domain/repositories/k10_setup_repository.dart';
import '../../../domain/repositories/k10_usage_repository.dart';
import '../../../model/aprs_message.dart';
import '../../../model/device/k10_aprs_config.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import '../system/consent_page.dart';
import '../system/data_notice_page.dart';
import 'k10_aprs_settings_page.dart';
import 'k10_device_view_model.dart';
import 'k10_history_page.dart';
import 'k10_usage_view_model.dart';

String k10BlockerLabel(S s, String blocker) => switch (blocker) {
  'link' => s.rfBlockLink,
  'read-config' => s.rfBlockNoSnapshot,
  'firmware' => s.rfBlockFirmware,
  'stale' => s.rfBlockStale,
  'native-interval-0' => s.rfBlockInterval,
  'callsign-ssid' => s.rfBlockCall,
  'preamble' => s.k10GuidePreamble,
  'native-auto-reply-off' => s.k10GuideNativeReply,
  'aprs-header' => s.k10GuideHeader,
  'tx-uncertain' => s.rfBlockUncertain,
  'blocked' => s.k10GuideUnavailable,
  'cps-busy' => s.k10AprsWorking,
  _ => s.k10GuideUnavailable,
};

String k10MessageStatus(S s, AprsMsg message) => message.acked
    ? s.k10SmsAck
    : switch (message.k10Tx) {
        K10MessageTx.queued => s.k10SmsQueued,
        K10MessageTx.accepted => s.k10RfTxAccepted,
        K10MessageTx.unconfirmed || null => s.k10RfTxUnconfirmed,
      };

class K10GuidePage extends StatelessWidget {
  const K10GuidePage({
    super.key,
    this.fromMessages = false,
    this.messagesBuilder,
    this.viewModel,
  });

  final bool fromMessages;
  final WidgetBuilder? messagesBuilder;
  final K10GuideViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    final child = _K10GuideView(
      fromMessages: fromMessages,
      messagesBuilder: messagesBuilder,
    );
    if (vm != null) {
      return ChangeNotifierProvider<K10GuideViewModel>.value(
        value: vm,
        child: child,
      );
    }
    return ChangeNotifierProvider<K10GuideViewModel>(
      create: (ctx) => K10GuideViewModel(repo: ctx.read<K10SetupRepository>()),
      child: child,
    );
  }
}

class _K10GuideView extends StatefulWidget {
  const _K10GuideView({
    required this.fromMessages,
    required this.messagesBuilder,
  });

  final bool fromMessages;
  final WidgetBuilder? messagesBuilder;

  @override
  State<_K10GuideView> createState() => _K10GuideViewState();
}

String k10SetupModeLabel(S s, K10WorkMode mode) => switch (mode) {
  K10WorkMode.receive => s.k10SetupReceive,
  K10WorkMode.messages => s.k10SetupMessages,
  K10WorkMode.radio => s.k10SetupRadioBeacon,
  K10WorkMode.appBeacon => s.k10SetupAppBeacon,
  K10WorkMode.offlineDigi => s.k10SetupDigi,
  K10WorkMode.offlineAck => s.k10SetupAck,
  K10WorkMode.receiveGate => s.k10SetupReceiveGate,
  K10WorkMode.twoWayGate => s.k10SetupTwoWay,
  K10WorkMode.allFeatures => s.k10SetupAllFeatures,
  _ => s.k10TopoTitle,
};

String _sourceLabel(S s, K10BeaconSource source) => switch (source) {
  K10BeaconSource.gps => s.k10AprsRadioGps,
  K10BeaconSource.fixed => s.k10AprsFixed,
  K10BeaconSource.phone => s.k10AprsPhone,
};

String _setupFieldLabel(S s, K10AprsField field) => switch (field) {
  K10AprsField.source => s.k10AprsSource,
  K10AprsField.interval => s.k10AprsInterval,
  K10AprsField.localCall => s.callsign,
  K10AprsField.localSsid => s.ssid,
  K10AprsField.latitude => s.latitude,
  K10AprsField.longitude => s.longitude,
  K10AprsField.altitude => s.altitude,
  K10AprsField.autoReply => s.k10AprsAutoReply,
  K10AprsField.preamble => s.k10AprsPreamble,
  _ => s.k10AprsSettings,
};

String _setupError(S s, Object error) => switch (error) {
  K10SetupError(:final problem, :final field) => switch (problem) {
    K10SetupProblem.link => s.k10SetupConnectionHint,
    K10SetupProblem.wrongTransport => s.k10UsbHint,
    K10SetupProblem.busy => s.k10AprsWorking,
    K10SetupProblem.blocked => s.k10GuideUnavailable,
    K10SetupProblem.network => s.k10SetupNetworkHint,
    K10SetupProblem.stale => s.k10AprsConflict,
    K10SetupProblem.firmware => s.k10AprsUnsupportedFirmware,
    K10SetupProblem.position => s.k10AprsNoFix,
    K10SetupProblem.duplicateBeacon => s.k10TxDuplicateRf,
    K10SetupProblem.invalidValue => s.k10AprsInvalid(
      _setupFieldLabel(s, field!),
    ),
    K10SetupProblem.radioCall => s.rfBlockCall,
    K10SetupProblem.header => s.k10GuideHeader,
    K10SetupProblem.consent => s.k10SetupConsent,
    K10SetupProblem.reconnect => s.k10SetupReconnectFailed,
    K10SetupProblem.restart => s.k10AprsRebootUnconfirmed,
    K10SetupProblem.verify => s.k10SetupVerifyFailed,
    K10SetupProblem.cancelled => s.k10AprsConflict,
    K10SetupProblem.communication => s.connectFailedCheckConfig,
  },
  K10AprsInputError(:final field) => s.k10AprsInvalid(
    _setupFieldLabel(s, field),
  ),
  K10AprsFailure.busy => s.k10AprsWorking,
  K10AprsFailure.protected => s.k10AprsProtected,
  K10AprsFailure.unsupported => s.k10AprsUnsupportedFirmware,
  K10AprsFailure.empty => s.k10AprsEmpty,
  K10AprsFailure.conflict => s.k10AprsConflict,
  K10AprsFailure.uncertain => s.k10AprsUncertain,
  K10AprsFailure.txRejected => s.k10TxRejected,
  K10AprsFailure.txCancelled => s.k10TxCancelled,
  K10AprsFailure.txUncertain => s.k10TxUncertain,
  _ => s.k10AprsCommError,
};

class _K10GuideViewState extends State<_K10GuideView> {
  late K10WorkMode _mode = widget.fromMessages &&
          !_vm.repo.k10TopologyMode.sendsMessages
      ? K10WorkMode.messages
      : K10WorkMode.guided.contains(_vm.repo.k10TopologyMode)
      ? _vm.repo.k10TopologyMode
      : K10WorkMode.receive;
  K10BeaconSource? _selectedSource;
  late bool _automatic =
      _vm.repo.k10WorkMode.sendsAppBeacon &&
      _vm.repo.k10.autoBeaconEnabled;
  late bool _withIgate =
      _vm.repo.k10WorkMode == K10WorkMode.allFeatures && _vm.repo.igateEnabled;
  late bool _usb = !widget.fromMessages && _vm.repo.k10.usingUsb;
  bool _identityExpanded = false;
  bool _confirming = false;

  final _radioInterval = TextEditingController();
  final _appInterval = TextEditingController();
  final _call = TextEditingController();
  final _ssid = TextEditingController();
  final _lat = TextEditingController();
  final _lon = TextEditingController();
  final _alt = TextEditingController();

  K10GuideViewModel get _vm => context.read<K10GuideViewModel>();
  K10AprsConfig? get _radioConfig =>
      _vm.hasSnapshot ? _vm.repo.k10.aprsSettings.lastSnapshot?.config : null;
  K10BeaconSource get _source =>
      _selectedSource ??
      K10BeaconSource.fromConfig(_radioConfig) ??
      K10BeaconSource.gps;
  String get _savedRadioInterval {
    final interval = int.tryParse(
      _radioConfig?.value(K10AprsField.interval) ?? '',
    );
    return interval != null && interval > 0 && interval <= 7200
        ? interval.toString()
        : '300';
  }

  String? _savedFixed(K10AprsField field) =>
      K10BeaconSource.fromConfig(_radioConfig) == K10BeaconSource.fixed
      ? _radioConfig?.value(field)
      : null;

  String _draft(TextEditingController field, [String? saved]) =>
      field.text.trim().isEmpty ? saved ?? '' : field.text;

  @override
  void dispose() {
    for (final controller in [
      _radioInterval,
      _appInterval,
      _call,
      _ssid,
      _lat,
      _lon,
      _alt,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _change(VoidCallback change) {
    if (_vm.busy || _confirming) return;
    setState(change);
    _vm.clearResult();
  }

  void _open(WidgetBuilder builder) =>
      Navigator.of(context).push<void>(MaterialPageRoute(builder: builder));

  Widget _field(
    String label,
    TextEditingController controller, {
    bool numeric = true,
    String? hint,
  }) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
    child: TextField(
      enabled: !_vm.busy && !_confirming,
      controller: controller,
      onChanged: (_) => _vm.clearResult(),
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true, signed: true)
          : TextInputType.text,
      textCapitalization: numeric
          ? TextCapitalization.none
          : TextCapitalization.characters,
      decoration: InputDecoration(labelText: label, hintText: hint),
    ),
  );

  String _modeHint(S s, K10WorkMode mode) => switch (mode) {
    K10WorkMode.receive => s.k10GuideReceiveHint,
    K10WorkMode.messages => s.k10GuideEnableHint,
    K10WorkMode.radio => s.k10GuideBeaconRadio,
    K10WorkMode.appBeacon => s.k10SetupAppBeaconHint,
    K10WorkMode.offlineDigi => s.k10SetupDigiHint,
    K10WorkMode.offlineAck => s.k10SetupAckHint,
    K10WorkMode.receiveGate => s.k10SetupReceiveGateHint,
    K10WorkMode.twoWayGate => s.k10SetupTwoWayHint,
    K10WorkMode.allFeatures => s.k10SetupAllFeaturesHint,
    _ => '',
  };

  String _value(S s, K10AprsField field, String value) => switch (field) {
    K10AprsField.source =>
      K10BeaconSource.values
              .where((source) => source.value == value)
              .map((source) => _sourceLabel(s, source))
              .firstOrNull ??
          value,
    K10AprsField.autoReply when value == '0' => s.k10AprsOff,
    K10AprsField.interval => '$value s',
    K10AprsField.preamble => '$value ms',
    K10AprsField.altitude when value.isNotEmpty => '$value m',
    _ => value.isEmpty ? '—' : value,
  };

  Future<void> _configure() async {
    FocusScope.of(context).unfocus();
    final vm = _vm;
    final plan = await vm.prepare(
      _mode,
      () => K10SetupRequest(
        _mode,
        source: _source,
        interval: _mode == K10WorkMode.radio
            ? _draft(_radioInterval, _savedRadioInterval)
            : _draft(_appInterval, vm.repo.k10AutoIntervalSec.toString()),
        automatic: _automatic,
        withIgate: _withIgate,
        call: _call.text,
        ssid: _ssid.text,
        latitude: _draft(_lat, _savedFixed(K10AprsField.latitude)),
        longitude: _draft(_lon, _savedFixed(K10AprsField.longitude)),
        altitude: _draft(_alt, _savedFixed(K10AprsField.altitude)),
      ),
    );
    if (!mounted || plan == null) return;
    setState(() => _confirming = true);
    final s = S.of(context);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.k10SetupReview),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              k10SetupModeLabel(s, plan.request.mode),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Text(_modeHint(s, plan.request.mode)),
            if (plan.request.mode.sendsAppBeacon)
              Text(
                plan.request.automatic
                    ? '${s.k10TxAuto} · ${plan.request.interval} s'
                    : s.k10SetupManual,
              ),
            if (plan.otherRfSource case final source?)
              Text(
                s.k10SetupTakeover(switch (source) {
                  DeviceSources.tnc => 'KISS TNC',
                  DeviceSources.audio => s.dataSourceAudio,
                  _ => source,
                }),
              ),
            if (plan.replacesK10Roles) Text(s.k10SetupReplacesRoles),
            if (plan.request.mode == K10WorkMode.allFeatures &&
                plan.request.usesIgate)
              Text(s.k10SetupTwoWayHint),
            if (plan.request.usesIgate) Text(s.k10SetupGateShared),
            if (plan.changes.isNotEmpty) ...[
              const SizedBox(height: 12),
              for (final entry in plan.changes.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Text(
                    '${_setupFieldLabel(s, entry.key)}  '
                    '${_value(s, entry.key, plan.snapshot!.config.value(entry.key))}'
                    ' → ${_value(s, entry.key, entry.value)}',
                  ),
                ),
            ],
            const SizedBox(height: 12),
            Text(
              plan.requiresRestart ? s.k10SetupRestartHint : s.k10SetupNoWrite,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.confirm),
          ),
        ],
      ),
    );
    if (!mounted) return;
    setState(() => _confirming = false);
    if (accepted != true) return;
    await vm.apply(plan);
    if (!mounted) return;
    final gate = context.read<GateRepository?>();
    if (gate == null || gate.pendingConsent.isEmpty) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (ctx) =>
            ConsentPage(onFinished: () => Navigator.of(ctx).pop()),
      ),
    );
    if (gate.pendingConsent.isNotEmpty) gate.declineConsent();
  }

  Future<void> _connectNetwork() async {
    await _vm.connectInternet();
    if (!mounted) return;
    final gate = context.read<GateRepository?>();
    if (gate == null || !gate.pendingDataNotice) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (ctx) =>
            DataNoticePage(onFinished: () => Navigator.of(ctx).pop()),
      ),
    );
    if (gate.pendingDataNotice) gate.declineDataNotice();
  }

  Future<void> _scan() async {
    final vm = _vm;
    final result = await vm.device.scan(usbOnly: _usb);
    if (!mounted || result != K10ScanResult.permissionMissingWarning) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(S.of(context).k10SetupBluetoothPermission)),
    );
  }

  Future<void> _connect([TncDevice? target]) async {
    final vm = _vm;
    final selected = target ?? vm.device.state.device;
    if (target != null) vm.device.bindDevice(target);
    final result = await vm.device.toggleLink();
    if (!mounted) return;
    final s = S.of(context);
    switch (result.outcome) {
      case K10ToggleOutcome.connected:
        _change(() => _usb = selected?.needsBaud ?? false);
      case K10ToggleOutcome.disconnected:
        vm.clearResult();
      case K10ToggleOutcome.ignored:
        break;
      case K10ToggleOutcome.permissionDenied:
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(s.k10SetupBluetoothPermission)));
      case K10ToggleOutcome.usbLineCodingFailed:
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(s.k10UsbLineCodingFailed)));
      default:
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(s.connectFailedCheckConfig)));
    }
  }

  Widget _connection(S s, K10GuideViewModel vm) {
    final st = vm.device.state;
    final locked =
        vm.busy || _confirming || st.busy || st.connecting || st.scanning;
    final selected = st.device;
    final canReconnect =
        selected != null && selected.needsBaud == _usb && !st.connected;
    return SettingsSectionCard(
      title: s.k10GuideConnect,
      icon: _usb || st.usingUsb ? Icons.usb_rounded : Icons.bluetooth_rounded,
      color: C.blue,
      children: [
        if (st.connected && selected != null)
          SettingsRow2(st.usingUsb ? 'USB' : s.k10TopoBle, selected.label),
        if (!st.connected || st.usingUsb)
          SettingsHint(
            _usb || st.usingUsb ? s.k10UsbHint : s.k10SetupConnectionHint,
          ),
        if (!st.connected && _usb && !st.supported)
          SettingsHint(s.k10GuideUnavailable),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (st.connected)
                OutlinedButton(
                  onPressed: locked ? null : () => _connect(),
                  child: Text(s.disconnect),
                )
              else ...[
                if (canReconnect)
                  OutlinedButton(
                    onPressed: locked ? null : () => _connect(),
                    child: Text(
                      '${s.connectAction} · ${selected.name.isEmpty ? selected.id : selected.name}',
                    ),
                  ),
                OutlinedButton.icon(
                  onPressed: locked || !st.supported ? null : _scan,
                  icon: const Icon(Icons.search_rounded),
                  label: Text(st.scanning ? s.k10AprsWorking : s.search),
                ),
              ],
            ],
          ),
        ),
        if (!st.connected)
          for (final d in st.devices.where((d) => d.needsBaud == _usb))
            Material(
              type: MaterialType.transparency,
              child: ListTile(
                title: Text(d.name.isEmpty ? d.id : d.name),
                subtitle: Text(d.id),
                enabled: !locked && st.boundOwnerOf(d.id) == null,
                trailing: const Icon(Icons.chevron_right),
                onTap: locked || st.boundOwnerOf(d.id) != null
                    ? null
                    : () => _connect(d),
              ),
            ),
      ],
    );
  }

  Widget _options(S s, K10GuideViewModel vm) {
    final before = vm.repo.k10.aprsSettings.lastSnapshot?.config;
    final missingIdentity = vm.hasSnapshot && vm.repo.k10RadioCall == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_mode == K10WorkMode.radio) ...[
          _choice(
            s.k10AprsSource,
            _source,
            K10BeaconSource.values,
            (source) => _sourceLabel(s, source),
            (source) => _change(() => _selectedSource = source),
          ),
          if (_source == K10BeaconSource.fixed) ...[
            _field(
              '${s.latitude} (°)',
              _lat,
              hint: _savedFixed(K10AprsField.latitude),
            ),
            _field(
              '${s.longitude} (°)',
              _lon,
              hint: _savedFixed(K10AprsField.longitude),
            ),
            _field(
              '${s.altitude} (m)',
              _alt,
              hint: _savedFixed(K10AprsField.altitude),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Wrap(
                spacing: 8,
                children: [
                  if (vm.repo.k10SetupPositionReady && vm.repo.myAlt != null)
                    OutlinedButton(
                      onPressed: vm.busy
                          ? null
                          : () => _change(() {
                              _lat.text = vm.repo.myLat!.toStringAsFixed(6);
                              _lon.text = vm.repo.myLng!.toStringAsFixed(6);
                              _alt.text = vm.repo.myAlt!.round().toString();
                            }),
                      child: Text(s.k10AprsFillFixedPosition),
                    ),
                  if (before != null && vm.hasSnapshot)
                    OutlinedButton(
                      onPressed: vm.busy
                          ? null
                          : () => _change(() {
                              _lat.text = before.value(K10AprsField.latitude);
                              _lon.text = before.value(K10AprsField.longitude);
                              _alt.text = before.value(K10AprsField.altitude);
                            }),
                      child: Text(s.k10SetupUseStoredFix),
                    ),
                ],
              ),
            ),
          ],
        ],
        if (_mode == K10WorkMode.allFeatures) ...[
          SettingsSwitch(
            s.k10SetupTwoWay,
            value: _withIgate,
            enabled: !vm.busy,
            onChanged: (value) => _change(() => _withIgate = value),
          ),
          SettingsHint(s.k10SetupTwoWayHint),
        ],
        if (_mode.sendsAppBeacon)
          SettingsSwitch(
            s.k10TxAuto,
            value: _automatic,
            enabled: !vm.busy,
            onChanged: (value) => _change(() => _automatic = value),
          ),
        if (_mode == K10WorkMode.radio ||
            (_mode.sendsAppBeacon && _automatic))
          _field(
            _mode == K10WorkMode.radio
                ? '${s.k10AprsInterval} (s)'
                : s.k10TxInterval,
            _mode == K10WorkMode.radio ? _radioInterval : _appInterval,
            hint: _mode == K10WorkMode.radio
                ? _savedRadioInterval
                : vm.repo.k10AutoIntervalSec.toString(),
          ),
        if (K10SetupRequest(_mode).readsRadio)
          Material(
            type: MaterialType.transparency,
            child: ExpansionTile(
              key: ValueKey(missingIdentity),
              title: Text(s.k10SetupIdentity),
              initiallyExpanded: missingIdentity || _identityExpanded,
              onExpansionChanged: (value) => _identityExpanded = value,
              children: [
                SettingsHint(s.k10SetupIdentityHint),
                _field(
                  s.callsign,
                  _call,
                  numeric: false,
                  hint: before?.value(K10AprsField.localCall),
                ),
                _field(
                  s.ssid,
                  _ssid,
                  hint: before?.value(K10AprsField.localSsid),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _choice<T>(
    String label,
    T value,
    List<T> values,
    String Function(T) labelOf,
    ValueChanged<T> changed,
  ) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    child: InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          isDense: true,
          items: [
            for (final option in values)
              DropdownMenuItem(
                value: option,
                child: Text(labelOf(option), overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: _vm.busy || _confirming
              ? null
              : (value) {
                  if (value != null) changed(value);
                },
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.watch<K10GuideViewModel>();
    final link = vm.repo.k10;
    final request = K10SetupRequest(
      _mode,
      source: _source,
      automatic: _automatic,
      withIgate: _withIgate,
    );
    final radioCall = vm.repo.k10RadioCall;
    final ready =
        vm.applied &&
        vm.repo.k10WorkMode == _mode &&
        vm.repo.k10TopologyModeActive;
    final readRadio = !_usb && request.readsRadio && link.receivingAprs;
    final canConfigure =
        !vm.busy &&
        !_confirming &&
        link.receivingAprs &&
        (!request.usesIgate || vm.repo.k10SetupNetworkReady) &&
        (!request.needsPosition || vm.repo.k10SetupPositionReady);
    return PopScope(
      canPop: !vm.busy && !vm.device.state.busy,
      child: SettingsPageShell(
        title: s.k10GuideTitle,
        icon: Icons.explore_outlined,
        color: C.blue,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsSectionCard(
              title: s.k10SetupChoose,
              icon: Icons.tune_rounded,
              color: C.blue,
              children: [
                _choice<K10WorkMode>(
                  s.k10SetupChoose,
                  _usb ? K10WorkMode.custom : _mode,
                  [...K10WorkMode.guided, K10WorkMode.custom],
                  (mode) => mode == K10WorkMode.custom
                      ? s.k10SetupUsb
                      : k10SetupModeLabel(s, mode),
                  (mode) => _change(() {
                    _usb = mode == K10WorkMode.custom;
                    if (!_usb) _mode = mode;
                  }),
                ),
                SettingsHint(_usb ? s.k10UsbHint : _modeHint(s, _mode)),
                if (!_usb && _mode == K10WorkMode.allFeatures)
                  const _K10CombinedHelp(),
                _K10ModeDiagram(
                  mode: _mode,
                  source: _source,
                  usb: _usb,
                  active: ready || (_usb && link.usingUsb),
                  connected: link.connected,
                  liveRf: link.receivingAprs,
                  networkReady: vm.repo.k10SetupNetworkReady,
                  withIgate: request.usesIgate,
                  gatewayActive: vm.repo.igateActive,
                  gatewayTwoWay: request.twoWayIgate,
                  rxFrames: link.rxNativeFrames,
                  txFrames: link.aprsSettings.txAcceptedCount,
                ),
                if (ready && _mode == K10WorkMode.allFeatures) ...[
                  SettingsRow2(s.k10TopoRx, '${link.rxNativeFrames}'),
                  SettingsRow2(s.k10TopoTx, '${link.aprsSettings.txAcceptedCount}'),
                ],
              ],
            ),
            const SizedBox(height: 12),
            _connection(s, vm),
            if (!_usb) ...[
              const SizedBox(height: 12),
              SettingsSectionCard(
                title: s.k10SetupConfigure,
                icon: Icons.settings_suggest_outlined,
                color: C.blue,
                children: [
                  if (readRadio) SettingsHint(s.k10AprsModeHint),
                  if (radioCall != null && request.readsRadio) ...[
                    SettingsRow2(
                      s.k10GuideCallCompare,
                      '${vm.repo.myFullCall} / $radioCall',
                    ),
                    if (radioCall != vm.repo.myFullCall.toUpperCase())
                      SettingsHint(s.k10GuideSeparateCalls),
                  ],
                  if (request.usesIgate && !vm.repo.k10SetupNetworkReady) ...[
                    SettingsHint(s.k10SetupNetworkHint),
                    if (!vm.repo.k10SetupNetworkReady &&
                        !vm.repo.k10SetupNetworkConnected)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: OutlinedButton(
                          onPressed: vm.busy ? null : _connectNetwork,
                          child: Text(s.connectAprsIs),
                        ),
                      ),
                  ],
                  if ((request.needsPosition || _mode.sendsAppBeacon) &&
                      !vm.repo.k10SetupPositionReady) ...[
                    SettingsHint(s.k10AprsNoFix, color: C.orange),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: OutlinedButton(
                        onPressed: vm.busy ? null : vm.locate,
                        child: Text(s.getLocation),
                      ),
                    ),
                  ],
                  _options(s, vm),
                  if (vm.error case final error?)
                    SettingsHint(_setupError(s, error), color: C.orange),
                  if (ready) SettingsHint(s.k10SetupApplied, color: C.green),
                  if (ready && _mode.sendsMessages)
                    SettingsHint(s.k10GuideTestHint),
                  if (vm.busy)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          const LinearProgressIndicator(),
                          const SizedBox(height: 8),
                          Text(switch (vm.step) {
                            K10SetupStep.saving => s.k10AprsWrite,
                            K10SetupStep.restarting => s.k10AprsWriteAndReboot,
                            K10SetupStep.reconnecting => s.k10SetupWaiting,
                            K10SetupStep.verifying => s.k10SetupVerifying,
                            K10SetupStep.syncingPosition =>
                              s.k10AprsSyncPosition,
                            K10SetupStep.applying => s.k10SetupConfigure,
                            null => s.k10AprsWorking,
                          }),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton(
                          onPressed: canConfigure ? _configure : null,
                          child: Text(s.k10SetupConfigure),
                        ),
                        if (readRadio)
                          OutlinedButton(
                            onPressed: vm.busy ? null : vm.readRadio,
                            child: Text(s.k10AprsRead),
                          ),
                        if (ready &&
                            _mode.sendsMessages &&
                            (widget.fromMessages ||
                                widget.messagesBuilder != null))
                          OutlinedButton(
                            onPressed: vm.busy
                                ? null
                                : () {
                                    if (widget.fromMessages) {
                                      Navigator.of(context).pop();
                                    } else {
                                      _open(widget.messagesBuilder!);
                                    }
                                  },
                            child: Text(s.message),
                          ),
                        if (ready && _mode.sendsAppBeacon)
                          OutlinedButton(
                            onPressed: vm.busy ||
                                    !vm.repo.k10SetupBeaconReady ||
                                    !vm.repo.k10SetupPositionReady
                                ? null
                                : () async {
                                    if (await vm.sendBeacon() && mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                            SnackBar(
                                              content: Text(s.k10TxAccepted),
                                            ),
                                          );
                                    }
                                  },
                            child: Text(s.k10SetupSendBeacon),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            SettingsSectionCard(
              title: s.k10HistoryTitle,
              icon: Icons.history_rounded,
              color: C.blue,
              children: [
                SettingsHint(s.k10GuideHistoryHint),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: vm.busy
                            ? null
                            : () => _open((_) => const K10HistoryPage()),
                        child: Text(s.k10HistoryTitle),
                      ),
                      if (link.connected)
                        OutlinedButton(
                          onPressed: vm.busy
                              ? null
                              : () => _open((_) => const K10AprsSettingsPage()),
                          child: Text(s.k10AprsSettings),
                        ),
                      OutlinedButton(
                        onPressed: vm.busy
                            ? null
                            : () => _open((_) => const K10TopologyPage()),
                        child: Text(s.k10TopoTitle),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _K10CombinedHelp extends StatelessWidget {
  const _K10CombinedHelp();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsHint(s.k10SetupFirstSteps),
        Material(
          type: MaterialType.transparency,
          child: ExpansionTile(
            title: Text(s.k10SetupHowItWorks),
            children: [
              for (final (title, description) in [
                (s.k10SetupMessages, s.k10GuideTestHint),
                (s.k10SetupAck, s.k10SetupAckHint),
                (s.k10SetupDigi, s.k10SetupDigiHint),
                (s.k10SetupAppBeacon, s.k10SetupAppBeaconHint),
                (s.k10SetupTwoWay, s.k10SetupTwoWayHint),
              ])
                ListTile(
                  dense: true,
                  title: Text(title),
                  subtitle: Text(description),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _K10ModeDiagram extends StatelessWidget {
  const _K10ModeDiagram({
    required this.mode,
    this.source,
    this.usb = false,
    this.active = false,
    this.preview = true,
    required this.connected,
    required this.liveRf,
    required this.networkReady,
    this.withIgate = false,
    this.gatewayActive = false,
    this.gatewayTwoWay = false,
    this.rxFrames = 0,
    this.txFrames = 0,
    this.igateFrames = (0, 0),
  });

  final K10WorkMode mode;
  final K10BeaconSource? source;
  final bool usb;
  final bool active;
  final bool preview;
  final bool connected;
  final bool liveRf;
  final bool networkReady;
  final bool withIgate;
  final bool gatewayActive;
  final bool gatewayTwoWay;
  final int rxFrames;
  final int txFrames;
  final (int, int) igateFrames;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final radio = ('UV-K10 Pro', Icons.radio_rounded, connected);
    const app = ('APRSLocus', Icons.devices_rounded, true);
    final rf = (s.k10TopoRf, Icons.settings_input_antenna_rounded, liveRf);
    final internet = ('APRS-IS', Icons.cloud_outlined, networkReady);
    final fix = (
      _sourceLabel(s, source ?? K10BeaconSource.gps),
      Icons.my_location_rounded,
      true,
    );
    final rows = usb
        ? [
            [app, radio],
          ]
        : switch (mode) {
            K10WorkMode.receive => [
              [rf, radio, app],
            ],
            K10WorkMode.messages => [
              [app, radio, rf],
            ],
            K10WorkMode.radio when source == K10BeaconSource.phone => [
              [app, radio, rf],
            ],
            K10WorkMode.radio => [
              [fix, radio, rf],
            ],
            K10WorkMode.appBeacon => [
              [app, radio, rf],
            ],
            K10WorkMode.offlineDigi || K10WorkMode.offlineAck => [
              [rf, radio, app],
              [app, radio, rf],
            ],
            K10WorkMode.allFeatures => [
              [rf, radio, app],
              if (withIgate) [app, internet],
            ],
            K10WorkMode.receiveGate || K10WorkMode.twoWayGate => [
              [rf, radio, app, internet],
            ],
            _ => [
              [rf, radio, app],
            ],
          };
    final both =
        usb || mode.sendsMessages || mode == K10WorkMode.twoWayGate;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            active
                ? s.k10SetupLive
                : (preview ? s.k10SetupPreview : s.offlineStatusPaused),
            style: ts(12, c: C.slate),
          ),
          for (final (index, row) in rows.indexed)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, (label, icon, online)) in row.indexed) ...[
                    if (i > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 9),
                        child: _pathArrow(
                          mode == K10WorkMode.allFeatures && index == 1
                              ? gatewayTwoWay
                              : both,
                          ready: active && online && row[i - 1].$3 &&
                              (mode != K10WorkMode.allFeatures ||
                                  index == 0 || gatewayActive),
                          frames: mode == K10WorkMode.allFeatures && index == 1
                              ? igateFrames
                              : (rxFrames, txFrames),
                        ),
                      ),
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: C.surfaceFill,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: C.border),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 3,
                            vertical: 6,
                          ),
                          child: Column(
                            children: [
                              Icon(
                                icon,
                                size: 18,
                                color: active && online ? C.blue : C.grey,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                label,
                                textAlign: TextAlign.center,
                                style: ts(11),
                                softWrap: true,
                              ),
                              if (row.length == 2 &&
                                  index == 0 &&
                                  i == 1 &&
                                  usb)
                                Text('USB', style: ts(10, c: C.slate)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          if (!usb &&
              (mode != K10WorkMode.radio || source == K10BeaconSource.phone))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                liveRf ? s.k10TopoBle : 'Bluetooth · ${s.disconnected}',
                style: ts(11, c: C.slate),
              ),
            ),
        ],
      ),
    );
  }

  Widget _pathArrow(bool both, {required bool ready, required (int, int) frames}) =>
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: Icon(
          both ? Icons.swap_horiz_rounded : Icons.arrow_forward_rounded,
          key: ValueKey((ready, ready ? frames : (0, 0))),
          size: 18,
          color: ready ? C.blue : C.grey,
        ),
      );
}

class K10TopologyPage extends StatelessWidget {
  final K10TopologyViewModel? viewModel;

  const K10TopologyPage({super.key, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<K10TopologyViewModel>.value(
        value: vm,
        child: const _K10TopologyView(),
      );
    }
    return ChangeNotifierProvider<K10TopologyViewModel>(
      create: (ctx) =>
          K10TopologyViewModel(repo: ctx.read<K10UsageRepository>()),
      child: const _K10TopologyView(),
    );
  }
}

class _K10TopologyView extends StatelessWidget {
  const _K10TopologyView();

  Widget _node(IconData icon, String title, String detail, Color color) =>
      Container(
        constraints: const BoxConstraints(minWidth: 128, minHeight: 112),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: C.surfaceFill,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: .45)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: ts(14, w: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: ts(12, c: C.slate),
            ),
          ],
        ),
      );

  Widget _edge(
    bool horizontal,
    bool ready, {
    required int? sent,
    required int received,
  }) {
    Widget arrow(IconData icon, int count, Color color) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: Icon(
        icon,
        key: ValueKey(count),
        size: 19,
        color: ready ? color : C.grey,
      ),
    );
    return SizedBox(
      width: horizontal ? 44 : null,
      height: horizontal ? null : 38,
      child: Center(
        child: Flex(
          direction: horizontal ? Axis.vertical : Axis.horizontal,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (sent != null)
              arrow(
                horizontal
                    ? Icons.arrow_forward_rounded
                    : Icons.arrow_downward_rounded,
                sent,
                C.blue,
              ),
            arrow(
              horizontal
                  ? Icons.arrow_back_rounded
                  : Icons.arrow_upward_rounded,
              received,
              C.green,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _combinedStatus(S s, K10TopologyState st) {
    Widget status(String label, String detail, bool ready) =>
        SettingsRow2(label, detail, valueColor: ready ? C.green : C.slate);
    final gatewayReady = st.gate && st.receivingAprs && st.igateActive;
    return [
      status(s.k10SetupMessages, st.active ? s.k10SmsReady : s.offlineStatusPaused,
          st.active),
      status(s.k10SetupAck, st.autoAck ? s.k10TopoReady : s.offlineStatusPaused,
          st.autoAck),
      status(s.k10SetupDigi, st.digipeating ? s.k10TopoReady : s.offlineStatusPaused,
          st.digipeating),
      status(
        s.k10GuideBeaconTitle,
        !st.beaconReady
            ? s.offlineStatusPaused
            : !st.positionReady
            ? s.k10AprsNoFix
            : st.autoBeacon ? s.k10TxAuto : s.k10SetupManual,
        st.beaconReady && st.positionReady,
      ),
      status(
        st.gate && !st.igateTwoWay ? s.k10SetupReceiveGate : s.k10SetupTwoWay,
        !st.gate
            ? s.k10AprsOff
            : gatewayReady
            ? s.connected
            : s.offlineStatusPaused,
        gatewayReady,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final st = context.watch<K10TopologyViewModel>().state;
    final now = MaterialLocalizations.of(context);
    final lastRx = st.lastRxAt;
    final queue = st.pendingTxCount;
    final txStatus = st.transmitting
        ? s.k10TopoSubmitting
        : (queue > 0
              ? s.k10SmsQueued
              : (st.active ? s.k10SmsReady : s.k10SmsSetupHint));
    final connection = st.connecting
        ? s.connecting
        : st.usingUsb
        ? s.k10TopoUsb
        : (st.receivingAprs ? s.k10TopoBle : s.disconnected);
    final message = st.lastK10Message;
    final combined = st.mode == K10WorkMode.allFeatures;
    return SettingsPageShell(
      title: s.k10TopoTitle,
      icon: Icons.account_tree_outlined,
      color: C.blue,
      body: Column(
        children: [
          if (st.usingUsb || K10WorkMode.guided.contains(st.mode))
            SettingsSectionCard(
              title: st.usingUsb
                  ? s.k10SetupUsb
                  : k10SetupModeLabel(s, st.mode),
              icon: Icons.account_tree_outlined,
              color: C.blue,
              children: [
                _K10ModeDiagram(
                  mode: st.mode,
                  source: st.beaconSource,
                  usb: st.usingUsb,
                  preview: false,
                  active:
                      st.usingUsb ||
                      (st.modeActive &&
                          st.receivingAprs &&
                          (!st.mode.isGate || st.igateActive)) ||
                      (combined && st.receivingAprs &&
                          (st.active || st.digipeating || st.autoAck ||
                              st.beaconReady || (st.gate && st.igateActive))),
                  connected: st.connected,
                  liveRf: st.receivingAprs,
                  networkReady: st.networkReady,
                  withIgate: st.gate,
                  gatewayActive: st.igateActive,
                  gatewayTwoWay: st.igateTwoWay,
                  rxFrames: st.rxNativeFrames,
                  txFrames: st.txAcceptedCount,
                  igateFrames: (st.igateDownloaded, st.igateUploaded),
                ),
                if (combined && !st.usingUsb)
                  ..._combinedStatus(s, st)
                else if (st.mode.sendsAppBeacon &&
                    st.modeActive &&
                    !st.usingUsb)
                  SettingsHint(st.autoBeacon ? s.k10TxAuto : s.k10SetupManual),
              ],
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= (st.gate ? 760 : 620);
                final nodes = [
                  if (st.gate)
                    _node(
                      Icons.cloud_outlined,
                      'APRS-IS · iGate',
                      st.igateActive ? s.connected : s.disconnected,
                      st.igateActive ? C.green : C.grey,
                    ),
                  _node(
                    Icons.devices_rounded,
                    'APRSLocus',
                    st.active
                        ? s.k10SmsRoute
                        : (st.receivingAprs ? s.k10TopoReceiving : connection),
                    C.blue,
                  ),
                  _node(
                    Icons.radio_rounded,
                    'UV-K10 Pro',
                    connection,
                    st.connected ? C.green : C.grey,
                  ),
                  _node(
                    Icons.settings_input_antenna_rounded,
                    s.k10TopoRf,
                    st.receivingAprs
                        ? s.k10TopoReceiving
                        : (st.usingUsb ? s.k10TopoUsb : s.disconnected),
                    st.receivingAprs ? C.blue : C.grey,
                  ),
                ];
                final edges = [
                  if (st.gate)
                    _edge(
                      wide,
                      st.igateActive,
                      sent: st.igateTwoWay ? 0 : null,
                      received: 0,
                    ),
                  _edge(
                    wide,
                    st.connected,
                    sent: st.txAcceptedCount,
                    received: st.rxFrames,
                  ),
                  _edge(
                    wide,
                    st.receivingAprs,
                    sent: st.txAcceptedCount,
                    received: st.rxNativeFrames,
                  ),
                ];
                return Flex(
                  direction: wide ? Axis.horizontal : Axis.vertical,
                  crossAxisAlignment: wide
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.stretch,
                  children: [
                    for (var index = 0; index < nodes.length; index++) ...[
                      if (index > 0) edges[index - 1],
                      if (wide) Expanded(child: nodes[index]) else nodes[index],
                    ],
                  ],
                );
              },
            ),
          const SizedBox(height: 12),
          SettingsSectionCard(
            title: s.k10TopoActivity,
            icon: Icons.monitor_heart_outlined,
            color: C.blue,
            children: [
              SettingsRow2(s.k10TopoRx, '${st.rxNativeFrames}'),
              if (lastRx != null)
                SettingsRow2(
                  s.k10LastRx,
                  now.formatTimeOfDay(TimeOfDay.fromDateTime(lastRx)),
                ),
              SettingsRow2(s.k10TopoTx, '${st.txAcceptedCount}'),
              SettingsRow2(s.k10TopoQueue, '$queue · $txStatus'),
              if (message != null)
                SettingsRow2(s.k10TopoLastSms, k10MessageStatus(s, message)),
            ],
          ),
        ],
      ),
    );
  }
}
