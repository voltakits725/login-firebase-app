import 'package:flutter/material.dart';
import 'package:login_firebase/widgets/chat_widgets.dart';

class ChatBackground extends StatelessWidget {
  final Widget child;

  const ChatBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: RepaintBoundary(
            child: ColoredBox(
              color: ChatColors.background,
              child: CustomPaint(painter: _DoodlePainter()),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _DoodlePainter extends CustomPainter {
  const _DoodlePainter();

  static const _icons = [
    Icons.school_outlined,
    Icons.menu_book_outlined,
    Icons.edit_outlined,
    Icons.chat_bubble_outline,
    Icons.lightbulb_outline,
    Icons.star_border,
    Icons.music_note_outlined,
    Icons.coffee_outlined,
    Icons.camera_alt_outlined,
    Icons.favorite_border,
    Icons.calculate_outlined,
    Icons.science_outlined,
  ];
  static const _cell = 64.0;
  static const _size = 22.0;
  static const _color = Color(0x12000000);

  static final List<TextPainter> _painters = _icons.map((icon) {
    return TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: _size,
          color: _color,
        ),
      ),
    )..layout();
  }).toList();

  @override
  void paint(Canvas canvas, Size size) {
    final rows = (size.height / _cell).ceil() + 1;
    final cols = (size.width / _cell).ceil() + 1;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final i = (r * 7 + c * 3) % _painters.length;
        final painter = _painters[i];
        final dx = c * _cell + (r.isOdd ? _cell / 2 : 0);
        final dy = r * _cell + 12;
        final angle = ((r + c) % 5 - 2) * 0.2;
        canvas
          ..save()
          ..translate(dx, dy)
          ..rotate(angle);
        painter.paint(
          canvas,
          Offset(-painter.width / 2, -painter.height / 2),
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_DoodlePainter oldDelegate) => false;
}