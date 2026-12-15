import '../../../domain/radio/icom/icom_lan_base.dart';
import '../../../domain/radio/icom/icom_lan_settings.dart';
export '../../../domain/radio/icom/icom_lan_base.dart';
export '../../../domain/radio/icom/icom_lan_settings.dart';
import 'icom_lan_stub.dart' if (dart.library.io) 'icom_lan_io.dart' as impl;

IcomLanLink createIcomLanLink({required IcomLanConfig config}) =>
    impl.createIcomLanLink(config: config);
