import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/story_viewmodel.dart';
import 'shake_widget.dart';

class QuizCard extends StatelessWidget {
  const QuizCard({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<StoryViewModel>();
    final quiz = viewModel.quizQuestion;
    final isWrong = viewModel.state == StoryState.wrongAnswer;

    // Distinct playful color choices for quiz option buttons
    final optionColors = [
      Colors.pink.shade100,
      Colors.lightGreen.shade100,
      Colors.lightBlue.shade100,
      Colors.amber.shade100,
      Colors.purple.shade100,
    ];

    final optionBorderColors = [
      Colors.pink.shade300,
      Colors.lightGreen.shade300,
      Colors.lightBlue.shade300,
      Colors.amber.shade300,
      Colors.purple.shade300,
    ];

    return ShakeWidget(
      active: isWrong,
      child: Card(
        elevation: 6,
        shadowColor: const Color(0xFFCE93D8).withValues(alpha: 0.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xFFF3E5F5), Color(0xFFEDE7F6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: const Color(0xFFE1BEE7),
              width: 3,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.help_outline_rounded,
                    color: Colors.purple,
                    size: 28,
                  ),
                  SizedBox(width: 8),
                  Text(
                    "Pop Quiz!",
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Question
              Text(
                quiz.question,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4A148C),
                ),
              ),
              const SizedBox(height: 24),
              // Options rendered dynamically
              ...List.generate(quiz.options.length, (index) {
                final option = quiz.options[index];
                final btnColor = optionColors[index % optionColors.length];
                final borderColor = optionBorderColors[index % optionBorderColors.length];

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: ElevatedButton(
                    onPressed: viewModel.state == StoryState.success ? null : () => viewModel.checkAnswer(option),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: btnColor,
                      foregroundColor: const Color(0xFF4A148C),
                      elevation: 3,
                      shadowColor: borderColor.withValues(alpha: 0.5),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: borderColor,
                          width: 2.5,
                        ),
                      ),
                    ),
                    child: Text(
                      option,
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
