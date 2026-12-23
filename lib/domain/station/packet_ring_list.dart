import 'dart:collection';

import '../../model/packet.dart';

class PacketRingList extends ListBase<Packet> {
  List<Packet?> _buf = List<Packet?>.filled(16, null);
  int _head = 0;
  int _length = 0;

  int get _mask => _buf.length - 1;

  @override
  int get length => _length;

  @override
  set length(int newLength) {
    if (newLength < 0 || newLength > _length) {
      throw RangeError.range(newLength, 0, _length, 'newLength');
    }
    if (newLength < _length) {
      removeRange(newLength, _length);
    }
  }

  @override
  Packet operator [](int index) {
    RangeError.checkValidIndex(index, this);
    return _buf[(_head + index) & _mask]!;
  }

  @override
  void operator []=(int index, Packet value) {
    RangeError.checkValidIndex(index, this);
    _buf[(_head + index) & _mask] = value;
  }

  void _grow() {
    final mask = _mask;
    final next = List<Packet?>.filled(_buf.length << 1, null);
    for (var i = 0; i < _length; i++) {
      next[i] = _buf[(_head + i) & mask];
    }
    _buf = next;
    _head = 0;
  }

  @override
  void add(Packet element) {
    if (_length == _buf.length) _grow();
    _buf[(_head + _length) & _mask] = element;
    _length++;
  }

  @override
  void addAll(Iterable<Packet> iterable) {
    for (final element in iterable) {
      add(element);
    }
  }

  @override
  void insert(int index, Packet element) {
    RangeError.checkValueInInterval(index, 0, _length, 'index');
    if (_length == _buf.length) _grow();
    final mask = _mask;
    if (index == 0) {
      _head = (_head - 1) & mask;
      _buf[_head] = element;
      _length++;
      return;
    }
    if (index == _length) {
      _buf[(_head + _length) & mask] = element;
      _length++;
      return;
    }
    if (index <= (_length >> 1)) {
      final newHead = (_head - 1) & mask;
      for (var i = 0; i < index; i++) {
        _buf[(newHead + i) & mask] = _buf[(_head + i) & mask];
      }
      _head = newHead;
    } else {
      for (var i = _length; i > index; i--) {
        _buf[(_head + i) & mask] = _buf[(_head + i - 1) & mask];
      }
    }
    _buf[(_head + index) & mask] = element;
    _length++;
  }

  @override
  void insertAll(int index, Iterable<Packet> iterable) {
    RangeError.checkValueInInterval(index, 0, _length, 'index');
    final items = iterable.toList(growable: false);
    if (items.isEmpty) return;
    final addLen = items.length;
    while (_length + addLen > _buf.length) {
      _grow();
    }
    final mask = _mask;
    if (index == 0) {
      _head = (_head - addLen) & mask;
      for (var i = 0; i < addLen; i++) {
        _buf[(_head + i) & mask] = items[i];
      }
    } else if (index == _length) {
      for (var i = 0; i < addLen; i++) {
        _buf[(_head + _length + i) & mask] = items[i];
      }
    } else {
      for (var i = _length - 1; i >= index; i--) {
        _buf[(_head + i + addLen) & mask] = _buf[(_head + i) & mask];
      }
      for (var i = 0; i < addLen; i++) {
        _buf[(_head + index + i) & mask] = items[i];
      }
    }
    _length += addLen;
  }

  @override
  Packet removeLast() {
    if (_length == 0) throw RangeError.index(0, this);
    _length--;
    final slot = (_head + _length) & _mask;
    final out = _buf[slot]!;
    _buf[slot] = null;
    return out;
  }

  @override
  Packet removeAt(int index) {
    RangeError.checkValidIndex(index, this);
    final mask = _mask;
    if (index == 0) {
      final out = _buf[_head]!;
      _buf[_head] = null;
      _head = (_head + 1) & mask;
      _length--;
      return out;
    }
    if (index == _length - 1) {
      return removeLast();
    }
    final out = _buf[(_head + index) & mask]!;
    if (index <= (_length >> 1)) {
      for (var i = index; i > 0; i--) {
        _buf[(_head + i) & mask] = _buf[(_head + i - 1) & mask];
      }
      _buf[_head] = null;
      _head = (_head + 1) & mask;
    } else {
      for (var i = index; i < _length - 1; i++) {
        _buf[(_head + i) & mask] = _buf[(_head + i + 1) & mask];
      }
      _buf[(_head + _length - 1) & mask] = null;
    }
    _length--;
    return out;
  }

  @override
  void removeRange(int start, int end) {
    RangeError.checkValidRange(start, end, _length);
    final count = end - start;
    if (count == 0) return;
    final mask = _mask;
    if (end == _length) {
      for (var i = start; i < _length; i++) {
        _buf[(_head + i) & mask] = null;
      }
      _length = start;
      return;
    }
    if (start == 0) {
      for (var i = 0; i < count; i++) {
        _buf[(_head + i) & mask] = null;
      }
      _head = (_head + count) & mask;
      _length -= count;
      return;
    }
    final tail = _length - end;
    for (var i = 0; i < tail; i++) {
      _buf[(_head + start + i) & mask] = _buf[(_head + end + i) & mask];
    }
    for (var i = _length - count; i < _length; i++) {
      _buf[(_head + i) & mask] = null;
    }
    _length -= count;
  }

  @override
  void removeWhere(bool Function(Packet element) test) {
    final mask = _mask;
    final kept = <Packet>[];
    for (var i = 0; i < _length; i++) {
      final item = _buf[(_head + i) & mask]!;
      if (!test(item)) kept.add(item);
    }
    if (kept.length == _length) return;
    for (var i = 0; i < _length; i++) {
      _buf[(_head + i) & mask] = null;
    }
    for (var i = 0; i < kept.length; i++) {
      _buf[i] = kept[i];
    }
    _head = 0;
    _length = kept.length;
  }

  @override
  void retainWhere(bool Function(Packet element) test) {
    removeWhere((e) => !test(e));
  }

  @override
  void clear() {
    final mask = _mask;
    for (var i = 0; i < _length; i++) {
      _buf[(_head + i) & mask] = null;
    }
    _head = 0;
    _length = 0;
  }

  @override
  void sort([int Function(Packet a, Packet b)? compare]) {
    if (_length <= 1) return;
    final mask = _mask;
    final tmp = List<Packet>.generate(
      _length,
      (i) => _buf[(_head + i) & mask]!,
      growable: false,
    );
    tmp.sort(compare);
    for (var i = 0; i < _length; i++) {
      _buf[(_head + i) & mask] = null;
    }
    for (var i = 0; i < _length; i++) {
      _buf[i] = tmp[i];
    }
    _head = 0;
  }
}
