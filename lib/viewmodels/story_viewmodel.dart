import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/quiz_model.dart';

enum StoryState {
  idle,
  loading,
  narrating,
  quiz,
  wrongAnswer,
  success,
}

class StoryViewModel extends ChangeNotifier {
  final FlutterTts _flutterTts = FlutterTts();

  StoryState _state = StoryState.idle;
  StoryState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  late QuizQuestion _quizQuestion;
  QuizQuestion get quizQuestion => _quizQuestion;

  final String _storyText = "Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods...";

  String get storyText => _storyText;

  // Mock response that simulates what the backend would send.
  final String _mockBackendQuizJson = '''
  {
    "question": "What colour was Pip the Robot's lost gear?",
    "options": ["Red", "Green", "Blue", "Yellow"],
    "answer": "Blue"
  }
  ''';

  StoryViewModel() {
    _initQuiz();
    _initTts();
  }

  void _initQuiz() {
    try {
      final decoded = jsonDecode(_mockBackendQuizJson) as Map<String, dynamic>;
      _quizQuestion = QuizQuestion.fromJson(decoded);
    } catch (e) {
      _errorMessage = "Failed to load quiz from backend.";
    }
  }

  Future<void> _initTts() async {
    _flutterTts.setStartHandler(() {
      _state = StoryState.narrating;
      _errorMessage = null;
      notifyListeners();
    });

    _flutterTts.setCompletionHandler(() {
      _state = StoryState.quiz;
      notifyListeners();
    });

    _flutterTts.setErrorHandler((msg) {
      _state = StoryState.idle;
      _errorMessage = "Speech synthesis failed: $msg. Please try again!";
      notifyListeners();
    });
  }

  Future<void> readStory() async {
    if (_state == StoryState.narrating || _state == StoryState.loading) return;

    _state = StoryState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      // Small artificial delay to show preparing/loading state (good UX!)
      await Future.delayed(const Duration(milliseconds: 600));

      // Native TTS speak command
      final result = await _flutterTts.speak(_storyText);
      if (result == 0) {
        // 0 indicates failure in some platforms/versions of flutter_tts
        throw Exception("TTS engine failed to start");
      }
    } catch (e) {
      _state = StoryState.idle;
      _errorMessage = "Could not play narration. Check your connection or volume!";
      notifyListeners();
    }
  }

  void checkAnswer(String selectedOption) {
    if (_state != StoryState.quiz && _state != StoryState.wrongAnswer) return;

    if (selectedOption == _quizQuestion.answer) {
      _state = StoryState.success;
      HapticFeedback.heavyImpact(); // Celebratory vibration
      notifyListeners();
    } else {
      _state = StoryState.wrongAnswer;
      HapticFeedback.vibrate(); // Error feedback vibration
      notifyListeners();
      
      // Auto reset wrong answer state after animation finishes so child can retry
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (_state == StoryState.wrongAnswer) {
          _state = StoryState.quiz;
          notifyListeners();
        }
      });
    }
  }

  void reset() {
    _flutterTts.stop();
    _state = StoryState.idle;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }
}
