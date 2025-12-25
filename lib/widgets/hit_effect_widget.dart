import 'package:flutter/material.dart';
import '../models/collision_model.dart';

class HitEffectWidget extends StatefulWidget {
  final HitEffect effect;
  final VoidCallback? onComplete;

  const HitEffectWidget({
    Key? key,
    required this.effect,
    this.onComplete,
  }) : super(key: key);

  @override
  State<HitEffectWidget> createState() => _HitEffectWidgetState();
}

class _HitEffectWidgetState extends State<HitEffectWidget>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: widget.effect.duration,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    _opacityAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
    ));

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: widget.effect.isCorrect ? 0.5 : -0.5,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    ));

    _controller.forward().then((_) {
      widget.onComplete?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: widget.effect.position.dx - 50,
      top: widget.effect.position.dy - 50,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Transform.rotate(
              angle: _rotationAnimation.value,
              child: Opacity(
                opacity: _opacityAnimation.value,
                child: Container(
                  width: 100,
                  height: 100,
                  child: Stack(
                    children: [
                      // Explosion effect
                      Center(
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: widget.effect.isCorrect
                                ? Colors.green.withOpacity(0.7)
                                : Colors.red.withOpacity(0.7),
                            boxShadow: [
                              BoxShadow(
                                color: widget.effect.isCorrect
                                    ? Colors.green
                                    : Colors.red,
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Particles
                      ...List.generate(8, (index) {
                        final angle = (index * 45) * (3.14159 / 180);
                        final distance = 30 + (_scaleAnimation.value * 20);
                        final x = 50 + (distance * cos(angle));
                        final y = 50 + (distance * sin(angle));
                        
                        return Positioned(
                          left: x - 3,
                          top: y - 3,
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: widget.effect.isCorrect
                                  ? Colors.greenAccent
                                  : Colors.redAccent,
                            ),
                          ),
                        );
                      }),
                      // Center icon
                      Center(
                        child: Icon(
                          widget.effect.isCorrect
                              ? Icons.check_circle
                              : Icons.close,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      // Answer text
                      Positioned(
                        bottom: 10,
                        left: 0,
                        right: 0,
                        child: Text(
                          widget.effect.answer,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

double cos(double radians) {
  return radians.cos();
}

double sin(double radians) {
  return radians.sin();
}

extension on double {
  double cos() {
    return dart_math.cos(this);
  }
  
  double sin() {
    return dart_math.sin(this);
  }
}

import 'dart:math' as dart_math;