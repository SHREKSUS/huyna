import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

// Кэш для JSON данных
List<HistoryItem>? _cachedHistories;

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage>
    with TickerProviderStateMixin {
  List<HistoryItem> _histories = [];
  int _currentStage = 0;
  AnimationController? _progressController;
  bool _isLoading = true;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _loadHistories();
  }

  Future<void> _loadHistories() async {
    // Используем кэш если доступен
    if (_cachedHistories != null) {
      if (mounted) {
        setState(() {
          _histories = _cachedHistories!;
          _isLoading = false;
          _currentStage = 0;
        });
        if (_histories.isNotEmpty) {
          _startProgressAnimation();
        }
      }
      return;
    }

    try {
      final String jsonString =
          await rootBundle.loadString('data/histories.json');
      final List<dynamic> jsonData = json.decode(jsonString);
      final loadedHistories = jsonData.map((item) => HistoryItem.fromJson(item)).toList();
      
      // Сохраняем в кэш
      _cachedHistories = loadedHistories;
      
      if (mounted) {
        setState(() {
          _histories = loadedHistories;
          _isLoading = false;
          _currentStage = 0; // Сброс на первую страницу
        });
        if (_histories.isNotEmpty) {
          _startProgressAnimation();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _startProgressAnimation() {
    if (_isDisposed || !mounted || _histories.isEmpty || _progressController == null) {
      return;
    }
    
    try {
      if (!_progressController!.isAnimating) {
        _progressController!.reset();
        _progressController!.forward().then((_) {
          if (!_isDisposed && mounted && _histories.isNotEmpty) {
            Future.delayed(const Duration(milliseconds: 500), () {
              if (!_isDisposed && mounted && _histories.isNotEmpty) {
                setState(() {
                  _currentStage = (_currentStage + 1) % _histories.length;
                });
                _startProgressAnimation();
              }
            });
          }
        }).catchError((error) {
          // Игнорируем ошибки анимации
        });
      }
    } catch (e) {
      // Игнорируем ошибки
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    try {
      _progressController?.stop();
      _progressController?.dispose();
    } catch (e) {
      // Игнорируем ошибки при dispose
    }
    _progressController = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_histories.isEmpty) {
      return const Scaffold(
        body: const Center(child: Text('Исторические данные недоступны')),
      );
    }

    // Безопасная проверка индекса
    if (_currentStage < 0 || _currentStage >= _histories.length) {
      setState(() {
        _currentStage = 0;
      });
    }

    final currentHistory = _histories[_currentStage];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'История Лиона',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              RichText(
                text: const TextSpan(
                  style: TextStyle(fontSize: 18, color: Colors.black87),
                  children: [
                    TextSpan(text: 'Лион - древняя '),
                    TextSpan(
                      text: 'столица Галлии',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                    TextSpan(text: ' с '),
                    TextSpan(
                      text: 'богатой историей более 2000 лет.',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Progress indicator
              Column(
                children: List.generate(_histories.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Stack(
                            children: [
                              Container(
                                height: 4,
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              if (index == _currentStage && _progressController != null)
                                AnimatedBuilder(
                                  animation: _progressController!,
                                  builder: (context, child) {
                                    return FractionallySizedBox(
                                      widthFactor: _progressController!.value,
                                      child: Container(
                                        height: 4,
                                        decoration: BoxDecoration(
                                          color: Colors.purple,
                                          borderRadius: BorderRadius.circular(2),
                                        ),
                                      ),
                                    );
                                  },
                                )
                              else if (index < _currentStage)
                                Container(
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: Colors.purple,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _histories[index].title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: index == _currentStage
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: index == _currentStage
                                ? Colors.purple
                                : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
              const SizedBox(height: 32),
              // History detail with image animation
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (child, animation) {
                    return ClipRect(
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(1.0, 0.0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    key: ValueKey(_currentStage),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey[100],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(12),
                            ),
                            child: currentHistory.image.isNotEmpty
                                ? Image.asset(
                                    currentHistory.image,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    cacheWidth: 800, // Кэшируем изображения с ограниченным размером для оптимизации
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        color: Colors.blue[100],
                                        child: const Icon(
                                          Icons.image,
                                          size: 100,
                                          color: Colors.blue,
                                        ),
                                      );
                                    },
                                  )
                                : Container(
                                    color: Colors.blue[100],
                                    child: const Icon(
                                      Icons.image,
                                      size: 100,
                                      color: Colors.blue,
                                    ),
                                  ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                currentHistory.title,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                currentHistory.timeRange,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                currentHistory.introduction,
                                style: const TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HistoryItem {
  final String title;
  final String timeRange;
  final String image;
  final String introduction;

  HistoryItem({
    required this.title,
    required this.timeRange,
    required this.image,
    required this.introduction,
  });

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      title: json['title'] ?? '',
      timeRange: json['timeRange'] ?? '',
      image: json['image'] ?? '',
      introduction: json['introduction'] ?? '',
    );
  }
}

