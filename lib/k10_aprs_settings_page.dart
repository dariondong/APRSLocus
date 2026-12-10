import 'package:flutter/material.dart';

import 'k10_aprs_cps.dart';
import 'k10_aprs_settings.dart';
import 'k10_aprs_symbols.dart';
import 'settings_widgets.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets.dart';

/// 泉盛 UV-K10 Pro「电台 APRS 设置」页。
///
/// 版式对齐设置页已有的语言（与 K10 设备页 / TNC 设备页同一套）：
///   * 顶部一张「连接」卡：状态、固件版本、提示，以及「读取 / 保存」两颗动作按钮；
///   * 下面按「信标 / 身份 / 预设频率 / 消息 / 接收过滤」分组，默认收起；
///   * 字段用「上方标签 + 全宽输入框」，选项用 [SettingsChoice]，开关用
///     [SettingsSwitch]，提示用 [SettingsHint] —— 不再用默认样式的
///     TextFormField/DropdownButton，那些在深色模式下会露出另一套配色。
class K10AprsSettingsPage extends StatefulWidget {
  const K10AprsSettingsPage({super.key, required this.state});

  final AppState state;

  @override
  State<K10AprsSettingsPage> createState() => _K10AprsSettingsPageState();
}

class _K10AprsSettingsPageState extends State<K10AprsSettingsPage> {
  K10AprsSnapshot? _snapshot;
  final _changes = <K10AprsField, String>{};
  final _expanded = <_AprsSection>{};
  K10AprsField? _invalid;
  bool _busy = false;
  bool _needsRead = false;
  int _formRevision = 0;
  int? _channelNumber = 1;
  K10AprsChannel? _channel;
  ({bool receive, int ptt, int preset})? _channelDraft;

  K10AprsCps get _cps => widget.state.k10.aprsSettings;
  bool get _connected => widget.state.k10.connected;
  bool get _rebootsOnSave => _snapshot?.supportsReboot ?? false;

  /// 可以编辑：连着、不是只读固件、没有等待重新读取、也不在通信中。
  bool get _canEdit =>
      !_busy &&
      !_needsRead &&
      _connected &&
      (_snapshot?.writable ?? false) &&
      _cps.isCurrent(_snapshot!);

  bool get _channelChanged {
    final channel = _channel;
    final draft = _channelDraft;
    return channel != null && draft != null &&
        (draft.receive != channel.receive ||
            draft.ptt != channel.ptt ||
            draft.preset != channel.preset);
  }

  bool get _editable => _canEdit && !_channelChanged;
  bool get _channelEditable => _canEdit && _changes.isEmpty;
  bool get _canSave => _editable && _changes.isNotEmpty;

  String _value(K10AprsField field) =>
      _changes[field] ?? _snapshot!.config.value(field);

  void _update(K10AprsField field, String value) {
    final preserveSpaces =
        field == K10AprsField.comment || field == K10AprsField.replyText;
    if ((preserveSpaces ? value : value.trim()) ==
        _snapshot!.config.value(field)) {
      _changes.remove(field);
    } else {
      _changes[field] = value;
    }
    if (_invalid == field) _invalid = null;
  }

  /// 与设备页同一套 toast：浮动 + 圆角，颜色区分成功 / 失败。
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

  void _load(K10AprsSnapshot snapshot) {
    _snapshot = snapshot;
    _changes.clear();
    _needsRead = false;
    _invalid = null;
    _channel = null;
    _channelDraft = null;
    _formRevision++;
  }

