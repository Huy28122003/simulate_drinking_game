import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';

class TiltData {
  final double dx;
  final double dy;

  TiltData(this.dx, this.dy);
}

class SensorManager {
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  final _tiltController = StreamController<TiltData>.broadcast();
  
  // Giá trị trung bình để làm mượt dữ liệu
  double _smoothX = 0.0;
  double _smoothY = 0.0;
  final double _smoothingFactor = 0.1;

  Stream<TiltData> get tiltStream => _tiltController.stream;

  Future<void> initialize() async {
    // Đọc cảm biến gia tốc để phát hiện nghiêng
    _accelerometerSubscription = accelerometerEventStream().listen(
      (AccelerometerEvent event) {
        // Làm mượt dữ liệu
        _smoothX += (event.x - _smoothX) * _smoothingFactor;
        _smoothY += (event.y - _smoothY) * _smoothingFactor;

        // Chuẩn hóa giá trị (chia cho 9.8 để có giá trị g)
        // Không đảo dấu - để logic nghiêng tự nhiên
        final tiltX = _smoothX / 9.8;
        final tiltY = -_smoothY / 9.8;

        // Giới hạn giá trị
        final clampedX = tiltX.clamp(-1.0, 1.0);
        final clampedY = tiltY.clamp(-1.0, 1.0);

        _tiltController.add(TiltData(clampedX, clampedY));
      },
      onError: (error) {
        print('Lỗi cảm biến: $error');
      },
    );
  }

  void dispose() {
    _accelerometerSubscription?.cancel();
    _tiltController.close();
  }
}
