import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  GoogleMapController? _mapController;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _showAutofill = false;
  final List<String> _autofillSuggestions = [
    'Lyon Cathedral',
    'Place Bellecour',
    'Vieux Lyon',
    'Fourvière Hill',
    'Parc de la Tête d\'Or',
  ];

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (!mounted) return;
    final hasFocus = _searchFocusNode.hasFocus;
    if (_showAutofill != hasFocus) {
      setState(() {
        _showAutofill = hasFocus;
      });
    }
  }

  Future<void> _closePage() async {
    // Закрываем autofill если открыт
    if (_showAutofill && mounted) {
      _searchFocusNode.unfocus();
      await Future.delayed(const Duration(milliseconds: 50));
    }
    
    // Освобождаем контроллер карты перед закрытием (особенно важно для веба)
    if (_mapController != null && mounted) {
      try {
        _mapController!.dispose();
      } catch (e) {
        // Игнорируем ошибки при dispose
      }
      _mapController = null;
    }
    
    // Небольшая задержка для веб-версии, чтобы ресурсы успели освободиться
    await Future.delayed(const Duration(milliseconds: 100));
    
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _searchFocusNode.removeListener(_onFocusChange);
    _searchFocusNode.unfocus();
    _searchController.dispose();
    _searchFocusNode.dispose();
    // Контроллер уже должен быть освобожден в _closePage
    // Но на всякий случай освобождаем здесь тоже
    _mapController?.dispose();
    _mapController = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background map
          GoogleMap(
            onMapCreated: (controller) {
              if (mounted) {
                _mapController = controller;
              } else {
                controller.dispose();
              }
            },
            initialCameraPosition: const CameraPosition(
              target: LatLng(45.764043, 4.835659), // Lyon coordinates
              zoom: 12.0,
            ),
            myLocationEnabled: false, // Отключаем для лучшей производительности
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            zoomGesturesEnabled: true,
            scrollGesturesEnabled: true,
            tiltGesturesEnabled: false,
            rotateGesturesEnabled: true,
          ),
          // Search input box
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        _showAutofill ? 12 : 24,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          decoration: InputDecoration(
                            hintText: 'Поиск',
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            suffixIcon: const Icon(Icons.search),
                          ),
                        ),
                        if (_showAutofill) ...[
                          Divider(height: 1, color: Colors.grey[300]),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            constraints: const BoxConstraints(maxHeight: 200),
                            child: ListView.builder(
                              shrinkWrap: true,
                              physics: const ClampingScrollPhysics(),
                              itemCount: _autofillSuggestions.length,
                              itemBuilder: (context, index) {
                                return ListTile(
                                  dense: true,
                                  title: Text(
                                    _autofillSuggestions[index],
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  onTap: () {
                                    if (mounted) {
                                      _searchController.text =
                                          _autofillSuggestions[index];
                                      _searchFocusNode.unfocus();
                                    }
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Shrink button
          Positioned(
            top: 16,
            right: 16,
            child: SafeArea(
              child: IconButton(
                icon: const Icon(Icons.close),
                onPressed: _closePage,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

