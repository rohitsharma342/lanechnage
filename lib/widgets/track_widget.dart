import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/game_constants.dart';

class TrackWidget extends StatefulWidget {
  final int numberOfLanes;
  final List<String> answers;

  const TrackWidget({
    Key? key,
    required this.numberOfLanes,
    required this.answers,
  }) : super(key: key);

  @override
  State<TrackWidget> createState() => _TrackWidgetState();
}

class _TrackWidgetState extends State<TrackWidget>
    with TickerProviderStateMixin {
  late AnimationController _roadController;
  late Animation<double> _roadAnimation;

  @override
  void initState() {
    super.initState();
    _roadController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _roadAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_roadController);
    
    _roadController.repeat();
  }

  @override
  void dispose() {
    _roadController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF4A5568),
            Color(0xFF2D3748),
          ],
        ),
      ),
      child: Stack(
        children: [
          _buildRoadLines(),
          _buildLaneMarkers(),
          _buildAnswerLabels(),
        ],
      ),
    );
  }

  Widget _buildRoadLines() {
    return AnimatedBuilder(
      animation: _roadAnimation,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: RoadLinePainter(_roadAnimation.value),
        );
      },
    );
  }

  Widget _buildLaneMarkers() {
    return Row(
      children: List.generate(
        widget.numberOfLanes - 1,
        (index) => Expanded(
          child: Container(
            margin: EdgeInsets.only(
              left: index == 0 ? 0 : 2,
              right: 2,
            ),
            child: Container(
              width: 2,
              decoration: BoxDecoration(
                color: AppColors.trackLine.withOpacity(0.6),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.3),
                    blurRadius: 2,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnswerLabels() {
    if (widget.answers.isEmpty) {
      return const SizedBox.shrink();
    }

    return Positioned(
      top: 50,
      left: 0,
      right: 0,
      child: Row(
        children: List.generate(
          widget.numberOfLanes,
          (index) => Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.3),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                index < widget.answers.length ? widget.answers[index] : '',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RoadLinePainter extends CustomPainter {
  final double animationValue;
  
  RoadLinePainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.trackLine
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    const dashHeight = 30.0;
    const dashSpace = 20.0;
    final totalDashHeight = dashHeight + dashSpace;
    
    final numberOfDashes = (size.height / totalDashHeight).ceil() + 1;
    final startOffset = animationValue * totalDashHeight;

    for (int lane = 1; lane < GameConstants.numberOfLanes; lane++) {
      final x = (size.width / GameConstants.numberOfLanes) * lane;
      
      for (int i = 0; i < numberOfDashes; i++) {
        final y = (i * totalDashHeight) - startOffset;
        
        if (y > -dashHeight && y < size.height) {
          canvas.drawLine(
            Offset(x, y),
            Offset(x, y + dashHeight),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(RoadLinePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}