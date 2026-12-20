import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';

class RiseIn extends StatefulWidget {
  final int index;
  final Widget child;

  final bool play;

  static const Duration step = Duration(milliseconds: 40);

  static const Duration span = Duration(milliseconds: 240);

  static const int maxStep = 8;

  static const double risePx = 14;

  const RiseIn(
      {super.key, required this.index, this.play = true, required this.child});

  @override
  State<RiseIn> createState() => _RiseInState();
}

class _RiseInState extends State<RiseIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _t;

  bool _live = true;

  @override
  void initState() {
    super.initState();
    final total = RiseIn.span + RiseIn.step * RiseIn.maxStep;
    final step = widget.index <= 0
        ? 0
        : (widget.index > RiseIn.maxStep ? RiseIn.maxStep : widget.index);
    final beginFrac = (RiseIn.step * step).inMilliseconds / total.inMilliseconds;
    final lenFrac = RiseIn.span.inMilliseconds / total.inMilliseconds;
    _c = AnimationController(vsync: this, duration: total, value: 1);
    _t = CurvedAnimation(
      parent: _c,
      curve: Interval(beginFrac, beginFrac + lenFrac, curve: Curves.linear),
    );
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) {
        setState(() => _live = false);
      }
    });
    if (widget.play) {
      _c.value = 0;
      _c.forward();
    } else {
      _live = false;
    }
  }

  @override
  void didUpdateWidget(covariant RiseIn old) {
    super.didUpdateWidget(old);
    if (widget.play && !old.play) {
      _live = true;
      _c.value = 0;
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mobile = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (!_live || !mobile || MediaQuery.of(context).disableAnimations) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) {
        final t = _t.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, RiseIn.risePx * (1 - t)),
            child: child,
          ),
        );
      },
    );
  }
}

class StaggerColumn extends StatelessWidget {
  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisAlignment mainAxisAlignment;
  final MainAxisSize mainAxisSize;

  final bool play;

  const StaggerColumn({
    super.key,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.mainAxisSize = MainAxisSize.max,
    this.play = true,
  });

  @override
  Widget build(BuildContext context) {
    final animated = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS) &&
        !MediaQuery.of(context).disableAnimations;
    if (!animated) {
      return Column(
        crossAxisAlignment: crossAxisAlignment,
        mainAxisAlignment: mainAxisAlignment,
        mainAxisSize: mainAxisSize,
        children: children,
      );
    }
    var slot = 0;
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisAlignment: mainAxisAlignment,
      mainAxisSize: mainAxisSize,
      children: [
        for (final w in children)
          if (w is SizedBox)
            w
          else
            RiseIn(index: slot++, play: play, child: w),
      ],
    );
  }
}
