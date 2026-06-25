import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/story_viewmodel.dart';

class StoryCard extends StatelessWidget {
  const StoryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<StoryViewModel>();
    final isNarrating = viewModel.state == StoryState.narrating;

    return Card(
      elevation: 6,
      shadowColor: const Color(0xFFFFCC80).withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Color(0xFFFFF8E1), Color(0xFFFFFDE7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: const Color(0xFFFFE082),
            width: 3,
          ),
        ),
        child: Column(
          children: [
            // Speaker Icon indicator when playing
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isNarrating ? Icons.volume_up_rounded : Icons.menu_book_rounded,
                  color: const Color(0xFFFFB300),
                  size: 28,
                ),
                const SizedBox(width: 8),
                Text(
                  isNarrating ? "Pip is Reading..." : "Story Time",
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFF8F00),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Story Text
            Text(
              viewModel.storyText,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Comic Neue',
                fontSize: 20,
                height: 1.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF4E342E),
                backgroundColor: isNarrating ? const Color(0xFFFFF59D) : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
