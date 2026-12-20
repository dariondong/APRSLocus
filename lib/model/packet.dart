class Packet {
  final String raw, src, dest, type;
  final DateTime time;
  final String? info;

  final String source;
  Packet(this.raw, this.src, this.dest, this.type, this.time,
      {this.info, this.source = 'local'});
}
