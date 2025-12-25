import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/collision_model.dart';
import '../constants/game_constants.dart';

class CollisionController extends ChangeNotifier {
  CarCollisionState _collisionState = const CarCollisionState();
  List<HitEffect> _activeEffects = [];
  Timer? _collisionTimer;

  CarCollisionState get collisionState => _collisionState;
  List<HitEffect> get activeEffects => List.unmodifiable(_activeEffects);

  bool checkCollision({
    required int carLane,
    required List<String> answers,
    required Size screenSize,
  }) {
    final laneWidth = screenSize.width / GameConstants.numberOfLanes;
    final carCenterX = (carLane * laneWidth) + (laneWidth / 2);
    final carY = 100.0; // Car's bottom position
    
    // Check collision with answer options
    for (int i = 0; i < answers.length; i++) {
      final optionCenterX = (i * laneWidth) + (laneWidth / 2);
      final optionY = 200.0; // Option's top position
      
      // Simple collision detection
      final horizontalDistance = (carCenterX - optionCenterX).abs();
      final verticalDistance = (carY - optionY).abs();
      
      if (horizontalDistance < (laneWidth / 2) && verticalDistance < 80) {
        _triggerCollision(
          lane: i,
          answer: answers[i],
          position: Offset(optionCenterX, optionY),
          isCorrect: carLane == i,
        );
        return true;
      }
    }
    
    return false;
  }

  void _triggerCollision({
    required int lane,
    required String answer,
    required Offset position,
    required bool isCorrect,
  }) {
    _collisionState = _collisionState.copyWith(
      isColliding: true,
      collidingLane: lane,
      collidingAnswer: answer,
      collisionPoint: position,
      impactForce: 1.0,
    );
    
    // Add hit effect
    _addHitEffect(HitEffect(
      position: position,
      isCorrect: isCorrect,
      answer: answer,
    ));
    
    notifyListeners();
    
    // Reset collision state after animation
    _collisionTimer?.cancel();
    _collisionTimer = Timer(const Duration(milliseconds: 800), () {
      _collisionState = const CarCollisionState();
      notifyListeners();
    });
  }

  void _addHitEffect(HitEffect effect) {
    _activeEffects.add(effect);
    
    // Remove effect after duration
    Timer(effect.duration, () {
      _activeEffects.remove(effect);
      notifyListeners();
    });
  }

  void simulateCarHit({
    required int targetLane,
    required String answer,
    required bool isCorrect,
    required Offset position,
  }) {
    _triggerCollision(
      lane: targetLane,
      answer: answer,
      position: position,
      isCorrect: isCorrect,
    );
  }

  void clearEffects() {
    _activeEffects.clear();
    _collisionState = const CarCollisionState();
    notifyListeners();
  }

  @override
  void dispose() {
    _collisionTimer?.cancel();
    super.dispose();
  }
}