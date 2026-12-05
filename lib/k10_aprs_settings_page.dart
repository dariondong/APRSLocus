import 'package:flutter/material.dart';

import 'k10_aprs_cps.dart';
import 'k10_aprs_settings.dart';
import 'settings_widgets.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets.dart';

class K10AprsSettingsPage extends StatefulWidget {
  const K10AprsSettingsPage({super.key, required this.state});

  final AppState state;

  @override
  State<K10AprsSettingsPage> createState() => _K10AprsSettingsPageState();
}

class _K10AprsSettingsPageState extends State<K10AprsSettingsPage> {
  K10AprsSnapshot? _snapshot;
  final _changes = <K10AprsField, String>{};
  K10AprsField? _invalid;
  bool _busy = false;
  bool _needsRead = false;
  int _formRevision = 0;

  K10AprsCps get _cps => widget.state.k10.aprsSettings;
  bool get _connected => widget.state.k10.connected;
  bool get _editable =>
      !_busy && !_needsRead && _connected && (_snapshot?.writable ?? false);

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

  void _show(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _load(K10AprsSnapshot snapshot) {
    _snapshot = snapshot;
    _changes.clear();
    _needsRead = false;
    _invalid = null;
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
      setState(() => _invalid = error.field);
      _show(s.k10AprsInvalid(_label(s, error.field)));
    } on K10AprsFailure catch (error) {
      if (!mounted) return;
      if (error == K10AprsFailure.conflict ||
          error == K10AprsFailure.uncertain) {
        _needsRead = true;
      }
      _show(switch (error) {
        K10AprsFailure.disconnected => s.k10AprsConnect,
        K10AprsFailure.busy => s.k10AprsWorking,
        K10AprsFailure.timeout ||
        K10AprsFailure.transport => s.k10AprsCommError,
        K10AprsFailure.unsupported => s.k10AprsUnsupportedFirmware,
        K10AprsFailure.protected => s.k10AprsProtected,
        K10AprsFailure.empty => s.k10AprsEmpty,
        K10AprsFailure.conflict => s.k10AprsConflict,
        K10AprsFailure.uncertain => s.k10AprsUncertain,
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _read() => _run(() async {
    final snapshot = await _cps.read();
    if (mounted) _load(snapshot);
  });

  Future<void> _save() => _run(() async {
    final snapshot = await _cps.save(_snapshot!, Map.of(_changes));
    if (!mounted) return;
    _load(snapshot);
    _show(S.of(context).k10AprsSaved);
  });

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
      _show(s.k10AprsNoFix);
      return;
    }
    await _cps.syncPosition(_snapshot!, K10AprsPhoneFix(lat, lng, state.myAlt));
    if (mounted) _show(s.k10AprsPositionSynced);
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

  Widget _input(
    S s,
    K10AprsField field, {
    String? hint,
    String? suffix,
    TextInputType? keyboard,
  }) {
    final tone = field == K10AprsField.toneValue
        ? _value(K10AprsField.toneType)
        : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: TextFormField(
        key: ValueKey((field, _formRevision, tone)),
        initialValue: _value(field),
        enabled: _editable,
        keyboardType: keyboard,
        onChanged: (value) => setState(() => _update(field, value)),
        decoration: InputDecoration(
          labelText: _label(s, field),
          helperText: hint,
          helperMaxLines: 2,
          suffixText: suffix,
          errorText: _invalid == field
              ? s.k10AprsInvalid(_label(s, field))
              : null,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _choice(S s, K10AprsField field, List<String> labels) {
    final value = int.tryParse(_value(field));
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: DropdownButton<int>(
        isExpanded: true,
        value: value != null && value >= 0 && value < labels.length
            ? value
            : null,
        hint: Text(_label(s, field)),
        items: [
          for (var i = 0; i < labels.length; i++)
            DropdownMenuItem(value: i, child: Text(labels[i])),
        ],
        selectedItemBuilder: (context) => [
          for (final label in labels)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                '${_label(s, field)} · $label',
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: !_editable
            ? null
            : (index) {
                if (index == null) return;
                setState(() {
                  _update(field, '$index');
                  if (field == K10AprsField.toneType) {
                    _changes.remove(K10AprsField.toneValue);
                    if (index != 0 &&
                        '$index' != _snapshot!.config.value(field)) {
                      _update(K10AprsField.toneValue, switch (index) {
                        1 => '100.0',
                        2 || 3 => '023',
                        _ => '0',
                      });
                    }
                  }
                });
              },
      ),
    );
  }

  Widget _switch(S s, K10AprsField field) => SettingsSwitch(
    _label(s, field),
    value: _value(field) == '1',
    color: C.orange,
    enabled: _editable,
    onChanged: (value) => setState(() => _update(field, value ? '1' : '0')),
  );

  Widget _actions(S s, {bool top = false}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    child: Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (top)
          OutlinedButton.icon(
            onPressed: _connected && !_busy ? _read : null,
            icon: const Icon(Icons.download_rounded),
            label: Text(s.k10AprsRead),
          ),
        if (_snapshot != null)
          FilledButton.icon(
            onPressed: _editable && _changes.isNotEmpty ? _save : null,
            icon: const Icon(Icons.save_outlined),
            label: Text(s.k10AprsWrite),
          ),
        if (_busy && top)
          const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    const number = TextInputType.number;
    const decimal = TextInputType.numberWithOptions(
      decimal: true,
      signed: true,
    );
    final beacon = s.k10AprsBeacon;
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
        sections: _snapshot == null
            ? const []
            : [
                beacon,
                s.stationIdentity,
                s.k10AprsPresets,
                s.messages,
                s.k10AprsFilter,
              ],
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsHint(_connected ? s.k10AprsModeHint : s.k10AprsConnect),
            if (_snapshot case final snapshot?) ...[
              SettingsRow2(s.version, snapshot.version),
              if (!snapshot.writable) SettingsHint(s.k10AprsReadOnlyFirmware),
            ],
            _actions(s, top: true),
            if (_snapshot != null) ...[
              SettingsSectionCard(
                title: beacon,
                icon: Icons.pin_drop_outlined,
                color: C.orange,
                children: [
                  _choice(s, K10AprsField.format, [
                    s.k10AprsNormalFormat,
                    'Mic-E',
                  ]),
                  _choice(s, K10AprsField.source, [
                    s.k10AprsRadioGps,
                    s.k10AprsFixed,
                    s.k10AprsPhone,
                  ]),
                  if (_value(K10AprsField.source) == '2') ...[
                    SettingsHint(s.k10AprsPhoneHint),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
                      child: OutlinedButton.icon(
                        onPressed:
                            _editable &&
                                _snapshot!.config.value(K10AprsField.source) ==
                                    '2'
                            ? _syncPosition
                            : null,
                        icon: const Icon(Icons.my_location_rounded),
                        label: Text(s.k10AprsSyncPosition),
                      ),
                    ),
                  ],
                  SettingsHint(s.k10AprsFixed),
                  _input(
                    s,
                    K10AprsField.latitude,
                    suffix: '°',
                    keyboard: decimal,
                  ),
                  _input(
                    s,
                    K10AprsField.longitude,
                    suffix: '°',
                    keyboard: decimal,
                  ),
                  _input(
                    s,
                    K10AprsField.altitude,
                    suffix: 'm',
                    keyboard: number,
                  ),
                  _input(s, K10AprsField.gap, hint: '0–60 s', keyboard: number),
                  _input(
                    s,
                    K10AprsField.interval,
                    hint: s.k10AprsIntervalHint,
                    keyboard: number,
                  ),
                  _input(
                    s,
                    K10AprsField.symbol,
                    hint: '0–147',
                    keyboard: number,
                  ),
                  _switch(s, K10AprsField.sidetone),
                ],
              ),
              const SizedBox(height: 14),
              SettingsSectionCard(
                title: s.stationIdentity,
                icon: Icons.badge_outlined,
                color: C.blue,
                children: [
                  _input(s, K10AprsField.localCall),
                  _input(
                    s,
                    K10AprsField.localSsid,
                    hint: '0–15',
                    keyboard: number,
                  ),
                  _input(s, K10AprsField.destination),
                  _input(
                    s,
                    K10AprsField.destinationSsid,
                    hint: '0–15',
                    keyboard: number,
                  ),
                  _input(s, K10AprsField.path, hint: 'WIDE1-1,WIDE2-1'),
                  _input(s, K10AprsField.comment),
                ],
              ),
              const SizedBox(height: 14),
              SettingsSectionCard(
                title: s.k10AprsPresets,
                icon: Icons.radio_rounded,
                color: C.orange,
                children: [
                  for (final field in K10AprsField.frequencies)
                    _input(s, field, suffix: 'MHz', keyboard: decimal),
                  _choice(s, K10AprsField.bandwidth, ['25 kHz', '12.5 kHz']),
                  _choice(s, K10AprsField.power, [s.k10AprsLow, s.k10AprsHigh]),
                  _input(
                    s,
                    K10AprsField.preamble,
                    hint: '30–1000 ms',
                    keyboard: number,
                  ),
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
                    _input(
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
              ),
              const SizedBox(height: 14),
              SettingsSectionCard(
                title: s.messages,
                icon: Icons.sms_outlined,
                color: C.blue,
                children: [
                  _switch(s, K10AprsField.messageId),
                  _switch(s, K10AprsField.autoReply),
                  _input(
                    s,
                    K10AprsField.replyDelay,
                    hint: '0–60 s',
                    keyboard: number,
                  ),
                  _input(s, K10AprsField.replyText),
                ],
              ),
              const SizedBox(height: 14),
              SettingsSectionCard(
                title: s.k10AprsFilter,
                icon: Icons.filter_alt_outlined,
                color: C.orange,
                children: [
                  for (var i = 0; i < types.length; i++)
                    SettingsSwitch(
                      types[i],
                      value:
                          int.parse(_value(K10AprsField.filter)) & (1 << i) !=
                          0,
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
              ),
              _actions(s),
            ],
          ],
        ),
      ),
    );
  }
}
