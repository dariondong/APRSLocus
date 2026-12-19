sealed class LinkEvent {
  const LinkEvent();
}

final class LinkLine extends LinkEvent {
  const LinkLine(this.line, {required this.rf, this.source = '', this.fromAcn = false});

  final String line;

  final bool rf;

  final String source;

  final bool fromAcn;
}

final class LinkFrame extends LinkEvent {
  const LinkFrame(this.frame, {this.source = ''});

  final List<int> frame;

  final String source;
}

final class LinkFix<T> extends LinkEvent {
  const LinkFix(this.fix);

  final T fix;
}

final class LinkClosed extends LinkEvent {
  const LinkClosed({this.source = ''});

  final String source;
}

final class LinkSessionEnded extends LinkEvent {
  const LinkSessionEnded({this.source = ''});

  final String source;
}
