import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'k10_aprs_cps.dart';
import 'k10_aprs_settings.dart';
import 'k10_aprs_tx.dart';
import 'settings_widgets.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets.dart';

String _rfBlockTextTop(S s, K10RfBlocker b) => switch (b) {
  K10RfBlocker.mode => s.rfBlockMode,
  K10RfBlocker.link => s.rfBlockLink,
  K10RfBlocker.rfConsent => s.rfBlockConsent,
  K10RfBlocker.noSnapshot => s.rfBlockNoSnapshot,
  K10RfBlocker.firmware => s.rfBlockFirmware,
  K10RfBlocker.stale => s.rfBlockStale,
  K10RfBlocker.interval => s.rfBlockInterval,
  K10RfBlocker.call => s.rfBlockCall,
  K10RfBlocker.uncertain => s.rfBlockUncertain,
};

/// K10 主页上的「发射与位置」卡：手动发信标 / 短信、自动发射开关、手机喂位置。
///
/// 这些原来藏在「电台 APRS 设置」子页的最后，要发一次得点进子页再展开。
/// 发射是高频动作，放到设备主页；APRS 设置子页只留电台配置。
class K10TxCard extends StatefulWidget {
  final AppState state;
  const K10TxCard({super.key, required this.state});

  @override
  State<K10TxCard> createState() => _K10TxCardState();
}

class _K10TxCardState extends State<K10TxCard> {
  K10AprsSnapshot? _snapshot;
  String? _loadError;
  bool _busy = false;
  bool _feeding = false;
  Timer? _intervalDebounce;

  AppState get st => widget.state;
  K10AprsCps get _cps => st.k10.aprsSettings;
  bool get _connected => st.k10.connected;

  @override
  void initState() {
    super.initState();
    unawaited(_read());
  }

  @override
  void dispose() {
    _intervalDebounce?.cancel();
    super.dispose();
  }

