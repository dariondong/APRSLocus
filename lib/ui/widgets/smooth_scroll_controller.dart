import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/widgets.dart';

bool get _desktopSmoothWheel =>
    defaultTargetPlatform == TargetPlatform.windows ||
    defaultTargetPlatform == TargetPlatform.linux ||
    defaultTargetPlatform == TargetPlatform.macOS;

class SmoothScrollController extends ScrollController {
  SmoothScrollController({
    super.initialScrollOffset,
    super.keepScrollOffset,
    super.debugLabel,
    super.onAttach,
    super.onDetach,
  });

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) {
    return _SmoothScrollPosition(
      physics: physics,
      context: context,
      initialPixels: initialScrollOffset,
      keepScrollOffset: keepScrollOffset,
      oldPosition: oldPosition,
      debugLabel: debugLabel,
    );
  }
}

class _SmoothScrollPosition extends ScrollPositionWithSingleContext {
  _SmoothScrollPosition({
    required super.physics,
    required super.context,
    super.initialPixels,
    super.keepScrollOffset,
    super.oldPosition,
    super.debugLabel,
  });

  static const Duration _duration = Duration(milliseconds: 160);

  @override
  void pointerScroll(double delta) {
    if (!_desktopSmoothWheel || delta == 0.0) {
      super.pointerScroll(delta);
      return;
    }
    final current = activity;
    final base = current is _WheelScrollActivity &&
            (current.target - pixels) * delta > 0
        ? current.target
        : pixels;
    final target = (base + delta).clamp(minScrollExtent, maxScrollExtent);
    if (current is _WheelScrollActivity && target == current.target) return;
    updateUserScrollDirection(
      -delta > 0.0 ? ScrollDirection.forward : ScrollDirection.reverse,
    );
    beginActivity(
      _WheelScrollActivity(
        this,
        from: pixels,
        target: target,
        duration: _duration,
        curve: Curves.easeOutCubic,
        vsync: context.vsync,
      ),
    );
  }
}

class _WheelScrollActivity extends DrivenScrollActivity {
  _WheelScrollActivity(
    super.delegate, {
    required super.from,
    required this.target,
    required super.duration,
    required super.curve,
    required super.vsync,
  }) : super(to: target);

  final double target;

  @override
  bool get shouldIgnorePointer => false;
}
