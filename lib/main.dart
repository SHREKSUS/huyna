import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'pages/home_page.dart';
import 'pages/history_page.dart';
import 'pages/moments_page.dart';
import 'pages/recommendation_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Путеводитель по Лиону',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.purple,
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Используем ленивую инициализацию страниц для лучшей производительности
  late final List<Widget> _pages = [
    const HomePage(),
    const HistoryPage(),
    const MomentsPage(),
    const RecommendationPage(),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });
  }

  void _goToNextPage() {
    if (_currentPage < _pages.length - 1 && _pageController.hasClients) {
      final nextPage = _currentPage + 1;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goToPreviousPage() {
    if (_currentPage > 0 && _pageController.hasClients) {
      final previousPage = _currentPage - 1;
      _pageController.animateToPage(
        previousPage,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            scrollDirection: Axis.vertical,
            children: _pages,
            // Оптимизация: кэшируем все страницы для плавной навигации
            allowImplicitScrolling: false,
          ),
          // Кнопки навигации справа (вверх над вниз)
          Positioned(
            right: 20,
            top: 0,
            bottom: 0,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Кнопка вверх (назад)
                  IconButton(
                    icon: const Icon(Icons.arrow_upward, size: 32),
                    onPressed: _currentPage > 0 ? _goToPreviousPage : null,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.7),
                      disabledBackgroundColor: Colors.grey.withOpacity(0.3),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Кнопка вниз (вперед)
                  IconButton(
                    icon: const Icon(Icons.arrow_downward, size: 32),
                    onPressed: _currentPage < _pages.length - 1 ? _goToNextPage : null,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.7),
                      disabledBackgroundColor: Colors.grey.withOpacity(0.3),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Индикатор текущей страницы
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentPage == index
                        ? Colors.purple
                        : Colors.grey.withOpacity(0.5),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
