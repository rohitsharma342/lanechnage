import 'package:flutter/material.dart';
import '../constants/colors.dart';

class ScoreDisplay extends StatefulWidget {
  final int score;
  final int lives;
  final double progress;

  const ScoreDisplay({
    Key? key,
    required this.score,
    required this.lives,
    required this.progress,
  }) : super(key: key);

  @override
  State<ScoreDisplay> createState() => _ScoreDisplayState();
}

class _ScoreDisplayState extends State<ScoreDisplay>
    with TickerProviderStateMixin {
  late AnimationController _scoreController;
  late AnimationController _livesController;
  late Animation<double> _scoreAnimation;
  late Animation<double> _livesAnimation;
  
  int _previousScore = 0;
  int _previousLives = 3;

  @override
  void initState() {
    super.initState();
    _previousScore = widget.score;
    _previousLives = widget.lives;
    
    _scoreController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _livesController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _scoreAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _scoreController,
      curve: Curves.elasticOut,
    ));

    _livesAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(
      parent: _livesController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void didUpdateWidget(ScoreDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (oldWidget.score != widget.score && widget.score > _previousScore) {
      _scoreController.forward().then((_) => _scoreController.reverse());
      _previousScore = widget.score;
    }
    
    if (oldWidget.lives != widget.lives && widget.lives < _previousLives) {
      _livesController.forward().then((_) => _livesController.reverse());
      _previousLives = widget.lives;
    }
  }

  @override
  void dispose() {
    _scoreController.dispose();
    _livesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _scoreAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _scoreAnimation.value,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.score}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: _livesAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _livesAnimation.value,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                    3,
                    (index) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1),
                      child: Icon(
                        Icons.favorite,
                        size: 16,
                        color: index < widget.lives
                            ? AppColors.error
                            : AppColors.border,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Container(
            width: 80,
            height: 6,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(3),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: widget.progress.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Progress',
            style: TextStyle(
              fontSize: 10,
              color: AppColors.textLight,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}