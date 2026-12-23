import '../../domain/beacon/beacon_phase.dart';
import '../../domain/repositories/beacon_repository.dart';
import '../../domain/repositories/power_save_repository.dart';
import '../../domain/result.dart';
import '../view_models/command.dart';
import '../view_models/view_model.dart';

class ReportActionsState {
  final bool beaconEnabled;
  final bool connected;
  final bool beaconArmed;
  final bool myPositionReportable;
  final String myGrid;
  final String beaconAttachedDetail;
  final bool toggling;

  const ReportActionsState({
    this.beaconEnabled = false,
    this.connected = false,
    this.beaconArmed = false,
    this.myPositionReportable = false,
    this.myGrid = '--',
    this.beaconAttachedDetail = '',
    this.toggling = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportActionsState &&
          other.beaconEnabled == beaconEnabled &&
          other.connected == connected &&
          other.beaconArmed == beaconArmed &&
          other.myPositionReportable == myPositionReportable &&
          other.myGrid == myGrid &&
          other.beaconAttachedDetail == beaconAttachedDetail &&
          other.toggling == toggling;

  @override
  int get hashCode => Object.hash(
        beaconEnabled,
        connected,
        beaconArmed,
        myPositionReportable,
        myGrid,
        beaconAttachedDetail,
        toggling,
      );
}

class ReportActionsViewModel extends ViewModel<ReportActionsState> {
  ReportActionsViewModel({required BeaconRepository beacon}) : this._(beacon);

  ReportActionsViewModel._(this._beacon) : super(const ReportActionsState()) {
    toggleAutoReportCommand = Command0<AutoReportResult>(_toggleAutoReport);
    _beacon.addListener(_sync);
    toggleAutoReportCommand.addListener(_sync);
    _sync();
  }

  final BeaconRepository _beacon;
  late final Command0<AutoReportResult> toggleAutoReportCommand;
  bool _disposed = false;

  bool get beaconEnabled => state.beaconEnabled;
  bool get connected => state.connected;
  bool get beaconArmed => state.beaconArmed;
  bool get myPositionReportable => state.myPositionReportable;
  String get myGrid => state.myGrid;
  String get beaconAttachedDetail => state.beaconAttachedDetail;

  Future<AutoReportResult?> toggleAutoReport() async {
    await toggleAutoReportCommand.execute();
    final res = toggleAutoReportCommand.result;
    return switch (res) {
      Ok<AutoReportResult>(:final value) => value,
      _ => null,
    };
  }

  BeaconSendResult sendBeacon() => _beacon.sendBeacon();

  void beginReporting() {
    _beacon.beginReporting();
    _sync();
  }

  Future<Result<AutoReportResult>> _toggleAutoReport() async {
    final result = await _beacon.toggleAutoReport();
    if (_disposed) return Ok<AutoReportResult>(result);
    _sync();
    return Ok<AutoReportResult>(result);
  }

  void _sync() {
    if (_disposed) return;
    final next = ReportActionsState(
      beaconEnabled: _beacon.beaconEnabled,
      connected: _beacon.connected,
      beaconArmed: _beacon.beaconArmed,
      myPositionReportable: _beacon.myPositionReportable,
      myGrid: _beacon.myGrid,
      beaconAttachedDetail: _beacon.beaconAttachedDetail,
      toggling: toggleAutoReportCommand.running,
    );
    if (next == state) return;
    state = next;
  }

  @override
  void dispose() {
    _disposed = true;
    _beacon.removeListener(_sync);
    toggleAutoReportCommand.removeListener(_sync);
    toggleAutoReportCommand.dispose();
    super.dispose();
  }
}

class PowerSaveState {
  final bool powerSave;
  final bool powerSaveNotice;

  const PowerSaveState({
    this.powerSave = false,
    this.powerSaveNotice = false,
  });

  bool get showHint => powerSave && powerSaveNotice;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PowerSaveState &&
          other.powerSave == powerSave &&
          other.powerSaveNotice == powerSaveNotice;

  @override
  int get hashCode => Object.hash(powerSave, powerSaveNotice);
}

class PowerSaveViewModel extends ViewModel<PowerSaveState> {
  PowerSaveViewModel({required PowerSaveRepository powerSave})
      : this._(powerSave);

  PowerSaveViewModel._(this._powerSave) : super(const PowerSaveState()) {
    _powerSave.addListener(_sync);
    _sync();
  }

  final PowerSaveRepository _powerSave;
  bool _disposed = false;

  void setPowerSaveNotice(bool v) {
    _powerSave.setPowerSaveNotice(v);
    _sync();
  }

  void setPowerSave(bool v) {
    _powerSave.setPowerSave(v);
    _sync();
  }

  void _sync() {
    if (_disposed) return;
    final next = PowerSaveState(
      powerSave: _powerSave.powerSave,
      powerSaveNotice: _powerSave.powerSaveNotice,
    );
    if (next == state) return;
    state = next;
  }

  @override
  void dispose() {
    _disposed = true;
    _powerSave.removeListener(_sync);
    super.dispose();
  }
}
