import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/app_colors.dart';
import 'mascot_controller.dart';

class PinkyBotWidget extends ConsumerStatefulWidget {
  final double? size;
  final bool isInteractive;
  final VoidCallback? onTap;
  final String? customSpeech;

  const PinkyBotWidget({
    super.key,
    this.size,
    this.isInteractive = true,
    this.onTap,
    this.customSpeech,
  });

  @override
  ConsumerState<PinkyBotWidget> createState() => _PinkyBotWidgetState();
}

class _PinkyBotWidgetState extends ConsumerState<PinkyBotWidget>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _pulseController;
  late AnimationController _bounceController;
  Timer? _actionTimer;
  Timer? _speechTimer;
  bool _isBlinking = false;
  Offset _cursorOffset = Offset.zero;
  String? _activeSpeech;

  final List<String> _pinkySpeechOptions = [
    "Don't forget your daily goals! ⏰",
    "Big achievements start with small steps 💕",
    "Stay hydrated and stay bright! 🌸",
    "You are doing fantastic today! ✨",
    "Ready to create something beautiful! 🎨",
  ];

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _startRandomAnimationLoop();
    _startSpeechLoop();
  }

  void _startRandomAnimationLoop() {
    _actionTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted) return;
      final rand = math.Random().nextInt(6);
      setState(() {
        if (rand == 0) {
          _isBlinking = true;
          Future.delayed(const Duration(milliseconds: 200), () {
            if (mounted) setState(() => _isBlinking = false);
          });
        }
      });
    });
  }

  void _startSpeechLoop() {
    _speechTimer = Timer.periodic(const Duration(seconds: 14), (timer) {
      if (!mounted) return;
      if (widget.customSpeech != null) return;
      final showSpeech = math.Random().nextDouble() < 0.5;
      if (showSpeech) {
        final phrase =
            _pinkySpeechOptions[math.Random().nextInt(
              _pinkySpeechOptions.length,
            )];
        setState(() => _activeSpeech = phrase);
        Future.delayed(const Duration(seconds: 4), () {
          if (mounted) setState(() => _activeSpeech = null);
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
    _actionTimer?.cancel();
    _speechTimer?.cancel();
    _floatController.dispose();
    _pulseController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveSize = _getResponsiveSize(context);
    final mascotState = ref.watch(pinkyStateProvider);
    final isSleeping = mascotState.action == MascotAction.sleeping;
    final isCelebrating = mascotState.action == MascotAction.celebrate;
    final isThinking = mascotState.action == MascotAction.think;
    final isListening = mascotState.action == MascotAction.listen;
    final displaySpeech =
        widget.customSpeech ?? mascotState.speechBubble ?? _activeSpeech;

    if (isCelebrating && !_bounceController.isAnimating) {
      _bounceController
          .forward(from: 0)
          .then((_) => _bounceController.reverse());
    }

    return MouseRegion(
      onHover: (event) {
        if (widget.isInteractive) {
          setState(() {
            _cursorOffset = Offset(
              (event.localPosition.dx - effectiveSize / 2) /
                  (effectiveSize / 2),
              (event.localPosition.dy - effectiveSize / 2) /
                  (effectiveSize / 2),
            );
          });
          ref
              .read(pinkyStateProvider.notifier)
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
              : math.sin((_floatController.value + 0.4) * 2 * math.pi) * 8;
          final pulseScale = 1.0 + (_pulseController.value * 0.04);
          final bounceY = _bounceController.value * -16.0;
          final tiltAngle =
              (_cursorOffset.dx * 0.08) -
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
                    _activeSpeech = "Sending positive energy! 💕";
                  });
                  _bounceController
                      .forward(from: 0)
                      .then((_) => _bounceController.reverse());
                  Future.delayed(const Duration(seconds: 3), () {
                    if (mounted) setState(() => _activeSpeech = null);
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
                      // Pink Breathing Glow Halo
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
                                  ? AppColors.softPink.withAlpha(50)
                                  : AppColors.softPink.withAlpha(160),
                              blurRadius: isCelebrating ? 45 : 34,
                              spreadRadius: isCelebrating ? 10 : 5,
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
                              color: AppColors.softPink,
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

                      // Pinky Bot Main Image
                      AnimatedScale(
                        duration: const Duration(milliseconds: 200),
                        scale: pulseScale,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 150),
                          opacity: (_isBlinking || mascotState.isBlinking)
                              ? 0.75
                              : (isSleeping ? 0.6 : 1.0),
                          child: Image.asset(
                            'assets/bots/pink_bot.png',
                            width: effectiveSize,
                            height: effectiveSize,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: effectiveSize,
                                height: effectiveSize,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.pinkyPink,
                                  border: Border.all(
                                    color: AppColors.softPink,
                                    width: 3,
                                  ),
                                  boxShadow: AppColors.pinkGlow,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.face_rounded,
                                      color: Colors.white,
                                      size: effectiveSize * 0.4,
                                    ),
                                    const Text(
                                      'PINKY',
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
                                color: AppColors.softPink,
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.softPink.withAlpha(100),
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
