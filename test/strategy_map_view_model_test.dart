import 'package:aprslocus/model/chat_group.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/model/strategy_map.dart';
import 'package:aprslocus/ui/scenes/map/strategy_map_view_model.dart';
import 'package:aprslocus/utils/coord_format.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_identity_repository.dart';
import 'support/fakes/fake_location_picker_repository.dart';
import 'support/fakes/fake_location_repository.dart';
import 'support/fakes/fake_station_detail_repository.dart';
import 'support/fakes/fake_strategy_repository.dart';
import 'support/fakes/fake_track_group_repository.dart';
import 'support/fakes/fake_ui_intent_repository.dart';

Station _station(String call, {double lat = 39.9, double lng = 116.4}) =>
    Station(
      call: call,
      symbol: '>',
      lat: lat,
      lng: lng,
      lastHeard: DateTime(2026, 1, 1),
    );

class _Harness {
  _Harness({void Function(_Harness h)? setup}) {
    setup?.call(this);
    vm = StrategyMapViewModel(
      strategy: strategy,
      map: map,
      identity: identity,
      location: location,
      stationDetail: stationDetail,
      groups: groups,
      intent: intent,
      groupCall: 'bg7lzg-g1',
    );
    vm.addListener(() => notifications++);
  }

  final FakeStrategyRepository strategy = FakeStrategyRepository();
  final FakeLocationPickerRepository map = FakeLocationPickerRepository();
  final FakeIdentityRepository identity = FakeIdentityRepository();
  final FakeLocationRepository location = FakeLocationRepository();
  final FakeStationDetailRepository stationDetail =
      FakeStationDetailRepository();
  final FakeTrackGroupRepository groups = FakeTrackGroupRepository();
  final FakeUiIntentRepository intent = FakeUiIntentRepository();
  late final StrategyMapViewModel vm;
  int notifications = 0;
  bool _vmDisposed = false;
  bool _disposed = false;

  void disposeVm() {
    if (_vmDisposed) return;
    _vmDisposed = true;
    vm.dispose();
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    disposeVm();
    strategy.dispose();
    map.dispose();
    location.dispose();
    stationDetail.dispose();
    groups.dispose();
  }
}

