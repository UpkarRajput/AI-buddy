import 'dart:math';
import 'package:flutter/material.dart';

class ConfettiParticle {
  double x;
  double y;
  double vx;
  double vy;
  double rotation;
  double rotationSpeed;
  Color color;
  double size;
  double opacity;

  ConfettiParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.rotation,
    required this.rotationSpeed,
    required this.color,
    required this.size,
    this.opacity = 1.0,
  });

  void update() {
    x += vx;
    y += vy;
    vy += 0.25; // Gravity
    vx *= 0.98; // Air resistance
    vy *= 0.98;
    rotation += rotationSpeed;
    if (y > 700) {
      opacity = (opacity - 0.03).clamp(0.0, 1.0);
    }
  }
}

class ConfettiCanvas extends StatefulWidget {
  final bool active;

  const ConfettiCanvas({super.key, required this.active});

  @override
  State<ConfettiCanvas> createState() => _ConfettiCanvasState();
}

class _ConfettiCanvasState extends State<ConfettiCanvas> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final List<ConfettiParticle> _particles = [];
  final Random _random = Random();
  final List<Color> _colors = [
    Colors.redAccent,
    Colors.orangeAccent,
    Colors.amberAccent,
    Colors.lightGreenAccent,
    Colors.cyanAccent,
    Colors.purpleAccent,
    Colors.pinkAccent,
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    _controller.addListener(_updateParticles);
    
    if (widget.active) {
      _startCelebration();
    }
  }

  @override
  void didUpdateWidget(covariant ConfettiCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _startCelebration();
    } else if (!widget.active && oldWidget.active) {
      _particles.clear();
      _controller.stop();
    }
  }

  void _startCelebration() {
    _particles.clear();
    _controller.repeat();
    // Spawn initial particle burst
    for (int i = 0; i < 80; i++) {
      _particles.add(_generateParticle(initial: true));
    }
  }

  ConfettiParticle _generateParticle({bool initial = false}) {
    return ConfettiParticle(
      x: _random.nextDouble() * 320, // Spawn horizontally
      y: initial ? (_random.nextDouble() * 200 - 100) : -30.0, // Spawn from top or slightly lower on start
      vx: (_random.nextDouble() - 0.5) * 6,
      vy: _random.nextDouble() * 5 + 3,
      rotation: _random.nextDouble() * 2 * pi,
      rotationSpeed: (_random.nextDouble() - 0.5) * 0.3,
      color: _colors[_random.nextInt(_colors.length)],
      size: _random.nextDouble() * 10 + 6,
    );
  }

  void _updateParticles() {
    if (!mounted) return;
    setState(() {
      for (final p in _particles) {
        p.update();
      }
      _particles.removeWhere((p) => p.opacity <= 0.0 || p.y > 900);
      
      // Keep spawning new particles to create a stream if active
      if (widget.active && _particles.length < 100) {
        _particles.add(_generateParticle(initial: false));
      }
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_updateParticles);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_particles.isEmpty) return const SizedBox.shrink();
    return CustomPaint(
      painter: _ConfettiPainter(particles: _particles),
      size: Size.infinite,
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final List<ConfettiParticle> particles;

  _ConfettiPainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in particles) {
      paint.color = p.color.withValues(alpha: p.opacity);
      canvas.save();
      // Map 0-320 x-scale to screen width
      final double actualX = (p.x / 320.0) * size.width;
      final double actualY = p.y;
      
      canvas.translate(actualX, actualY);
      canvas.rotate(p.rotation);
      
      // Draw standard square/rectangle confetti
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.6),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => true;
}
