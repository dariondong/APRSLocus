import '../../../domain/radio/audio/audio_base.dart';
export '../../../domain/radio/audio/audio_base.dart';
import 'audio_stub.dart'
    if (dart.library.io) 'audio_io.dart'
    if (dart.library.html) 'audio_web.dart' as impl;

AudioTransport createAudioTransport(
        {AudioBackend backend = AudioBackend.auto}) =>
    impl.createAudioTransport(backend: backend);
