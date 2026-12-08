
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../models/restaurant.dart';
import '../services/restaurant_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  final RestaurantService _restaurantService = RestaurantService();

  LatLng? _userLocation;
  List<Restaurant> _restaurants = [];

  bool _isLoading = false;
  bool _isLoadingRestaurants = false;

  String _status = 'Определяем местоположение...';

  static const Color accentColor = Color(0xFFC4492A);
  static const Color backgroundColor = Color(0xFFFFFAF3);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _getLocation();
      }
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _setStatus(String status) {
    if (!mounted) return;

    setState(() {
      _status = status;
    });
  }

  Future<void> _getLocation() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _status = 'Определяем местоположение...';
    });

    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _setStatus('Включите геолокацию');
        return;
      }

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _setStatus('Нет доступа к геолокации');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      if (!mounted) return;

      final location = LatLng(
        position.latitude,
        position.longitude,
      );

      setState(() {
        _userLocation = location;
      });

      _mapController.move(location, 15);

      await _loadRestaurants(location);
    } catch (error) {
      debugPrint('Location error: $error');
      _setStatus('Ошибка геолокации: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadRestaurants(LatLng location) async {
    if (_isLoadingRestaurants) return;

    setState(() {
      _isLoadingRestaurants = true;
      _status = 'Ищем заведения...';
    });

    try {
      final restaurants =
          await _restaurantService.getNearbyRestaurants(
        location,
        radius: 1000,
      );

      if (!mounted) return;

      setState(() {
        _restaurants = restaurants;
        _status = 'Заведений рядом: ${restaurants.length}';
      });
    } catch (error) {
      debugPrint('Restaurant error: $error');
      _setStatus('Ошибка загрузки: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingRestaurants = false;
        });
      }
    }
  }

  void _showRestaurant(Restaurant restaurant) {
    showModalBottomSheet(
      context: context,
      backgroundColor: backgroundColor,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  restaurant.typeLabel,
                  style: const TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  restaurant.name,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text('Расстояние: ${restaurant.distanceLabel}'),
                if (restaurant.address.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('Адрес: ${restaurant.address}'),
                ],
                if (restaurant.cuisine.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Кухня: ${restaurant.cuisine.replaceAll(';', ', ')}',
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: null,
                    child: const Text('Меню — скоро'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: const MapOptions(
            initialCenter: LatLng(55.7558, 37.6173),
            initialZoom: 14,
            minZoom: 3,
            maxZoom: 19,
          ),
          children: [
            TileLayer(
              urlTemplate:
                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.pokushai.stol',
            ),
            MarkerLayer(
              markers: [
                ..._restaurants.map(
                  (restaurant) => Marker(
                    point: restaurant.location,
                    width: 40,
                    height: 40,
                    child: GestureDetector(
                      onTap: () => _showRestaurant(restaurant),
                      child: Container(
                        decoration: BoxDecoration(
                          color: accentColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          restaurant.type == 'cafe'
                              ? Icons.local_cafe
                              : Icons.restaurant,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_userLocation != null)
                  Marker(
                    point: _userLocation!,
                    width: 26,
                    height: 26,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 4,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Card(
            color: backgroundColor,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  if (_isLoadingRestaurants)
                    const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  else
                    const Icon(
                      Icons.restaurant,
                      color: accentColor,
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _status,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Обновить рестораны',
                    onPressed: _userLocation == null ||
                            _isLoadingRestaurants ||
                            _isLoading
                        ? null
                        : () => _loadRestaurants(_userLocation!),
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          right: 16,
          bottom: 40,
          child: FloatingActionButton(
            backgroundColor: backgroundColor,
            foregroundColor: accentColor,
            tooltip: 'Моё местоположение',
            onPressed: _isLoading || _isLoadingRestaurants
                ? null
                : _getLocation,
            child: const Icon(Icons.my_location),
          ),
        ),
        const Positioned(
          bottom: 4,
          right: 4,
          child: ColoredBox(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(4),
              child: Text(
                '© OpenStreetMap contributors',
                style: TextStyle(fontSize: 10),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
