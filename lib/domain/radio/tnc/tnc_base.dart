library;

import 'dart:typed_data';

const k10UsbLineCodingError = 'USB_CDC_LINE_CODING';

class TncDevice {
  final String id;

  final String name;

  final String kind;

  final bool paired;

  final int baud;

  final String txSerialId;

  const TncDevice({
    required this.id,
    this.name = '',
    this.kind = 'bluetooth',
    this.paired = true,
    this.baud = 0,
    this.txSerialId = '',
  });

  String get label => name.isEmpty ? id : '$name · $id';

  static const k10PluginKind = 'k10-plugin-ble';
  static final _legacyK10Name = RegExp(
    r'^(UV[- ]?)?K10[- ]?PRO',
    caseSensitive: false,
  );

  bool get isK10Plugin => kind == k10PluginKind;

  TncDevice pluginBinding(TncTransport transport) {
    if (!isK10Plugin &&
        (isBluetooth || isBle) &&
        transport is K10PluginRoute &&
        transport.k10Plugin != null &&
        _legacyK10Name.hasMatch(name.trim())) {
      return copyWith(kind: k10PluginKind);
    }
    return this;
  }

  bool usesK10Plugin(TncTransport transport) =>
      transport is K10PluginRoute && transport.k10Plugin != null && isK10Plugin;

  bool get isBluetooth => kind == 'bluetooth';

  bool get isBle => kind == 'ble' || isK10Plugin;

  bool get isUsb => kind == 'usb';

  bool get needsBaud => kind == 'usb' || kind == 'serial';

  TncDevice copyWith({
    String? id,
    String? name,
    String? kind,
    bool? paired,
    int? baud,
    String? txSerialId,
  }) => TncDevice(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    paired: paired ?? this.paired,
    baud: baud ?? this.baud,
    txSerialId: txSerialId ?? this.txSerialId,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'kind': kind,
    'paired': paired,
  };

  static TncDevice? fromJson(Object? j) {
    if (j is! Map) return null;
    final id = j['id']?.toString() ?? '';
    if (id.isEmpty) return null;
    return TncDevice(
      id: id,
      name: j['name']?.toString() ?? '',
      kind: j['kind']?.toString() ?? 'bluetooth',
      paired: j['paired'] == null ? true : j['paired'] == true,
    );
  }

  @override
  bool operator ==(Object other) => other is TncDevice && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

abstract class TncTransport {
  bool get connected;

  Future<bool> get supported;

  void Function(List<int> bytes)? onBytes;

  void Function(String status)? onStatus;

  void Function()? onClosed;

  void Function(String reason)? onTxFailed;

  void Function(int size)? onTxAck;

  Future<List<TncDevice>> listDevices();

  Future<bool> requestPermissions();

  Future<String?> connect(TncDevice device);

  Future<void> disconnect();

  void send(Uint8List bytes);
}

abstract interface class K10PluginRoute implements TncTransport {
  TncTransport? get k10Plugin;
}

abstract interface class TncFrameWriteAcks {
  bool get wholeFrameWriteAcks;
}
