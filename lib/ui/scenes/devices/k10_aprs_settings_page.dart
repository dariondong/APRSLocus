import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/repositories/k10_aprs_settings_repository.dart';
import '../../../model/device/k10_aprs_config.dart';
import '../../../model/device/k10_aprs_symbols.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import 'k10_aprs_settings_view_model.dart';

class K10AprsSettingsPage extends StatelessWidget {
  const K10AprsSettingsPage({super.key, this.viewModel});

  final K10AprsSettingsViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<K10AprsSettingsViewModel>.value(
        value: vm,
        child: const _K10AprsSettingsView(),
      );
    }
    return ChangeNotifierProvider<K10AprsSettingsViewModel>(
      create: (ctx) => K10AprsSettingsViewModel(
        repo: ctx.read<K10AprsSettingsRepository>(),
      ),
      child: const _K10AprsSettingsView(),
    );
  }
}

class _K10AprsSettingsView extends StatefulWidget {
  const _K10AprsSettingsView();

  @override
  State<_K10AprsSettingsView> createState() => _K10AprsSettingsViewState();
}

class _K10AprsSettingsViewState extends State<_K10AprsSettingsView> {
  final Set<_AprsSection> _expanded = <_AprsSection>{};
  late final K10AprsSettingsViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = context.read<K10AprsSettingsViewModel>();
  }

  void _show(String message, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: color ?? C.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _runAction(Future<K10AprsActionResult> Function() action) async {
    final s = S.of(context);
    final res = await action();
    if (!mounted) return;
    switch (res.notice) {
      case K10AprsActionNotice.none:
        break;
      case K10AprsActionNotice.saved:
        _show(s.k10AprsSaved, color: C.green);
      case K10AprsActionNotice.rebootSent:
        _show(s.k10AprsRebootSent, color: C.green);
      case K10AprsActionNotice.rebootUnconfirmed:
        _show(s.k10AprsRebootUnconfirmed, color: C.orange);
      case K10AprsActionNotice.positionSynced:
        _show(s.k10AprsPositionSynced, color: C.green);
      case K10AprsActionNotice.noFix:
        _show(s.k10AprsNoFix, color: C.orange);
      case K10AprsActionNotice.invalidInput:
        final field = res.invalidField;
        if (field != null) {
          setState(() => _expanded.add(_sectionOf(field)));
          _show(s.k10AprsInvalid(_label(s, field)), color: C.orange);
        }
      case K10AprsActionNotice.failure:
        final code = res.errorCode;
        if (code != null) {
          _show(_failureText(s, code), color: C.red);
        }
    }
  }

  String _failureText(S s, K10AprsErrorCode error) => switch (error) {
        K10AprsErrorCode.disconnected => s.k10AprsConnect,
        K10AprsErrorCode.busy => s.k10AprsWorking,
        K10AprsErrorCode.timeout ||
        K10AprsErrorCode.transport =>
          s.k10AprsCommError,
        K10AprsErrorCode.unsupported => s.k10AprsUnsupportedFirmware,
        K10AprsErrorCode.protected => s.k10AprsProtected,
        K10AprsErrorCode.empty => s.k10AprsEmpty,
        K10AprsErrorCode.emptyChannel => s.k10ChannelEmpty,
        K10AprsErrorCode.conflict => s.k10AprsConflict,
        K10AprsErrorCode.uncertain => s.k10AprsUncertain,
        K10AprsErrorCode.txRejected => s.k10TxRejected,
        K10AprsErrorCode.txUncertain => s.k10TxUncertain,
        K10AprsErrorCode.txCancelled => s.k10TxCancelled,
        K10AprsErrorCode.txInvalid => s.k10TxInvalid,
      };

  static String _label(S s, K10AprsField field) => switch (field) {
        K10AprsField.gap => s.k10AprsGap,
        K10AprsField.interval => s.k10AprsInterval,
        K10AprsField.source => s.k10AprsSource,
        K10AprsField.format => s.k10AprsFormat,
        K10AprsField.symbol => s.k10AprsSymbol,
        K10AprsField.latitude => s.latitude,
        K10AprsField.longitude => s.longitude,
        K10AprsField.altitude => s.altitude,
        K10AprsField.localCall => s.callsign,
        K10AprsField.destination => s.deviceToCall,
        K10AprsField.localSsid => s.ssid,
        K10AprsField.destinationSsid => s.k10AprsDestinationSsid,
        K10AprsField.path => s.kissRfPath,
        K10AprsField.comment => s.k10AprsComment,
        K10AprsField.sidetone => s.k10AprsSidetone,
        K10AprsField.messageId => s.k10AprsMessageId,
        K10AprsField.autoReply => s.k10AprsAutoReply,
        K10AprsField.replyDelay => s.k10AprsReplyDelay,
        K10AprsField.replyText => s.k10AprsReplyText,
        K10AprsField.filter => s.k10AprsFilter,
        K10AprsField.bandwidth => s.k10AprsBandwidth,
        K10AprsField.power => s.k10AprsPower,
        K10AprsField.preamble => s.k10AprsPreamble,
        K10AprsField.toneType => s.k10AprsTone,
        K10AprsField.toneValue => s.k10AprsToneValue,
        _ =>
          '${s.k10AprsPreset} ${1 + K10AprsField.frequencies.indexOf(field)}',
      };

  static _AprsSection _sectionOf(K10AprsField field) => switch (field) {
        K10AprsField.localCall ||
        K10AprsField.destination ||
        K10AprsField.localSsid ||
        K10AprsField.destinationSsid ||
        K10AprsField.path ||
        K10AprsField.comment =>
          _AprsSection.identity,
        K10AprsField.messageId ||
        K10AprsField.autoReply ||
        K10AprsField.replyDelay ||
        K10AprsField.replyText =>
          _AprsSection.messages,
        K10AprsField.filter => _AprsSection.filter,
        K10AprsField.bandwidth ||
        K10AprsField.power ||
        K10AprsField.preamble ||
        K10AprsField.toneType ||
        K10AprsField.toneValue =>
          _AprsSection.presets,
        _ => K10AprsField.frequencies.contains(field)
            ? _AprsSection.presets
            : _AprsSection.beacon,
      };

  Widget _currentPosition(S s, K10AprsSettingsState st) {
    final fix = st.phoneFix;
    final altitude = st.fixedAltitudeMeters;
    return Column(
      children: [
        SettingsRow2(
          s.k10AprsAppPosition,
          fix == null
              ? s.k10AprsNoFix
              : '${fix.latitude.toStringAsFixed(6)}°, ${fix.longitude.toStringAsFixed(6)}°',
        ),
        if (fix != null)
          SettingsRow2(
            s.altitude,
            altitude == null ? s.noData : '$altitude m',
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
          child: SettingsActionButton(
            key: const ValueKey('k10-fill-fixed-position'),
            label: s.k10AprsFillFixedPosition,
            icon: Icons.edit_location_alt_outlined,
            kind: SettingsActionKind.secondary,
            onPressed:
                st.editable && fix != null ? _vm.fillFixedPosition : null,
          ),
        ),
        SettingsHint(s.k10AprsFillFixedHint),
      ],
    );
  }

  Widget _field(
    S s,
    K10AprsSettingsState st,
    K10AprsField field, {
    String? hint,
    String? suffix,
    TextInputType? keyboard,
  }) {
    final tone = field == K10AprsField.toneValue
        ? st.value(K10AprsField.toneType)
        : null;
    final error = st.invalidField == field;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: C.border),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _label(s, field),
                  style: ts(12, c: C.slate),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (suffix != null) ...[
                const SizedBox(width: 8),
                Text(suffix, style: ts(10, c: C.grey)),
              ],
            ],
          ),
          if (hint != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(hint, style: ts(9.5, c: C.greyLight, h: 1.3)),
            ),
          const SizedBox(height: 6),
          TextFormField(
            key: ValueKey((field, st.formRevision, tone)),
            initialValue: st.value(field),
            enabled: st.editable,
            keyboardType: keyboard,
            style: ts(13.5, w: FontWeight.w500),
            onChanged: (value) => _vm.updateField(field, value),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              filled: true,
              fillColor: C.bgSoft,
              border: border,
              enabledBorder: border,
              disabledBorder: border,
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: error ? C.red : C.blue,
                  width: 1.4,
                ),
              ),
              errorText: error ? s.k10AprsInvalid(_label(s, field)) : null,
              errorStyle: ts(9.5, c: C.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _choice(
    S s,
    K10AprsSettingsState st,
    K10AprsField field,
    List<String> labels,
  ) {
    final raw = int.tryParse(st.value(field));
    final safe = (raw != null && raw >= 0 && raw < labels.length) ? raw : 0;
    if (!st.editable) {
      return SettingsRow2(_label(s, field), labels[safe]);
    }
    return SettingsChoice<int>(
      _label(s, field),
      value: safe,
      options: [for (var i = 0; i < labels.length; i++) i],
      labelOf: (i) => labels[i],
      onChanged: (index) => _vm.selectChoice(field, index),
    );
  }

  Widget _switch(S s, K10AprsSettingsState st, K10AprsField field) =>
      SettingsSwitch(
        _label(s, field),
        value: st.value(field) == '1',
        color: C.orange,
        enabled: st.editable,
        onChanged: (value) => _vm.updateField(field, value ? '1' : '0'),
      );

  Widget _symbolOption(S s, int index) {
    final entry = K10AprsSymbols.at(index);
    return Row(
      children: [
        if (entry != null)
          AprsSymbolImage(entry.$1[1], entry.$1[0], size: 26)
        else
          Icon(Icons.help_outline_rounded, size: 26, color: C.grey),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                entry?.$2 ?? s.unknown,
                style: ts(12.5, w: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                entry == null ? '#$index' : '#$index · ${entry.$1}',
                style: ts(9.5, c: C.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _symbolPicker(S s, K10AprsSettingsState st) {
    const field = K10AprsField.symbol;
    final index = int.parse(st.value(field));
    final entry = K10AprsSymbols.at(index);
    final errorText = st.invalidField == field
        ? Padding(
            padding: const EdgeInsets.fromLTRB(14, 2, 14, 6),
            child: Text(
              s.k10AprsInvalid(_label(s, field)),
              style: ts(10, c: C.red),
            ),
          )
        : null;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
          ),
          child: Row(
            children: [
              Flexible(
                child: Text(
                  _label(s, field),
                  style: ts(12, c: C.slate),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Spacer(),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 240),
                child: DropdownButton<int>(
                  key: const ValueKey(K10AprsField.symbol),
                  value: index,
                  isDense: true,
                  underline: const SizedBox.shrink(),
                  borderRadius: BorderRadius.circular(12),
                  dropdownColor: C.surfaceFill,
                  menuMaxHeight: 360,
                  style: ts(13, w: FontWeight.w600, c: C.blue),
                  icon: Icon(
                    Icons.expand_more_rounded,
                    size: 18,
                    color: st.editable ? C.blue : C.grey,
                  ),
                  items: [
                    if (entry == null)
                      DropdownMenuItem<int>(
                        value: index,
                        enabled: false,
                        child: SizedBox(
                          width: 210,
                          child: _symbolOption(s, index),
                        ),
                      ),
                    for (var option = 0;
                        option < K10AprsSymbols.entries.length;
                        option++)
                      DropdownMenuItem<int>(
                        value: option,
                        child: SizedBox(
                          width: 210,
                          child: _symbolOption(s, option),
                        ),
                      ),
                  ],
                  onChanged: st.editable
                      ? (value) {
                          if (value != null) _vm.updateField(field, '$value');
                        }
                      : null,
                ),
              ),
            ],
          ),
        ),
        ?errorText,
      ],
    );
  }

  Widget _section({
    required _AprsSection section,
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    final expanded = _expanded.contains(section);
    return SoftCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            expanded: expanded,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                FocusManager.instance.primaryFocus?.unfocus();
                setState(() {
                  if (expanded) {
                    _expanded.remove(section);
                  } else {
                    _expanded.add(section);
                  }
                });
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: color, size: 17),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: ts(13, c: color, w: FontWeight.w700),
                      ),
                    ),
                    Icon(
                      expanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      color: C.grey,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (expanded) ...[Divider(height: 1, color: C.border), ...children],
        ],
      ),
    );
  }

  Widget _connCard(S s, K10AprsSettingsState st) {
    return SettingsSectionCard(
      title: s.connection,
      icon: Icons.link_rounded,
      color: C.blue,
      children: [
        SettingsRow2(
          s.connection,
          st.connected ? s.connected : s.disconnected,
          valueColor: st.connected ? C.green : C.red,
        ),
        if (st.hasSnapshot) SettingsRow2(s.version, st.snapshotVersion),
        if (!st.connected)
          SettingsHint(s.k10AprsConnect, color: C.orange)
        else
          SettingsHint(st.usingUsb ? s.k10UsbHint : s.k10AprsModeHint),
        if (st.hasSnapshot && !st.writable)
          SettingsHint(s.k10AprsReadOnlyFirmware, color: C.orange),
        if (st.rebootsOnSave) SettingsHint(s.k10AprsRebootHint),
        if (st.channelChanged) SettingsHint(s.k10AprsFinishDraft),
        if (st.needsRead) SettingsHint(s.k10AprsConflict, color: C.red),
        if (st.busy) SettingsHint(s.k10AprsWorking, color: C.blue),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          child: Row(
            children: [
              Expanded(
                child: SettingsActionButton(
                  label: s.k10AprsRead,
                  icon: Icons.download_rounded,
                  kind: SettingsActionKind.secondary,
                  color: C.blue,
                  onPressed: st.connected &&
                          !st.busy &&
                          (!st.channelChanged || st.needsRead)
                      ? () => _runAction(_vm.read)
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SettingsActionButton(
                  label: st.rebootsOnSave
                      ? s.k10AprsWriteAndReboot
                      : s.k10AprsWrite,
                  icon: Icons.save_outlined,
                  color: C.orange,
                  onPressed: st.canSave ? () => _runAction(_vm.save) : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _beaconCard(S s, K10AprsSettingsState st) {
    const number = TextInputType.number;
    const decimal = TextInputType.numberWithOptions(
      decimal: true,
      signed: true,
    );
    return _section(
      section: _AprsSection.beacon,
      title: s.k10AprsBeacon,
      icon: Icons.pin_drop_outlined,
      color: C.orange,
      children: [
        _choice(
          s,
          st,
          K10AprsField.format,
          [s.k10AprsNormalFormat, 'Mic-E'],
        ),
        _choice(s, st, K10AprsField.source, [
          s.k10AprsRadioGps,
          s.k10AprsFixed,
          s.k10AprsPhone,
        ]),
        if (st.value(K10AprsField.source) == '2') ...[
          SettingsHint(s.k10AprsPhoneHint),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 2, 14, 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SettingsActionButton(
                label: s.k10AprsSyncPosition,
                icon: Icons.my_location_rounded,
                kind: SettingsActionKind.secondary,
                color: C.blue,
                expand: false,
                onPressed:
                    st.editable && st.originalValue(K10AprsField.source) == '2'
                        ? () => _runAction(_vm.syncPosition)
                        : null,
              ),
            ),
          ),
        ],
        SettingsHint(s.k10AprsPositionFieldsHint),
        _currentPosition(s, st),
        SettingsHint(s.k10AprsFixed),
        _field(s, st, K10AprsField.latitude, suffix: '°', keyboard: decimal),
        _field(s, st, K10AprsField.longitude, suffix: '°', keyboard: decimal),
        _field(s, st, K10AprsField.altitude, suffix: 'm', keyboard: number),
        _field(s, st, K10AprsField.gap, hint: '0–60 s', keyboard: number),
        _field(
          s,
          st,
          K10AprsField.interval,
          hint: s.k10AprsIntervalHint,
          keyboard: number,
        ),
        _symbolPicker(s, st),
        _switch(s, st, K10AprsField.sidetone),
      ],
    );
  }

  Widget _channelCard(S s, K10AprsSettingsState st) {
    final channel = st.channel;
    final draft = st.channelDraft;
    final canSelectChannel = st.channelEditable && !st.channelChanged;
    final maxTxSelection = K10AprsChannel.maxTxSelection(
      st.supportsAprsTxChannelAB,
    );
    return _section(
      section: _AprsSection.channel,
      title: s.k10ChannelAprs,
      icon: Icons.tune_rounded,
      color: C.blue,
      children: [
        if (st.changes.isNotEmpty) SettingsHint(s.k10AprsFinishDraft),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: TextFormField(
            initialValue: st.channelNumber?.toString() ?? '',
            enabled: canSelectChannel,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: s.k10ChannelNumber),
            onChanged: (value) =>
                _vm.setChannelNumber(int.tryParse(value.trim())),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: SettingsActionButton(
            label: s.k10AprsRead,
            kind: SettingsActionKind.secondary,
            onPressed: canSelectChannel &&
                    (st.channelNumber ?? 0) >= 1 &&
                    (st.channelNumber ?? 0) <= 999
                ? () => _runAction(_vm.readChannel)
                : null,
          ),
        ),
        if (channel != null && draft != null) ...[
          SettingsRow2(
            'CH ${channel.number}',
            '${channel.frequency.toStringAsFixed(5)} MHz',
          ),
          SettingsSwitch(
            s.k10ChannelRx,
            value: draft.receive,
            enabled: st.channelEditable,
            onChanged: (value) => _vm.updateChannelDraft(receive: value),
          ),
          if (st.channelEditable) ...[
            SettingsChoice<int>(
              s.k10ChannelPtt,
              value: draft.ptt,
              options: [0, 1, 2, if (draft.ptt > 2) draft.ptt],
              labelOf: (value) => switch (value) {
                0 => s.k10AprsOff,
                1 => 'BOT',
                2 => 'EOT',
                _ => '#$value',
              },
              onChanged: (value) => _vm.updateChannelDraft(ptt: value),
            ),
            SettingsChoice<int>(
              s.k10ChannelTxPreset,
              value: draft.preset,
              options: [
                for (var index = 0; index <= maxTxSelection; index++) index,
                if (draft.preset > maxTxSelection) draft.preset,
              ],
              labelOf: (value) => switch (value) {
                0 => s.k10ChannelCurrent,
                >= 1 && <= K10AprsChannel.lastFrequencyPreset
                    when st.supportsAprsTxChannelAB =>
                  '${s.k10AprsPreset} $value',
                >= 1 && <= K10AprsChannel.legacyMaxTxSelection =>
                  '$value → ${s.k10AprsPreset} ${value + 1}',
                K10AprsChannel.txChannelA when st.supportsAprsTxChannelAB =>
                  s.k10ChannelCorresponding('A'),
                K10AprsChannel.txChannelB when st.supportsAprsTxChannelAB =>
                  s.k10ChannelCorresponding('B'),
                _ => '#$value',
              },
              onChanged: (value) => _vm.updateChannelDraft(preset: value),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
            child: SettingsActionButton(
              label: s.k10AprsWriteAndReboot,
              icon: Icons.save_outlined,
              onPressed: st.channelEditable && st.channelChanged
                  ? () => _runAction(_vm.saveChannel)
                  : null,
            ),
          ),
        ],
      ],
    );
  }

  Widget _identityCard(S s, K10AprsSettingsState st) {
    const number = TextInputType.number;
    return _section(
      section: _AprsSection.identity,
      title: s.stationIdentity,
      icon: Icons.badge_outlined,
      color: C.blue,
      children: [
        _field(s, st, K10AprsField.localCall),
        _field(s, st, K10AprsField.localSsid, hint: '0–15', keyboard: number),
        _field(s, st, K10AprsField.destination),
        _field(
          s,
          st,
          K10AprsField.destinationSsid,
          hint: '0–15',
          keyboard: number,
        ),
        _field(s, st, K10AprsField.path, hint: 'WIDE1-1,WIDE2-1'),
        _field(s, st, K10AprsField.comment),
      ],
    );
  }

  Widget _presetsCard(S s, K10AprsSettingsState st) {
    const number = TextInputType.number;
    const decimal = TextInputType.numberWithOptions(
      decimal: true,
      signed: true,
    );
    return _section(
      section: _AprsSection.presets,
      title: s.k10AprsPresets,
      icon: Icons.radio_rounded,
      color: C.orange,
      children: [
        for (final field in K10AprsField.frequencies)
          _field(s, st, field, suffix: 'MHz', keyboard: decimal),
        _choice(s, st, K10AprsField.bandwidth, ['25 kHz', '12.5 kHz']),
        _choice(s, st, K10AprsField.power, [s.k10AprsLow, s.k10AprsHigh]),
        _field(
          s,
          st,
          K10AprsField.preamble,
          hint: '30–1000 ms；低于 100 ms 会拒绝发射，建议 300 ms',
          keyboard: number,
        ),
        _choice(s, st, K10AprsField.toneType, [
          s.k10AprsOff,
          'CTCSS',
          'DCS N',
          'DCS I',
          'RAW 23 bit',
          'RAW 24 bit',
        ]),
        if (const ['1', '2', '3', '4', '5']
            .contains(st.value(K10AprsField.toneType)))
          _field(
            s,
            st,
            K10AprsField.toneValue,
            keyboard: decimal,
            hint: switch (st.value(K10AprsField.toneType)) {
              '1' => '60.0–260.0 Hz',
              '2' || '3' => '000–777',
              _ => null,
            },
          ),
      ],
    );
  }

  Widget _messagesCard(S s, K10AprsSettingsState st) {
    const number = TextInputType.number;
    return _section(
      section: _AprsSection.messages,
      title: s.messages,
      icon: Icons.sms_outlined,
      color: C.blue,
      children: [
        _switch(s, st, K10AprsField.messageId),
        _switch(s, st, K10AprsField.autoReply),
        _field(
          s,
          st,
          K10AprsField.replyDelay,
          hint: '0–60 s',
          keyboard: number,
        ),
        _field(s, st, K10AprsField.replyText),
      ],
    );
  }

  Widget _filterCard(S s, K10AprsSettingsState st, List<String> types) {
    return _section(
      section: _AprsSection.filter,
      title: s.k10AprsFilter,
      icon: Icons.filter_alt_outlined,
      color: C.orange,
      children: [
        for (var i = 0; i < types.length; i++)
          SettingsSwitch(
            types[i],
            value: int.parse(st.value(K10AprsField.filter)) & (1 << i) != 0,
            color: C.orange,
            enabled: st.editable,
            onChanged: (value) => _vm.toggleFilterBit(i, value),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final st = context.watch<K10AprsSettingsViewModel>().state;
    final types = [
      s.position,
      'Mic-E',
      s.message,
      s.objectType,
      s.k10AprsItem,
      s.weather,
      'NMEA',
      s.statusType,
    ];
    return SettingsPageShell(
      title: s.k10AprsSettings,
      icon: Icons.tune_rounded,
      color: C.orange,
      sections: !st.hasSnapshot
          ? const []
          : [
              s.k10AprsBeacon,
              s.stationIdentity,
              s.k10AprsPresets,
              s.messages,
              s.k10AprsFilter,
              if (st.supportsUsbChannels) s.k10ChannelAprs,
            ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _connCard(s, st),
          if (st.hasSnapshot) ...[
            const SizedBox(height: 14),
            _beaconCard(s, st),
            const SizedBox(height: 14),
            _identityCard(s, st),
            const SizedBox(height: 14),
            _presetsCard(s, st),
            const SizedBox(height: 14),
            _messagesCard(s, st),
            const SizedBox(height: 14),
            _filterCard(s, st, types),
            if (st.supportsUsbChannels) ...[
              const SizedBox(height: 14),
              _channelCard(s, st),
            ],
            const SizedBox(height: 16),
            SettingsActionButton(
              label:
                  st.rebootsOnSave ? s.k10AprsWriteAndReboot : s.k10AprsWrite,
              icon: Icons.save_outlined,
              color: C.orange,
              onPressed: st.canSave ? () => _runAction(_vm.save) : null,
            ),
            const SizedBox(height: 22),
          ],
        ],
      ),
    );
  }
}

enum _AprsSection { beacon, identity, presets, messages, filter, channel }
