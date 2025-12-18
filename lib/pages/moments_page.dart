import 'package:flutter/material.dart';

class MomentsPage extends StatefulWidget {
  const MomentsPage({super.key});

  @override
  State<MomentsPage> createState() => _MomentsPageState();
}

class _MomentsPageState extends State<MomentsPage>
    with SingleTickerProviderStateMixin {
  late ScrollController _leftScrollController;
  late ScrollController _rightScrollController;
  late AnimationController _animationController;
  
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
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    
    _startScrolling();
  }

  void _startScrolling() {
    _animationController.addListener(() {
      if (_leftScrollController.hasClients) {
        _leftScrollController.animateTo(
          _animationController.value * 2000,
          duration: const Duration(milliseconds: 100),
          curve: Curves.linear,
        );
      }
      if (_rightScrollController.hasClients) {
        _rightScrollController.animateTo(
          (1 - _animationController.value) * 2000,
          duration: const Duration(milliseconds: 100),
          curve: Curves.linear,
        );
      }
    });
  }

  @override
  void dispose() {
    _leftScrollController.dispose();
    _rightScrollController.dispose();
    _animationController.dispose();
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
                  children: [
                    Expanded(
                      child: _buildPhotoGallery(_leftScrollController, true),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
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
    // Создаем дубликаты для бесконечной прокрутки
    final extendedImages = List.generate(20, (index) => images[index % images.length]);
    
    return ListView.builder(
      controller: controller,
      scrollDirection: Axis.vertical,
      itemCount: extendedImages.length,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 150,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              extendedImages[index],
              fit: BoxFit.cover,
              width: double.infinity,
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

