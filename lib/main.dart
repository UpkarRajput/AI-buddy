import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'viewmodels/story_viewmodel.dart';
import 'widgets/buddy_character.dart';
import 'widgets/story_card.dart';
import 'widgets/quiz_card.dart';
import 'widgets/confetti_canvas.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => StoryViewModel(),
      child: const StoryBuddyApp(),
    ),
  );
}

class StoryBuddyApp extends StatelessWidget {
  const StoryBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Story Buddy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF47A5FF),
          surface: const Color(0xFFE8F5E9),
        ),
        textTheme: GoogleFonts.fredokaTextTheme(),
      ),
      home: const StoryBuddyScreen(),
    );
  }
}

class StoryBuddyScreen extends StatelessWidget {
  const StoryBuddyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<StoryViewModel>();
    final isConfettiActive = viewModel.state == StoryState.success;
    final isQuizState = viewModel.state == StoryState.quiz ||
        viewModel.state == StoryState.wrongAnswer ||
        viewModel.state == StoryState.success;

    return Scaffold(
      body: Stack(
        children: [
          // 1. Beautiful playful background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFE0F7FA), // Soft cyan
                  Color(0xFFF3E5F5), // Soft purple
                  Color(0xFFFFF9C4), // Soft yellow
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // 2. Main content canvas
          SafeArea(
            child: Column(
              children: [
                // Custom App Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            color: Color(0xFFFFB300),
                            size: 28,
                          ),
                          SizedBox(width: 8),
                          Text(
                            "Pip the Buddy",
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF37474F),
                            ),
                          ),
                        ],
                      ),
                      // Restart button
                      IconButton(
                        onPressed: viewModel.reset,
                        icon: const Icon(
                          Icons.replay_circle_filled_rounded,
                          size: 36,
                          color: Color(0xFF47A5FF),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        // AI Buddy character at the top
                        BuddyCharacter(state: viewModel.state),
                        const SizedBox(height: 24),

                        // Error message if any
                        if (viewModel.errorMessage != null)
                          Container(
                            padding: const EdgeInsets.all(16),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.red.shade100,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.red.shade300, width: 2),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.error_outline_rounded, color: Colors.red.shade700),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    viewModel.errorMessage!,
                                    style: TextStyle(
                                      color: Colors.red.shade900,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Animated switcher between Story Card and Quiz Card
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 600),
                          transitionBuilder: (Widget child, Animation<double> animation) {
                            return SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0.0, 0.2),
                                end: Offset.zero,
                              ).animate(CurvedAnimation(
                                parent: animation,
                                curve: Curves.easeOutBack,
                              )),
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            );
                          },
                          child: !isQuizState
                              ? Column(
                                  key: const ValueKey('story_state_column'),
                                  children: [
                                    const StoryCard(),
                                    const SizedBox(height: 28),
                                    // Prominent 'Read Me a Story' button
                                    _buildNarrationButton(context, viewModel),
                                  ],
                                )
                              : const QuizCard(
                                  key: ValueKey('quiz_state_card'),
                                ),
                        ),
                        
                        // Celebrating visual success button
                        if (viewModel.state == StoryState.success) ...[
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: viewModel.reset,
                            icon: const Icon(Icons.play_arrow_rounded, size: 28),
                            label: const Text("Read Again!"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade400,
                              foregroundColor: Colors.white,
                              elevation: 4,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 3. High performance confetti canvas overlay
          IgnorePointer(
            child: ConfettiCanvas(active: isConfettiActive),
          ),
        ],
      ),
    );
  }

  Widget _buildNarrationButton(BuildContext context, StoryViewModel viewModel) {
    final state = viewModel.state;
    final isLoading = state == StoryState.loading;
    final isNarrating = state == StoryState.narrating;

    String buttonText = "Read Me a Story!";
    IconData buttonIcon = Icons.play_arrow_rounded;
    Color buttonColor = const Color(0xFF47A5FF);

    if (isLoading) {
      buttonText = "Preparing...";
      buttonIcon = Icons.hourglass_empty_rounded;
      buttonColor = Colors.orangeAccent;
    } else if (isNarrating) {
      buttonText = "Narrating...";
      buttonIcon = Icons.volume_up_rounded;
      buttonColor = Colors.blue.shade300;
    }

    return SizedBox(
      width: double.infinity,
      height: 64,
      child: ElevatedButton.icon(
        onPressed: isLoading || isNarrating ? null : viewModel.readStory,
        icon: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Icon(buttonIcon, size: 32),
        label: Text(
          buttonText,
          style: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          foregroundColor: Colors.white,
          elevation: 5,
          shadowColor: buttonColor.withValues(alpha: 0.4),
          disabledBackgroundColor: buttonColor.withValues(alpha: 0.7),
          disabledForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(
              color: Colors.white.withValues(alpha: 0.5),
              width: 2,
            ),
          ),
        ),
      ),
    );
  }
}
