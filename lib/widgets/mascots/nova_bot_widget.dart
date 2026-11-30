import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/app_colors.dart';
import 'mascot_controller.dart';

/// Nova (Blue AI Assistant) - Live Interactive Mascot with 60 FPS Animations
class NovaBotWidget extends ConsumerStatefulWidget {
  final double? size;
  final bool isInteractive;
  final VoidCallback? onTap;
  final String? customSpeech;

  const NovaBotWidget({
    super.key,
    this.size,
    this.isInteractive = true,
    this.onTap,
    this.customSpeech,
  });

  @override
  ConsumerState<NovaBotWidget> createState() => _NovaBotWidgetState();
}

class _NovaBotWidgetState extends ConsumerState<NovaBotWidget>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _pulseController;
  late AnimationController _bounceController;
  Timer? _blinkTimer;
  Timer? _speechTimer;

  bool _isLocalBlinking = false;
  Offset _cursorOffset = Offset.zero;
  String? _localSpeech;

  final List<String> _novaSpeechOptions = [
    "At your service, Commander! 🚀",
    "All AI systems online and optimal! ⚡",
    "Let me know if you need anything! 💙",
    "Ready to optimize your workflow! ✨",
    "Let's explore your ecosystem! 🌟",
  ];

  @override
  void initState() {
    super.initState();
    // Floating Animation
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);

    // Breathing / Pulse Glow Animation
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    // Celebration Bounce Animation
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _startBlinkLoop();
    _startSpeechLoop();
  }

  void _startBlinkLoop() {
    _blinkTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted) return;
      setState(() => _isLocalBlinking = true);
      Future.delayed(const Duration(milliseconds: 180), () {
        if (mounted) setState(() => _isLocalBlinking = false);
      });
    });
  }

  void _startSpeechLoop() {
    _speechTimer = Timer.periodic(const Duration(seconds: 16), (timer) {
      if (!mounted) return;
      if (widget.customSpeech != null) return;
      final show = math.Random().nextDouble() < 0.5;
      if (show) {
        final phrase =
            _novaSpeechOptions[math.Random().nextInt(
              _novaSpeechOptions.length,
            )];
        setState(() => _localSpeech = phrase);
        Future.delayed(const Duration(seconds: 4), () {
          if (mounted) setState(() => _localSpeech = null);
        });
      }
    });
  }

  double _getResponsiveSize(BuildContext context) {
    if (widget.size != null) return widget.size!;
    final width = MediaQuery.of(context).size.width;
    if (width >= 1800) {
      return 360.0; // Large monitors 340+
    } else if (width >= 1440) {
      return 340.0; // Large desktop 340+
    } else if (width >= 1200) {
      return (width * 0.24).clamp(260.0, 320.0); // Desktop 260-320
    } else if (width >= 900) {
      return (width * 0.26).clamp(220.0, 260.0); // Laptop 220-260
    } else if (width >= 600) {
      return (width * 0.30).clamp(170.0, 210.0); // Tablet 170-210
    } else {
      return (width * 0.34).clamp(110.0, 140.0); // Phone 110-140
    }
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _speechTimer?.cancel();
    _floatController.dispose();
    _pulseController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveSize = _getResponsiveSize(context);
    final mascotState = ref.watch(novaStateProvider);
    final isSleeping = mascotState.action == MascotAction.sleeping;
    final isCelebrating = mascotState.action == MascotAction.celebrate;
    final isThinking = mascotState.action == MascotAction.think;
    final isListening = mascotState.action == MascotAction.listen;
    final displaySpeech =
        widget.customSpeech ?? mascotState.speechBubble ?? _localSpeech;

    if (isCelebrating && !_bounceController.isAnimating) {
      _bounceController
          .forward(from: 0)
          .then((_) => _bounceController.reverse());
    }

    return MouseRegion(
      onHover: (event) {
        if (widget.isInteractive) {
          final center = Offset(effectiveSize / 2, effectiveSize / 2);
          final dx = ((event.localPosition.dx - center.dx) / center.dx).clamp(
            -1.0,
            1.0,
          );
          final dy = ((event.localPosition.dy - center.dy) / center.dy).clamp(
            -1.0,
            1.0,
          );
          setState(() => _cursorOffset = Offset(dx, dy));
          ref
              .read(novaStateProvider.notifier)
              .trackPointer(
                event.localPosition,
                Size(effectiveSize, effectiveSize),
              );
        }
      },
      onExit: (_) {
        if (widget.isInteractive) {
          setState(() => _cursorOffset = Offset.zero);
        }
      },
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _floatController,
          _pulseController,
          _bounceController,
        ]),
        builder: (context, child) {
          final floatY = isSleeping
              ? 0.0
              : math.sin(_floatController.value * 2 * math.pi) * 8.0;
          final pulseScale = 1.0 + (_pulseController.value * 0.04);
          final bounceY = _bounceController.value * -18.0;
          final tiltAngle =
              (_cursorOffset.dx * 0.08) +
              math.sin(_floatController.value * math.pi) * 0.03;

          return Transform.translate(
            offset: Offset(
              mascotState.walkOffset.dx,
              floatY + bounceY + mascotState.walkOffset.dy,
            ),
            child: Transform.rotate(
              angle: tiltAngle,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _localSpeech = "Commander, Nova is ready! ⚡";
                  });
                  _bounceController
                      .forward(from: 0)
                      .then((_) => _bounceController.reverse());
                  Future.delayed(const Duration(seconds: 3), () {
                    if (mounted) setState(() => _localSpeech = null);
                  });
                  if (widget.onTap != null) widget.onTap!();
                },
                child: SizedBox(
                  width: effectiveSize,
                  height: effectiveSize + 35,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    clipBehavior: Clip.none,
                    children: [
                      // Cyan Breathing Glow Halo Behind Nova
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: effectiveSize * pulseScale * 0.85,
                        height: effectiveSize * pulseScale * 0.85,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: isListening
                                  ? AppColors.emeraldGreen.withAlpha(180)
                                  : isThinking
                                  ? AppColors.stellarAmber.withAlpha(180)
                                  : isSleeping
                                  ? AppColors.cyberCyan.withAlpha(50)
                                  : AppColors.cyberCyan.withAlpha(160),
                              blurRadius: isCelebrating ? 45 : 32,
                              spreadRadius: isCelebrating ? 10 : 4,
                            ),
                          ],
                        ),
                      ),

                      // Sleeping Zzz Bubble Overlay
                      if (isSleeping)
                        Positioned(
                          top: -10,
                          right: 10,
                          child: Text(
                            'Zzz...',
                            style: TextStyle(
                              color: AppColors.cyberCyan,
                              fontSize: 16 + (_pulseController.value * 4),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                      // Thinking / Listening Glowing Halo Ring
                      if (isThinking || isListening)
                        Positioned(
                          top: 0,
                          child: Container(
                            width: effectiveSize * 0.9,
                            height: effectiveSize * 0.9,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isListening
                                    ? AppColors.emeraldGreen
                                    : AppColors.stellarAmber,
                                width: 2.5,
                              ),
                            ),
                          ),
                        ),

                      // Nova Bot Image Body with Eye Blink Opacity
                      AnimatedScale(
                        duration: const Duration(milliseconds: 200),
                        scale: pulseScale,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 150),
                          opacity: (_isLocalBlinking || mascotState.isBlinking)
                              ? 0.75
                              : (isSleeping ? 0.6 : 1.0),
                          child: Image.asset(
                            'assets/bots/blue_bot.png',
                            width: effectiveSize,
                            height: effectiveSize,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: effectiveSize,
                                height: effectiveSize,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.novaBlue,
                                  border: Border.all(
                                    color: AppColors.cyberCyan,
                                    width: 3,
                                  ),
                                  boxShadow: AppColors.cyanGlow,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.smart_toy_rounded,
                                      color: Colors.white,
                                      size: effectiveSize * 0.4,
                                    ),
                                    const Text(
                                      'NOVA',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 12,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      // Speech Bubble Overlay
                      if (displaySpeech != null)
                        Positioned(
                          top: -24,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            constraints: BoxConstraints(
                              maxWidth: effectiveSize * 1.5,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.spaceCardBg.withAlpha(245),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: AppColors.cyberCyan,
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.cyberCyan.withAlpha(100),
                                  blurRadius: 18,
                                ),
                              ],
                            ),
                            child: Text(
                              displaySpeech,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
