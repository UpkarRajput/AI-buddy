import 'package:flutter/material.dart';
import '../viewmodels/story_viewmodel.dart';

class BuddyCharacter extends StatefulWidget {
  final StoryState state;

  const BuddyCharacter({super.key, required this.state});

  @override
  State<BuddyCharacter> createState() => _BuddyCharacterState();
}

class _BuddyCharacterState extends State<BuddyCharacter> with TickerProviderStateMixin {
  late final AnimationController _hoverController;
  late final AnimationController _speakController;
  late final AnimationController _jumpController;

  late final Animation<double> _hoverAnimation;
  late final Animation<double> _speakAnimation;
  late final Animation<double> _jumpAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Idle breathing hover
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _hoverAnimation = Tween<double>(begin: -5.0, end: 5.0).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeInOut),
    );

    // 2. Speaking bounce animation
    _speakController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _speakAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _speakController, curve: Curves.easeInOut),
    );

    // 3. Celebrating jumps
    _jumpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _jumpAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0.0, end: -35.0).chain(CurveTween(curve: Curves.easeOut)), weight: 50),
      TweenSequenceItem(tween: Tween<double>(begin: -35.0, end: 0.0).chain(CurveTween(curve: Curves.easeIn)), weight: 50),
    ]).animate(_jumpController);

    _triggerStateAnimations();
  }

  @override
  void didUpdateWidget(covariant BuddyCharacter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state != oldWidget.state) {
      _triggerStateAnimations();
    }
  }

  void _triggerStateAnimations() {
    if (widget.state == StoryState.narrating) {
      _speakController.repeat(reverse: true);
    } else {
      _speakController.stop();
      _speakController.value = 0.0;
    }

    if (widget.state == StoryState.success) {
      _jumpController.repeat();
    } else {
      _jumpController.stop();
      _jumpController.value = 0.0;
    }
  }

  @override
  void dispose() {
    _hoverController.dispose();
    _speakController.dispose();
    _jumpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget textBubble = const SizedBox.shrink();
    Color glowColor = Colors.transparent;
    double glowRadius = 0;

    switch (widget.state) {
      case StoryState.idle:
        textBubble = _buildTextBubble("Tap 'Read Me a Story'!");
        break;
      case StoryState.loading:
        glowColor = Colors.orangeAccent.withValues(alpha: 0.4);
        glowRadius = 15;
        textBubble = _buildTextBubble("Preparing story...");
        break;
      case StoryState.narrating:
        glowColor = Colors.blueAccent.withValues(alpha: 0.5);
        glowRadius = 20;
        textBubble = _buildTextBubble("Once upon a time...");
        break;
      case StoryState.quiz:
        textBubble = _buildTextBubble("Help me find the answer!");
        break;
      case StoryState.wrongAnswer:
        glowColor = Colors.redAccent.withValues(alpha: 0.4);
        glowRadius = 15;
        textBubble = _buildTextBubble("Let's try again! You can do it!");
        break;
      case StoryState.success:
        glowColor = Colors.greenAccent.withValues(alpha: 0.6);
        glowRadius = 30;
        textBubble = _buildTextBubble("Wow! That is correct! 🎉");
        break;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Text bubble with pop animation
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          child: textBubble,
        ),
        const SizedBox(height: 16),
        // Pip Robot base
        AnimatedBuilder(
          animation: Listenable.merge([_hoverController, _speakController, _jumpController]),
          builder: (context, child) {
            double yOffset = _hoverAnimation.value;
            if (widget.state == StoryState.success) {
              yOffset += _jumpAnimation.value;
            }

            double scale = 1.0;
            if (widget.state == StoryState.narrating) {
              scale = _speakAnimation.value;
            }

            return Transform.translate(
              offset: Offset(0.0, yOffset),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: glowRadius > 0
                        ? [
                            BoxShadow(
                              color: glowColor,
                              blurRadius: glowRadius,
                              spreadRadius: 3,
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/buddy_idle.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: const Color(0xFFCDEBFF),
                          child: const Icon(
                            Icons.face_retouching_natural_rounded,
                            size: 80,
                            color: Color(0xFF47A5FF),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTextBubble(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFECEFF1), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF37474F),
        ),
      ),
    );
  }
}
