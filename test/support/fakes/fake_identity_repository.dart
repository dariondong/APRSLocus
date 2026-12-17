import 'package:aprslocus/domain/repositories/identity_repository.dart';

class FakeIdentityRepository implements IdentityRepository {
  FakeIdentityRepository({
    this.myCall = 'BG7LZG-9',
    this.myFullCall = 'BG7LZG-9',
    this.myComment = 'test',
    this.beaconSymbolNow = '>',
    this.mySymbol = '>',
    this.mySsid = '',
  });

  final List<({String call, String ssid})> callsigns = [];
  final List<String> symbols = [];

  @override
  String myCall;

  @override
  String myFullCall;

  @override
  String myComment;

  @override
  String beaconSymbolNow;

  @override
  String mySymbol;

  @override
  String mySsid;

  @override
  void applyCallsign(String call, String ssid) {
    callsigns.add((call: call, ssid: ssid));
    myCall = call;
    mySsid = ssid;
  }

  @override
  void applySymbol(String symbol) {
    symbols.add(symbol);
    mySymbol = symbol;
  }
}
