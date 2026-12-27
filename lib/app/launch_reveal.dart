import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Covers the first route only while the cold-start animation is playing.
class LaunchReveal extends StatefulWidget {
  const LaunchReveal({super.key, required this.child});
  final Widget child;
  @override
  State<LaunchReveal> createState() => _LaunchRevealState();
}

class _LaunchRevealState extends State<LaunchReveal>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  bool _started = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _started = true;
      _motion.value = 1;
    } else if (!_started) {
      _started = true;
      _motion.forward();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _motion,
    child: widget.child,
    builder: (context, child) {
      final t = _motion.value;
      if (t >= 1) return Stack(fit: StackFit.expand, children: [child!]);
      final size = MediaQuery.sizeOf(context);
      final grow = const Interval(
        0,
        .48,
        curve: Curves.easeOutBack,
      ).transform(t);
      final zoom = const Interval(
        .48,
        .84,
        curve: Curves.easeInCubic,
      ).transform(t);
      final wash = const Interval(
        .76,
        .88,
        curve: Curves.easeInOut,
      ).transform(t);
      final fade = const Interval(.88, 1, curve: Curves.easeOut).transform(t);
      final diameter = math.sqrt(
        size.width * size.width + size.height * size.height,
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          child!,
          BlockSemantics(
            child: AbsorbPointer(
              child: AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle.dark.copyWith(
                  statusBarColor: Colors.transparent,
                ),
                child: Opacity(
                  opacity: 1 - fade,
                  child: ColoredBox(
                    color: const Color(0xfff3eee6),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Transform.scale(
                          scale: 1 + grow * .62 + zoom * 4.8,
                          child: Image.asset(
                            'assets/icon/foreground.png',
                            width: 144,
                            height: 144,
                            excludeFromSemantics: true,
                            filterQuality: FilterQuality.medium,
                          ),
                        ),
                        if (wash > 0)
                          Transform.scale(
                            scale: diameter * wash / 100,
                            child: const DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xffffdd00),
                              ),
                              child: SizedBox.square(dimension: 100),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
