import 'package:flutter_test/flutter_test.dart';

import '../lib/l10n/app_localizations_en.dart';
import '../lib/l10n/app_localizations_es.dart';
import '../lib/l10n/app_localizations_id.dart';
import '../lib/l10n/app_localizations_ja.dart';
import '../lib/l10n/app_localizations_zh.dart';

void main() {
  test('Shared RF relay labels are available for all six locales', () {
    final labels = [
      AppLocalizationsZh(),
      AppLocalizationsZhTw(),
      AppLocalizationsEn(),
      AppLocalizationsJa(),
      AppLocalizationsEs(),
      AppLocalizationsId(),
    ];
    for (final s in labels) {
      expect(
        [
          s.rfRelayTitle,
          s.rfRelayHint,
          s.rfK10Arm,
          s.rfK10Hint,
          s.k10RfExtensionsHint,
          s.k10RfDigi,
          s.k10RfWideLimit,
          s.k10RfWideHint,
          s.k10RfGate,
          s.k10RfAllowlist,
          s.k10RfAutoAck,
          s.k10RfBeaconFeedback,
          s.k10RfWaitIngress,
          s.k10RfIngress,
          s.k10RfNoIngress,
          s.k10RfWaitAck,
          s.k10RfAck,
          s.k10RfRej,
          s.k10RfNoAck,
          s.k10RfTxAccepted,
          s.k10RfTxUnconfirmed,
        ].every((text) => text.isNotEmpty),
        isTrue,
      );
    }
    expect(labels.map((s) => s.rfRelayTitle).toSet(), hasLength(6));
  });
}
