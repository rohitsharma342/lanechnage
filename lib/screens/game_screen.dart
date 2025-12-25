import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/game_controller.dart';
import '../controllers/collision_controller.dart';
import '../controllers/animation_controller.dart';
import '../models/game_state.dart';
import '../widgets/car_widget.dart';
import '../widgets/track_widget.dart';
import '../widgets/question_banner.dart';
import '../widgets/score_display.dart';
import '../widgets/option_target_widget.dart';
import '../widgets/hit_effect_widget.dart';
import '../screens/game_over_overlay.dart';
import '../constants/colors.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({Key? key}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late CollisionController _collisionController;
  late GameAnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _collisionController = CollisionController();
    _animationController = GameAnimationController();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final gameController = context.read<GameController>();
      gameController.setControllers(_collisionController, _animationController);
      gameController.setScreenSize(MediaQuery.of(context).size);
      gameController.initializeGame();
      gameController.startGame();
    });
  }

  @override
  void dispose() {
    _collisionController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _collisionController),
        ChangeNotifierProvider.value(value: _animationController),
      ],
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Consumer3<GameController, CollisionController, GameAnimationController>(
          builder: (context, gameController, collisionController, animationController, child) {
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
                  child: Transform.translate(
                    offset: animationController.isScreenShaking
                        ? Offset(
                            (animationController.screenShakeIntensity * 0.5) - 
                            (animationController.screenShakeIntensity * 1.0 * (DateTime.now().millisecondsSinceEpoch % 100) / 100),
                            0,
                          )
                        : Offset.zero,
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
                                // Answer option targets
                                if (gameController.currentQuestion != null)
                                  ...gameController.currentQuestion!.answers.asMap().entries.map(
                                    (entry) => OptionTargetWidget(
                                      answer: entry.value,
                                      lane: entry.key,
                                      isCorrect: entry.key == gameController.currentQuestion!.correctAnswerIndex,
                                      isHit: collisionController.collisionState.isColliding &&
                                             collisionController.collisionState.collidingLane == entry.key,
                                      opacity: gameController.gameState.isAnswering ? 0.7 : 1.0,
                                    ),
                                  ),
                                // Car widget
                                CarWidget(
                                  lane: gameController.gameState.carLane,
                                  isMoving: gameController.isGameActive,
                                ),
                                // Hit effects
                                ...collisionController.activeEffects.map(
                                  (effect) => HitEffectWidget(
                                    effect: effect,
                                    onComplete: () {
                                      // Effect cleanup is handled in CollisionController
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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
      ),
    );
  }
}