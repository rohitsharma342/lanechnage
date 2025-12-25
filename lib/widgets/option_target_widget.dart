import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/game_constants.dart';

class OptionTargetWidget extends StatefulWidget {
  final String answer;
  final int lane;
  final bool isCorrect;
  final bool isHit;
  final VoidCallback? onHit;
  final double opacity;

  const OptionTargetWidget({
    Key? key,
    required this.answer,
    required this.lane,
    required this.isCorrect,
    this.isHit = false,
    this.onHit,
    this.opacity = 1.0,
  }) : super(key: key);

  @override
  State<OptionTargetWidget> createState() => _OptionTargetWidgetState();
}

class _OptionTargetWidgetState extends State<OptionTargetWidget>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _hitController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _hitController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.8,
    ).animate(CurvedAnimation(
      parent: _hitController,
      curve: Curves.elasticOut,
    ));

    _colorAnimation = ColorTween(
      begin: AppColors.surface,
      end: widget.isCorrect ? Colors.green : Colors.red,
    ).animate(CurvedAnimation(
      parent: _hitController,
      curve: Curves.easeInOut,
    ));

    _pulseController.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(OptionTargetWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.isHit && !oldWidget.isHit) {
      _triggerHitAnimation();
    }
  }

  void _triggerHitAnimation() {
    _pulseController.stop();
    _hitController.forward().then((_) {
      widget.onHit?.call();
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _hitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final laneWidth = screenWidth / GameConstants.numberOfLanes;
    final xPosition = (widget.lane * laneWidth) + (laneWidth / 2) - 60;

    return AnimatedBuilder(
      animation: Listenable.merge([_pulseAnimation, _scaleAnimation, _colorAnimation]),
      builder: (context, child) {
        final pulseScale = 1.0 + (_pulseAnimation.value * 0.1);
        final hitScale = widget.isHit ? _scaleAnimation.value : 1.0;
        final finalScale = pulseScale * hitScale;
        
        return Positioned(
          left: xPosition,
          top: 200 + (_pulseAnimation.value * 5),
          child: Opacity(
            opacity: widget.opacity,
            child: Transform.scale(
              scale: finalScale,
              child: Container(
                width: 120,
                height: 80,
                decoration: BoxDecoration(
                  color: widget.isHit 
                      ? _colorAnimation.value 
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: widget.isHit
                        ? (widget.isCorrect ? Colors.green : Colors.red)
                        : AppColors.primary.withOpacity(0.3),
                    width: widget.isHit ? 3 : 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (widget.isHit 
                          ? (widget.isCorrect ? Colors.green : Colors.red)
                          : AppColors.primary).withOpacity(0.3),
                      blurRadius: widget.isHit ? 15 : 8,
                      spreadRadius: widget.isHit ? 2 : 0,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    if (!widget.isHit)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white.withOpacity(0.1),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    Center(
                      child: Text(
                        widget.answer,
                        style: TextStyle(
                          color: widget.isHit
                              ? Colors.white
                              : AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (widget.isHit)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Icon(
                          widget.isCorrect ? Icons.check_circle : Icons.cancel,
                          color: Colors.white,
                          size: 20,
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
  }
}