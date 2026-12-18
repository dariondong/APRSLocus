import '../../data/network/http_send.dart';
import '../../domain/services/tle_fetcher.dart';

const TleFetcher httpTleFetcher = _HttpTleFetcher();

class _HttpTleFetcher implements TleFetcher {
  const _HttpTleFetcher();

  @override
  Future<String> fetchTle(Uri uri, Duration timeout) =>
      httpSend('GET', uri, timeout: timeout);
}
