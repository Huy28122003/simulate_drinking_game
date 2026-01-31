import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:simulate_drinking_game/components/sensor_manager.dart';
import '../components/water_component.dart';

class DrinkingGame extends FlameGame {
  late WaterComponent water;
  late final SensorManager _sensorManager;
  double currentTilt = 0.0;

  @override
  Color backgroundColor() => Colors.white;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    water = WaterComponent(screenSize: size);

    add(water);
    _sensorManager = SensorManager();

    await _sensorManager.initialize();
    _sensorManager.tiltStream.listen((tilt)
    {
      currentTilt = tilt.dx;

      print("dx ${tilt.dx>0? "left": "right"}  ---- Intensity: ${tilt.dx}");
    });
  }

  @override
  void update(double dt) {
    super.update(dt);

    water.setTilt(currentTilt);
  }

  @override
  void onRemove() {
    _sensorManager.dispose();
    super.onRemove();
  }
}
