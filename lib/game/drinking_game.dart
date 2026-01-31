import 'dart:async';
import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../components/water_component.dart';
import '../components/topping_component.dart';
import '../components/sensor_manager.dart';

class DrinkingGame extends FlameGame with HasCollisionDetection {
  late WaterComponent water;
  late SensorManager sensorManager;
  final List<ToppingComponent> toppings = [];

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Khởi tạo sensor manager để đọc cảm biến nghiêng
    sensorManager = SensorManager();
    await sensorManager.initialize();

    // Tạo nước fill toàn bộ màn hình
    water = WaterComponent();
    water.size = size;
    water.position = Vector2.zero();
    add(water);

    // Tạo một số topping ngẫu nhiên
    _createToppings();

    // Lắng nghe sự thay đổi của cảm biến
    sensorManager.tiltStream.listen((tilt) {
      _updatePhysics(tilt.dx, tilt.dy);
    });
  }

  void _createToppings() {
    final random = math.Random();
    final toppingTypes = ['strawberry', 'cherry', 'bubble', 'ice'];
    
    // Tạo topping ngẫu nhiên trong phần nước (2/3 dưới màn hình)
    // Nước đầy từ dưới lên, nên topping nên ở phần dưới
    final waterLevel = 2.0 / 3.0;
    final waterTop = size.y * (1 - waterLevel); // Vị trí mặt nước khi không nghiêng
    
    for (int i = 0; i < 12; i++) {
      final topping = ToppingComponent(
        type: toppingTypes[random.nextInt(toppingTypes.length)],
        initialX: random.nextDouble() * size.x,
        initialY: waterTop + random.nextDouble() * (size.y * waterLevel * 0.8), // Trong phần nước
        screenWidth: size.x,
        screenHeight: size.y,
      );
      toppings.add(topping);
      add(topping);
    }
  }

  double currentTiltX = 0.0;
  double currentTiltY = 0.0;

  void _updatePhysics(double tiltX, double tiltY) {
    // Lưu giá trị nghiêng hiện tại
    currentTiltX = tiltX;
    currentTiltY = tiltY;
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    // Cập nhật góc nghiêng của nước mỗi frame
    water.updateTilt(currentTiltX, currentTiltY);

    // Cập nhật vật lý của các topping mỗi frame
    for (final topping in toppings) {
      topping.updatePhysics(currentTiltX, currentTiltY, water.waterLevel);
    }
  }

  @override
  void onRemove() {
    sensorManager.dispose();
    super.onRemove();
  }
}
