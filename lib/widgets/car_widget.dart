import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/game_constants.dart';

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
  late Animation<double> _moveAnimation;
  late Animation<double> _bounceAnimation;
  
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

  @override
  void dispose() {
    _moveController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final laneWidth = screenWidth / GameConstants.numberOfLanes;
    
    return AnimatedBuilder(
      animation: Listenable.merge([_moveAnimation, _bounceAnimation]),
      builder: (context, child) {
        final xPosition = (_moveAnimation.value * laneWidth) + 
                         (laneWidth / 2) - (GameConstants.carWidth / 2);
        final bounceOffset = _bounceAnimation.value * 3;
        
        return Positioned(
          left: xPosition,
          bottom: 100 - bounceOffset,
          child: Transform.scale(
            scale: 1.0 + (_bounceAnimation.value * 0.05),
            child: Container(
              width: GameConstants.carWidth,
              height: GameConstants.carHeight,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 8,
                    offset: Offset(0, 4 + bounceOffset),
                  ),
                ],
              ),
              child: Stack(
                children: [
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
                  const Center(
                    child: Icon(
                      Icons.directions_car,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}