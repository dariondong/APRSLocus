class ParsedPos {
  final double lat, lng;
  final String symbol;
  final String symbolTable;
  final String? comment;
  final double? speed;
  final double? course;
  final double? alt;
  final int posAmbiguity;
  final String format;

  final DateTime? fixTime;

  const ParsedPos({
    required this.lat,
    required this.lng,
    this.symbol = '>',
    this.symbolTable = '/',
    this.comment,
    this.speed,
    this.course,
    this.alt,
    this.posAmbiguity = 0,
    this.format = 'uncompressed',
    this.fixTime,
  });
}
