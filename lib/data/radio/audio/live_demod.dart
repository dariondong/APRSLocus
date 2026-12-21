import '../../../model/device/afsk_params.dart';
import 'live_demod_base.dart';
import 'live_demod_stub.dart' if (dart.library.io) 'live_demod_io.dart' as impl;

export 'live_demod_base.dart';

LiveDemodSession? startLiveDemod(
  AfskParams params,
  LiveDemodResultHandler onResult,
  LiveDemodErrorHandler onError,
) =>
    impl.startLiveDemod(params, onResult, onError);
