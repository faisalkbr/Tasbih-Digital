import 'package:flutter/material.dart';
import '../theme.dart';

/// Menampilkan angka bergaya LCD 7-segment (seperti tasbih digital fisik).
/// Digambar penuh dengan CustomPainter -> tidak butuh font/aset eksternal.
class SevenSegmentDisplay extends StatelessWidget {
  final int value;
  final int digits;
  final double digitWidth;
  final double digitHeight;

  const SevenSegmentDisplay({
    super.key,
    required this.value,
    this.digits = 4,
    this.digitWidth = 30,
    this.digitHeight = 54,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = value < 0 ? 0 : (value > 9999 ? 9999 : value);
    final text = clamped.toString().padLeft(digits, '0');
    final gap = digitWidth * 0.32;
    final totalWidth = digits * digitWidth + (digits - 1) * gap;

    return SizedBox(
      width: totalWidth,
      height: digitHeight,
      child: CustomPaint(
        painter: _SevenSegPainter(
          text: text,
          digitWidth: digitWidth,
          digitHeight: digitHeight,
          gap: gap,
        ),
      ),
    );
  }
}

class _SevenSegPainter extends CustomPainter {
  final String text;
  final double digitWidth;
  final double digitHeight;
  final double gap;

  _SevenSegPainter({
    required this.text,
    required this.digitWidth,
    required this.digitHeight,
    required this.gap,
  });

  // Urutan segmen: [a, b, c, d, e, f, g]
  //   aaa
  //  f   b
  //  f   b
  //   ggg
  //  e   c
  //  e   c
  //   ddd
  static const Map<String, List<bool>> _digitMap = {
    '0': [true, true, true, true, true, true, false],
    '1': [false, true, true, false, false, false, false],
    '2': [true, true, false, true, true, false, true],
    '3': [true, true, true, true, false, false, true],
    '4': [false, true, true, false, false, true, true],
    '5': [true, false, true, true, false, true, true],
    '6': [true, false, true, true, true, true, true],
    '7': [true, true, true, false, false, false, false],
    '8': [true, true, true, true, true, true, true],
    '9': [true, true, true, true, false, true, true],
  };

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < text.length; i++) {
      final ox = i * (digitWidth + gap);
      _drawDigit(canvas, text[i], ox);
    }
  }

  void _drawDigit(Canvas canvas, String ch, double ox) {
    final segments = _digitMap[ch] ?? List<bool>.filled(7, false);
    final w = digitWidth;
    final h = digitHeight;
    final t = w * 0.15; // ketebalan segmen

    void hSeg(double cx, double cy, bool on) {
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = on ? kLcdSegmentOn : kLcdSegmentOn.withValues(alpha: 0.10);
      final half = (w - t * 1.7) / 2;
      final tt = t / 2;
      final path = Path()
        ..moveTo(cx - half, cy)
        ..lineTo(cx - half + tt, cy - tt)
        ..lineTo(cx + half - tt, cy - tt)
        ..lineTo(cx + half, cy)
        ..lineTo(cx + half - tt, cy + tt)
        ..lineTo(cx - half + tt, cy + tt)
        ..close();
      canvas.drawPath(path, paint);
    }

    void vSeg(double cx, double cy, bool on) {
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = on ? kLcdSegmentOn : kLcdSegmentOn.withValues(alpha: 0.10);
      final half = ((h / 2) - t * 1.7) / 2;
      final tt = t / 2;
      final path = Path()
        ..moveTo(cx, cy - half)
        ..lineTo(cx + tt, cy - half + tt)
        ..lineTo(cx + tt, cy + half - tt)
        ..lineTo(cx, cy + half)
        ..lineTo(cx - tt, cy + half - tt)
        ..lineTo(cx - tt, cy - half + tt)
        ..close();
      canvas.drawPath(path, paint);
    }

    final cx = ox + w / 2;
    final upperCy = h / 4 + t / 4;
    final lowerCy = 3 * h / 4 - t / 4;

    hSeg(cx, t / 2, segments[0]); // a
    hSeg(cx, h / 2, segments[6]); // g
    hSeg(cx, h - t / 2, segments[3]); // d
    vSeg(ox + t / 2, upperCy, segments[5]); // f
    vSeg(ox + w - t / 2, upperCy, segments[1]); // b
    vSeg(ox + t / 2, lowerCy, segments[4]); // e
    vSeg(ox + w - t / 2, lowerCy, segments[2]); // c
  }

  @override
  bool shouldRepaint(covariant _SevenSegPainter old) => old.text != text;
}
