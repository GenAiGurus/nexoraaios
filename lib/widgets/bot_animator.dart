import 'package:flutter/material.dart';

/// Enum representing the various animation states for the companion bots.
enum BotState {
  idle,
  listening,
  thinking,
  speaking,
  walking,
  running,
  celebrating,
  alerting,
}

/// A reusable widget that animates a bot image based on the provided [state].
///
/// * [assetPath] – path to the bot PNG asset (e.g. `assets/bots/blue_bot.png`).
/// * [size] – width and height of the widget (default 120).
/// * [loopDuration] – base duration of the animation loop; each state may use a fraction.
/// * [isNova] – true for Nova (blue tint), false for Pinky (pink tint).
class BotAnimator extends StatefulWidget {
  const BotAnimator({
    super.key,
    required this.assetPath,
    this.state = BotState.idle,
    this.size = 120.0,
    this.loopDuration = const Duration(seconds: 2),
    this.isNova = true,
  });

  final String assetPath;
  final BotState state;
  final double size;
  final Duration loopDuration;
  final bool isNova;

  @override
  State<BotAnimator> createState() => _BotAnimatorState();
}

class _BotAnimatorState extends State<BotAnimator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.loopDuration)
      ..repeat();
  }

  @override
  void didUpdateWidget(covariant BotAnimator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.loopDuration != oldWidget.loopDuration) {
      _controller.duration = widget.loopDuration;
      _controller.reset();
      _controller.repeat();
    }
    // State changes trigger a rebuild; controller continues running.
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Optional tint for listening/alerting based on bot type.
  Color? _tintForState() {
    if (!widget.isNova &&
        (widget.state == BotState.listening || widget.state == BotState.alerting)) {
      return Colors.pinkAccent.withAlpha(51);
    }
    if (widget.isNova &&
        (widget.state == BotState.listening || widget.state == BotState.alerting)) {
      return Colors.blueAccent.withAlpha(51);
    }
    return null;
  }

  Widget _buildAnimated(BuildContext context) {
    final image = Image.asset(widget.assetPath,
        width: widget.size, height: widget.size);
    final tint = _tintForState();
    final base = tint == null
        ? image
        : ColorFiltered(
            colorFilter: ColorFilter.mode(tint, BlendMode.modulate), child: image);

    // Helper to get a value that oscillates between 0 and 1 linearly.
    double _osc() => (2 * _controller.value - 1).abs();

    switch (widget.state) {
      case BotState.idle:
        // gentle vertical bob and slight scale.
        final dy = 5 * (1 - _osc());
        final scale = 0.98 + 0.02 * (1 - _osc());
        return Transform.translate(
          offset: Offset(0, -dy),
          child: Transform.scale(scale: scale, child: base),
        );
      case BotState.listening:
        // subtle pulse.
        final scale = 1.0 + 0.05 * (1 - _osc());
        return Transform.scale(scale: scale, child: base);
      case BotState.thinking:
        // slow rotation + slight bob.
        final angle = 0.06 * (2 * _controller.value - 1);
        final dy = 4 * (1 - _osc());
        return Transform.translate(
          offset: Offset(0, -dy),
          child: Transform.rotate(angle: angle, child: base),
        );
      case BotState.speaking:
        // rhythmic vertical bounce.
        final dy = 6 * (1 - _osc());
        return Transform.translate(offset: Offset(0, -dy), child: base);
      case BotState.walking:
        // small horizontal sway and tilt.
        final dx = 6 * (2 * _controller.value - 1);
        final angle = 0.04 * (2 * _controller.value - 1);
        return Transform.translate(
          offset: Offset(dx, 0),
          child: Transform.rotate(angle: angle, child: base),
        );
      case BotState.running:
        // faster horizontal movement and bounce.
        final fast = (_controller.value * 2) % 1.0;
        final dx = 12 * (2 * fast - 1);
        final dy = 8 * (1 - (2 * fast - 1).abs());
        return Transform.translate(offset: Offset(dx, -dy), child: base);
      case BotState.celebrating:
        // joyful scaling bounce and rotation.
        final scale = 1.0 + 0.2 * (1 - _osc());
        final angle = 0.3 * (2 * _controller.value - 1);
        return Transform.rotate(
          angle: angle,
          child: Transform.scale(scale: scale, child: base),
        );
      case BotState.alerting:
        // quick side‑to‑side shake.
        final dx = 8 * (2 * _controller.value - 1);
        return Transform.translate(offset: Offset(dx, 0), child: base);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(animation: _controller, builder: (_, __) => _buildAnimated(context)),
    );
  }
}
