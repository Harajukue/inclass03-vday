// In-Class Activity #03 — Drawing with Flutter (Cupid's Code Challenge)
// CSC 4360 — Mobile App Development — Spring 2026
// Luci Liu

import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const ValentineApp());

class ValentineApp extends StatelessWidget {
  const ValentineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Cupid's Canvas",
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.pink),
      home: const ValentineHome(),
    );
  }
}

class ValentineHome extends StatefulWidget {
  const ValentineHome({super.key});

  @override
  State<ValentineHome> createState() => _ValentineHomeState();
}

class _ValentineHomeState extends State<ValentineHome>
    with TickerProviderStateMixin {
  String _selectedEmoji = 'Sweet Heart';
  bool _showBalloons = false;

  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;
  late final AnimationController _sparkleCtrl;
  late final AnimationController _balloonCtrl;
  late final Animation<double> _balloonAnim;

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
    _pulseAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.2), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _sparkleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();

    _balloonCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    _balloonAnim = CurvedAnimation(parent: _balloonCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _sparkleCtrl.dispose();
    _balloonCtrl.dispose();
    super.dispose();
  }

  void _togglePulse() {
    if (_pulseCtrl.isAnimating) {
      _pulseCtrl.stop();
      _pulseCtrl.value = 0;
    } else {
      _pulseCtrl.repeat();
    }
    setState(() {});
  }

  void _launchBalloons() {
    setState(() => _showBalloons = true);
    _balloonCtrl.forward(from: 0).then((_) {
      if (mounted) setState(() => _showBalloons = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cupid's Canvas"),
        centerTitle: true,
        backgroundColor: const Color(0xFFE91E63),
        foregroundColor: Colors.white,
        actions: const [Icon(Icons.favorite), SizedBox(width: 16)],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [Color(0xFFFFCDD2), Color(0xFFAD1457)],
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.88),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.pink.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: DropdownButton<String>(
                value: _selectedEmoji,
                underline: const SizedBox(),
                icon: const Icon(Icons.favorite, color: Colors.pink),
                items: ['Sweet Heart', 'Party Heart']
                    .map((e) => DropdownMenuItem(
                          value: e,
                          child: Text(e,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                        ))
                    .toList(),
                onChanged: (v) =>
                    setState(() => _selectedEmoji = v ?? _selectedEmoji),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: Listenable.merge([_pulseAnim, _sparkleCtrl]),
                    builder: (_, __) => Transform.scale(
                      scale: _pulseAnim.value,
                      child: CustomPaint(
                        size: const Size(300, 300),
                        painter: HeartEmojiPainter(
                          type: _selectedEmoji,
                          sparkleValue: _sparkleCtrl.value,
                        ),
                      ),
                    ),
                  ),
                  if (_showBalloons)
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _balloonAnim,
                        builder: (_, __) => CustomPaint(
                          painter: BalloonPainter(progress: _balloonAnim.value),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 20, horizontal: 32),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _ActionButton(
                    icon: _pulseCtrl.isAnimating
                        ? Icons.pause_circle
                        : Icons.favorite,
                    label: _pulseCtrl.isAnimating ? 'Stop' : 'Pulse',
                    color: Colors.pink.shade700,
                    onTap: _togglePulse,
                  ),
                  _ActionButton(
                    icon: Icons.celebration,
                    label: 'Balloons!',
                    color: Colors.purple.shade600,
                    onTap: _launchBalloons,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        elevation: 4,
      ),
      icon: Icon(icon),
      label: Text(label,
          style: const TextStyle(fontWeight: FontWeight.bold)),
      onPressed: onTap,
    );
  }
}

// ── Shared heart path helper ─────────────────────────────────────────
Path _heartPath(Offset center, double scale) {
  final s = scale;
  return Path()
    ..moveTo(center.dx, center.dy + 60 * s)
    ..cubicTo(
      center.dx + 110 * s, center.dy - 10 * s,
      center.dx + 60 * s, center.dy - 120 * s,
      center.dx, center.dy - 40 * s,
    )
    ..cubicTo(
      center.dx - 60 * s, center.dy - 120 * s,
      center.dx - 110 * s, center.dy - 10 * s,
      center.dx, center.dy + 60 * s,
    )
    ..close();
}

// ── Heart emoji CustomPainter ────────────────────────────────────────
class HeartEmojiPainter extends CustomPainter {
  const HeartEmojiPainter({required this.type, required this.sparkleValue});

  final String type;
  final double sparkleValue;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Love trail — faint aura outline behind the heart
    canvas.drawPath(
      _heartPath(center, 1.15),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..color = Colors.pink.withOpacity(0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.drawPath(
      _heartPath(center, 1.07),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..color = Colors.white.withOpacity(0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Heart fill — linear gradient
    final heartPath = _heartPath(center, 1.0);
    final gradColors = type == 'Party Heart'
        ? [const Color(0xFFF48FB1), const Color(0xFFE91E63)]
        : [const Color(0xFFFF8A80), const Color(0xFFB71C1C)];
    canvas.drawPath(
      heartPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradColors,
        ).createShader(
            Rect.fromCenter(center: center, width: 230, height: 230)),
    );

    // Soft outline
    canvas.drawPath(
      heartPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = Colors.white.withOpacity(0.55),
    );

    _drawFace(canvas, center);

    if (type == 'Party Heart') _drawPartyExtras(canvas, center);

    _drawSparkles(canvas, center, sparkleValue);
  }

  void _drawFace(Canvas canvas, Offset center) {
    // Eyes
    for (final side in [-1.0, 1.0]) {
      final ex = center.dx + side * 30;
      final ey = center.dy - 8;
      canvas.drawCircle(Offset(ex, ey), 12, Paint()..color = Colors.white);
      canvas.drawCircle(
          Offset(ex + side * 2, ey + 2), 6,
          Paint()..color = const Color(0xFF4E342E));
      canvas.drawCircle(
          Offset(ex + side * 2 - 2, ey - 1), 2.5,
          Paint()..color = Colors.white);
    }
    // Rosy cheeks
    for (final side in [-1.0, 1.0]) {
      canvas.drawCircle(
        Offset(center.dx + side * 52, center.dy + 12),
        18,
        Paint()
          ..color = Colors.pink.shade100.withOpacity(0.6)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      );
    }
    // Smile
    canvas.drawArc(
      Rect.fromCircle(
          center: Offset(center.dx, center.dy + 24), radius: 28),
      0.15, pi - 0.3, false,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawPartyExtras(Canvas canvas, Offset center) {
    // Party hat with gradient
    final hatRect = Rect.fromLTWH(center.dx - 40, center.dy - 130, 80, 75);
    canvas.drawPath(
      Path()
        ..moveTo(center.dx, center.dy - 128)
        ..lineTo(center.dx - 38, center.dy - 55)
        ..lineTo(center.dx + 38, center.dy - 55)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFD54F), Color(0xFFFF6F00)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(hatRect),
    );
    // Hat band
    canvas.drawLine(
      Offset(center.dx - 19, center.dy - 90),
      Offset(center.dx + 19, center.dy - 90),
      Paint()
        ..color = Colors.redAccent
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    // Pom-pom
    canvas.drawCircle(
      Offset(center.dx, center.dy - 130),
      8,
      Paint()..color = Colors.pink.shade200,
    );

    // Confetti — circles, squares, and triangles
    final rng = Random(42);
    const confettiColors = [
      Color(0xFFFFEB3B), Color(0xFF00BCD4), Color(0xFF4CAF50),
      Color(0xFFFF5722), Color(0xFF9C27B0), Color(0xFFE91E63),
      Color(0xFF03A9F4),
    ];
    final cp = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 24; i++) {
      final angle = rng.nextDouble() * 2 * pi;
      final dist = 88 + rng.nextDouble() * 58;
      final cx = center.dx + cos(angle) * dist;
      final cy = center.dy + sin(angle) * dist;
      cp.color = confettiColors[i % confettiColors.length];
      final sz = 5.0 + rng.nextDouble() * 4;
      switch (i % 3) {
        case 0:
          canvas.drawCircle(Offset(cx, cy), sz, cp);
        case 1:
          canvas.drawRect(
              Rect.fromCenter(
                  center: Offset(cx, cy), width: sz * 1.6, height: sz * 1.6),
              cp);
        default:
          canvas.drawPath(
            Path()
              ..moveTo(cx, cy - sz)
              ..lineTo(cx - sz * 0.87, cy + sz * 0.5)
              ..lineTo(cx + sz * 0.87, cy + sz * 0.5)
              ..close(),
            cp,
          );
      }
    }
  }

  void _drawSparkles(Canvas canvas, Offset center, double t) {
    const offsets = [
      Offset(-128, -72), Offset(128, -72),
      Offset(-142, 28),  Offset(142, 28),
      Offset(-102, 88),  Offset(102, 88),
      Offset(0, -144),
    ];
    for (int i = 0; i < offsets.length; i++) {
      final phase = (t + i / offsets.length) % 1.0;
      final opacity = sin(phase * pi).clamp(0.0, 1.0);
      final pos = center + offsets[i];
      final sp = Paint()
        ..color = Colors.yellow.shade200.withOpacity(opacity * 0.9)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      for (int j = 0; j < 4; j++) {
        final a = j * pi / 2 + t * pi;
        canvas.drawLine(pos, pos + Offset(cos(a) * 10, sin(a) * 10), sp);
      }
      canvas.drawCircle(
          pos, 2.5, Paint()..color = Colors.white.withOpacity(opacity));
    }
  }

  @override
  bool shouldRepaint(covariant HeartEmojiPainter old) =>
      old.type != type || old.sparkleValue != sparkleValue;
}

// ── Balloon CustomPainter ────────────────────────────────────────────
class BalloonPainter extends CustomPainter {
  const BalloonPainter({required this.progress});

  final double progress;

  static const _balloons = [
    _Balloon(0.12, Color(0xFFEF9A9A), 0.00),
    _Balloon(0.30, Color(0xFF90CAF9), 0.10),
    _Balloon(0.52, Color(0xFFA5D6A7), 0.18),
    _Balloon(0.70, Color(0xFFFFCC80), 0.06),
    _Balloon(0.88, Color(0xFFCE93D8), 0.14),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final b in _balloons) {
      final phase =
          ((progress - b.delay) / (1 - b.delay)).clamp(0.0, 1.0);
      if (phase <= 0) continue;
      final y = size.height - size.height * 1.3 * phase;
      final x = size.width * b.xFraction;
      final sway = sin(phase * pi * 3) * 14;

      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(x + sway, y), width: 52, height: 68),
        Paint()..color = b.color,
      );
      canvas.drawCircle(
        Offset(x + sway - 11, y - 18),
        8,
        Paint()..color = Colors.white.withOpacity(0.35),
      );
      canvas.drawPath(
        Path()
          ..moveTo(x + sway, y + 34)
          ..quadraticBezierTo(x + sway + 12, y + 56, x + sway, y + 72),
        Paint()
          ..color = b.color.withOpacity(0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(covariant BalloonPainter old) =>
      old.progress != progress;
}

class _Balloon {
  const _Balloon(this.xFraction, this.color, this.delay);
  final double xFraction;
  final Color color;
  final double delay;
}
