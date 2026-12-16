import '../../model/acn.dart';

abstract class AcnPort {
  Future<List<AcnStation>> fetchAcnStations({
    required String account,
    required String password,
  });

  String get acnServer;

  String get acnAccount;

  String get acnPassword;

  String acnErrorText(Object error);

  void noteAcnServerLine(String line);

  void bumpAcnRx();

  void resetAcnRx();
}
