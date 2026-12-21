import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../providers/orbit_provider.dart';

/// Glowing animated HUD core: rotating rings, pulsing center.
class OrbitCore extends StatefulWidget {
  final OrbitState state;
  final VoidCallback onTap;
  const OrbitCore({super.key, required this.state, required this.onTap});

  @override
  State<OrbitCore> createState() => _OrbitCoreState();
}

class _OrbitCoreState extends State<OrbitCore>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 8))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Color get _color {
    switch (widget.state) {
      case OrbitState.listening:
        return const Color(0xFF00FFC8);
      case OrbitState.thinking:
        return const Color(0xFFFFC400);
      case OrbitState.speaking:
        return const Color(0xFF4DA6FF);
      case OrbitState.idle:
        return const Color(0xFF00D4FF);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final pulse = widget.state == OrbitState.idle
              ? 1 + 0.03 * sin(_c.value * 2 * pi * 2)
              : 1 + 0.09 * sin(_c.value * 2 * pi * 6);
          return SizedBox(
            width: 230,
            height: 230,
            child: CustomPaint(
              painter: _CorePainter(_c.value, _color, pulse),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      widget.state == OrbitState.listening
                          ? Icons.mic
                          : Icons.graphic_eq,
                      color: _color,
                      size: 40,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.state == OrbitState.listening
                          ? 'LISTENING'
                          : widget.state == OrbitState.thinking
                              ? 'THINKING'
                              : widget.state == OrbitState.speaking
                                  ? 'SPEAKING'
                                  : 'TAP TO TALK',
                      style: TextStyle(
                        color: _color,
                        fontSize: 12,
                        letterSpacing: 3,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CorePainter extends CustomPainter {
  final double t;
  final Color color;
  final double pulse;
  _CorePainter(this.t, this.color, this.pulse);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width / 2;

    // glow
    canvas.drawCircle(
      center,
      maxR * 0.62 * pulse,
      Paint()
        ..color = color.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28),
    );
    // center disc
    canvas.drawCircle(
      center,
      maxR * 0.44 * pulse,
      Paint()..color = const Color(0xFF04121F),
    );
    canvas.drawCircle(
      center,
      maxR * 0.44 * pulse,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color,
    );

    void ring(double radius, double start, double sweep, double width,
        double alpha) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..color = color.withValues(alpha: alpha),
      );
    }

    final a = t * 2 * pi;
    ring(maxR * 0.56, a, pi * 1.25, 5, 0.95);
    ring(maxR * 0.56, a + pi, pi * 0.45, 5, 0.5);
    ring(maxR * 0.70, -a * 0.7, pi * 0.9, 3, 0.75);
    ring(maxR * 0.70, -a * 0.7 + pi * 1.2, pi * 0.5, 3, 0.4);
    ring(maxR * 0.84, a * 0.45, pi * 1.6, 2, 0.55);
    ring(maxR * 0.97, -a * 0.3, pi * 0.7, 1.5, 0.35);

    // tick marks
    final tick = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..strokeWidth = 2;
    for (var i = 0; i < 36; i++) {
      final ang = a * 0.2 + i * 2 * pi / 36;
      final r1 = maxR * 0.90;
      final r2 = maxR * (i % 3 == 0 ? 0.96 : 0.93);
      canvas.drawLine(
        center + Offset(cos(ang) * r1, sin(ang) * r1),
        center + Offset(cos(ang) * r2, sin(ang) * r2),
        tick,
      );
    }
    // orbiting dot
    final dotAng = a * 1.4;
    canvas.drawCircle(
      center + Offset(cos(dotAng) * maxR * 0.84, sin(dotAng) * maxR * 0.84),
      5,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_CorePainter old) =>
      old.t != t || old.color != color || old.pulse != pulse;
}
