import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class WaterComponent extends Component {
  final Vector2 screenSize;
  double tilt = 0.0;

  WaterComponent({required this.screenSize});

  void setTilt(double value) {
    tilt = value.clamp(-1.0, 1.0);
  }

  double _calculateDelta() {
    final maxDelta = screenSize.x * 0.4;
    final delta = tilt * maxDelta;
    return delta;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final waterHeight = screenSize.y * (2 / 3);
    final baseY = screenSize.y - waterHeight;

    final delta = _calculateDelta();

    // final leftY = baseY - delta;
    // final rightY = baseY + delta;

    final paint = Paint()
      ..color = Colors.blue.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, baseY - delta)
      ..lineTo(screenSize.x, baseY+ delta)
      ..lineTo(screenSize.x, screenSize.y)
      ..lineTo(0, screenSize.y)
      ..close();

    canvas.drawPath(path, paint);
  }
}
