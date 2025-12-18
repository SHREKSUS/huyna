import 'package:flutter/material.dart';
import 'dart:math' as math;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with TickerProviderStateMixin {
  late List<AnimationController> _letterControllers;
  late List<Animation<Offset>> _letterAnimations;
  late List<Animation<double>> _letterFadeAnimations;
  
  late List<AnimationController> _lineControllers;
  late List<Animation<Offset>> _lineAnimations;
  late List<Animation<double>> _lineFadeAnimations;

  @override
  void initState() {
    super.initState();
    
    // Initialize letter animations
    _letterControllers = List.generate(4, (index) => AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    ));
    
    _letterAnimations = _letterControllers.map((controller) {
      return Tween<Offset>(
        begin: const Offset(0, 0),
        end: Offset(
          (math.Random().nextDouble() - 0.5) * 200,
          (math.Random().nextDouble() - 0.5) * 200,
        ),
      ).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.easeOut,
      ));
    }).toList();
    
    _letterFadeAnimations = _letterControllers.map((controller) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeIn),
      );
    }).toList();
    
    // Initialize line animations (9 lines total: 5 above, 4 below)
    _lineControllers = List.generate(9, (index) => AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    ));
    
    _lineAnimations = _lineControllers.map((controller) {
      return Tween<Offset>(
        begin: const Offset(0, 0),
        end: Offset(
          (math.Random().nextDouble() - 0.5) * 300,
          (math.Random().nextDouble() - 0.5) * 300,
        ),
      ).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.easeOut,
      ));
    }).toList();
    
    _lineFadeAnimations = _lineControllers.map((controller) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeIn),
      );
    }).toList();
    
    _startAnimations();
  }

  void _startAnimations() {
    // Animate letters sequentially
    for (int i = 0; i < 4; i++) {
      Future.delayed(Duration(milliseconds: i * 200), () {
        if (mounted && i < _letterControllers.length) {
          try {
            _letterControllers[i].forward();
          } catch (e) {
            // Игнорируем ошибки если контроллер уже disposed
          }
        }
      });
    }
    
    // Animate lines sequentially after letters
    for (int i = 0; i < 9; i++) {
      Future.delayed(Duration(milliseconds: 800 + i * 100), () {
        if (mounted && i < _lineControllers.length) {
          try {
            _lineControllers[i].forward();
          } catch (e) {
            // Игнорируем ошибки если контроллер уже disposed
          }
        }
      });
    }
  }

  @override
  void dispose() {
    for (var controller in _letterControllers) {
      try {
        controller.stop();
        controller.dispose();
      } catch (e) {
        // Игнорируем ошибки при dispose
      }
    }
    for (var controller in _lineControllers) {
      try {
        controller.stop();
        controller.dispose();
      } catch (e) {
        // Игнорируем ошибки при dispose
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF6B46C1), // Purple background
      child: Stack(
        children: [
          // Simple LYON text at the top - full width and centered vertically
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: double.infinity,
                child: Text(
                  'LYON',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 8,
                  ),
                ),
              ),
            ),
          ),
          // Lines above letters (5 lines)
          ...List.generate(5, (index) {
            return Positioned(
              left: 100 + index * 150,
              top: 100 + index * 50,
              child: SlideTransition(
                position: _lineAnimations[index],
                child: FadeTransition(
                  opacity: _lineFadeAnimations[index],
                  child: Transform.rotate(
                    angle: -0.3,
                    child: Container(
                      width: 200,
                      height: 2,
                      color: Colors.white.withOpacity(0.6),
                    ),
                  ),
                ),
              ),
            );
          }),
          
          // Letters
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLetter('L', 0),
                _buildLetter('Y', 1),
                _buildLetter('O', 2),
                _buildLetter('N', 3),
              ],
            ),
          ),
          
          // Lines below letters (4 lines)
          ...List.generate(4, (index) {
            return Positioned(
              left: 150 + index * 180,
              top: MediaQuery.of(context).size.height - 200 - index * 60,
              child: SlideTransition(
                position: _lineAnimations[5 + index],
                child: FadeTransition(
                  opacity: _lineFadeAnimations[5 + index],
                  child: Transform.rotate(
                    angle: 0.3,
                    child: Container(
                      width: 200,
                      height: 2,
                      color: Colors.white.withOpacity(0.6),
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLetter(String letter, int index) {
    return SlideTransition(
      position: _letterAnimations[index],
      child: FadeTransition(
        opacity: _letterFadeAnimations[index],
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          child: letter == 'O'
              ? Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(
                      letter,
                      style: const TextStyle(
                        fontSize: 120,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    // Image overlay for 'O'
                    ClipOval(
                      child: Image.asset(
                        'assets/history1.jpg',
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 80,
                            height: 80,
                            color: Colors.blue.withOpacity(0.5),
                            child: const Icon(Icons.image, color: Colors.white),
                          );
                        },
                      ),
                    ),
                  ],
                )
              : Text(
                  letter,
                  style: const TextStyle(
                    fontSize: 120,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }
}

