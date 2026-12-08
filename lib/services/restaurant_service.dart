
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../models/restaurant.dart';

class RestaurantService {
  static const String _apiUrl =
      'https://overpass.openstreetmap.fr/api/interpreter';

  Future<List<Restaurant>> getNearbyRestaurants(
    LatLng location, {
    int radius = 2000,
  }) async {
    final query = '''
      [out:json][timeout:25];
      nwr["amenity"~"^(restaurant|cafe|fast_food)\$"]
      (around:$radius,${location.latitude},${location.longitude});
      out center;
    ''';

    final response = await http.post(
    Uri.parse(_apiUrl),
    headers: {
        'User-Agent': 'PokushaiApp/1.0 (Android; com.pokushai.stol)',
        'Accept': 'application/json',
        'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: {'data': query},
    ).timeout(const Duration(seconds: 40));

    final data = jsonDecode(
      utf8.decode(response.bodyBytes),
    ) as Map<String, dynamic>;

    final elements = data['elements'] as List<dynamic>;
    final restaurants = <Restaurant>[];

    for (final element in elements) {
      final item = element as Map<String, dynamic>;

      final tags =
          item['tags'] as Map<String, dynamic>? ?? {};

      final center =
          item['center'] as Map<String, dynamic>?;

      final latitude =
          (item['lat'] ?? center?['lat']) as num?;

      final longitude =
          (item['lon'] ?? center?['lon']) as num?;

      if (latitude == null || longitude == null) {
        continue;
      }

      final name = tags['name']?.toString();

      if (name == null || name.trim().isEmpty) {
        continue;
      }

      final distance = Geolocator.distanceBetween(
        location.latitude,
        location.longitude,
        latitude.toDouble(),
        longitude.toDouble(),
      );

      final address = [
        tags['addr:street'],
        tags['addr:housenumber'],
      ].whereType<String>().join(' ');

      restaurants.add(
        Restaurant(
          id: '${item['type']}-${item['id']}',
          name: name,
          type: tags['amenity']?.toString() ?? 'restaurant',
          cuisine: tags['cuisine']?.toString() ?? '',
          address: address,
          location: LatLng(
            latitude.toDouble(),
            longitude.toDouble(),
          ),
          distance: distance,
        ),
      );
    }

    restaurants.sort(
      (a, b) => a.distance.compareTo(b.distance),
    );

    return restaurants;
  }
}

