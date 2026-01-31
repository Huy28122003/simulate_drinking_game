import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class ToppingComponent extends PositionComponent {
  final String type;
  final double initialX;
  final double initialY;
  final double screenWidth;
  final double screenHeight;
  
  double velocityX = 0.0;
  double velocityY = 0.0;
  final double radius = 15.0;
  final double gravity = 0.5;
  final double friction = 0.95;
  final double bounce = 0.2;

  ToppingComponent({
    required this.type,
    required this.initialX,
    required this.initialY,
    required this.screenWidth,
    required this.screenHeight,
  }) : super(
          position: Vector2(initialX, initialY),
          size: Vector2(30, 30),
        );

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);

    final paint = Paint()..style = PaintingStyle.fill;

    // Vẽ topping dựa trên loại
    switch (type) {
      case 'strawberry':
        paint.color = Colors.red;
        canvas.drawCircle(Offset.zero, radius, paint);
        // Vẽ lá
        paint.color = Colors.green;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(0, -radius), width: 8, height: 6),
          paint,
        );
        break;
      case 'cherry':
        paint.color = Colors.red.shade700;
        canvas.drawCircle(Offset.zero, radius, paint);
        // Vẽ cuống
        paint.color = Colors.brown;
        paint.strokeWidth = 2;
        paint.style = PaintingStyle.stroke;
        canvas.drawLine(Offset(0, -radius), Offset(0, -radius - 4), paint);
        break;
      case 'bubble':
        paint.color = Colors.white.withOpacity(0.8);
        canvas.drawCircle(Offset.zero, radius, paint);
        // Vẽ highlight
        paint.color = Colors.white;
        canvas.drawCircle(Offset(-radius * 0.3, -radius * 0.3), radius * 0.3, paint);
        break;
      case 'ice':
        paint.color = Colors.lightBlue.withOpacity(0.6);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: radius * 2, height: radius * 2),
            const Radius.circular(4),
          ),
          paint,
        );
        break;
    }

    canvas.restore();
  }

  void updatePhysics(double tiltX, double tiltY, double waterLevel) {
    // Lực do nghiêng
    // Khi nghiêng phải (tiltX > 0), topping di chuyển sang phải
    // Đảo dấu để đúng chiều với cảm biến
    final forceX = -tiltX * 5.0;
    final forceY = -tiltY * 5.0 + gravity;

    // Cập nhật vận tốc
    velocityX += forceX;
    velocityY += forceY;
    
    // Giới hạn vận tốc tối đa để tránh di chuyển quá nhanh
    velocityX = velocityX.clamp(-10.0, 10.0);
    velocityY = velocityY.clamp(-10.0, 15.0);

    // Tính vị trí mặt nước (nước đầy 2/3 màn hình)
    final waterHeight = screenHeight * waterLevel;
    final centerY = screenHeight - waterHeight;
    
    // Tính toán mặt nước nghiêng (giống như trong WaterComponent)
    final tiltOffsetX = tiltX * screenWidth * 0.4;
    final tiltOffsetY = tiltY * screenHeight * 0.2;
    // Đảo ngược để khi nghiêng phải thì nước đổ sang phải
    final waterLeftY = centerY + tiltOffsetX + tiltOffsetY;
    final waterRightY = centerY - tiltOffsetX + tiltOffsetY;
    
    // Tính vị trí mặt nước tại vị trí x của topping
    final t = position.x / screenWidth;
    final currentWaterY = waterLeftY + (waterRightY - waterLeftY) * t;

    // Áp dụng ma sát khi ở trong nước
    if (position.y > currentWaterY) {
      velocityX *= friction;
      velocityY *= friction * 0.9; // Ma sát nước mạnh hơn
    }

    // Cập nhật vị trí
    position.x += velocityX;
    position.y += velocityY;

    // Giới hạn chặt chẽ trong màn hình - không cho ra ngoài
    // Giới hạn trái/phải
    if (position.x - radius < 0) {
      position.x = radius;
      velocityX = 0; // Dừng lại thay vì bounce
    } else if (position.x + radius > screenWidth) {
      position.x = screenWidth - radius;
      velocityX = 0; // Dừng lại thay vì bounce
    }

    // Giới hạn trên/dưới
    if (position.y - radius < 0) {
      position.y = radius;
      velocityY = 0;
    } else if (position.y + radius > screenHeight) {
      position.y = screenHeight - radius;
      velocityY = 0;
      velocityX *= friction; // Ma sát khi chạm đáy
    }

    // Va chạm với mặt nước (nếu topping nổi)
    if (type == 'bubble' || type == 'ice') {
      if (position.y - radius < currentWaterY) {
        position.y = currentWaterY + radius;
        velocityY = 0; // Dừng lại trên mặt nước
      }
    }
  }

  @override
  bool get debugMode => false;
}
