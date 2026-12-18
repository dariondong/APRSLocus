class InboundAprsLine {
  const InboundAprsLine({
    required this.line,
    required this.source,
    required this.rf,
    this.fromAcn = false,
  });

  final String line;
  final String source;
  final bool rf;
  final bool fromAcn;
}

class InboundAx25Frame {
  const InboundAx25Frame({
    required this.frame,
    required this.source,
  });

  final List<int> frame;
  final String source;
}

class LinkClosedEvent {
  const LinkClosedEvent({required this.source});

  final String source;
}
