import '../../data/network/aprsnetcn_client.dart';
import '../../domain/services/acn_port.dart';
import '../../model/acn.dart';

class AcnPortAdapter implements AcnPort {
  AcnPortAdapter({
    required this.client,
    required this.server,
    required this.account,
    required this.password,
    required this.acnError,
    required this.onServerLine,
    required this.onBumpRx,
    required this.onResetRx,
  });

  final AcnClient Function() client;
  final String Function() server;
  final String Function() account;
  final String Function() password;
  final String Function(Object error) acnError;
  final void Function(String line) onServerLine;
  final void Function() onBumpRx;
  final void Function() onResetRx;

  @override
  Future<List<AcnStation>> fetchAcnStations({
    required String account,
    required String password,
  }) => client().stations(account: account, password: password);

  @override
  String get acnServer => server();

  @override
  String get acnAccount => account();

  @override
  String get acnPassword => password();

  @override
  String acnErrorText(Object error) => acnError(error);

  @override
  void noteAcnServerLine(String line) => onServerLine(line);

  @override
  void bumpAcnRx() => onBumpRx();

  @override
  void resetAcnRx() => onResetRx();
}
