import '../../../../model/acn.dart';

abstract interface class AcnStationSyncPort {
  Future<AcnSyncResult> syncAcnStations();

  bool get isAcnSyncing;

  AcnSyncResult? get acnLast;
}
