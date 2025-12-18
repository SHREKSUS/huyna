import 'package:flutter/material.dart';
import 'dart:async';

class MomentsPage extends StatefulWidget {
  const MomentsPage({super.key});

  @override
  State<MomentsPage> createState() => _MomentsPageState();
}

class _MomentsPageState extends State<MomentsPage> {
  late ScrollController _leftScrollController;
  late ScrollController _rightScrollController;
  Timer? _scrollTimer;
  double _leftScrollPosition = 0;
  double _rightScrollPosition = 0;
  
  // Список изображений для галереи
  final List<String> _leftGalleryImages = [
    'assets/history1.jpg',
    'assets/history2.jpg',
    'assets/history3.jpg',
    'assets/history4.jpg',
    'assets/history6.jpg',
    'assets/history7.jpg',
    'assets/history8.jpg',
    'assets/history9.jpg',
    'assets/history10.jpg',
    'assets/history11.jpg',
    'assets/history12.jpg',
  ];
  
  final List<String> _rightGalleryImages = [
    'assets/history12.jpg',
    'assets/history11.jpg',
    'assets/history10.jpg',
    'assets/history9.jpg',
    'assets/history8.jpg',
    'assets/history7.jpg',
    'assets/history6.jpg',
    'assets/history4.jpg',
    'assets/history3.jpg',
    'assets/history2.jpg',
    'assets/history1.jpg',
  ];

  @override
  void initState() {
    super.initState();
    _leftScrollController = ScrollController();
    _rightScrollController = ScrollController();
    
    // Запускаем анимацию после первого кадра с небольшой задержкой
    // чтобы убедиться, что все контроллеры готовы
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        // Добавляем небольшую задержку для стабильности
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            // Инициализируем правую колонку с максимальной позиции для прокрутки вверх
            if (_rightScrollController.hasClients && 
                _rightScrollController.position.hasContentDimensions) {
              _rightScrollPosition = _rightScrollController.position.maxScrollExtent;
              _rightScrollController.jumpTo(_rightScrollPosition);
            }
            _startScrolling();
          }
        });
      }
    });
  }

  void _startScrolling() {
    // Проверяем, что контроллеры готовы перед запуском
    if (!_leftScrollController.hasClients || !_rightScrollController.hasClients) {
      // Если контроллеры еще не готовы, пробуем еще раз через некоторое время
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          _startScrolling();
        }
      });
      return;
    }
    
    // Используем Timer вместо AnimationController для лучшей производительности в вебе
    const scrollSpeed = 1.2; // пикселей за обновление (увеличено для более быстрой прокрутки)
    const updateInterval = Duration(milliseconds: 30); // Обновляем чаще для более плавной и быстрой прокрутки
    
    _scrollTimer = Timer.periodic(updateInterval, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      
      try {
        if (_leftScrollController.hasClients && 
            _leftScrollController.position.hasContentDimensions &&
            _leftScrollController.position.maxScrollExtent > 0) {
          final maxScroll = _leftScrollController.position.maxScrollExtent;
          _leftScrollPosition += scrollSpeed;
          // Используем модульную арифметику для бесконечной прокрутки
          if (_leftScrollPosition >= maxScroll) {
            _leftScrollPosition = _leftScrollPosition % maxScroll;
          }
          // Проверяем, что позиция в допустимых пределах
          final safePosition = _leftScrollPosition.clamp(0.0, maxScroll);
          // Используем animateTo только если разница значительна, иначе jumpTo
          if ((_leftScrollController.offset - safePosition).abs() > 1.0) {
            _leftScrollController.jumpTo(safePosition);
          }
        }
      } catch (e) {
        // Игнорируем ошибки при прокрутке
      }
      
      try {
        if (_rightScrollController.hasClients && 
            _rightScrollController.position.hasContentDimensions &&
            _rightScrollController.position.maxScrollExtent > 0) {
          final maxScroll = _rightScrollController.position.maxScrollExtent;
          _rightScrollPosition -= scrollSpeed;
          // Используем модульную арифметику для бесконечной прокрутки вверх
          if (_rightScrollPosition <= 0) {
            _rightScrollPosition = maxScroll;
          }
          // Проверяем, что позиция в допустимых пределах
          final safePosition = _rightScrollPosition.clamp(0.0, maxScroll);
          // Обновляем позицию прокрутки
          if ((_rightScrollController.offset - safePosition).abs() > 0.5) {
            _rightScrollController.jumpTo(safePosition);
          }
        }
      } catch (e) {
        // Игнорируем ошибки при прокрутке
      }
    });
  }

  @override
  void dispose() {
    _scrollTimer?.cancel();
    _leftScrollController.dispose();
    _rightScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Незабываемые',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Моменты в Лионе',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Откройте для себя красоту и очарование Лиона глазами наших посетителей.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              // Statistics
              Row(
                children: [
                  Expanded(
                    child: _buildStatistic('Посетители', '1,234,567'),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _buildStatistic('Фотографии', '89,012'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
                child: const Text('Исследовать'),
              ),
              const SizedBox(height: 24),
              // Photo galleries
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: _buildPhotoGallery(_leftScrollController, true),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 1,
                      child: _buildPhotoGallery(_rightScrollController, false),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatistic(String label, String number) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            number,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoGallery(ScrollController controller, bool isLeft) {
    final images = isLeft ? _leftGalleryImages : _rightGalleryImages;
    // Используем меньший список и переиспользуем его для бесконечной прокрутки
    // Это более эффективно, чем создавать 50 элементов
    const itemCount = 20; // Достаточно для видимой области
    
    return ListView.builder(
      controller: controller,
      scrollDirection: Axis.vertical,
      physics: const NeverScrollableScrollPhysics(), // Отключаем ручную прокрутку
      itemCount: itemCount,
      shrinkWrap: false,
      cacheExtent: 500, // Кэшируем больше элементов для плавности
      itemBuilder: (context, index) {
        final imageIndex = index % images.length;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 150,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              images[imageIndex],
              fit: BoxFit.cover,
              width: double.infinity,
              cacheWidth: 400, // Кэшируем изображения с ограниченным размером
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.blue[100],
                  child: const Center(
                    child: Icon(Icons.image, size: 50, color: Colors.blue),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

