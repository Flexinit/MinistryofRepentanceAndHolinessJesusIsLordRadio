import 'package:flutter/material.dart';

class PlayerBackground extends StatelessWidget {
  final bool useLightBlue;
  const PlayerBackground({super.key, this.useLightBlue = false});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: useLightBlue
                ? [
                    const Color(0xFF1E3A8A), // Royal Blue (Lightest for landing)
                    const Color(0xFF172554), // Darker Blue
                    const Color(0xFF0F172A), // Deep Midnight
                  ]
                : [
                    const Color(0xFF001F3F), // Midnight Blue
                    const Color(0xFF1E3A8A), // Royal Blue
                    const Color(0xFF3B82F6), // Bright Blue
                  ],
            ),
          ),
        ),
        Positioned.fill(
          child: Opacity(
            opacity: 0.05,
            child: CustomPaint(
              painter: HolyWavePainter(),
            ),
          ),
        ),
      ],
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
