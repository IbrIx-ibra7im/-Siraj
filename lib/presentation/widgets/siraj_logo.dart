import 'package:flutter/material.dart';
import 'package:my_app/core/theme/app_theme.dart';

/// Simple vector brand icon for "سراج | Siraj" (a glowing lamp/lantern above
/// an open book representing English learning & knowledge).
class SirajLogo extends StatelessWidget {
  const SirajLogo({super.key, this.size = 76});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primaryIndigo, AppTheme.primaryDark],
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryIndigo.withValues(alpha: 0.25),
            blurRadius: size * 0.2,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.24),
        child: Image.asset(
          'assets/icon/siraj_icon.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => CustomPaint(
            painter: _SirajLogoPainter(),
          ),
        ),
      ),
    );
  }
}

class _SirajLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft warm glow behind the flame
    final glowPaint = Paint()
      ..color = const Color(0xFFFFD54F).withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.5, h * 0.34), w * 0.22, glowPaint);

    // Golden lamp flame
    final flamePath = Path()
      ..moveTo(w * 0.5, h * 0.16)
      ..quadraticBezierTo(w * 0.63, h * 0.30, w * 0.58, h * 0.42)
      ..quadraticBezierTo(w * 0.5, h * 0.49, w * 0.42, h * 0.42)
      ..quadraticBezierTo(w * 0.37, h * 0.30, w * 0.5, h * 0.16)
      ..close();
    canvas.drawPath(
      flamePath,
      Paint()..color = const Color(0xFFFFD54F),
    );

    // Inner bright core
    final corePath = Path()
      ..moveTo(w * 0.5, h * 0.25)
      ..quadraticBezierTo(w * 0.56, h * 0.34, w * 0.53, h * 0.41)
      ..quadraticBezierTo(w * 0.5, h * 0.44, w * 0.47, h * 0.41)
      ..quadraticBezierTo(w * 0.44, h * 0.34, w * 0.5, h * 0.25)
      ..close();
    canvas.drawPath(
      corePath,
      Paint()..color = const Color(0xFFFFF8E1),
    );

    // Minimal open book base in crisp white
    final bookPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final leftPage = Path()
      ..moveTo(w * 0.5, h * 0.78)
      ..lineTo(w * 0.22, h * 0.72)
      ..lineTo(w * 0.22, h * 0.52)
      ..quadraticBezierTo(w * 0.36, h * 0.52, w * 0.5, h * 0.58);

    final rightPage = Path()
      ..moveTo(w * 0.5, h * 0.78)
      ..lineTo(w * 0.78, h * 0.72)
      ..lineTo(w * 0.78, h * 0.52)
      ..quadraticBezierTo(w * 0.64, h * 0.52, w * 0.5, h * 0.58);

    canvas.drawPath(leftPage, bookPaint);
    canvas.drawPath(rightPage, bookPaint);

    // Center spine
    canvas.drawLine(
      Offset(w * 0.5, h * 0.58),
      Offset(w * 0.5, h * 0.78),
      bookPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
