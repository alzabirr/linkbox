import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

/// The nine transparent Clipi illustrations, loaded individually.
enum MascotMood {
  happy,
  cheer,
  hug,
  confused,
  surprised,
  backup,
  sad,
  sleepy,
  wink;

  String get asset => 'assets/mascot/clipi/$name.webp';
}

/// The fixed box reserves space before the first image frame is decoded.
class Mascot extends StatelessWidget {
  const Mascot(this.mood, {super.key, this.size = 110});

  final MascotMood mood;
  final double size;

  @override
  Widget build(BuildContext context) {
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).ceil();
    return Image.asset(
      mood.asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      cacheWidth: pixels,
      excludeFromSemantics: true,
    );
  }
}

/// Blink the waving mascot without loading a second copy of the artwork.
class BlinkingMascot extends StatefulWidget {
  const BlinkingMascot({super.key, required this.size});

  final double size;

  @override
  State<BlinkingMascot> createState() => _BlinkingMascotState();
}

class _BlinkingMascotState extends State<BlinkingMascot> {
  bool _closed = false;
  Timer? _every;
  Timer? _open;

  @override
  void initState() {
    super.initState();
    _every = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || AppMotion.reduce(context)) return;
      setState(() => _closed = true);
      _open = Timer(const Duration(milliseconds: 120), () {
        if (mounted) setState(() => _closed = false);
      });
    });
  }

  @override
  void dispose() {
    _every?.cancel();
    _open?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _closed ? const _ClosedEyes() : null,
    child: Mascot(MascotMood.happy, size: widget.size),
  );
}

/// Eye positions use the waving illustration's 354 x 358 source coordinates.
class _ClosedEyes extends CustomPainter {
  const _ClosedEyes();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.height / 358;
    canvas.translate((size.width - 354 * scale) / 2, 0);
    canvas.scale(scale);
    final lid = Paint()..color = AppColors.sun;
    final line = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8;
    for (final x in [139.0, 205.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 145), width: 79, height: 86),
        lid,
      );
      canvas.drawPath(
        Path()
          ..moveTo(x - 21, 150)
          ..quadraticBezierTo(x, 125, x + 21, 150),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_ClosedEyes oldDelegate) => false;
}
