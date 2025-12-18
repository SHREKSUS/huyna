import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'map_page.dart';

// Кэш для комментариев
List<CommentItem>? _cachedComments;

class RecommendationPage extends StatefulWidget {
  const RecommendationPage({super.key});

  @override
  State<RecommendationPage> createState() => _RecommendationPageState();
}

class _RecommendationPageState extends State<RecommendationPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  GoogleMapController? _mapController;
  final List<GoogleMapController?> _recommendationMapControllers = [];
  final List<bool> _mapInitialized = [false, false, false, false]; // Отслеживаем инициализацию карт
  bool _thingsToDoExpanded = true;
  bool _budgetExpanded = true;
  bool _ratingExpanded = true;
  double _budgetValue = 50;
  int _selectedRating = 5;
  List<CommentItem> _comments = [];
  bool _isLoading = true;
  
  // Координаты Лиона и разных мест для рекомендаций
  static const LatLng _lyonCenter = LatLng(45.764043, 4.835659);
  final List<LatLng> _recommendationLocations = [
    const LatLng(45.7673, 4.8334), // Place 1
    const LatLng(45.7608, 4.8267), // Place 2
    const LatLng(45.7715, 4.8312), // Place 3
    const LatLng(45.7589, 4.8412), // Place 4
  ];

  @override
  void initState() {
    super.initState();
    _recommendationMapControllers.addAll([null, null, null, null]);
    _loadComments();
    // Ленивая загрузка карт: загружаем первую сразу, остальные с задержкой
    _initializeMapsLazily();
  }

  void _initializeMapsLazily() {
    // Загружаем первую карту сразу
    if (mounted) {
      setState(() {
        _mapInitialized[0] = true;
      });
    }
    // Остальные карты загружаем с задержками для оптимизации
    for (int i = 1; i < _mapInitialized.length; i++) {
      Future.delayed(Duration(milliseconds: 300 * i), () {
        if (mounted && !_mapInitialized[i]) {
          setState(() {
            _mapInitialized[i] = true;
          });
        }
      });
    }
  }
  
  @override
  void dispose() {
    // Останавливаем все контроллеры карт перед dispose
    _mapController?.dispose();
    _mapController = null;
    for (var i = 0; i < _recommendationMapControllers.length; i++) {
      _recommendationMapControllers[i]?.dispose();
      _recommendationMapControllers[i] = null;
    }
    _recommendationMapControllers.clear();
    super.dispose();
  }

  Future<void> _loadComments() async {
    // Используем кэш если доступен
    if (_cachedComments != null) {
      if (mounted) {
        setState(() {
          _comments = _cachedComments!;
          _isLoading = false;
        });
      }
      return;
    }

    try {
      final String jsonString =
          await rootBundle.loadString('data/comments.json');
      final List<dynamic> jsonData = json.decode(jsonString);
      final loadedComments = jsonData.map((item) => CommentItem.fromJson(item)).toList();
      
      // Сохраняем в кэш
      _cachedComments = loadedComments;
      
      if (mounted) {
        setState(() {
          _comments = loadedComments;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _navigateToMap(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const MapPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600;
    final isMobile = screenWidth < 600;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      drawer: isMobile ? _buildMobileDrawer() : null,
      body: SafeArea(
        child: Row(
          children: [
            // Sidebar - только для планшетов
            if (isTablet)
              Container(
                width: 300,
                color: Colors.grey[50],
                child: _buildSidebarContent(),
              ),
            // Main content
            Expanded(
              child: Column(
                children: [
                  // App bar для мобильных устройств
                  if (isMobile)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.menu),
                            onPressed: () {
                              _scaffoldKey.currentState?.openDrawer();
                            },
                          ),
                          const Expanded(
                            child: const Text(
                              'Рекомендации',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(width: 48), // Balance for menu icon
                        ],
                      ),
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(isMobile ? 16 : 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Map area
                          Stack(
                            children: [
                              GestureDetector(
                                onTap: () => _navigateToMap(context),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: SizedBox(
                                    height: isMobile ? 200 : 300,
                                    width: double.infinity,
                                    child: GoogleMap(
                                      onMapCreated: (controller) {
                                        _mapController = controller;
                                      },
                                      initialCameraPosition: CameraPosition(
                                        target: _lyonCenter,
                                        zoom: 13.0,
                                      ),
                                      zoomControlsEnabled: false,
                                      myLocationButtonEnabled: false,
                                      mapToolbarEnabled: false,
                                      scrollGesturesEnabled: false,
                                      zoomGesturesEnabled: false,
                                      tiltGesturesEnabled: false,
                                      rotateGesturesEnabled: false,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 16,
                                right: 16,
                                child: IconButton(
                                  icon: const Icon(Icons.open_in_full, color: Colors.white),
                                  onPressed: () => _navigateToMap(context),
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.purple,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: isMobile ? 24 : 32),
                          // Recommendations
                          Text(
                            'Рекомендовано вам',
                            style: TextStyle(
                              fontSize: isMobile ? 20 : 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: isMobile ? 180 : 200,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: 4,
                              itemBuilder: (context, index) {
                                return Container(
                                  width: isMobile ? 200 : 250,
                                  margin: const EdgeInsets.only(right: 16),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: Colors.grey[200],
                                  ),
                                  child: Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: SizedBox(
                                          width: double.infinity,
                                          height: double.infinity,
                                          child: _mapInitialized[index]
                                              ? GoogleMap(
                                                  key: ValueKey('map_$index'),
                                                  onMapCreated: (controller) {
                                                    if (index < _recommendationMapControllers.length) {
                                                      _recommendationMapControllers[index] = controller;
                                                    }
                                                  },
                                                  initialCameraPosition: CameraPosition(
                                                    target: index < _recommendationLocations.length
                                                        ? _recommendationLocations[index]
                                                        : _lyonCenter,
                                                    zoom: 14.0,
                                                  ),
                                                  zoomControlsEnabled: false,
                                                  myLocationButtonEnabled: false,
                                                  mapToolbarEnabled: false,
                                                  scrollGesturesEnabled: false,
                                                  zoomGesturesEnabled: false,
                                                  tiltGesturesEnabled: false,
                                                  rotateGesturesEnabled: false,
                                                )
                                              : Container(
                                                  color: Colors.grey[300],
                                                  child: const Center(
                                                    child: Icon(Icons.map, size: 40, color: Colors.grey),
                                                  ),
                                                ),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 0,
                                        left: 0,
                                        right: 0,
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Colors.transparent,
                                                Colors.black.withOpacity(0.7),
                                              ],
                                            ),
                                            borderRadius: const BorderRadius.vertical(
                                              bottom: Radius.circular(12),
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                'Рекомендация ${index + 1}',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: isMobile ? 14 : 16,
                                                ),
                                              ),
                                              Text(
                                                'Описание',
                                                style: TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: isMobile ? 11 : 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          SizedBox(height: isMobile ? 24 : 32),
                          // Comments
                          Text(
                            'Комментарии',
                            style: TextStyle(
                              fontSize: isMobile ? 20 : 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (_isLoading)
                            const CircularProgressIndicator()
                          else
                            ..._comments.map((comment) => _buildComment(comment, isMobile)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileDrawer() {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: const Text(
                'Фильтры',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: _buildSidebarContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebarContent() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSidebarSection(
          'Чем заняться',
          _thingsToDoExpanded,
          () => setState(() => _thingsToDoExpanded = !_thingsToDoExpanded),
          _thingsToDoExpanded
              ? Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildTag('Музеи'),
                    _buildTag('Рестораны'),
                    _buildTag('Парки'),
                    _buildTag('Шопинг'),
                  ],
                )
              : null,
        ),
        const SizedBox(height: 16),
        _buildSidebarSection(
          'Бюджет',
          _budgetExpanded,
          () => setState(() => _budgetExpanded = !_budgetExpanded),
          _budgetExpanded
              ? Column(
                  children: [
                    Text('€${_budgetValue.toInt()}'),
                    Slider(
                      value: _budgetValue,
                      min: 0,
                      max: 200,
                      onChanged: (value) {
                        setState(() => _budgetValue = value);
                      },
                    ),
                  ],
                )
              : null,
        ),
        const SizedBox(height: 16),
        _buildSidebarSection(
          'Рейтинг путешественников',
          _ratingExpanded,
          () => setState(() => _ratingExpanded = !_ratingExpanded),
          _ratingExpanded
              ? Column(
                  children: List.generate(4, (index) {
                    final rating = 5 - index;
                    return RadioListTile<int>(
                      title: Row(
                        children: List.generate(5, (starIndex) {
                          return Icon(
                            starIndex < rating
                                ? Icons.star
                                : Icons.star_border,
                            size: 20,
                          );
                        }),
                      ),
                      value: rating,
                      groupValue: _selectedRating,
                      onChanged: (value) {
                        setState(() => _selectedRating = value!);
                      },
                    );
                  }),
                )
              : null,
        ),
      ],
    );
  }

  Widget _buildSidebarSection(
    String title,
    bool isExpanded,
    VoidCallback onToggle,
    Widget? content,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
                onPressed: onToggle,
              ),
            ],
          ),
          if (content != null && isExpanded) ...[
            const SizedBox(height: 12),
            content,
          ],
        ],
      ),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.purple[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14),
      ),
    );
  }

  Widget _buildComment(CommentItem comment, bool isMobile) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            comment.question,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isMobile ? 14 : 16,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: isMobile ? 20 : 24,
                backgroundImage: AssetImage(comment.userAvatar),
                onBackgroundImageError: (exception, stackTrace) {
                  // Handle error if image not found
                },
                child: comment.userAvatar.isEmpty
                    ? const Icon(Icons.person)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comment.username,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      comment.comment,
                      style: TextStyle(fontSize: isMobile ? 13 : 14),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.favorite, color: Colors.red, size: 20),
                  const SizedBox(width: 4),
                  Text(
                    '${comment.likes}',
                    style: TextStyle(fontSize: isMobile ? 12 : 14),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CommentItem {
  final String question;
  final String userAvatar;
  final String username;
  final String comment;
  final int likes;

  CommentItem({
    required this.question,
    required this.userAvatar,
    required this.username,
    required this.comment,
    required this.likes,
  });

  factory CommentItem.fromJson(Map<String, dynamic> json) {
    return CommentItem(
      question: json['question'] ?? '',
      userAvatar: json['userAvatar'] ?? '',
      username: json['username'] ?? '',
      comment: json['comment'] ?? '',
      likes: json['likes'] ?? 0,
    );
  }
}
