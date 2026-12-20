import '../../../../model/parsed_position.dart';

abstract interface class StationUpsertPort {
  void upsert(String call, ParsedPos pos, {String? raw, String? toCall});
}
