import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final centerX = size.width / 2;
    final centerY = size.height / 2;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2D1B4E), Color(0xFF4A2870), Color(0xFF2D1B4E)],
          ),
        ),
        child: Stack(
          children: [
            // Розовые линии под буквами
            // _buildLine(centerX - 100, centerY - 220, -45),
            // _buildLine(centerX + 50, centerY - 180, -45),
            // _buildLine(centerX + 250, centerY - 240, -45),
            // _buildLine(centerX + 400, centerY - 200, -45),

            // Центрированный текст LYON
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildLetter('L'),
                  const SizedBox(width: 8),
                  _buildLetter('y'),
                  const SizedBox(width: 8),
                  _buildLetterO(),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: _buildLetter('N'),
                  ),
                ],
              ),
            ),

            // Розовые линии строгие
            _buildLineWidth(centerX - 140, centerY + 40, -45, 200),
            _buildLineWidth(centerX - 555, centerY + 350, -45, 150),
            _buildLineWidth(centerX + 430, centerY - 485, -45, 315),
            _buildLineWidth(centerX + 170, centerY + 20, -45, 150),
            _buildLineWidth(centerX - 245, centerY - 85, -45, 100),

            // Розовые размытые
            _buildLine(centerX - 40, centerY - 420, -45),
            _buildLine(centerX + 40, centerY + 270, -45),
            _buildLine(centerX - 600, centerY + 70, -45),
            _buildLine(centerX + 490, centerY - 110, -45),
            // _buildLine(centerX - 50, centerY + 200, -45),
            // _buildLine(centerX + 150, centerY + 220, -45),
            // _buildLine(centerX + 350, centerY + 190, -45),
          ],
        ),
      ),
    );
  }

  Widget _buildLetter(String letter) {
    return Text(
      letter,
      style: const TextStyle(
        fontSize: 180,
        fontWeight: FontWeight.bold,
        color: Colors.white,
        fontFamily: 'Arial',
        height: 1.0,
      ),
    );
  }

  Widget _buildLetterO() {
    return Stack(
      children: [
        // Буква O как контур
        Positioned(
          // left: 10,
          // top: 10,
          child: Text(
            'O',
            style: TextStyle(
              fontSize: 175,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'Arial',
              height: 1.0,
              // foreground: Paint()
              //   ..style = PaintingStyle.stroke
              //   ..strokeWidth = 8
              //   ..color = Colors.white,
            ),
          ),
        ),
        // Заполнение буквы O изображением
        Positioned(
          left: -10,
          top: -17,
          child: ClipPath(
            clipper: OLetterClipper(),
            child: Container(
              width: 140,
              height: 200,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(
                    'https://images.unsplash.com/photo-1524396309943-e03f5249f002?w=400',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLine(double left, double top, double angle) {
    return Positioned(
      left: left,
      top: top,
      child: Transform.rotate(
        angle: angle * 3.14159 / 180,
        child: Container(
          width: 200,
          height: 8,
          decoration: BoxDecoration(
            color: const Color.fromARGB(10, 250, 30, 100),
            borderRadius: BorderRadius.circular(4),
            boxShadow: [
              BoxShadow(
                color: const Color.fromARGB(100, 250, 30, 100),
                blurRadius: 12,
                spreadRadius: 8,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLineWidth(double left, double top, double angle, double width) {
    return Positioned(
      left: left,
      top: top,
      child: Transform.rotate(
        angle: angle * 3.14159 / 180,
        child: Container(
          width: width,
          height: 8,
          decoration: BoxDecoration(
            color: const Color(0xFFE91E63),
            borderRadius: BorderRadius.circular(4),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFE91E63).withOpacity(0.5),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Кастомный clipper для буквы O
class OLetterClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    // Внешний овал
    final outerRect = Rect.fromLTWH(10, 20, 120, 160);
    path.addOval(outerRect);

    // Внутренний овал (вырезаем центр)
    final innerRect = Rect.fromLTWH(40, 50, 60, 100);
    path.addOval(innerRect);

    path.fillType = PathFillType.evenOdd;

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
