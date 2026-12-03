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
  late AnimationController _shakeController;
  late AnimationController _glitchController;
  
  String _tagline = "";
  final String _fullTagline = "Membangkitkan kegelapan...";
  final List<Ember> _embers = [];
  final Random _random = Random();
  bool _showEnter = false;
  bool _isEntering = false;

  @override
  void initState() {
    super.initState();
    _drawController = AnimationController(vsync: this, duration: const Duration(milliseconds: 2900))..forward();
    _shakeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _glitchController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300))..repeat(reverse: true);

    for (int i = 0; i < 45; i++) {
      _embers.add(Ember(
        x: _random.nextDouble(),
        size: 2 + _random.nextDouble() * 3,
        speed: 0.1 + _random.nextDouble() * 0.2,
        delay: _random.nextDouble(),
      ));
    }

    // Text Typewriter delay 4.2 detik
    Timer(const Duration(milliseconds: 4200), () {
      Timer.periodic(const Duration(milliseconds: 80), (timer) {
        if (_tagline.length < _fullTagline.length) {
          setState(() => _tagline += _fullTagline[_tagline.length]);
        } else {
          timer.cancel();
        }
      });
    });

    // Efek Getar (Shake) di detik 2.9
    Timer(const Duration(milliseconds: 2900), () {
      _shakeController.forward().then((_) {
        _shakeController.reverse();
        Timer(const Duration(milliseconds: 500), () {
           _shakeController.forward().then((_) => _shakeController.reverse());
        });
      });
    });

    // Tampilkan teks "Sentuh" di detik 7.8
    Timer(const Duration(milliseconds: 7800), () {
      if (mounted) setState(() => _showEnter = true);
    });
  }

  @override
  void dispose() {
    _drawController.dispose();
    _shakeController.dispose();
    _glitchController.dispose();
    super.dispose();
  }

  void _enter() {
    if (_isEntering) return;
    setState(() => _isEntering = true);
    widget.onEnter();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _showEnter ? _enter : null,
        child: AnimatedOpacity(
          opacity: _isEntering ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 900),
          child: Stack(
            children: [
              // Fog / Vignette
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [kBlood.withOpacity(0.3), Colors.black],
                      radius: 1.2,
                      center: const Alignment(0, 0.1),
                    ),
                  ),
                ),
              ),
              
              // Embers (Partikel Api)
              AnimatedBuilder(
                animation: _drawController,
                builder: (context, child) {
                  return Stack(
                    children: _embers.map((e) {
                      double y = (1.0 - (_drawController.value * e.speed * 5) + e.delay) % 1.0;
                      return Positioned(
                        left: e.x * MediaQuery.of(context).size.width,
                        top: y * MediaQuery.of(context).size.height,
                        child: Container(
                          width: e.size, height: e.size,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle, color: kGlow,
                            boxShadow: const [BoxShadow(color: kGlow, blurRadius: 8)],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),

              // Konten Utama (Stage)
              AnimatedBuilder(
                animation: Listenable.merge([_drawController, _shakeController, _glitchController]),
                builder: (context, child) {
                  double shakeX = 0, shakeY = 0;
                  if (_shakeController.isAnimating) {
                    shakeX = sin(_shakeController.value * pi * 15) * 8;
                    shakeY = cos(_shakeController.value * pi * 15) * 5;
                  }

                  return Transform.translate(
                    offset: Offset(shakeX, shakeY),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Gambar Sigil
                          SizedBox(
                            width: 250, height: 250,
                            child: CustomPaint(painter: SigilPainter(_drawController.value)),
                          ),
                          const SizedBox(height: 34),
                          
                          // Teks Glitch (Judul)
                          _buildGlitchTitle(),
                          const SizedBox(height: 10),
                          
                          // Teks Ketik
                          Text(_tagline, style: const TextStyle(color: Color(0xFFC9B3B3), fontSize: 16, fontFamily: 'Courier')),
                          const SizedBox(height: 26),
                          
                          // Loading Bar
                          Container(
                            width: 260, height: 4,
                            color: const Color(0xFF2A0505),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: min(1.0, _drawController.value * 1.1),
                              child: Container(decoration: const BoxDecoration(color: kBlood, boxShadow: [BoxShadow(color: kGlow, blurRadius: 10)])),
                            ),
                          ),
                          
                          // Teks Enter
                          const SizedBox(height: 26),
                          AnimatedOpacity(
                            opacity: _showEnter ? 1.0 : 0.0,
                            duration: const Duration(milliseconds: 800),
                            child: const Text('SENTUH UNTUK MASUK', style: TextStyle(color: Color(0xFFCDB8B8), fontSize: 14, letterSpacing: 3)),
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
              
              // Efek Scanlines
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: ScanlinePainter()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlitchTitle() {
    bool glitch = _glitchController.value > 0.8;
    return Stack(
      children: [
        Transform.translate(
          offset: Offset(glitch ? -4.0 : 0.0, 0),
          child: Text('Dukexclod', style: TextStyle(fontFamily: 'Cinzel', fontSize: 42, fontWeight: FontWeight.bold, letterSpacing: 4, color: kGlow.withOpacity(0.8))),
        ),
        Text('Dukexclod', style: const TextStyle(fontFamily: 'Cinzel', fontSize: 42, fontWeight: FontWeight.bold, letterSpacing: 4, color: kBone, shadows: [Shadow(color: kGlow, blurRadius: 16)])),
      ],
    );
  }
}

class Ember {
  final double x, size, speed, delay;
  Ember({required this.x, required this.size, required this.speed, required this.delay});
}

class SigilPainter extends CustomPainter {
  final double progress;
  SigilPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = kBlood..style = PaintingStyle.stroke..strokeWidth = 14;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.33;

    // Gambar Lingkaran (0.0 - 0.45)
    if (progress <= 0.45) {
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -pi / 2, pi * 2 * (progress / 0.45), false, paint);
    } else {
      canvas.drawCircle(center, radius, paint);
      
      // Gambar Bintang (0.45 - 1.0)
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

class ScanlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.035)..strokeWidth = 1;
    for (double i = 0; i < size.height; i += 4) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
