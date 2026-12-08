import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flame/components.dart';

import 'components/customer.dart';
import 'components/kitchen_room.dart';

class RestaurantGame extends FlameGame {
  RestaurantGame({
    required this.onStationTap,
    required this.onOrderAccepted,
    required this.dishEmoji,
  }) : super(
         camera: CameraComponent.withFixedResolution(width: 360, height: 560),
       );

  final void Function(String station) onStationTap;
  final VoidCallback onOrderAccepted;
  final String dishEmoji;

  bool _orderAccepted = false;

  bool get orderAccepted => _orderAccepted;

  @override
  Color backgroundColor() {
    return const Color(0xFFF3EADF);
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    camera.viewfinder.anchor = Anchor.topLeft;
    camera.viewfinder.position = Vector2.zero();

    await world.add(KitchenRoom(onStationTap: onStationTap));

    await world.add(
      Customer(
        dishEmoji: dishEmoji,
        onOrderAccepted: () {
          _orderAccepted = true;
          onOrderAccepted();
        },
      ),
    );
  }
}
