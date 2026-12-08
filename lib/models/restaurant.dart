
import 'package:latlong2/latlong.dart';

class Restaurant {
  final String id;
  final String name;
  final String type;
  final String cuisine;
  final String address;
  final LatLng location;
  final double distance;

  const Restaurant({
    required this.id,
    required this.name,
    required this.type,
    required this.cuisine,
    required this.address,
    required this.location,
    required this.distance,
  });

  String get typeLabel {
    switch (type) {
      case 'cafe':
        return 'Кафе';
      case 'fast_food':
        return 'Быстрое питание';
      default:
        return 'Ресторан';
    }
  }

  String get distanceLabel {
    if (distance < 1000) {
      return '${distance.round()} м';
    }

    return '${(distance / 1000).toStringAsFixed(1)} км';
  }
}
