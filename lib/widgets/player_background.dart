import 'package:flutter/material.dart';

class PlayerBackground extends StatelessWidget {
  final bool showWaves;
  const PlayerBackground({super.key, this.showWaves = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF0D0821),
        image: DecorationImage(
          image: AssetImage('assets/images/radio_background.jpg'),
          fit: BoxFit.cover,
          opacity: 0.4, // Adjust opacity to ensure text remains readable
        ),
      ),
      child: showWaves
          ? Opacity(
        opacity: 0.05,
        child: CustomPaint(
          painter: HolyWavePainter(),
        ),
      )
          : null,
    );
  }
}

class HolyWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD32F2F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    final path = Path();
    for (var i = 0; i < 8; i++) {
      path.moveTo(0, size.height * (0.1 + i * 0.1));
      path.quadraticBezierTo(
        size.width * 0.3,
        size.height * (0.05 + i * 0.1),
        size.width * 0.6,
        size.height * (0.15 + i * 0.1),
      );
      path.quadraticBezierTo(
        size.width * 0.85,
        size.height * (0.2 + i * 0.1),
        size.width,
        size.height * (0.1 + i * 0.1),
      );
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
