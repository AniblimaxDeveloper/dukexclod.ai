import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'theme.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onEnter;
  const SplashScreen({super.key, required this.onEnter});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _drawController;
  late AnimationController _shakeController;
  
  String _tagline = "";
  final String _fullTagline = "Membangkitkan kegelapan...";
  bool _showEnter = false;

  @override
  void initState() {
    super.initState();
    // Durasi gambar dipercepat jadi 2 detik
    _drawController = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000))..forward();
    _shakeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));

    // Teks mulai ngetik di detik 1.5
    Timer(const Duration(milliseconds: 1500), () {
      Timer.periodic(const Duration(milliseconds: 60), (timer) {
        if (_tagline.length < _fullTagline.length) {
          setState(() => _tagline += _fullTagline[_tagline.length]);
        } else {
          timer.cancel();
        }
      });
    });

    // Efek getar di detik 2
    Timer(const Duration(milliseconds: 2000), () {
      _shakeController.forward().then((_) => _shakeController.reverse());
    });

    // Tampilkan tombol masuk di detik 3 (jauh lebih cepat)
    Timer(const Duration(milliseconds: 3000), () {
      if (mounted) setState(() => _showEnter = true);
    });
  }

  @override
  void dispose() {
    _drawController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        // Bisa diklik di mana saja jika tombol sudah muncul
        onTap: _showEnter ? widget.onEnter : null,
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [kBlood.withOpacity(0.2), Colors.black],
                    radius: 1.0,
                  ),
                ),
              ),
            ),
            AnimatedBuilder(
              animation: Listenable.merge([_drawController, _shakeController]),
              builder: (context, child) {
                double shakeX = _shakeController.isAnimating ? sin(_shakeController.value * pi * 15) * 8 : 0;
                double shakeY = _shakeController.isAnimating ? cos(_shakeController.value * pi * 15) * 5 : 0;

                return Transform.translate(
                  offset: Offset(shakeX, shakeY),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 200, height: 200,
                          child: CustomPaint(painter: SigilPainter(_drawController.value)),
                        ),
                        const SizedBox(height: 30),
                        Text(
                          'Dukexclod',
                          style: GoogleFonts.cinzel(
                            fontSize: 42, fontWeight: FontWeight.w800, letterSpacing: 4,
                            color: kBone, shadows: [Shadow(color: kGlow, blurRadius: 16)],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(_tagline, style: GoogleFonts.courierPrime(color: const Color(0xFFC9B3B3), fontSize: 16)),
                        const SizedBox(height: 26),
                        Container(
                          width: 260, height: 4, color: const Color(0xFF2A0505),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: min(1.0, _drawController.value * 1.2),
                            child: Container(decoration: const BoxDecoration(color: kBlood, boxShadow: [BoxShadow(color: kGlow, blurRadius: 10)])),
                          ),
                        ),
                        const SizedBox(height: 30),
                        AnimatedOpacity(
                          opacity: _showEnter ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 500),
                          child: Text('SENTUH UNTUK MASUK', style: GoogleFonts.courierPrime(color: const Color(0xFFCDB8B8), fontSize: 14, letterSpacing: 3)),
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class SigilPainter extends CustomPainter {
  final double progress;
  SigilPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = kBlood..style = PaintingStyle.stroke..strokeWidth = 14;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.33;

    if (progress <= 0.45) {
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -pi / 2, pi * 2 * (progress / 0.45), false, paint);
    } else {
      canvas.drawCircle(center, radius, paint);
      double starProgress = (progress - 0.45) / 0.55;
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
  bool shouldRepaint(covariant SigilPainter oldDelegate) => oldDelegate.progress != progress;
}
