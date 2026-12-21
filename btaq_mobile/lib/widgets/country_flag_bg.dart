import 'package:flutter/material.dart';

class CountryFlagBg extends StatelessWidget {
  final String code;
  final double opacity;
  const CountryFlagBg({super.key, required this.code, this.opacity = 0.16});

  @override
  Widget build(BuildContext context) {
    return Opacity(opacity: opacity, child: CustomPaint(painter: _FlagPainter(code), size: Size.infinite));
  }
}

class _FlagPainter extends CustomPainter {
  final String code;
  _FlagPainter(this.code);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final p = Paint();
    void rect(double l, double t, double r, double b, Color c) => canvas.drawRect(Rect.fromLTRB(w * l, h * t, w * r, h * b), p..color = c);
    void tri(Offset a, Offset b, Offset c, Color col) => canvas.drawPath(Path()..moveTo(a.dx, a.dy)..lineTo(b.dx, b.dy)..lineTo(c.dx, c.dy)..close(), p..color = col);

    switch (code) {
      case 'BVMT':
        rect(0, 0, 1, 1, const Color(0xFFE70013));
        canvas.drawCircle(Offset(w * 0.55, h * 0.5), h * 0.28, p..color = Colors.white);
        canvas.drawCircle(Offset(w * 0.55, h * 0.5), h * 0.19, p..color = const Color(0xFFE70013));
        canvas.drawCircle(Offset(w * 0.59, h * 0.5), h * 0.15, p..color = Colors.white);
        break;
      case 'CSE':
        rect(0, 0, 1, 1, const Color(0xFFC1272D));
        canvas.drawCircle(Offset(w * 0.55, h * 0.5), h * 0.22, p..color = const Color(0xFF006233)..style = PaintingStyle.stroke..strokeWidth = 4);
        p.style = PaintingStyle.fill;
        break;
      case 'EGX':
        rect(0, 0, 1, 0.33, const Color(0xFFCE1126)); rect(0, 0.33, 1, 0.67, Colors.white); rect(0, 0.67, 1, 1, Colors.black);
        canvas.drawCircle(Offset(w * 0.55, h * 0.5), h * 0.1, p..color = const Color(0xFFC09300));
        break;
      case 'ASE':
        rect(0, 0, 1, 0.33, Colors.black); rect(0, 0.33, 1, 0.67, Colors.white); rect(0, 0.67, 1, 1, const Color(0xFF007A3D));
        tri(Offset.zero, Offset(0, h), Offset(w * 0.38, h * 0.5), const Color(0xFFCE1126));
        break;
      case 'TADAWUL':
        rect(0, 0, 1, 1, const Color(0xFF006C35));
        rect(w * 0.35, h * 0.62, w * 0.78, h * 0.68, Colors.white);
        rect(w * 0.4, h * 0.35, w * 0.73, h * 0.52, Colors.white);
        break;
      case 'ADX': case 'DFM':
        rect(0.26, 0, 1, 0.33, const Color(0xFF00732F)); rect(0.26, 0.33, 1, 0.67, Colors.white); rect(0.26, 0.67, 1, 1, Colors.black);
        rect(0, 0, 0.26, 1, const Color(0xFFFF0000));
        break;
      case 'QSE':
        rect(0, 0, 1, 1, const Color(0xFF8A1538)); rect(0, 0, 0.32, 1, Colors.white);
        break;
      case 'KWX':
        rect(0.26, 0, 1, 0.33, const Color(0xFF007A3D)); rect(0.26, 0.33, 1, 0.67, Colors.white); rect(0.26, 0.67, 1, 1, const Color(0xFFCE1126));
        tri(Offset.zero, Offset(0, h), Offset(w * 0.28, h * 0.5), Colors.black);
        break;
      case 'JSE':
        rect(0, 0, 1, 0.42, const Color(0xFFE03C31)); rect(0, 0.58, 1, 1, const Color(0xFF001489));
        rect(0, 0.42, 1, 0.58, const Color(0xFF007749));
        tri(Offset.zero, Offset(0, h), Offset(w * 0.35, h * 0.5), Colors.black);
        break;
      case 'BRVM':
        rect(0, 0, 0.33, 1, const Color(0xFFF77F00)); rect(0.33, 0, 0.67, 1, Colors.white); rect(0.67, 0, 1, 1, const Color(0xFF009E60));
        break;
    }
  }
  @override
  bool shouldRepaint(covariant _FlagPainter old) => old.code != code;
}