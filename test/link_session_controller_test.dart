import 'package:aprslocus/domain/radio/link/services/link_session_controller.dart';
import 'package:aprslocus/domain/radio/tnc/conn_phase.dart';
import 'package:aprslocus/l10n/app_localizations_zh.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ConnPhase 状态设置、plannedLinkChange 与 reset', () {
    var notifies = 0;
    bool? armed;
    final c = LinkSessionController(
      getL10n: () => AppLocalizationsZh(),
      onNotify: () => notifies++,
      onSetBeaconArmed: (v) => armed = v,
    );
    expect(c.connPhase, ConnPhase.idle);
    expect(c.userDisconnected, isFalse);

    c.setConnStatus(ConnPhase.online, arg: 'BG7LZQ', seconds: 5);
    expect(c.connPhase, ConnPhase.online);
    expect(c.connArg, 'BG7LZQ');
    expect(c.connSeconds, 5);
    expect(c.connInfo, contains('BG7LZQ'));

    c.plannedLinkChange(disconnecting: true);
    expect(c.userDisconnected, isTrue);
    expect(armed, isFalse);
    expect(notifies, 1);

    c.reset();
    expect(c.connPhase, ConnPhase.idle);
    expect(c.connArg, isEmpty);
    expect(c.connSeconds, 0);
    expect(c.userDisconnected, isFalse);
  });
}
