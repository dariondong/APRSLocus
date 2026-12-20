import '../../../domain/repositories/hr_alarm_repository.dart';
import '../../../model/station.dart';
import '../../view_models/view_model.dart';

class HrAlarmState {
  final int hrAlarmSeq;
  final int crashAlarmSeq;
  final int? hrAlarm;
  final int hrAlarmLow;
  final int hrAlarmHigh;
  final String? crashAlarm;
  final String crashAlarmKind;
  final String emergencyTel;
  final int? myHr;
  final bool myPositionReportable;
  final double? myLat;
  final double? myLng;

  const HrAlarmState({
    this.hrAlarmSeq = 0,
    this.crashAlarmSeq = 0,
    this.hrAlarm,
    this.hrAlarmLow = 40,
    this.hrAlarmHigh = 150,
    this.crashAlarm,
    this.crashAlarmKind = 'crash',
    this.emergencyTel = '120',
    this.myHr,
    this.myPositionReportable = false,
    this.myLat,
    this.myLng,
  });

  bool get isFall => crashAlarmKind == 'fall';

  String get nearbySosText {
    final pos = myPositionReportable && myLat != null && myLng != null
        ? '${myLat!.toStringAsFixed(4)},${myLng!.toStringAsFixed(4)}'
        : '--';
    final hr = myHr ?? 0;
    return crashAlarm != null
        ? 'SOS CRASH HR=$hr $pos'
        : 'SOS HR=${hrAlarm ?? hr} $pos';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HrAlarmState &&
          other.hrAlarmSeq == hrAlarmSeq &&
          other.crashAlarmSeq == crashAlarmSeq &&
          other.hrAlarm == hrAlarm &&
          other.hrAlarmLow == hrAlarmLow &&
          other.hrAlarmHigh == hrAlarmHigh &&
          other.crashAlarm == crashAlarm &&
          other.crashAlarmKind == crashAlarmKind &&
          other.emergencyTel == emergencyTel &&
          other.myHr == myHr &&
          other.myPositionReportable == myPositionReportable &&
          other.myLat == myLat &&
          other.myLng == myLng;

  @override
  int get hashCode => Object.hash(
        hrAlarmSeq,
        crashAlarmSeq,
        hrAlarm,
        hrAlarmLow,
        hrAlarmHigh,
        crashAlarm,
        crashAlarmKind,
        emergencyTel,
        myHr,
        myPositionReportable,
        myLat,
        myLng,
      );
}

class HrAlarmViewModel extends ViewModel<HrAlarmState> {
  HrAlarmViewModel({required HrAlarmRepository repo}) : this._(repo);

  HrAlarmViewModel._(this._repo) : super(const HrAlarmState()) {
    _repo.addListener(_sync);
    _sync();
  }

  final HrAlarmRepository _repo;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = HrAlarmState(
      hrAlarmSeq: _repo.hrAlarmSeq,
      crashAlarmSeq: _repo.crashAlarmSeq,
      hrAlarm: _repo.hrAlarm,
      hrAlarmLow: _repo.hrAlarmLow,
      hrAlarmHigh: _repo.hrAlarmHigh,
      crashAlarm: _repo.crashAlarm,
      crashAlarmKind: _repo.crashAlarmKind,
      emergencyTel: _repo.emergencyTel,
      myHr: _repo.myHr,
      myPositionReportable: _repo.myPositionReportable,
      myLat: _repo.myLat,
      myLng: _repo.myLng,
    );
    if (next == state) return;
    state = next;
  }

  List<Station> nearbyStations(double radiusKm, {int limit = 5}) =>
      List<Station>.unmodifiable(_repo.nearbyStations(radiusKm, limit: limit));

  void clearHrAlarm() {
    _repo.clearHrAlarm();
    _sync();
  }

  void clearCrashAlarm() {
    _repo.clearCrashAlarm();
    _sync();
  }

  void clearAllAlarms() {
    _repo.clearHrAlarm();
    _repo.clearCrashAlarm();
    _sync();
  }

  int sendNearby(List<Station> targets) {
    final text = state.nearbySosText;
    var sent = 0;
    for (final t in targets) {
      try {
        _repo.sendMessage(t.call, text);
        sent++;
      } catch (_) {
        continue;
      }
    }
    _repo.clearHrAlarm();
    _repo.clearCrashAlarm();
    _sync();
    return sent;
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    super.dispose();
  }
}
