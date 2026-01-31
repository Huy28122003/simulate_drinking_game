import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class WaterComponent extends PositionComponent {
  double tiltX = 0.0;
  double tiltY = 0.0;
  double waterLevel = 2.0 / 3.0; // Nước đầy 2/3 màn hình
  double maxTilt = 0.5; // Độ nghiêng tối đa

  @override
  void render(Canvas canvas) {
    // Tính toán góc nghiêng của mặt nước
    final tiltAngle = math.atan2(tiltY, tiltX);
    final tiltMagnitude = math.min(
      math.sqrt(tiltX * tiltX + tiltY * tiltY),
      maxTilt,
    );

    // Vẽ nước với hiệu ứng nghiêng - fill toàn bộ màn hình
    final waterPaint = Paint()
      ..color = Colors.blue.withOpacity(0.7)
      ..style = PaintingStyle.fill;

    // Tính toán vị trí mặt nước dựa trên độ nghiêng
    // Màn hình có chiều cao = size.y, nước đầy 2/3 từ DƯỚI LÊN
    final waterHeight = size.y * waterLevel;
    // Mặt nước ở vị trí: từ đáy màn hình lên waterHeight
    final centerY = size.y - waterHeight;

    // Tính toán các điểm của mặt nước nghiêng
    // Khi nghiêng sang phải (tiltX > 0), nước đổ sang phải (rightY cao hơn = gần đáy hơn)
    // tiltX: nghiêng trái/phải, tiltY: nghiêng trước/sau
    final tiltOffsetX = tiltX * size.x * 0.4; // Độ nghiêng ngang
    final tiltOffsetY = tiltY * size.y * 0.2; // Độ nghiêng dọc

    final leftY = centerY - tiltOffsetX + tiltOffsetY;
    final rightY = centerY + tiltOffsetX + tiltOffsetY;

    // Giới hạn trong phạm vi màn hình
    final topBound = 0.0;
    final bottomBound = size.y;
    final clampedLeftY = math.max(topBound, math.min(bottomBound, leftY));
    final clampedRightY = math.max(topBound, math.min(bottomBound, rightY));

    // Vẽ hình nước từ ĐÁY MÀN HÌNH LÊN đến mặt nước nghiêng
    final waterPath = Path();
    waterPath.moveTo(0, size.y); // Góc dưới trái
    waterPath.lineTo(size.x, size.y); // Góc dưới phải
    waterPath.lineTo(size.x, clampedRightY); // Điểm phải của mặt nước
    waterPath.lineTo(0, clampedLeftY); // Điểm trái của mặt nước
    waterPath.close();

    canvas.drawPath(waterPath, waterPaint);

    // Vẽ hiệu ứng sóng trên mặt nước
    final wavePaint = Paint()
      ..color = Colors.blue.withOpacity(0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    // Vẽ đường mặt nước với hiệu ứng sóng động
    final wavePath = Path();
    final time = DateTime.now().millisecondsSinceEpoch / 1000.0;

    wavePath.moveTo(0, clampedLeftY);

    for (double x = 0; x <= size.x; x += 5) {
      final t = x / size.x;
      final y = clampedLeftY + (clampedRightY - clampedLeftY) * t;
      // Thêm hiệu ứng sóng động
      final wave = math.sin(x * 0.02 + time * 3) * 3;
      wavePath.lineTo(x, y + wave);
    }

    canvas.drawPath(wavePath, wavePaint);
  }

  void updateTilt(double x, double y) {
    tiltX = x;
    tiltY = y;
  }

  @override
  bool get debugMode => false;
}
