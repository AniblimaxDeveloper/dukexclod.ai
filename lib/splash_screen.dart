import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'main.dart';
import 'theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _drawController;
  late AnimationController _shakeController;
  late AnimationController _glitchController;
  late AnimationController _loadController;
  
  String _tagline = "";
  final String _fullTagline = "Membangkitkan kegelapan...";
  bool _showEnter = false;
  bool _isEntering = false;
  
  final List<Ember> _embers = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();

    // 1. Controller untuk menggambar Pentagram
    _drawController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..forward();

    // 2. Controller untuk efek getar (shake) saat pentagram muncul
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    // 3. Controller untuk efek Glitch pada teks
    _glitchController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    )..repeat(reverse: true);

    // 4. Controller untuk loading bar
    _loadController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..forward();

    // Generate partikel api (embers)
    for (int i = 0; i < 45; i++) {
      _embers.add(Ember(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        size: 2 + _random.nextDouble() * 3,
        speed: 0.1 + _random.nextDouble() * 0.2,
        delay: _random.nextDouble(),
      ));
    }

    // Jalankan animasi teks ketik (typewriter)
    _startTypewriter();

    // Trigger efek getar setelah 2.9 detik (saat bintang selesai digambar)
    Timer(const Duration(milliseconds: 2900), () {
      _shakeController.forward().then((_) => _shakeController.reverse());
    });

    // Tampilkan tombol masuk setelah selesai
    Timer(const Duration(seconds: 6), () {
      if (mounted) setState(() => _showEnter = true);
    });
  }

  void _startTypewriter() {
    Timer.periodic(const Duration(milliseconds: 80), (timer) {
      if (_tagline.length < _fullTagline.length) {
        setState(() {
          _tagline += _fullTagline[_tagline.length];
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _enterApp() {
    if (_isEntering) return;
    setState(() => _isEntering = true);
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const ChatScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 900),
      ),
    );
  }

  @override
  void dispose() {
    _drawController.dispose();
    _shakeController.dispose();
    _glitchController.dispose();
    _loadController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _showEnter ? _enterApp : null,
        child: AnimatedBuilder(
          animation: Listenable.merge([_drawController, _shakeController, _glitchController, _loadController]),
          builder: (context, child) {
            // Efek getar (shake)
            double shakeX = 0;
            double shakeY = 0;
            if (_shakeController.isAnimating) {
              shakeX = sin(_shakeController.value * pi * 10) * 8;
              shakeY = cos(_shakeController.value * pi * 10) * 5;
            }

            // Efek Fade Out saat masuk
            double opacity = _isEntering ? 0.0 : 1.0;

            return AnimatedOpacity(
              opacity: opacity,
              duration: const Duration(milliseconds: 900),
              child: Transform.translate(
                offset: Offset(shakeX, shakeY),
                child: Stack(
                  children: [
                    // Background Fog
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            colors: [kPrimaryRed.withOpacity(0.2), Colors.black],
                            radius: 0.8,
                          ),
                        ),
                      ),
                    ),
                    
                    // Partikel Embers
                    ..._embers.map((e) => _buildEmber(e)),

                    // Konten Utama
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // SVG Pentagram digambar dengan CustomPainter
                          SizedBox(
                            width: 250,
                            height: 250,
                            child: CustomPaint(
                              painter: PentagramPainter(_drawController.value),
                            ),
                          ),
                          const SizedBox(height: 30),
                          
                          // Glitch Title
                          _buildGlitchTitle(),
                          const SizedBox(height: 15),
                          
                          // Tagline Typewriter
                          Text(
                            _tagline,
                            style: const TextStyle(color: kTextSecondary, fontFamily: 'Courier', fontSize: 16),
                          ),
                          const SizedBox(height: 30),
                          
                          // Loading Bar
                          Container(
                            width: 200,
                            height: 4,
                            color: kPrimaryRed.withOpacity(0.2),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: _loadController.value,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: kPrimaryRed,
                                  boxShadow: [BoxShadow(color: kPrimaryRed, blurRadius: 10)],
                                ),
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 40),
                          
                          // Enter Text
                          if (_showEnter)
                            AnimatedOpacity(
                              opacity: _showEnter ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 500),
                              child: const Text(
                                'SENTUH UNTUK MASUK',
                                style: TextStyle(
                                  color: Colors.white54,
                                  letterSpacing: 4,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildGlitchTitle() {
    // Efek Glitch merah
    double glitchOffset = _glitchController.value > 0.8 ? 3.0 : 0.0;
    
    return Stack(
      children: [
        // Teks Merah (Glitch bawah)
        Transform.translate(
          offset: Offset(-glitchOffset, 0),
          child: Text(
            'Dukexclod',
            style: TextStyle(
              fontFamily: 'Cinzel',
              fontSize: 42,
              fontWeight: FontWeight.w800,
              color: kPrimaryRed.withOpacity(0.8),
              letterSpacing: 4,
            ),
          ),
        ),
        // Teks Utama (Putih)
        Text(
          'Dukexclod',
          style: TextStyle(
            fontFamily: 'Cinzel',
            fontSize: 42,
            fontWeight: FontWeight.w800,
            color: kTextPrimary,
            letterSpacing: 4,
            shadows: [Shadow(color: kPrimaryRed, blurRadius: 15)],
          ),
        ),
      ],
    );
  }

  Widget _buildEmber(Ember ember) {
    // Simulasi pergerakan api ke atas
    double y = (ember.y - (_loadController.value * ember.speed * 2)) % 1.0;
    return Positioned(
      left: ember.x * MediaQuery.of(context).size.width,
      top: y * MediaQuery.of(context).size.height,
      child: Container(
        width: ember.size,
        height: ember.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: kPrimaryRed,
          boxShadow: [BoxShadow(color: kPrimaryRed, blurRadius: 8, spreadRadius: 2)],
        ),
      ),
    );
  }
}

class Ember {
  final double x, y, size, speed, delay;
  Ember({required this.x, required this.y, required this.size, required this.speed, required this.delay});
}

// Custom Painter untuk Menggambar Lingkaran dan Bintang 5 (Pentagram)
class PentagramPainter extends CustomPainter {
  final double progress;
  PentagramPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = kPrimaryRed
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    // 1. Gambar Lingkaran (0% - 50% progress)
    if (progress <= 0.5) {
      double circleProgress = progress * 2;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        pi * 2 * circleProgress,
        false,
        paint,
      );
    } else {
      canvas.drawCircle(center, radius, paint);
    }

    // 2. Gambar Bintang 5 (50% - 100% progress)
    if (progress > 0.5) {
      double starProgress = (progress - 0.5) * 2;
      final path = Path();
      
      // Hitung 5 titik bintang
      List<Offset> points = [];
      for (int i = 0; i < 5; i++) {
        double angle = -pi / 2 + (i * 4 * pi / 5); // Melompati 2 titik untuk membuat bintang
        points.add(Offset(
          center.dx + radius * cos(angle),
          center.dy + radius * sin(angle),
        ));
      }

      path.moveTo(points[0].dx, points[0].dy);
      
      // Gambar garis bintang secara bertahap
      double totalLength = 5.0;
      double currentLength = starProgress * totalLength;
      
      for (int i = 1; i <= 5; i++) {
        if (currentLength <= 0) break;
        
        Offset currentPoint = points[i % 5];
        Offset prevPoint = points[(i - 1) % 5];
        
        if (currentLength >= 1.0) {
          path.lineTo(currentPoint.dx, currentPoint.dy);
          currentLength -= 1.0;
        } else {
          // Animasi garis sedang berjalan
          double dx = currentPoint.dx - prevPoint.dx;
          double dy = currentPoint.dy - prevPoint.dy;
          path.lineTo(
            prevPoint.dx + (dx * currentLength),
            prevPoint.dy + (dy * currentLength),
          );
          currentLength = 0;
        }
      }
      
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant PentagramPainter oldDelegate) => oldDelegate.progress != progress;
}