  Future<void> _read() async {
    if (!_connected) return;
    try {
      final snapshot = await _cps.read();
      if (!mounted) return;
      setState(() {
        _snapshot = snapshot;
        _loadError = null;
      });
    } on K10AprsFailure catch (e) {
      if (!mounted) return;
      setState(() => _loadError = _failureText(S.of(context), e));
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadError = S.of(context).k10AprsCommError);
    }
  }

  bool get _canTransmit {
    final snapshot = _snapshot;
    return _connected &&
        snapshot != null &&
        snapshot.supportsTx &&
        !_busy &&
        !_cps.busy &&
        !_cps.txUncertain &&
        _cps.isCurrent(snapshot);
  }

  String _failureText(S s, K10AprsFailure error) => switch (error) {
    K10AprsFailure.disconnected => s.k10AprsConnect,
    K10AprsFailure.busy => s.k10AprsWorking,
    K10AprsFailure.timeout || K10AprsFailure.transport => s.k10AprsCommError,
    K10AprsFailure.unsupported => s.k10AprsUnsupportedFirmware,
    K10AprsFailure.protected => s.k10AprsProtected,
    K10AprsFailure.empty => s.k10AprsEmpty,
    K10AprsFailure.conflict => s.k10AprsConflict,
    K10AprsFailure.uncertain => s.k10AprsUncertain,
    K10AprsFailure.txRejected => s.k10TxRejected,
    K10AprsFailure.txUncertain => s.k10TxUncertain,
    K10AprsFailure.txCancelled => s.k10TxCancelled,
    K10AprsFailure.txInvalid => s.k10TxInvalid,
  };

  void _show(String text, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(text),
      behavior: SnackBarBehavior.floating,
      backgroundColor: color ?? C.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on K10AprsFailure catch (e) {
      if (mounted) _show(_failureText(S.of(context), e), color: C.red);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// 射频发射授权：交给全局同意书（app.dart 负责显示），同意后继续。
  void _withRfConsent(Future<void> Function() action) {
    void start() => unawaited(action());
    if (!st.ensureRfConsent(start)) return;
    start();
  }

  Future<void> _setAutoBeacon(bool enabled) async {
    if (!enabled) {
      st.k10.stopAutoBeacon();
      setState(() {});
      return;
    }
    final snapshot = _snapshot;
    if (!_canTransmit || snapshot == null) return;
    final s = S.of(context);
    if (st.k10AutoFollow) {
      if (!st.beaconEnabled) {
        _show(s.k10TxFollowNeedsApp, color: C.orange);
        return;
      }
      if (st.usingRf) {
        _show(s.k10TxFollowUseIndependent, color: C.orange);
        return;
      }
    } else if (st.usingRf && st.rfBeaconEnabled) {
      _show(s.k10TxDuplicateRf, color: C.orange);
      return;
    }
    _withRfConsent(() async {
      if (!mounted ||
          !_canTransmit ||
          _snapshot != snapshot ||
          !st.canK10Transmit) {
        return;
      }
      final ok = st.k10.armAutoBeacon(snapshot, DateTime.now());
      if (!mounted) return;
      setState(() {});
      if (!ok) _show(S.of(context).k10TxNativeTimer, color: C.orange);
    });
  }

  Future<void> _sendPacket({(String, String)? message}) async {
    final snapshot = _snapshot;
    if (!_canTransmit || snapshot == null) return;
    final s = S.of(context);
    final lat = st.myLat, lng = st.myLng;
    if (message == null &&
        (!st.myPositionReportable || lat == null || lng == null)) {
      _show(s.k10AprsNoFix, color: C.orange);
      return;
    }
    final K10AprsPacket packet;
    try {
      packet = message != null
          ? K10AprsTx.message(snapshot.config, message.$1, message.$2,
              messageId: Random.secure().nextInt(90000).toString().padLeft(5, '0'))
          : K10AprsTx.beacon(snapshot.config, lat!, lng!,
              ambiguity: st.beaconAmbiguity);
    } on K10AprsInputError {
      _show(s.k10TxInvalid, color: C.orange);
      return;
    } on FormatException {
      _show(s.k10TxInvalid, color: C.orange);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.k10TxTitle),
        content: SelectableText(packet.preview),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(s.txButton),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || !_canTransmit || _snapshot != snapshot) {
      return;
    }
    _withRfConsent(() => _transmit(snapshot, packet, isMessage: message != null));
  }

  Future<void> _transmit(
    K10AprsSnapshot snapshot,
    K10AprsPacket packet, {
    required bool isMessage,
  }) async {
    final s = S.of(context);
    if (!mounted || !_canTransmit || _snapshot != snapshot) return;
    await _run(() async {
      await _cps.transmit(snapshot, packet.bytes,
          allowed: () => mounted && st.canK10Transmit && _snapshot == snapshot);
      if (!mounted) return;
      _show(s.k10TxAccepted, color: C.green);
      st.noteK10Tx(packet.preview, kind: isMessage ? 'message' : 'position');
    });
  }

  /// 手机位置 → 电台（喂位置）：K10 自己的屏幕/菜单里就能看到当前位置。
  Future<void> _feedPosition() async {
    final snapshot = _snapshot;
    final s = S.of(context);
    final lat = st.myLat, lng = st.myLng;
    if (snapshot == null || lat == null || lng == null || !st.myPositionReportable) {
      _show(s.k10AprsNoFix, color: C.orange);
      return;
    }
    setState(() => _feeding = true);
    await _run(() async {
      await _cps.syncPosition(
          snapshot, K10AprsPhoneFix(lat, lng, st.myAlt));
      if (!mounted) return;
      _show(s.k10AprsPositionSynced, color: C.green);
    });
    if (mounted) setState(() => _feeding = false);
  }

  Future<void> _composeMessage() async {
    final s = S.of(context);
    final message = await showDialog<(String, String)>(
      context: context,
      builder: (dialogContext) {
        var recipient = '', text = '';
        return AlertDialog(
          title: Text(s.k10TxMessage),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              decoration: InputDecoration(labelText: s.sendTo),
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [LengthLimitingTextInputFormatter(9)],
              onChanged: (v) => recipient = v,
            ),
            TextField(
              decoration: InputDecoration(labelText: s.message),
              maxLength: 67,
              onChanged: (v) => text = v,
            ),
          ]),
          scrollable: true,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(s.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, (recipient, text)),
              child: Text(s.confirm),
            ),
          ],
        );
      },
    );
    if (mounted && message != null) await _sendPacket(message: message);
  }

  Widget _intervalField(S s) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(s.k10TxInterval, style: ts(12, c: C.slate)),
        const SizedBox(height: 6),
        TextFormField(
          initialValue: '${st.k10AutoIntervalSec}',
          keyboardType: TextInputType.number,
          style: ts(13.5, w: FontWeight.w500),
          onChanged: (text) {
            final n = int.tryParse(text.trim());
            if (n == null) return;
            _intervalDebounce?.cancel();
            _intervalDebounce = Timer(const Duration(milliseconds: 300), () {
              if (!mounted) return;
              st.setK10AutoIntervalSec(n);
              setState(() {});
            });
          },
          decoration: InputDecoration(
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            filled: true,
            fillColor: C.bgSoft,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: C.border),
            ),
          ),
        ),
      ]),
    );
  }

  String _rfBlockText(S s, K10RfBlocker b) => switch (b) {
    K10RfBlocker.mode => s.rfBlockMode,
    K10RfBlocker.link => s.rfBlockLink,
    K10RfBlocker.rfConsent => s.rfBlockConsent,
    K10RfBlocker.noSnapshot => s.rfBlockNoSnapshot,
    K10RfBlocker.firmware => s.rfBlockFirmware,
    K10RfBlocker.stale => s.rfBlockStale,
    K10RfBlocker.interval => s.rfBlockInterval,
    K10RfBlocker.call => s.rfBlockCall,
    K10RfBlocker.uncertain => s.rfBlockUncertain,
  };

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    if (!_connected) {
      return SettingsSectionCard(
        title: s.k10TxTitle,
        icon: Icons.cell_tower_rounded,
        color: C.orange,
        children: [SettingsHint(s.k10AprsConnect)],
      );
    }
    final snapshot = _snapshot;
    final link = st.k10;
    final nativeInterval = snapshot?.config.value(K10AprsField.interval);
    final failure = _cps.txUncertain
        ? K10AprsFailure.txUncertain
        : link.autoBeaconFailure;
    return SettingsSectionCard(
      title: s.k10TxTitle,
      icon: Icons.cell_tower_rounded,
      color: C.orange,
      children: [
        if (_loadError != null)
          SettingsHint(_loadError!, color: C.red)
        else if (snapshot == null)
          SettingsHint(s.k10AprsWorking)
        else ...[
          SettingsHint(s.k10TxHint),
          if (st.k10ScheduledByApp)
            SettingsHint(
              'K10 已作为 App 的位置/消息链路，信标与消息由 App 统一调度；'
              '下面的独立自动发射请保持关闭，否则会重复发同一帧。',
              color: C.orange,
            ),
          if (nativeInterval != '0')
            SettingsHint(s.k10TxNativeTimer, color: C.orange),
          if (failure != null)
            SettingsHint(_failureText(s, failure), color: C.orange),
          SettingsChoice<bool>(
            s.k10TxSchedule,
            value: st.k10AutoFollow,
            options: const [true, false],
            labelOf: (v) =>
                v ? s.k10TxScheduleFollow : s.k10TxScheduleIndependent,
            onChanged: (v) {
              st.setK10AutoFollow(v);
              setState(() {});
            },
          ),
          if (st.k10AutoFollow)
            SettingsHint(s.k10TxFollowHint)
          else ...[
            _intervalField(s),
            SettingsHint(s.k10TxIndependentHint),
          ],
          if (st.usingRf && st.rfBeaconEnabled)
            SettingsHint(s.k10TxDuplicateRf, color: C.orange),
          SettingsSwitch(
            s.k10TxAuto,
            value: link.autoBeaconEnabled,
            enabled: link.autoBeaconEnabled ||
                (_canTransmit && nativeInterval == '0'),
            onChanged: _setAutoBeacon,
            color: C.orange,
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          child: Column(children: [
            SettingsActionButton(
              label: s.sendBeacon,
              icon: Icons.my_location_rounded,
              onPressed: _canTransmit ? _sendPacket : null,
            ),
            const SizedBox(height: 8),
            SettingsActionButton(
              label: s.message,
              icon: Icons.sms_outlined,
              kind: SettingsActionKind.secondary,
              onPressed: _canTransmit ? _composeMessage : null,
            ),
            const SizedBox(height: 8),
            SettingsActionButton(
              label: s.k10AprsSyncPosition,
              icon: Icons.place_rounded,
              kind: SettingsActionKind.secondary,
              onPressed: _canTransmit && !_feeding ? _feedPosition : null,
            ),
          ]),
        ),
      ],
    );
  }
}

