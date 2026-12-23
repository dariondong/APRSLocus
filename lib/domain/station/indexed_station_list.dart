import 'dart:collection';

import '../../model/station.dart';

class IndexedStationList extends ListBase<Station> {
  final List<Station> _items = <Station>[];
  final Map<String, int> _indexByCall = <String, int>{};

  int indexOfCall(String call) => _indexByCall[call] ?? -1;

  @override
  int get length => _items.length;

  @override
  set length(int newLength) {
    _items.length = newLength;
    _rebuildIndex();
  }

  @override
  Station operator [](int index) => _items[index];

  @override
  void operator []=(int index, Station value) {
    final prev = _items[index];
    _items[index] = value;
    if (prev.call == value.call) return;
    if (_indexByCall[prev.call] == index) {
      _indexByCall.remove(prev.call);
      for (var i = index + 1; i < _items.length; i++) {
        if (_items[i].call == prev.call) {
          _indexByCall[prev.call] = i;
          break;
        }
      }
    }
    final existing = _indexByCall[value.call];
    if (existing == null || index < existing) {
      _indexByCall[value.call] = index;
    }
  }

  @override
  void add(Station element) {
    final idx = _items.length;
    _items.add(element);
    _indexByCall.putIfAbsent(element.call, () => idx);
  }

  @override
  void addAll(Iterable<Station> iterable) {
    for (final element in iterable) {
      add(element);
    }
  }

  @override
  void clear() {
    _items.clear();
    _indexByCall.clear();
  }

  @override
  Station removeLast() {
    final removed = _items.removeLast();
    if (_indexByCall[removed.call] == _items.length) {
      _indexByCall.remove(removed.call);
    }
    return removed;
  }

  @override
  bool remove(Object? element) {
    final ok = _items.remove(element);
    if (ok) _rebuildIndex();
    return ok;
  }

  @override
  void insert(int index, Station element) {
    _items.insert(index, element);
    _rebuildIndex();
  }

  @override
  void insertAll(int index, Iterable<Station> iterable) {
    _items.insertAll(index, iterable);
    _rebuildIndex();
  }

  @override
  Station removeAt(int index) {
    final removed = _items.removeAt(index);
    _rebuildIndex();
    return removed;
  }

  @override
  void removeRange(int start, int end) {
    _items.removeRange(start, end);
    _rebuildIndex();
  }

  @override
  void removeWhere(bool Function(Station element) test) {
    _items.removeWhere(test);
    _rebuildIndex();
  }

  @override
  void retainWhere(bool Function(Station element) test) {
    _items.retainWhere(test);
    _rebuildIndex();
  }

  @override
  void sort([int Function(Station a, Station b)? compare]) {
    _items.sort(compare);
    _rebuildIndex();
  }

  void _rebuildIndex() {
    _indexByCall.clear();
    for (var i = 0; i < _items.length; i++) {
      _indexByCall.putIfAbsent(_items[i].call, () => i);
    }
  }
}
