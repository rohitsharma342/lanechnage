import 'package:flutter/material.dart';

class CollisionData {
  final Offset position;
  final String hitAnswer;
  final bool isCorrect;
  final DateTime timestamp;
  final int lane;

  const CollisionData({
    required this.position,
    required this.hitAnswer,
    required this.isCorrect,
    required this.timestamp,
    required this.lane,
  });
}

class HitEffect {
  final Offset position;
  final bool isCorrect;
  final String answer;
  final double intensity;
  final Duration duration;

  const HitEffect({
    required this.position,
    required this.isCorrect,
    required this.answer,
    this.intensity = 1.0,
    this.duration = const Duration(milliseconds: 800),
  });
}

class CarCollisionState {
  final bool isColliding;
  final int collidingLane;
  final String collidingAnswer;
  final Offset collisionPoint;
  final double impactForce;

  const CarCollisionState({
    this.isColliding = false,
    this.collidingLane = -1,
    this.collidingAnswer = '',
    this.collisionPoint = Offset.zero,
    this.impactForce = 0.0,
  });

  CarCollisionState copyWith({
    bool? isColliding,
    int? collidingLane,
    String? collidingAnswer,
    Offset? collisionPoint,
    double? impactForce,
  }) {
    return CarCollisionState(
      isColliding: isColliding ?? this.isColliding,
      collidingLane: collidingLane ?? this.collidingLane,
      collidingAnswer: collidingAnswer ?? this.collidingAnswer,
      collisionPoint: collisionPoint ?? this.collisionPoint,
      impactForce: impactForce ?? this.impactForce,
    );
  }
}