/// Inbound APRS line decoded from an IS or RF link.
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

/// Inbound raw AX.25 frame received from an RF link.
class InboundAx25Frame {
  const InboundAx25Frame({
    required this.frame,
    required this.source,
  });

  final List<int> frame;
  final String source;
}

/// Notification that a link closed unexpectedly.
class LinkClosedEvent {
  const LinkClosedEvent({required this.source});

  final String source;
}
