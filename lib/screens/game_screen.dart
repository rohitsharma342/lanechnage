import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/game_controller.dart';
import '../models/game_state.dart';
import '../widgets/car_widget.dart';
import '../widgets/track_widget.dart';
import '../widgets/question_banner.dart';
import '../widgets/score_display.dart';
import '../screens/game_over_overlay.dart';
import '../constants/colors.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({Key? key}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GameController>().initializeGame();
      context.read<GameController>().startGame();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<GameController>(
        builder: (context, gameController, child) {
          return Stack(
            children: [
              GestureDetector(
                onPanUpdate: (details) {
                  if (details.delta.dx > 5) {
                    gameController.swipeRight();
                  } else if (details.delta.dx < -5) {
                    gameController.swipeLeft();
                  }
                },
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  child: Column(
                    children: [
                      Container(
                        height: 100,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: QuestionBanner(
                                question: gameController.currentQuestion,
                                isAnswering: gameController.gameState.isAnswering,
                              ),
                            ),
                            const SizedBox(width: 20),
                            ScoreDisplay(
                              score: gameController.gameState.score,
                              lives: gameController.gameState.lives,
                              progress: gameController.progress,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Stack(
                          children: [
                            TrackWidget(
                              numberOfLanes: 3,
                              answers: gameController.currentQuestion?.answers ?? [],
                            ),
                            Positioned(
                              bottom: 100,
                              left: 0,
                              right: 0,
                              child: CarWidget(
                                lane: gameController.gameState.carLane,
                                isMoving: gameController.isGameActive,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (gameController.isGameOver)
                GameOverOverlay(
                  finalScore: gameController.gameState.score,
                  totalQuestions: gameController.totalQuestions,
                  onRestart: () => gameController.restartGame(),
                  onExit: () => Navigator.of(context).pop(),
                ),
            ],
          );
        },
      ),
    );
  }
}