import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/fire_theme.dart';

class _EmberParticle {
  double x;
  double y;
  double radius;
  double speed;
  double drift;
  double opacity;

  _EmberParticle({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.drift,
    required this.opacity,
  });
}

/// GPU-friendly ambient ember particle field.
/// Automatically pauses when app is backgrounded or reduced-motion is enabled.
class EmberParticlesBackground extends StatefulWidget {
  final Widget child;
  final int particleCount;

  const EmberParticlesBackground({
    super.key,
    required this.child,
    this.particleCount = 28,
  });

  @override
  State<EmberParticlesBackground> createState() => _EmberParticlesBackgroundState();
}

class _EmberParticlesBackgroundState extends State<EmberParticlesBackground>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;
  final math.Random _rng = math.Random(7);
  late final List<_EmberParticle> _particles;
  bool _isBackgrounded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _particles = List.generate(widget.particleCount, (_) => _spawn(randomY: true));
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..addListener(_tick);
    _controller.repeat();
  }

  _EmberParticle _spawn({bool randomY = false}) {
    return _EmberParticle(
      x: _rng.nextDouble(),
      y: randomY ? _rng.nextDouble() : 1.05,
      radius: 1.2 + _rng.nextDouble() * 2.6,
      speed: 0.0012 + _rng.nextDouble() * 0.0028,
      drift: (_rng.nextDouble() - 0.5) * 0.0008,
      opacity: 0.15 + _rng.nextDouble() * 0.45,
    );
  }

  void _tick() {
    if (_isBackgrounded) return;
    for (final p in _particles) {
      p.y -= p.speed;
      p.x += p.drift;
      if (p.y < -0.05 || p.x < -0.05 || p.x > 1.05) {
        final next = _spawn();
        p.x = next.x;
        p.y = next.y;
        p.radius = next.radius;
        p.speed = next.speed;
        p.drift = next.drift;
        p.opacity = next.opacity;
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final bg = state != AppLifecycleState.resumed;
    if (bg != _isBackgrounded) {
      _isBackgrounded = bg;
      if (bg) {
        _controller.stop();
      } else {
        _controller.repeat();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.0, 0.85),
                radius: 1.2,
                colors: [Color(0xFF220E06), NexoraFireTheme.obsidian],
              ),
            ),
            child: reduceMotion
                ? const SizedBox.shrink()
                : AnimatedBuilder(
                    animation: _controller,
                    builder: (_, __) => CustomPaint(
                      painter: _EmberPainter(_particles),
                    ),
                  ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _EmberPainter extends CustomPainter {
  final List<_EmberParticle> particles;
  _EmberPainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final p in particles) {
      final color = Color.lerp(
        NexoraFireTheme.magmaRed,
        NexoraFireTheme.amberGold,
        (1.0 - p.y).clamp(0.0, 1.0),
      )!;
      paint.color = color.withValues(alpha: p.opacity * p.y.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(p.x * size.width, p.y * size.height), p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _EmberPainter oldDelegate) => true;
}
