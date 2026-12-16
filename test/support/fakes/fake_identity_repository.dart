import 'package:aprslocus/domain/repositories/identity_repository.dart';

class FakeIdentityRepository implements IdentityRepository {
  FakeIdentityRepository({
    this.myCall = 'BG7LZG-9',
    this.myFullCall = 'BG7LZG-9',
    this.myComment = 'test',
    this.beaconSymbolNow = '>',
  });

  @override
  String myCall;

  @override
  String myFullCall;

  @override
  String myComment;

  @override
  String beaconSymbolNow;
}