/// K10 互联模式卡：电台主导（推荐）/ App 主导（实验）。
class K10InteropCard extends StatefulWidget {
  final AppState state;
  const K10InteropCard({super.key, required this.state});

  @override
  State<K10InteropCard> createState() => _K10InteropCardState();
}

class _K10InteropCardState extends State<K10InteropCard> {
  AppState get st => widget.state;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final snapshot = st.k10.aprsSettings.lastSnapshot;
    final interval = snapshot?.config.value(K10AprsField.interval);
    return SettingsSectionCard(
      title: s.k10InteropTitle,
      icon: Icons.sync_alt_rounded,
      color: C.blue,
      children: [
        SettingsChoice<String>(
          s.k10InteropMode,
          value: st.k10Mode,
          options: const ['radio', 'app'],
          labelOf: (v) => v == 'app' ? s.k10ModeApp : s.k10ModeRadio,
          onChanged: (v) {
            st.setK10Mode(v);
            setState(() {});
          },
        ),
        if (st.k10Mode == 'radio') ...[
          SettingsSwitch(
            s.k10AutoFeed,
            value: st.k10AutoFeed,
            onChanged: st.setK10AutoFeed,
            color: C.blue,
          ),
          SettingsHint(s.k10AutoFeedHint),
          if (interval != null)
            SettingsRow2(s.k10AprsInterval, '$interval s'),
        ] else ...[
          SettingsHint(s.k10AppModeHint),
          SettingsHint(s.rfK10Hint),
          SettingsSwitch(s.rfK10Arm, value: st.k10ForwardArmed,
              enabled: st.k10ForwardArmed ||
                  (st.k10.connected && st.k10Mode == 'app'),
              onChanged: st.armK10Forwarding, color: C.blue),
          if (st.k10Mode == 'app')
            Builder(builder: (context) {
              final pre = int.tryParse(st.k10.aprsSettings.lastSnapshot?.config
                          .value(K10AprsField.preamble) ??
                      '') ??
                  0;
              return SettingsHint(
                pre > 0 && pre < 300
                    ? '电台前导只有 $pre ms，射频可能解不出来；到「电台 APRS 设置」调到 300 ms 以上。'
                    : '原生消息的自动回复、消息编号与回复文本在「电台 APRS 设置 → 消息」里配置。',
                color: C.slate,
              );
            }),
          if (!st.k10ForwardArmed && st.k10RfBlockers.isNotEmpty)
            SettingsHint(
              st.k10RfBlockers.map((b) => _rfBlockTextTop(s, b)).join(' · '),
              color: C.orange,
            ),
        ],
      ],
    );
  }
}
