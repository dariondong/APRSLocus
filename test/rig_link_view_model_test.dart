import 'dart:async';

import 'package:aprslocus/domain/radio/rig/rig_daemon_base.dart';
import 'package:aprslocus/ui/scenes/devices/rig_link_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_rig_repository.dart';

class _Harness {
  _Harness({void Function(_Harness h)? setup}) {
    setup?.call(this);
    vm = RigLinkViewModel(rig: rig);
    vm.addListener(() => notifications++);
  }

  final FakeRigRepository rig = FakeRigRepository();
  late final RigLinkViewModel vm;
  int notifications = 0;
  bool _disposed = false;

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    vm.dispose();
    rig.dispose();
  }
}

void main() {
  test('initial sync snapshots rig repository and daemon state', () {
    final h = _Harness(setup: (h) {
      h.rig
        ..rigOn = true
        ..rigHost = '192.168.1.50'
        ..rigPort = 4532
        ..rigConnected = true
        ..rigBusy = true
        ..rigError = 'boom'
        ..rigInfo = 'IC-705'
        ..rigFreqHz = 144640000
        ..rigMode = 'FM'
        ..rigTxFreqHz = 433500000
        ..rigTxMode = 'FM'
        ..rigKeyTx = false
        ..rigLocalOn = true
        ..rigLocalDevice = 'COM3'
        ..rigLocalModel = 3085
        ..rigLocalBaud = 38400
        ..rigLocalPort = 4533
        ..rigLocalPttType = 'RTS'
        ..rigReuseExisting = false
        ..rigDaemonBusy = true
        ..rigDaemonError = RigDaemonError.portBusy
        ..rigAddr = '127.0.0.1:4533';
      h.rig.daemon
        ..supported = true
        ..running = true
        ..reused = true
        ..exe = '/usr/bin/rigctld'
        ..log = 'line one\n\nline two\n';
    });
    addTearDown(h.dispose);

    final st = h.vm.state;
    expect(st.rigOn, isTrue);
    expect(st.rigHost, '192.168.1.50');
    expect(st.rigPort, 4532);
    expect(st.rigConnected, isTrue);
    expect(st.rigBusy, isTrue);
    expect(st.rigError, 'boom');
    expect(st.rigInfo, 'IC-705');
    expect(st.rigFreqHz, 144640000);
    expect(st.rigMode, 'FM');
    expect(st.rigTxFreqHz, 433500000);
    expect(st.rigTxMode, 'FM');
    expect(st.rigKeyTx, isFalse);
    expect(st.rigLocalOn, isTrue);
    expect(st.rigLocalDevice, 'COM3');
    expect(st.rigLocalModel, 3085);
    expect(st.rigLocalBaud, 38400);
    expect(st.rigLocalPort, 4533);
    expect(st.rigLocalPttType, 'RTS');
    expect(st.rigReuseExisting, isFalse);
    expect(st.rigDaemonBusy, isTrue);
    expect(st.rigDaemonError, RigDaemonError.portBusy);
    expect(st.rigAddr, '127.0.0.1:4533');
    expect(st.daemonSupported, isTrue);
    expect(st.daemonRunning, isTrue);
    expect(st.daemonReused, isTrue);
    expect(st.daemonExe, '/usr/bin/rigctld');
    expect(st.rigFreqText, '144.640 MHz');
    expect(st.daemonLogLineCount, 2);
  });

  test('notifies once on repository change and skips unchanged snapshots', () {
    final h = _Harness();
    addTearDown(h.dispose);

    expect(h.vm.state.rigFreqText, '—');
    expect(h.vm.state.daemonLogLineCount, 0);
    expect(h.notifications, 0);

    h.rig
      ..rigHost = 'radio.local'
      ..publish();
    expect(h.notifications, 1);
    expect(h.vm.state.rigHost, 'radio.local');

    h.rig.publish();
    expect(h.notifications, 1);

    h.rig.daemon.log = 'started\nconnected\n';
    h.rig.publish();
    expect(h.notifications, 2);
    expect(h.vm.state.daemonLogLineCount, 2);

    h.rig
      ..rigDaemonError = RigDaemonError.noBinary
      ..publish();
    expect(h.notifications, 3);
    expect(h.vm.state.rigDaemonError, RigDaemonError.noBinary);
  });

  test('delegates sync setters and async rig commands to repository', () async {
    final h = _Harness();
    addTearDown(h.dispose);

    h.vm.setRigHost(' host ');
    h.vm.setRigPort(4532);
    h.vm.setRigLocalModel(3085);
    h.vm.setRigLocalDevice('COM3');
    h.vm.setRigLocalBaud(38400);
    h.vm.setRigLocalPttType('RTS');
    h.vm.setRigLocalPort(4533);
    h.vm.setRigKeyTx(false);
    h.vm.setRigTxFreq(433500000);
    h.vm.setRigTxMode('FM');

    expect(h.rig.calls, [
      'setRigHost',
      'setRigPort',
      'setRigLocalModel',
      'setRigLocalDevice',
      'setRigLocalBaud',
      'setRigLocalPttType',
      'setRigLocalPort',
      'setRigKeyTx',
      'setRigTxFreq',
      'setRigTxMode',
    ]);
    expect(h.vm.state.rigHost, 'host');
    expect(h.vm.state.rigPort, 4532);
    expect(h.vm.state.rigLocalModel, 3085);
    expect(h.vm.state.rigTxMode, 'FM');

    await h.vm.setRigLocalOn(true);
    await h.vm.setRigReuseExisting(false);
    await h.vm.setRigOn(true);
    await h.vm.reconnectRig();
    expect(await h.vm.startRigDaemon(connect: false), isTrue);
    await h.vm.stopRigDaemon();
    await h.vm.rigSetFreq(144640000);
    await h.vm.rigSetMode('USB');
    await h.vm.rigSetPtt(true);

    expect(h.rig.calls.skip(10).toList(), [
      'setRigLocalOn',
      'setRigReuseExisting',
      'setRigOn',
      'reconnectRig',
      'startRigDaemon',
      'stopRigDaemon',
      'rigSetFreq',
      'rigSetMode',
      'rigSetPtt:true',
    ]);
    expect(h.vm.state.rigLocalOn, isTrue);
    expect(h.vm.state.rigReuseExisting, isFalse);
    expect(h.vm.state.rigOn, isTrue);
    expect(h.vm.state.rigFreqHz, 144640000);
    expect(h.vm.state.rigMode, 'USB');

    h.rig.daemon
      ..models = const [RigModel(3085, 'IC-705')]
      ..ports = const ['COM3'];
    expect((await h.vm.listModels()).single.id, 3085);
    expect(await h.vm.listPorts(), ['COM3']);
  });

  test('restartRigDaemon stops and starts once while reentrant calls return',
      () async {
    final h = _Harness();
    addTearDown(h.dispose);
    h.rig.stopGate = Completer<void>();

    final first = h.vm.restartRigDaemon();
    final second = h.vm.restartRigDaemon();
    await h.vm.restartRigDaemon();

    expect(h.rig.calls.where((c) => c == 'stopRigDaemon').length, 1);
    expect(h.rig.calls.where((c) => c == 'startRigDaemon').length, 0);

    h.rig.stopGate!.complete();
    await first;
    await second;

    expect(h.rig.calls, ['stopRigDaemon', 'startRigDaemon']);
  });

  test('locateDaemon refreshes state and skips updates after dispose', () async {
    final h = _Harness();
    h.rig.daemon
      ..exe = '/opt/rigctld'
      ..locateGate = Completer<void>();
    final pending = h.vm.locateDaemon();
    h.vm.dispose();
    h.rig.daemon.locateGate!.complete();
    await pending;
    expect(h.vm.state.daemonExe, '');

    final before = h.vm.state;
    h.rig
      ..rigHost = 'after-dispose'
      ..publish();
    expect(h.vm.state, same(before));
    h.rig.dispose();
  });

  test('pending restart does not start daemon after dispose', () async {
    final h = _Harness();
    h.rig.stopGate = Completer<void>();
    final pending = h.vm.restartRigDaemon();
    h.vm.dispose();
    h.rig.stopGate!.complete();
    await pending;
    expect(h.rig.calls, ['stopRigDaemon']);
    h.rig.dispose();
  });
}
