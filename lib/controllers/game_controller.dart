import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/question.dart';
import '../models/game_state.dart';
import '../constants/game_constants.dart';
import 'collision_controller.dart';
import 'animation_controller.dart';

class GameController extends ChangeNotifier {
  GameState _gameState = const GameState();
  List<Question> _questions = [];
  Timer? _gameTimer;
  Timer? _questionTimer;
  
  CollisionController? _collisionController;
  GameAnimationController? _animationController;
  Size _screenSize = Size.zero;

  GameState get gameState => _gameState;
  Question? get currentQuestion {
    if (_questions.isEmpty || _gameState.currentQuestionIndex >= _questions.length) {
      return null;
    }
    return _questions[_gameState.currentQuestionIndex];
  }

  bool get isGameActive => _gameState.status == GameStatus.playing;
  bool get isGameOver => _gameState.status == GameStatus.gameOver;
  int get totalQuestions => _questions.length;
  double get progress => _questions.isEmpty ? 0.0 : (_gameState.currentQuestionIndex + 1) / _questions.length;

  void setControllers(CollisionController collisionController, GameAnimationController animationController) {
    _collisionController = collisionController;
    _animationController = animationController;
  }

  void setScreenSize(Size size) {
    _screenSize = size;
  }

  void initializeGame() {
    _questions = Question.getStaticQuestions();
    _questions.shuffle(Random());
    _gameState = const GameState(
      status: GameStatus.initial,
      carLane: 1,
      score: 0,
      currentQuestionIndex: 0,
      lives: 3,
    );
    _collisionController?.clearEffects();
    _animationController?.resetAnimations();
    notifyListeners();
  }

  void startGame() {
    if (_questions.isEmpty) {
      initializeGame();
    }
    
    _gameState = _gameState.copyWith(status: GameStatus.playing);
    notifyListeners();
    
    _startQuestionTimer();
  }

  void _startQuestionTimer() {
    _questionTimer?.cancel();
    _questionTimer = Timer(GameConstants.questionDisplayTime, () {
      _processAnswer();
    });
  }

  void swipeLeft() {
    if (!isGameActive || _gameState.isAnswering) return;
    
    if (_gameState.carLane > 0) {
      _gameState = _gameState.copyWith(carLane: _gameState.carLane - 1);
      notifyListeners();
    }
  }

  void swipeRight() {
    if (!isGameActive || _gameState.isAnswering) return;
    
    if (_gameState.carLane < GameConstants.numberOfLanes - 1) {
      _gameState = _gameState.copyWith(carLane: _gameState.carLane + 1);
      notifyListeners();
    }
  }

  void _processAnswer() {
    if (!isGameActive) return;
    
    _questionTimer?.cancel();
    _gameState = _gameState.copyWith(isAnswering: true);
    notifyListeners();

    final question = currentQuestion;
    if (question == null) {
      _endGame();
      return;
    }

    bool isCorrect = _gameState.carLane == question.correctAnswerIndex;
    
    // Trigger collision and hit effects
    if (_collisionController != null && _screenSize != Size.zero) {
      final laneWidth = _screenSize.width / GameConstants.numberOfLanes;
      final hitPosition = Offset(
        (_gameState.carLane * laneWidth) + (laneWidth / 2),
        200,
      );
      
      _collisionController!.simulateCarHit(
        targetLane: _gameState.carLane,
        answer: question.answers[_gameState.carLane],
        isCorrect: isCorrect,
        position: hitPosition,
      );
    }
    
    // Trigger animation effects
    _animationController?.triggerImpactEffect(
      isCorrect: isCorrect,
      intensity: 1.0,
    );
    
    if (isCorrect) {
      _gameState = _gameState.copyWith(
        score: _gameState.score + GameConstants.pointsPerCorrectAnswer,
      );
    } else {
      _gameState = _gameState.copyWith(
        lives: _gameState.lives - 1,
      );
    }

    Timer(const Duration(milliseconds: 1500), () {
      if (_gameState.lives <= 0 || _gameState.currentQuestionIndex >= _questions.length - 1) {
        _endGame();
      } else {
        _nextQuestion();
      }
    });
  }

  void _nextQuestion() {
    _collisionController?.clearEffects();
    _animationController?.resetAnimations();
    
    _gameState = _gameState.copyWith(
      currentQuestionIndex: _gameState.currentQuestionIndex + 1,
      isAnswering: false,
    );
    notifyListeners();
    _startQuestionTimer();
  }

  void _endGame() {
    _questionTimer?.cancel();
    _gameTimer?.cancel();
    
    _gameState = _gameState.copyWith(
      status: GameStatus.gameOver,
      isAnswering: false,
    );
    notifyListeners();
  }

  void restartGame() {
    _questionTimer?.cancel();
    _gameTimer?.cancel();
    initializeGame();
    startGame();
  }

  void pauseGame() {
    if (_gameState.status == GameStatus.playing) {
      _questionTimer?.cancel();
      _gameState = _gameState.copyWith(status: GameStatus.paused);
      notifyListeners();
    }
  }

  void resumeGame() {
    if (_gameState.status == GameStatus.paused) {
      _gameState = _gameState.copyWith(status: GameStatus.playing);
      notifyListeners();
      _startQuestionTimer();
    }
  }

  @override
  void dispose() {
    _questionTimer?.cancel();
    _gameTimer?.cancel();
    super.dispose();
  }
}