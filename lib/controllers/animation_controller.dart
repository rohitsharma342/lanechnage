import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class GameAnimationController extends ChangeNotifier {
  bool _isCarShaking = false;
  bool _isScreenShaking = false;
  double _carRotation = 0.0;
  double _screenShakeIntensity = 0.0;
  Timer? _shakeTimer;
  Timer? _rotationTimer;

  bool get isCarShaking => _isCarShaking;
  bool get isScreenShaking => _isScreenShaking;
  double get carRotation => _carRotation;
  double get screenShakeIntensity => _screenShakeIntensity;

  void triggerCarHitAnimation({
    bool isCorrect = false,
    Duration duration = const Duration(milliseconds: 600),
  }) {
    _isCarShaking = true;
    _carRotation = isCorrect ? 0.05 : -0.1;
    notifyListeners();

    _rotationTimer?.cancel();
    _rotationTimer = Timer(const Duration(milliseconds: 200), () {
      _carRotation = isCorrect ? -0.05 : 0.1;
      notifyListeners();
      
      Timer(const Duration(milliseconds: 200), () {
        _carRotation = 0.0;
        _isCarShaking = false;
        notifyListeners();
      });
    });
  }

  void triggerScreenShake({
    double intensity = 5.0,
    Duration duration = const Duration(milliseconds: 400),
  }) {
    _isScreenShaking = true;
    _screenShakeIntensity = intensity;
    notifyListeners();

    _shakeTimer?.cancel();
    _shakeTimer = Timer(duration, () {
      _isScreenShaking = false;
      _screenShakeIntensity = 0.0;
      notifyListeners();
    });
  }

  void triggerImpactEffect({
    required bool isCorrect,
    double intensity = 1.0,
  }) {
    if (isCorrect) {
      triggerCarHitAnimation(isCorrect: true);
    } else {
      triggerCarHitAnimation(isCorrect: false);
      triggerScreenShake(intensity: intensity * 8.0);
    }
  }

  void resetAnimations() {
    _shakeTimer?.cancel();
    _rotationTimer?.cancel();
    _isCarShaking = false;
    _isScreenShaking = false;
    _carRotation = 0.0;
    _screenShakeIntensity = 0.0;
    notifyListeners();
  }

  @override
  void dispose() {
    _shakeTimer?.cancel();
    _rotationTimer?.cancel();
    super.dispose();
  }
}