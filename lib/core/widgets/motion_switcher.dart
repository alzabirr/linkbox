import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

/// Fades between keyed children. Retiring controls cannot receive another tap
/// or be announced a second time while their exit is still visible.
class MotionSwitcher extends StatelessWidget {
  const MotionSwitcher({super.key, required this.child, this.panel = false});
  final Widget child;
  final bool panel;

  static Widget _entry(Widget item, {required bool leaving}) => KeyedSubtree(
    key: item.key,
    child: ExcludeSemantics(
      excluding: leaving,
      child: IgnorePointer(ignoring: leaving, child: item),
    ),
  );

  static Widget _layout(Widget? current, List<Widget> previous) => Stack(
    alignment: Alignment.bottomCenter,
    children: [
      for (final old in previous) _entry(old, leaving: true),
      if (current != null) _entry(current, leaving: false),
    ],
  );

  static Widget _fade(Widget child, Animation<double> animation) =>
      FadeTransition(
        opacity: animation,
        child: RepaintBoundary(child: child),
      );

  static Widget _rise(Widget child, Animation<double> animation) =>
      FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, .16),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final reduce = AppMotion.reduce(context);
    return AnimatedSwitcher(
      duration: reduce
          ? AppMotion.reduced
          : panel
          ? AppMotion.pop
          : AppMotion.swap,
      reverseDuration: reduce
          ? AppMotion.reduced
          : panel
          ? AppMotion.dismiss
          : AppMotion.select,
      switchInCurve: Curves.easeOutQuad,
      switchOutCurve: Curves.easeInQuad,
      layoutBuilder: _layout,
      transitionBuilder: panel && !reduce ? _rise : _fade,
      child: child,
    );
  }
}
