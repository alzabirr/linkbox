import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

enum MascotMood {
  happy,
  cheer,
  hug,
  confused,
  surprised,
  backup,
  sad,
  sleepy,
  wink,
}

class BlinkingMascot extends Mascot {
  const BlinkingMascot({super.key, required super.size})
    : super(MascotMood.happy);
}

class Mascot extends StatefulWidget {
  const Mascot(this.mood, {super.key, this.size = 110});
  final MascotMood mood;
  final double size;
  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with SingleTickerProviderStateMixin {
  late final motion = AnimationController(vsync: this);
  Timer? pause;
  bool enabled = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active =
        !AppMotion.reduce(context) && TickerMode.valuesOf(context).enabled;
    if (active != enabled) {
      enabled = active;
      restart();
    }
  }

  @override
  void didUpdateWidget(Mascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) restart();
  }

  void restart() {
    pause?.cancel();
    motion.reset();
    if (!enabled) return;
    final mood = widget.mood;
    motion.duration = Duration(
      milliseconds: switch (mood) {
        MascotMood.happy => 180,
        MascotMood.sleepy => 1600,
        MascotMood.cheer => 520,
        _ => 720,
      },
    );
    if (mood != MascotMood.happy) motion.forward();
    pause = Timer.periodic(
      const Duration(seconds: 4),
      (_) => motion.forward(from: 0),
    );
  }

  @override
  void dispose() {
    pause?.cancel();
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.square(widget.size),
      painter: _Clipi(widget.mood, motion),
    ),
  );
}

