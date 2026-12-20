import 'dart:async';
import 'dart:typed_data';

import '../../../model/device/k10_aprs_config.dart';
import '../../../model/device/k10_history.dart';
import 'k10_aprs_types.dart';

abstract class K10AprsCpsContract {
  bool get busy;

  K10AprsSnapshot? get lastSnapshot;

  bool get txUncertain;

  void Function()? get onSnapshotInvalidated;
  set onSnapshotInvalidated(void Function()? value);

  int get pendingTxCount;

  bool get transmitting;

  int get txAcceptedCount;

  int get pendingAckCount;

  bool get scheduledTxBusy;

  void noteRfReceived();

  Future<void> scheduleTransmit(
    K10AprsSnapshot snapshot,
    List<int> frame, {
    required bool Function() allowed,
    required K10TxPriority priority,
    Duration lifetime = const Duration(seconds: 65),
    String? key,
  });

  void cancelScheduled();

  bool isCurrent(K10AprsSnapshot snapshot);

  void linkClosed();

  void writeFailed();

  void acceptWriteAck(int size);

  void acceptReply(Uint8List body);

  Future<K10AprsSnapshot> read();

  Future<K10AprsSnapshot> save(
    K10AprsSnapshot snapshot,
    Map<K10AprsField, String> changes,
  );

  Future<void> rebootAfterSave(K10AprsSnapshot snapshot);

  Future<void> syncPosition(K10AprsSnapshot snapshot, K10AprsPhoneFix fix);

  Future<void> readHistory(
    Iterable<K10HistoryRing> rings, {
    required void Function(K10HistoryEntry) onEntry,
    DateTime? since,
    DateTime? through,
  });

  Future<K10AprsChannel> readUsbChannel(K10AprsSnapshot snapshot, int number);

  Future<bool> saveUsbChannel(
    K10AprsSnapshot snapshot,
    K10AprsChannel channel, {
    required bool receive,
    required int ptt,
    required int preset,
  });

  Future<void> transmit(
    K10AprsSnapshot snapshot,
    List<int> frame, {
    required bool Function() allowed,
  });
}
