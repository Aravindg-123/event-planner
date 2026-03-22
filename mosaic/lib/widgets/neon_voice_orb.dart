import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Animated Neon Voice Orb — the interactive centerpiece of Mosaic.
///
/// Renders concentric animated rings using CustomPainter.
/// Pulses with a [ScaleTransition] when [isListening] is true.
class NeonVoiceOrb extends StatefulWidget {
  final bool isListening;
  final VoidCallback? onTap;

  const NeonVoiceOrb({
    super.key,
    this.isListening = false,
    this.onTap,
  });

  @override
  State<NeonVoiceOrb> createState() => _NeonVoiceOrbState();
}

class _NeonVoiceOrbState extends State<NeonVoiceOrb>
    with TickerProviderStateMixin {
  late AnimationController _ringController;
  late AnimationController _breathController;
  late AnimationController _pulseController;

  late Animation<double> _ringAnimation;
  late Animation<double> _breathAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _ringAnimation = CurvedAnimation(
      parent: _ringController,
      curve: Curves.linear,
    );

    _breathAnimation = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
  }

  @override
  void didUpdateWidget(NeonVoiceOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isListening && !oldWidget.isListening) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isListening && oldWidget.isListening) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _ringController.dispose();
    _breathController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_ringAnimation, _breathAnimation, _pulseAnimation]),
        builder: (context, _) {
          final scale = widget.isListening
              ? _pulseAnimation.value
              : _breathAnimation.value;

          return Transform.scale(
            scale: scale,
            child: SizedBox(
              width: 220,
              height: 220,
              child: CustomPaint(
                painter: _OrbPainter(
                  ringProgress: _ringAnimation.value,
                  isListening: widget.isListening,
                ),
                child: Center(
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.neonBlue.withOpacity(0.9),
                          AppColors.neonPurple.withOpacity(0.7),
                          AppColors.neonPink.withOpacity(0.5),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.neonBlueGlow,
                          blurRadius: 30,
                          spreadRadius: 8,
                        ),
                        BoxShadow(
                          color: AppColors.neonPinkGlow,
                          blurRadius: 50,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Icon(
                      widget.isListening ? Icons.graphic_eq_rounded : Icons.mic_rounded,
                      color: Colors.white,
                      size: 38,
                    ),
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

class _OrbPainter extends CustomPainter {
  final double ringProgress;
  final bool isListening;

  _OrbPainter({required this.ringProgress, required this.isListening});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radii = [52.0, 72.0, 92.0, 108.0];
    final colors = [
      AppColors.neonBlue,
      AppColors.neonPurple,
      AppColors.neonPink,
      AppColors.neonCyan,
    ];

    for (int i = 0; i < radii.length; i++) {
      final progress = (ringProgress + i * 0.25) % 1.0;
      final sweepAngle = isListening ? pi * 1.8 : pi * 0.6;
      final startAngle = 2 * pi * progress;
      final opacity = isListening ? 0.9 : 0.5;

      final paint = Paint()
        ..color = colors[i].withOpacity(opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isListening ? 2.5 : 1.5
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, isListening ? 6 : 3);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radii[i]),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      // Draw a small bright dot at the leading edge
      final dotAngle = startAngle + sweepAngle;
      final dotX = center.dx + radii[i] * cos(dotAngle);
      final dotY = center.dy + radii[i] * sin(dotAngle);
      canvas.drawCircle(
        Offset(dotX, dotY),
        isListening ? 3.5 : 2.5,
        Paint()
          ..color = colors[i]
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4),
      );
    }
  }

  @override
  bool shouldRepaint(_OrbPainter old) =>
      old.ringProgress != ringProgress || old.isListening != isListening;
}
