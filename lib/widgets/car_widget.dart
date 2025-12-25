import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/colors.dart';
import '../constants/game_constants.dart';
import '../controllers/animation_controller.dart';
import '../controllers/collision_controller.dart';

class CarWidget extends StatefulWidget {
  final int lane;
  final bool isMoving;

  const CarWidget({
    Key? key,
    required this.lane,
    required this.isMoving,
  }) : super(key: key);

  @override
  State<CarWidget> createState() => _CarWidgetState();
}

class _CarWidgetState extends State<CarWidget>
    with TickerProviderStateMixin {
  late AnimationController _moveController;
  late AnimationController _bounceController;
  late AnimationController _impactController;
  late Animation<double> _moveAnimation;
  late Animation<double> _bounceAnimation;
  late Animation<double> _impactAnimation;
  
  double _currentLane = 1.0;

  @override
  void initState() {
    super.initState();
    _currentLane = widget.lane.toDouble();
    
    _moveController = AnimationController(
      duration: GameConstants.laneChangeAnimation,
      vsync: this,
    );
    
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _impactController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _moveAnimation = Tween<double>(
      begin: _currentLane,
      end: _currentLane,
    ).animate(CurvedAnimation(
      parent: _moveController,
      curve: Curves.easeInOut,
    ));

    _bounceAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _bounceController,
      curve: Curves.elasticOut,
    ));

    _impactAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _impactController,
      curve: Curves.elasticOut,
    ));

    if (widget.isMoving) {
      _bounceController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(CarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (oldWidget.lane != widget.lane) {
      _moveToLane(widget.lane.toDouble());
    }
    
    if (oldWidget.isMoving != widget.isMoving) {
      if (widget.isMoving) {
        _bounceController.repeat(reverse: true);
      } else {
        _bounceController.stop();
      }
    }
  }

  void _moveToLane(double targetLane) {
    _moveAnimation = Tween<double>(
      begin: _currentLane,
      end: targetLane,
    ).animate(CurvedAnimation(
      parent: _moveController,
      curve: Curves.easeInOut,
    ));
    
    _currentLane = targetLane;
    _moveController.forward(from: 0);
  }

  void _triggerImpact() {
    _impactController.forward(from: 0);
  }

  @override
  void dispose() {
    _moveController.dispose();
    _bounceController.dispose();
    _impactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final laneWidth = screenWidth / GameConstants.numberOfLanes;
    
    return Consumer2<GameAnimationController, CollisionController>(
      builder: (context, animController, collisionController, child) {
        // Check if car is colliding and trigger impact
        if (collisionController.collisionState.isColliding &&
            collisionController.collisionState.collidingLane == widget.lane) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _triggerImpact();
          });
        }

        return AnimatedBuilder(
          animation: Listenable.merge([
            _moveAnimation, 
            _bounceAnimation, 
            _impactAnimation
          ]),
          builder: (context, child) {
            final xPosition = (_moveAnimation.value * laneWidth) + 
                             (laneWidth / 2) - (GameConstants.carWidth / 2);
            final bounceOffset = _bounceAnimation.value * 3;
            final impactOffset = _impactAnimation.value * 10;
            final shakeOffset = animController.isScreenShaking 
                ? (animController.screenShakeIntensity * (0.5 - _bounceAnimation.value))
                : 0.0;
            
            return Positioned(
              left: xPosition + shakeOffset,
              bottom: 100 - bounceOffset - impactOffset,
              child: Transform.rotate(
                angle: animController.carRotation,
                child: Transform.scale(
                  scale: 1.0 + (_bounceAnimation.value * 0.05) + (_impactAnimation.value * 0.15),
                  child: Container(
                    width: GameConstants.carWidth,
                    height: GameConstants.carHeight,
                    decoration: BoxDecoration(
                      color: collisionController.collisionState.isColliding &&
                             collisionController.collisionState.collidingLane == widget.lane
                          ? (widget.lane == collisionController.collisionState.collidingLane 
                              ? Colors.green 
                              : Colors.red)
                          : AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: (collisionController.collisionState.isColliding &&
                                 collisionController.collisionState.collidingLane == widget.lane
                              ? (widget.lane == collisionController.collisionState.collidingLane 
                                  ? Colors.green 
                                  : Colors.red)
                              : Colors.black).withOpacity(0.3),
                          blurRadius: collisionController.collisionState.isColliding ? 15 : 8,
                          spreadRadius: collisionController.collisionState.isColliding ? 3 : 0,
                          offset: Offset(0, 4 + bounceOffset + impactOffset),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Car windshield
                        Positioned(
                          top: 8,
                          left: 8,
                          right: 8,
                          child: Container(
                            height: 20,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        // Car wheels
                        Positioned(
                          bottom: 8,
                          left: 4,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: const BoxDecoration(
                              color: Colors.black,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 8,
                          right: 4,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: const BoxDecoration(
                              color: Colors.black,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        // Car icon
                        Center(
                          child: Icon(
                            Icons.directions_car,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        // Impact effect overlay
                        if (collisionController.collisionState.isColliding &&
                            collisionController.collisionState.collidingLane == widget.lane)
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}