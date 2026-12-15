enum TncFramingMode {
  kiss,

  ax25Hdlc,

  uvK10,

  textAprs;

  String get wireName => switch (this) {
        TncFramingMode.kiss => 'kiss',
        TncFramingMode.ax25Hdlc => 'ax25',
        TncFramingMode.uvK10 => 'uvk10',
        TncFramingMode.textAprs => 'text',
      };

  static TncFramingMode fromWire(Object? value) {
    final v = value?.toString().trim().toLowerCase();
    if (v == 'uvk10' || v == 'k10' || v == 'quansheng') {
      return TncFramingMode.uvK10;
    }
    if (v == 'text' || v == 'textaprs' || v == 'text-aprs' || v == 'line') {
      return TncFramingMode.textAprs;
    }
    return v == 'ax25' || v == 'ax25-hdlc' || v == 'hdlc'
        ? TncFramingMode.ax25Hdlc
        : TncFramingMode.kiss;
  }
}
