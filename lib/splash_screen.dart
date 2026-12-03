import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'theme.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onEnter;
  const SplashScreen({super.key, required this.onEnter});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _drawController;
  String _tagline = "";
  final String _fullTagline = "Membangkitkan kegelapan...";

  @override
  void initState() {
    super.initState();
    _drawController = AnimationController(vsync: this, duration: const Duration(milliseconds: 2500))..forward();

    // Typewriter Effect
    Timer.periodic(const Duration(milliseconds: 80), (timer) {
      if (_tagline.length < _fullTagline.length) {
        setState(() => _tagline += _fullTagline[_tagline.length]);
      } else {
        timer.cancel();
      }
    });

    Timer(const Duration(seconds: 3), () {
      if (mounted) widget.onEnter();
    });
  }

  @override
  void dispose() {
    _drawController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 200, height: 200,
              child: AnimatedBuilder(
                animation: _drawController,
                builder: (context, child) => CustomPaint(painter: PentagramPainter(_drawController.value)),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Dukexclod', style: TextStyle(fontFamily: 'Cinzel', fontSize: 36, fontWeight: FontWeight.bold, color: kBone, letterSpacing: 4)),
            const SizedBox(height: 10),
            Text(_tagline, style: const TextStyle(fontFamily: 'Courier', color: kAsh, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class PentagramPainter extends CustomPainter {
  final double progress;
  PentagramPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = kBlood..style = PaintingStyle.stroke..strokeWidth = 8;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    if (progress <= 0.5) {
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -pi / 2, pi * 2 * (progress * 2), false, paint);
    } else {
      canvas.drawCircle(center, radius, paint);
      double starProgress = (progress - 0.5) * 2;
      final path = Path();
      List<Offset> points = List.generate(5, (i) {
        double angle = -pi / 2 + (i * 4 * pi / 5);
        return Offset(center.dx + radius * cos(angle), center.dy + radius * sin(angle));
      });
      path.moveTo(points[0].dx, points[0].dy);
      double currentLength = starProgress * 5;
      for (int i = 1; i <= 5; i++) {
        if (currentLength <= 0) break;
        if (currentLength >= 1.0) {
          path.lineTo(points[i % 5].dx, points[i % 5].dy);
          currentLength -= 1.0;
        } else {
          double dx = points[i % 5].dx - points[(i - 1) % 5].dx;
          double dy = points[i % 5].dy - points[(i - 1) % 5].dy;
          path.lineTo(points[(i - 1) % 5].dx + (dx * currentLength), points[(i - 1) % 5].dy + (dy * currentLength));
          currentLength = 0;
        }
      }
      canvas.drawPath(path, paint);
    }
  }
  @override
  bool shouldRepaint(covariant PentagramPainter oldDelegate) => oldDelegate.progress != progress;
}