class _Clipi extends CustomPainter {
  _Clipi(this.mood, this.motion) : super(repaint: motion);
  final MascotMood mood;
  final Animation<double> motion;
  @override
  bool shouldRepaint(_Clipi old) => old.mood != mood || old.motion != motion;
  @override
  void paint(Canvas c, Size size) {
    final t = motion.value;
    final pulse = math.sin(math.pi * t);
    final sad = mood == MascotMood.sad, puzzled = mood == MascotMood.confused;
    const ink = Color(0xff100c03),
        pink = Color(0xffff4874),
        white = Color(0xffffffff),
        blue = Color(0xff039de5);
    c.save();
    c.scale(size.width / 100);
    c.translate(
      50,
      50 +
          switch (mood) {
            MascotMood.cheer => -4 * pulse,
            MascotMood.sleepy || MascotMood.sad => 2 * pulse,
            _ => 0.0,
          },
    );
    if (puzzled) c.rotate(-.12 * pulse);
    if (mood == MascotMood.surprised || mood == MascotMood.hug) {
      c.scale(1 + .065 * pulse);
    }
    c.translate(-50, -50);
    void oval(double x, double y, double w, double h, Color color) =>
        c.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: w, height: h),
          Paint()..color = color,
        );
    void line(Path p, [double width = 1.8, Color color = ink]) => c.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    void fill(Path p, Color color) => c.drawPath(p, Paint()..color = color);
    fill(
      Path()
        ..moveTo(34, 15)
        ..lineTo(64, 15)
        ..quadraticBezierTo(81, 15, 81, 33)
        ..lineTo(81, 76)
        ..cubicTo(81, 85, 75, 92, 66, 87)
        ..lineTo(53, 78)
        ..quadraticBezierTo(50, 76, 46, 78)
        ..lineTo(32, 87)
        ..cubicTo(23, 92, 17, 85, 17, 76)
        ..lineTo(17, 33)
        ..quadraticBezierTo(17, 15, 34, 15)
        ..close(),
      const Color(0xffffd400),
    );
    // Bow, anchored to the upper right corner.
    c.save();
    c.translate(69, 18);
    c.rotate(.52);
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      fill(
        Path()
          ..moveTo(2, -3)
          ..cubicTo(13, -15, 18, -9, 18, 0)
          ..cubicTo(18, 10, 13, 14, 2, 3)
          ..close(),
        pink,
      );
      for (final dot in const [Offset(8, 0), Offset(13, -4), Offset(13, 4)]) {
        oval(dot.dx, dot.dy, 3.6, 3.6, white);
      }
      c.restore();
    }
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-3.3, -5, 6.6, 10),
        const Radius.circular(1.5),
      ),
      Paint()..color = const Color(0xfff62158),
    );
    c.restore();
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.translate(49 + side * 9, 44);
      c.scale(side, 1);
      oval(6, 10, 9, 6, pink);
      final closed = mood == MascotMood.hug || mood == MascotMood.sleepy;
      final arch =
          mood == MascotMood.cheer || (mood == MascotMood.wink && side > 0);
      final blink = mood == MascotMood.happy ? pulse : 0.0;
      if (closed || arch || blink > .85) {
        final curve = arch ? -5.0 : 4.0;
        line(
          Path()
            ..moveTo(-4, 0)
            ..quadraticBezierTo(0, curve, 4, 0),
        );
        line(
          Path()
            ..moveTo(3, .2)
            ..relativeLineTo(2, -1),
          1.2,
        );
      } else {
        c.save();
        c.scale(1, 1 - blink);
        oval(0, 0, 8, 12, ink);
        oval(-side * .7, -3, 2.2, 2.2, white);
        line(
          Path()
            ..moveTo(2, -4)
            ..quadraticBezierTo(6, -4, 6.7, -7)
            ..moveTo(3, -2)
            ..quadraticBezierTo(7, -2, 8.5, -4),
          1.5,
        );
        c.restore();
      }
      if (sad || puzzled) {
        c.save();
        if (puzzled && side < 0) c.scale(-1, 1);
        line(
          Path()
            ..moveTo(-4, -11)
            ..quadraticBezierTo(-2, -8, 3, -9),
          1.5,
        );
        c.restore();
      }
      c.restore();
    }
    switch (mood) {
      case MascotMood.cheer:
        fill(
          Path()
            ..moveTo(42, 53)
            ..lineTo(56, 53)
            ..cubicTo(56, 64, 42, 64, 42, 53),
          ink,
        );
        oval(49, 59, 7, 3, pink);
        for (final p in const [Offset(13, 17), Offset(20, 10)]) {
          c.save();
          c.translate(p.dx, p.dy);
          c.scale(1 + .3 * pulse);
          fill(
            Path()
              ..moveTo(0, -4)
              ..lineTo(1, -1)
              ..lineTo(4, 0)
              ..lineTo(1, 1)
              ..lineTo(0, 4)
              ..lineTo(-1, 1)
              ..lineTo(-4, 0)
              ..lineTo(-1, -1)
              ..close(),
            const Color(0xffffb000),
          );
          c.restore();
        }
      case MascotMood.sad:
        line(
          Path()
            ..moveTo(45, 58)
            ..quadraticBezierTo(49, 52, 53, 58),
        );
        oval(64, 60 + 3 * pulse, 3.5, 5, blue);
      case MascotMood.confused:
        line(
          Path()
            ..moveTo(45, 57)
            ..cubicTo(47, 52, 50, 60, 53, 55),
        );
        line(
          Path()
            ..moveTo(23, 29)
            ..cubicTo(23, 23, 33, 25, 29, 30)
            ..quadraticBezierTo(26, 32, 26, 34),
          2.2,
        );
        oval(26, 38, 2.5, 2.5, ink);
      case MascotMood.surprised || MascotMood.sleepy:
        oval(49, 56, 6, 7 + 2 * pulse, ink);
        if (mood == MascotMood.sleepy) {
          for (var i = 0; i < 2; i++) {
            final x = 64.0 + 7 * i, y = 35.0 - i * 3 - pulse * 2;
            line(
              Path()
                ..moveTo(x, y)
                ..relativeLineTo(4, 0)
                ..relativeLineTo(-4, 4)
                ..relativeLineTo(4, 0),
              1.4,
            );
          }
        }
      default:
        line(
          Path()
            ..moveTo(44.5, 55)
            ..cubicTo(46, 59.5, 52, 59.5, 53.5, 55),
          2,
        );
    }
    if (mood == MascotMood.hug) {
      fill(
        Path()
          ..moveTo(68, 69)
          ..cubicTo(55, 60, 65, 57, 68, 61)
          ..cubicTo(71, 57, 81, 60, 68, 69),
        pink,
      );
    }
    if (mood == MascotMood.backup) {
      oval(49, 68, 19, 8, blue);
      oval(49, 66, 11, 10, blue);
      c.translate(0, -pulse * 2);
      line(
        Path()
          ..moveTo(49, 70)
          ..lineTo(49, 65)
          ..moveTo(46, 67)
          ..lineTo(49, 64)
          ..lineTo(52, 67),
        1.5,
        white,
      );
    }
    c.restore();
  }
}
