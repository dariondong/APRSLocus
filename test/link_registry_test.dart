import 'package:aprslocus/domain/device/device_sources.dart';
import 'package:aprslocus/domain/radio/link/link_registry.dart';
import 'package:aprslocus/domain/radio/link/ports/link_event.dart';
import 'package:aprslocus/domain/radio/link/ports/link_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_link_session.dart';

void main() {
  test('注册、状态汇总、事件扇出、批量断开与 dispose', () async {
    final registry = LinkRegistry();
    final tnc = FakeLinkSession(DeviceSources.tnc);
    final aprs = FakeLinkSession(DeviceSources.aprsIs);
    registry.register(tnc);
    registry.register(aprs);

    expect(registry.ids, containsAll([DeviceSources.tnc, DeviceSources.aprsIs]));
    expect(registry.anyLinkUp, isFalse);

    final received = <LinkEvent>[];
    final sub = registry.events.listen(received.add);

    await tnc.connect();
    expect(registry.isUp(DeviceSources.tnc), isTrue);
    expect(registry.anyLinkUp, isTrue);

    tnc.emit(LinkLine('A>B:hi', rf: true, source: DeviceSources.tnc));
    await Future<void>.delayed(Duration.zero);
    expect(received.length, 1);
    expect((received.single as LinkLine).line, 'A>B:hi');

    await registry.disconnectAll(manual: false);
    expect(tnc.lastDisconnectManual, isFalse);
    expect(aprs.lastDisconnectManual, isFalse);
    expect(registry.anyLinkUp, isFalse);
    expect(tnc.state.value, LinkState.disconnected);

    await sub.cancel();
    registry.dispose();
  });
}