  Future<void> _run(Future<void> Function() operation) async {
    if (_busy) return;
    setState(() => _busy = true);
    final s = S.of(context);
    try {
      await operation();
    } on K10AprsInputError catch (error) {
      if (!mounted) return;
      setState(() {
        _invalid = error.field;
        _expanded.add(_sectionOf(error.field));
      });
      _show(s.k10AprsInvalid(_label(s, error.field)), color: C.orange);
    } on K10AprsFailure catch (error) {
      if (!mounted) return;
      if (error == K10AprsFailure.conflict ||
          error == K10AprsFailure.uncertain) {
        _needsRead = true;
      }
      _show(_failureText(s, error), color: C.red);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _failureText(S s, K10AprsFailure error) => switch (error) {
    K10AprsFailure.disconnected => s.k10AprsConnect,
    K10AprsFailure.busy => s.k10AprsWorking,
    K10AprsFailure.timeout || K10AprsFailure.transport => s.k10AprsCommError,
    K10AprsFailure.unsupported => s.k10AprsUnsupportedFirmware,
    K10AprsFailure.protected => s.k10AprsProtected,
    K10AprsFailure.empty => s.k10AprsEmpty,
    K10AprsFailure.emptyChannel => s.k10ChannelEmpty,
    K10AprsFailure.conflict => s.k10AprsConflict,
    K10AprsFailure.uncertain => s.k10AprsUncertain,
    K10AprsFailure.txRejected => s.k10TxRejected,
    K10AprsFailure.txUncertain => s.k10TxUncertain,
    K10AprsFailure.txCancelled => s.k10TxCancelled,
    K10AprsFailure.txInvalid => s.k10TxInvalid,
  };

  Future<void> _read() => _run(() async {
    widget.state.k10.stopAutoBeacon();
    final snapshot = await _cps.read();
    if (mounted) _load(snapshot);
  });

  Future<void> _readUsbHistory() => _run(() async {
    final reports = await _cps.readUsbHistory(_snapshot!);
    if (!mounted) return;
    final s = S.of(context);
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
    final localizations = MaterialLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.k10UsbHistory),
        scrollable: true,
        content: reports.isEmpty
            ? Text(s.k10UsbHistoryEmpty)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final report in reports)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '${report.sender} · ${types[report.kind]}\n'
                        '${localizations.formatShortDate(report.time)} '
                        '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(report.time))}',
                      ),
                    ),
                ],
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(s.close),
          ),
        ],
      ),
    );
  });

  Future<void> _save() => _run(() async {
    if (_channelChanged) return;
    final state = widget.state;
    final link = state.k10;
    final strings = S.of(context);
    final original = _snapshot!;
    link.stopAutoBeacon();
    final snapshot = await _cps.save(original, Map.of(_changes));
    if (mounted) _load(snapshot);
    if (identical(snapshot, original)) return;
    await _applySaved(state, snapshot, strings);
  });

  Future<void> _applySaved(
    AppState state,
    K10AprsSnapshot snapshot,
    S strings,
  ) async {
    final link = state.k10;
    if (!snapshot.supportsReboot) {
      _show(strings.k10AprsSaved, color: C.green);
      return;
    }
    try {
      await link.rebootAfterAprsSave(snapshot);
      if (!link.connected) state.adoptK10Link(false);
      _show(strings.k10AprsRebootSent, color: C.green);
    } on K10AprsFailure {
      _show(strings.k10AprsRebootUnconfirmed, color: C.orange);
    }
  }

  Future<void> _readChannel() => _run(() async {
    _channel = null;
    _channelDraft = null;
    final channel = await _cps.readUsbChannel(_snapshot!, _channelNumber!);
    if (!mounted) return;
    _channel = channel;
    _channelDraft = (
      receive: channel.receive,
      ptt: channel.ptt,
      preset: channel.preset,
    );
  });

  Future<void> _saveChannel() => _run(() async {
    if (_changes.isNotEmpty) return;
    final state = widget.state;
    final snapshot = _snapshot!;
    final strings = S.of(context);
    final draft = _channelDraft!;
    final written = await _cps.saveUsbChannel(
      snapshot,
      _channel!,
      receive: draft.receive,
      ptt: draft.ptt,
      preset: draft.preset,
    );
    if (written) {
      _channel = null;
      _channelDraft = null;
      await _applySaved(state, snapshot, strings);
    }
  });

  K10AprsPhoneFix? get _phoneFix {
    final state = widget.state;
    final latitude = state.myLat, longitude = state.myLng;
    if (!state.myPositionReportable ||
        latitude == null ||
        longitude == null ||
        !latitude.isFinite ||
        !longitude.isFinite ||
        latitude.abs() > 90 ||
        longitude.abs() > 180) {
      return null;
    }
    return K10AprsPhoneFix(latitude, longitude, state.myAlt);
  }

  void _fillFixedPosition() {
    final fix = _phoneFix;
    if (!_editable || fix == null) return;
    setState(() {
      _update(K10AprsField.latitude, fix.latitude.toStringAsFixed(6));
      _update(K10AprsField.longitude, fix.longitude.toStringAsFixed(6));
      final altitude = fix.altitude;
      if (altitude != null &&
          altitude.isFinite &&
          altitude >= 0 &&
          altitude <= 300000) {
        _update(K10AprsField.altitude, '${altitude.round()}');
      }
      _formRevision++;
    });
  }

  Widget _currentPosition(S s) {
    final fix = _phoneFix;
    return Column(
      children: [
        SettingsRow2(
          s.k10AprsAppPosition,
          fix == null
              ? s.k10AprsNoFix
              : '${fix.latitude.toStringAsFixed(6)}°, ${fix.longitude.toStringAsFixed(6)}°',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
          child: SettingsActionButton(
            key: const ValueKey('k10-fill-fixed-position'),
            label: s.k10AprsFillFixedPosition,
            icon: Icons.edit_location_alt_outlined,
            kind: SettingsActionKind.secondary,
            onPressed: _editable && fix != null ? _fillFixedPosition : null,
          ),
        ),
        SettingsHint(s.k10AprsFillFixedHint),
      ],
    );
  }

  Future<void> _syncPosition() => _run(() async {
    final state = widget.state;
    final lat = state.myLat, lng = state.myLng;
    final s = S.of(context);
    if (!state.myPositionReportable ||
        lat == null ||
        lng == null ||
        !lat.isFinite ||
        !lng.isFinite ||
        lat.abs() > 90 ||
        lng.abs() > 180) {
      _show(s.k10AprsNoFix, color: C.orange);
      return;
    }
    await _cps.syncPosition(_snapshot!, K10AprsPhoneFix(lat, lng, state.myAlt));
    if (mounted) _show(s.k10AprsPositionSynced, color: C.green);
  });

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
    _ => '${s.k10AprsPreset} ${1 + K10AprsField.frequencies.indexOf(field)}',
  };

  /// 文本 / 数字字段：「上方标签 + 全宽输入框」，与外接 GPS、TNC 那几页的
  /// 框式输入一致（浅底 + 圆角 + 聚焦变主题蓝），单位放在标签行右侧。
  Widget _field(
    S s,
    K10AprsField field, {
    String? hint,
    String? suffix,
    TextInputType? keyboard,
  }) {
    final tone = field == K10AprsField.toneValue
        ? _value(K10AprsField.toneType)
        : null;
    final error = _invalid == field;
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
            key: ValueKey((field, _formRevision, tone)),
            initialValue: _value(field),
            enabled: _editable,
            keyboardType: keyboard,
            style: ts(13.5, w: FontWeight.w500),
            onChanged: (value) => setState(() => _update(field, value)),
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

  /// 固定选项：用设置页统一的 [SettingsChoice] 行；没有写权限时降级成只读行
  /// （下拉框在只读状态下仍然能点开会让人以为能改）。
  Widget _choice(S s, K10AprsField field, List<String> labels) {
    final raw = int.tryParse(_value(field));
    final safe = (raw != null && raw >= 0 && raw < labels.length) ? raw : 0;
    if (!_editable) {
      return SettingsRow2(_label(s, field), labels[safe]);
    }
    return SettingsChoice<int>(
      _label(s, field),
      value: safe,
      options: [for (var i = 0; i < labels.length; i++) i],
      labelOf: (i) => labels[i],
      onChanged: (index) => setState(() {
        _update(field, '$index');
        if (field == K10AprsField.toneType) {
          _changes.remove(K10AprsField.toneValue);
          if (index != 0 && '$index' != _snapshot!.config.value(field)) {
            _update(K10AprsField.toneValue, switch (index) {
              1 => '100.0',
              2 || 3 => '023',
              _ => '0',
            });
          }
        }
      }),
    );
  }

  Widget _switch(S s, K10AprsField field) => SettingsSwitch(
    _label(s, field),
    value: _value(field) == '1',
    color: C.orange,
    enabled: _editable,
    onChanged: (value) => setState(() => _update(field, value ? '1' : '0')),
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

  Widget _symbolPicker(S s) {
    const field = K10AprsField.symbol;
    final index = int.parse(_value(field));
    final entry = K10AprsSymbols.at(index);
    final errorText = _invalid == field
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
                    color: _editable ? C.blue : C.grey,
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
                    for (
                      var option = 0;
                      option < K10AprsSymbols.entries.length;
                      option++
                    )
                      DropdownMenuItem<int>(
                        value: option,
                        child: SizedBox(
                          width: 210,
                          child: _symbolOption(s, option),
                        ),
                      ),
                  ],
                  onChanged: _editable
                      ? (value) {
                          if (value != null)
                            setState(() => _update(field, '$value'));
                        }
                      : null,
                ),
              ),
            ],
          ),
        ),
        if (errorText != null) errorText,
      ],
    );
  }

  static _AprsSection _sectionOf(K10AprsField field) => switch (field) {
    K10AprsField.localCall ||
    K10AprsField.destination ||
    K10AprsField.localSsid ||
    K10AprsField.destinationSsid ||
    K10AprsField.path ||
    K10AprsField.comment => _AprsSection.identity,
    K10AprsField.messageId ||
    K10AprsField.autoReply ||
    K10AprsField.replyDelay ||
    K10AprsField.replyText => _AprsSection.messages,
    K10AprsField.filter => _AprsSection.filter,
    K10AprsField.bandwidth ||
    K10AprsField.power ||
    K10AprsField.preamble ||
    K10AprsField.toneType ||
    K10AprsField.toneValue => _AprsSection.presets,
    _ =>
      K10AprsField.frequencies.contains(field)
          ? _AprsSection.presets
          : _AprsSection.beacon,
  };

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

  /// ① 连接与读/写：状态、固件版本、各种阻塞提示，以及两颗动作按钮。
  Widget _connCard(S s) {
    final snapshot = _snapshot;
    return SettingsSectionCard(
      title: s.connection,
      icon: Icons.link_rounded,
      color: C.blue,
      children: [
        SettingsRow2(
          s.connection,
          _connected ? s.connected : s.disconnected,
          valueColor: _connected ? C.green : C.red,
        ),
        if (snapshot != null) SettingsRow2(s.version, snapshot.version),
        if (!_connected)
          SettingsHint(s.k10AprsConnect, color: C.orange)
        else
          SettingsHint(
            widget.state.k10.usingUsb ? s.k10UsbHint : s.k10AprsModeHint,
          ),
        if (snapshot != null && !snapshot.writable)
          SettingsHint(s.k10AprsReadOnlyFirmware, color: C.orange),
        if (_rebootsOnSave) SettingsHint(s.k10AprsRebootHint),
        if (_channelChanged) SettingsHint(s.k10AprsFinishDraft),
        if (_needsRead) SettingsHint(s.k10AprsConflict, color: C.red),
        if (_busy) SettingsHint(s.k10AprsWorking, color: C.blue),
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
                  onPressed: _connected && !_busy &&
                      (!_channelChanged || _needsRead) ? _read : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SettingsActionButton(
                  label: _rebootsOnSave
                      ? s.k10AprsWriteAndReboot
                      : s.k10AprsWrite,
                  icon: Icons.save_outlined,
                  color: C.orange,
                  onPressed: _canSave ? _save : null,
                ),
              ),
            ],
          ),
        ),
        if (snapshot?.supportsUsbHistory == true)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: SettingsActionButton(
              label: s.k10UsbHistory,
              icon: Icons.history_rounded,
              kind: SettingsActionKind.secondary,
              onPressed: _editable ? _readUsbHistory : null,
            ),
          ),
      ],
    );
  }

  /// ② 信标设置
  Widget _beaconCard(S s) {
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
        _choice(s, K10AprsField.format, [s.k10AprsNormalFormat, 'Mic-E']),
        _choice(s, K10AprsField.source, [
          s.k10AprsRadioGps,
          s.k10AprsFixed,
          s.k10AprsPhone,
        ]),
        if (_value(K10AprsField.source) == '2') ...[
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
                    _editable &&
                        _snapshot!.config.value(K10AprsField.source) == '2'
                    ? _syncPosition
                    : null,
              ),
            ),
          ),
        ],
        SettingsHint(s.k10AprsPositionFieldsHint),
        _currentPosition(s),
        SettingsHint(s.k10AprsFixed),
        _field(s, K10AprsField.latitude, suffix: '°', keyboard: decimal),
        _field(s, K10AprsField.longitude, suffix: '°', keyboard: decimal),
        _field(s, K10AprsField.altitude, suffix: 'm', keyboard: number),
        _field(s, K10AprsField.gap, hint: '0–60 s', keyboard: number),
        _field(
          s,
          K10AprsField.interval,
          hint: s.k10AprsIntervalHint,
          keyboard: number,
        ),
        _symbolPicker(s),
        _switch(s, K10AprsField.sidetone),
      ],
    );
  }

  Widget _channelCard(S s) {
    final channel = _channel;
    final draft = _channelDraft;
    final canSelectChannel = _channelEditable && !_channelChanged;
    return _section(
      section: _AprsSection.channel,
      title: s.k10ChannelAprs,
      icon: Icons.tune_rounded,
      color: C.blue,
      children: [
        if (_changes.isNotEmpty) SettingsHint(s.k10AprsFinishDraft),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: TextFormField(
            initialValue: _channelNumber?.toString() ?? '',
            enabled: canSelectChannel,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: s.k10ChannelNumber),
            onChanged: (value) => setState(() {
              _channelNumber = int.tryParse(value.trim());
              _channel = null;
              _channelDraft = null;
            }),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: SettingsActionButton(
            label: s.k10AprsRead,
            kind: SettingsActionKind.secondary,
            onPressed:
                canSelectChannel &&
                    (_channelNumber ?? 0) >= 1 &&
                    (_channelNumber ?? 0) <= 999
                ? _readChannel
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
            enabled: _channelEditable,
            onChanged: (value) => setState(
              () => _channelDraft = (
                receive: value,
                ptt: draft.ptt,
                preset: draft.preset,
              ),
            ),
          ),
          if (_channelEditable) ...[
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
              onChanged: (value) => setState(
                () => _channelDraft = (
                  receive: draft.receive,
                  ptt: value,
                  preset: draft.preset,
                ),
              ),
            ),
            SettingsChoice<int>(
              s.k10ChannelTxPreset,
              value: draft.preset,
              options: [
                for (var index = 0; index <= 7; index++) index,
                if (draft.preset > 7) draft.preset,
              ],
              labelOf: (value) => switch (value) {
                0 => s.k10ChannelCurrent,
                > 7 => '#$value',
                _ => '$value → ${s.k10AprsPreset} ${value + 1}',
              },
              onChanged: (value) => setState(
                () => _channelDraft = (
                  receive: draft.receive,
                  ptt: draft.ptt,
                  preset: value,
                ),
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
            child: SettingsActionButton(
              label: s.k10AprsWriteAndReboot,
              icon: Icons.save_outlined,
              onPressed: _channelEditable && _channelChanged ? _saveChannel : null,
            ),
          ),
        ],
      ],
    );
  }

  /// ③ 电台身份
  Widget _identityCard(S s) {
    const number = TextInputType.number;
    return _section(
      section: _AprsSection.identity,
      title: s.stationIdentity,
      icon: Icons.badge_outlined,
      color: C.blue,
      children: [
        _field(s, K10AprsField.localCall),
        _field(s, K10AprsField.localSsid, hint: '0–15', keyboard: number),
        _field(s, K10AprsField.destination),
        _field(s, K10AprsField.destinationSsid, hint: '0–15', keyboard: number),
        _field(s, K10AprsField.path, hint: 'WIDE1-1,WIDE2-1'),
        _field(s, K10AprsField.comment),
      ],
    );
  }

  /// ④ APRS 预设频率与发射参数
  Widget _presetsCard(S s) {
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
          _field(s, field, suffix: 'MHz', keyboard: decimal),
        _choice(s, K10AprsField.bandwidth, ['25 kHz', '12.5 kHz']),
        _choice(s, K10AprsField.power, [s.k10AprsLow, s.k10AprsHigh]),
        _field(s, K10AprsField.preamble,
            hint: '30–1000 ms；低于 100 ms 会拒绝发射，建议 300 ms',
            keyboard: number),
        _choice(s, K10AprsField.toneType, [
          s.k10AprsOff,
          'CTCSS',
          'DCS N',
          'DCS I',
          'RAW 23 bit',
          'RAW 24 bit',
        ]),
        if (const [
          '1',
          '2',
          '3',
          '4',
          '5',
        ].contains(_value(K10AprsField.toneType)))
          _field(
            s,
            K10AprsField.toneValue,
            keyboard: decimal,
            hint: switch (_value(K10AprsField.toneType)) {
              '1' => '60.0–260.0 Hz',
              '2' || '3' => '000–777',
              _ => null,
            },
          ),
      ],
    );
  }

  /// ⑤ 消息
  Widget _messagesCard(S s) {
    const number = TextInputType.number;
    return _section(
      section: _AprsSection.messages,
      title: s.messages,
      icon: Icons.sms_outlined,
      color: C.blue,
      children: [
        _switch(s, K10AprsField.messageId),
        _switch(s, K10AprsField.autoReply),
        _field(s, K10AprsField.replyDelay, hint: '0–60 s', keyboard: number),
        _field(s, K10AprsField.replyText),
      ],
    );
  }

  /// ⑥ 接收过滤（位掩码，一项一个开关）
  Widget _filterCard(S s, List<String> types) {
    return _section(
      section: _AprsSection.filter,
      title: s.k10AprsFilter,
      icon: Icons.filter_alt_outlined,
      color: C.orange,
      children: [
        for (var i = 0; i < types.length; i++)
          SettingsSwitch(
            types[i],
            value: int.parse(_value(K10AprsField.filter)) & (1 << i) != 0,
            color: C.orange,
            enabled: _editable,
            onChanged: (value) => setState(() {
              final mask = int.parse(_value(K10AprsField.filter));
              _update(
                K10AprsField.filter,
                '${value ? mask | (1 << i) : mask & ~(1 << i)}',
              );
            }),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final snapshot = _snapshot;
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
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) => SettingsPageShell(
        state: widget.state,
        title: s.k10AprsSettings,
        icon: Icons.tune_rounded,
        color: C.orange,
        sections: snapshot == null
            ? const []
            : [
                s.k10AprsBeacon,
                s.stationIdentity,
                s.k10AprsPresets,
                s.messages,
                s.k10AprsFilter,
                if (snapshot.supportsUsbHistory) s.k10ChannelAprs,
              ],
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _connCard(s),
            if (snapshot != null) ...[
              const SizedBox(height: 14),
              _beaconCard(s),
              const SizedBox(height: 14),
              _identityCard(s),
              const SizedBox(height: 14),
              _presetsCard(s),
              const SizedBox(height: 14),
              _messagesCard(s),
              const SizedBox(height: 14),
              _filterCard(s, types),
              if (snapshot.supportsUsbHistory) ...[
                const SizedBox(height: 14),
                _channelCard(s),
              ],
              // 长表单滚到底后再给一次保存，不用再滚回顶部
              const SizedBox(height: 16),
              SettingsActionButton(
                label: _rebootsOnSave ? s.k10AprsWriteAndReboot : s.k10AprsWrite,
                icon: Icons.save_outlined,
                color: C.orange,
                onPressed: _canSave ? _save : null,
              ),
              const SizedBox(height: 22),
            ],
          ],
        ),
      ),
    );
  }
}

enum _AprsSection { beacon, identity, presets, messages, filter, channel }