void main() {
  test('initial sync snapshots items, teammates, position and map settings', () {
    final group = ChatGroup(
      id: 'g1',
      name: 'Group',
      groupCall: 'BG7LZG-G1',
      owner: 'BG7LZG-9',
    );
    final item = const StrategyItem(
      id: 'YW1',
      kind: StrategyKind.point,
      owner: 'BG7LZG-9',
      groupCall: 'BG7LZG-G1',
      updatedAt: 10,
      lat: 39.9,
      lng: 116.4,
      label: 'P1',
    );
    final mate = _station('BA3RZL');
    final h = _Harness(setup: (h) {
      h.strategy
        ..itemsByGroup['BG7LZG-G1'] = [item]
        ..teammates = [mate]
        ..ackPending['BG7LZG-G1'] = 2;
      h.groups.chatGroups = [group];
      h.map
        ..mapType = 'gaode_sat'
        ..coordDatum = 'gcj'
        ..coordFmt = CoordFormat.dm
        ..tileCacheOn = false
        ..offlineOnly = true;
      h.location
        ..myHasFix = true
        ..myLat = 39.9
        ..myLng = 116.4
        ..myCourse = 30;
    });
    final st = h.vm.state;
    expect(st.items, [item]);
    expect(st.teammates, [mate]);
    expect(st.ackPending, 2);
    expect(st.myCall, 'BG7LZG-9');
    expect(st.myHasFix, isTrue);
    expect(st.myLat, 39.9);
    expect(st.myLng, 116.4);
    expect(st.myCourse, 30);
    expect(st.mapType, 'gaode_sat');
    expect(st.coordDatum, 'gcj');
    expect(st.coordFmt, CoordFormat.dm);
    expect(st.tileCacheOn, isFalse);
    expect(st.offlineOnly, isTrue);
    h.dispose();
  });

  test('repository notification updates state once and dedupes equal syncs', () {
    final h = _Harness();
    h.notifications = 0;
    h.strategy.ackPending['BG7LZG-G1'] = 3;
    h.strategy.publish();
    expect(h.notifications, 1);
    expect(h.vm.state.ackPending, 3);
    h.strategy.publish();
    expect(h.notifications, 1);
    h.map.coordFmt = CoordFormat.dms;
    h.map.publish();
    expect(h.notifications, 2);
    expect(h.vm.state.coordFmt, CoordFormat.dms);
    h.dispose();
  });

  test('teammates follow matching group and station updates', () {
    final group = ChatGroup(
      id: 'g1',
      name: 'Group',
      groupCall: 'BG7LZG-G1',
      owner: 'BG7LZG-9',
    );
    final h = _Harness();
    h.strategy.teammates = [_station('BA3RZL')];
    h.groups.chatGroups = [group];
    h.groups.publish();
    expect(h.vm.state.teammates.map((s) => s.call).toList(), ['BA3RZL']);
    h.strategy.teammates = [_station('BA3RZL', lat: 40.1)];
    h.strategy.publish();
    expect(h.vm.state.teammates.single.lat, 40.1);
    h.groups.chatGroups = [];
    h.groups.publish();
    expect(h.vm.state.teammates, isEmpty);
    h.dispose();
  });

  test('strategy commands delegate with normalized group call', () {
    final h = _Harness();
    h.vm.requestSnapshot();
    expect(h.strategy.requestSnapshotCalls, 1);
    expect(h.strategy.lastSnapshotGroup, 'BG7LZG-G1');

    final ok = h.vm.putStrategy(
      StrategyKind.circle,
      lat: 39.9,
      lng: 116.4,
      radiusM: 500,
      label: 'zone',
      colorIndex: 2,
    );
    expect(ok, isTrue);
    expect(h.strategy.putCalls, 1);
    expect(h.strategy.lastGroupCall, 'BG7LZG-G1');
    expect(h.strategy.lastKind, StrategyKind.circle);
    expect(h.strategy.lastLat, 39.9);
    expect(h.strategy.lastLng, 116.4);
    expect(h.strategy.lastRadiusM, 500);
    expect(h.strategy.lastLabel, 'zone');
    expect(h.strategy.lastColorIndex, 2);

    h.strategy.putResult = false;
    expect(
      h.vm.putStrategy(StrategyKind.point, lat: 1, lng: 2),
      isFalse,
    );

    h.vm.deleteStrategy('YW1');
    expect(h.strategy.deleteCalls, 1);
    expect(h.strategy.lastDeleteGroup, 'BG7LZG-G1');
    expect(h.strategy.lastDeleteId, 'YW1');

    h.vm.clearStrategy();
    expect(h.strategy.clearCalls, 1);

    h.strategy.retryResult = 3;
    expect(h.vm.retryStrategy(all: true), 3);
    expect(h.strategy.retryCalls, 1);
    expect(h.strategy.lastRetryGroup, 'BG7LZG-G1');
    expect(h.strategy.lastRetryAll, isTrue);
    h.dispose();
  });

  test('focusOnMap and myStation delegate to intent and station detail', () {
    final h = _Harness();
    final target = _station('BA3RZL');
    final me = _station('BG7LZG-9');
    h.stationDetail.myStation = me;
    h.vm.focusOnMap(target);
    expect(h.intent.focused, [target]);
    expect(h.vm.myStation, same(me));
    h.dispose();
  });

  test('dispose removes listeners and ignores later updates', () {
    final h = _Harness();
    h.notifications = 0;
    h.disposeVm();
    h.strategy.ackPending['BG7LZG-G1'] = 9;
    h.strategy.publish();
    h.map.mapType = 'osm';
    h.map.publish();
    expect(h.vm.state.ackPending, 0);
    expect(h.vm.state.mapType, 'gaode');
    expect(h.notifications, 0);
    h.dispose();
  });
}
