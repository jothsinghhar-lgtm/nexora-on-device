import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/fire_theme.dart';

/// Actual activity states only — never pretend the model is working when idle.
enum CoreActivityState {
  idle,
  thinking,
  searching,
  coding,
  responding,
}

class NexoraCoreVisualizer extends StatefulWidget {
  final CoreActivityState state;
  final double size;

  const NexoraCoreVisualizer({
    super.key,
    this.state = CoreActivityState.idle,
    this.size = 110,
  });

  @override
  State<NexoraCoreVisualizer> createState() => _NexoraCoreVisualizerState();
}

class _NexoraCoreVisualizerState extends State<NexoraCoreVisualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _stateColor => switch (widget.state) {
        CoreActivityState.idle => NexoraFireTheme.fireOrange,
        CoreActivityState.thinking => NexoraFireTheme.amberGold,
        CoreActivityState.searching => Colors.deepOrangeAccent,
        CoreActivityState.coding => NexoraFireTheme.magmaRed,
        CoreActivityState.responding => const Color(0xFFFF7733),
      };

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: reduceMotion
          ? CustomPaint(painter: _CorePainter(0.0, _stateColor, widget.state))
          : AnimatedBuilder(
              animation: _controller,
              builder: (_, __) => CustomPaint(
                painter: _CorePainter(_controller.value, _stateColor, widget.state),
              ),
            ),
    );
  }
}

class _CorePainter extends CustomPainter {
  final double t;
  final Color color;
  final CoreActivityState state;

  _CorePainter(this.t, this.color, this.state);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseR = size.shortestSide * 0.34;
    final pulse = state == CoreActivityState.idle
        ? 1.0 + 0.04 * math.sin(t * math.pi * 2)
        : 1.0 + 0.12 * math.sin(t * math.pi * 4);

    // Outer ambient glow
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawCircle(center, baseR * 1.25 * pulse, glowPaint);

    // Interconnected neural nodes
    const nodeCount = 6;
    final nodePaint = Paint()..color = color.withValues(alpha: 0.85);
    final linePaint = Paint()
      ..color = color.withValues(alpha: 0.32)
      ..strokeWidth = 1.2;

    final nodes = <Offset>[];
    for (var i = 0; i < nodeCount; i++) {
      final angle = (i / nodeCount) * math.pi * 2 + t * math.pi * 2;
      final r = baseR * (1.05 + 0.08 * math.sin(t * math.pi * 4 + i));
      final pt = Offset(center.dx + math.cos(angle) * r, center.dy + math.sin(angle) * r);
      nodes.add(pt);
    }

    for (var i = 0; i < nodeCount; i++) {
      canvas.drawLine(center, nodes[i], linePaint);
      canvas.drawLine(nodes[i], nodes[(i + 1) % nodeCount], linePaint);
      canvas.drawCircle(nodes[i], 3.2, nodePaint);
    }

    // Central molten core
    final corePaint = Paint()
      ..shader = RadialGradient(
        colors: [NexoraFireTheme.amberGold, color, NexoraFireTheme.magmaRed],
      ).createShader(Rect.fromCircle(center: center, radius: baseR * 0.55));
    canvas.drawCircle(center, baseR * 0.52 * pulse, corePaint);
  }

  @override
  bool shouldRepaint(covariant _CorePainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.state != state || oldDelegate.color != color;
}
