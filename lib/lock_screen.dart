import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'theme.dart';

class LockScreen extends StatefulWidget {
  final String correctPin;
  final VoidCallback onUnlock;
  const LockScreen({super.key, required this.correctPin, required this.onUnlock});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _input = '';

  void _onKeyPress(String val) {
    if (_input.length < 4) {
      setState(() => _input += val);
      if (_input.length == 4) {
        if (_input == widget.correctPin) {
          widget.onUnlock();
        } else {
          Future.delayed(const Duration(milliseconds: 300), () => setState(() => _input = ''));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock, color: kBlood, size: 60),
            const SizedBox(height: 20),
            Text('Masukkan PIN', style: GoogleFonts.cinzel(color: kBone, fontSize: 20)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (i) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                width: 20, height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _input.length ? kBlood : kLine2,
                ),
              )),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: 250,
              child: Wrap(
                spacing: 10, runSpacing: 10,
                alignment: WrapAlignment.center,
                children: List.generate(9, (i) => _buildNum('${i + 1}'))
                  ..add(const SizedBox(width: 60)) // Empty space
                  ..add(_buildNum('0'))
                  ..add(_buildNum('DEL')),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildNum(String val) {
    return GestureDetector(
      onTap: () {
        if (val == 'DEL') {
          if (_input.isNotEmpty) setState(() => _input = _input.substring(0, _input.length - 1));
        } else {
          _onKeyPress(val);
        }
      },
      child: Container(
        width: 60, height: 60,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: kLine2)),
        child: Center(child: Text(val, style: GoogleFonts.courierPrime(color: kBone, fontSize: 20))),
      ),
    );
  }
}
