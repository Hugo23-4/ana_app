import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Widget de feedback visual interactivo para la voz.
/// Soporta dos presentaciones:
/// 1. [VoiceWaveBars]: 5 barras ecualizadoras verticales que oscilan con el volumen.
/// 2. [VoiceWaveRipples]: Ondas concéntricas que pulsan alrededor del botón de micrófono.
class VoiceWaveBars extends StatelessWidget {
  final ValueNotifier<double> soundLevel;
  final Color? color;
  final double height;
  final double width;

  const VoiceWaveBars({
    super.key,
    required this.soundLevel,
    this.color,
    this.height = 20,
    this.width = 36,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = color ?? Theme.of(context).colorScheme.primary;

    return ValueListenableBuilder<double>(
      valueListenable: soundLevel,
      builder: (context, level, _) {
        // Multiplicadores de altura para cada una de las 5 barras
        final weights = [0.45, 0.75, 1.0, 0.7, 0.4];

        return SizedBox(
          height: height,
          width: width,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(5, (index) {
              final factor = weights[index];
              // Altura mínima garantizada de 4px, expandiéndose según el volumen
              final barHeight = math.max(4.0, height * (0.2 + (level * factor * 0.8)));

              return AnimatedContainer(
                duration: const Duration(milliseconds: 90),
                curve: Curves.easeOutQuad,
                width: 3.5,
                height: barHeight,
                decoration: BoxDecoration(
                  color: themeColor.withValues(alpha: 0.6 + (level * 0.4)),
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

/// Ondas o anillos concéntricos que pulsan reactivamente al hablar.
class VoiceWaveRipples extends StatelessWidget {
  final ValueNotifier<double> soundLevel;
  final Widget child;
  final Color rippleColor;
  final bool isListening;

  const VoiceWaveRipples({
    super.key,
    required this.soundLevel,
    required this.child,
    required this.rippleColor,
    required this.isListening,
  });

  @override
  Widget build(BuildContext context) {
    if (!isListening) {
      return child;
    }

    return ValueListenableBuilder<double>(
      valueListenable: soundLevel,
      builder: (context, level, _) {
        final scale1 = 1.0 + (level * 0.28);
        final scale2 = 1.0 + (level * 0.48);

        return Stack(
          alignment: Alignment.center,
          children: [
            // Anillo exterior
            AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              curve: Curves.easeOut,
              width: 104 * scale2,
              height: 104 * scale2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: rippleColor.withValues(alpha: math.max(0.08, level * 0.25)),
              ),
            ),
            // Anillo intermedio
            AnimatedContainer(
              duration: const Duration(milliseconds: 90),
              curve: Curves.easeOut,
              width: 96 * scale1,
              height: 96 * scale1,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: rippleColor.withValues(alpha: math.max(0.14, level * 0.38)),
              ),
            ),
            // Widget principal (botón de micrófono)
            child,
          ],
        );
      },
    );
  }
}
