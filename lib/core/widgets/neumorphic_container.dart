import 'package:flutter/material.dart';
import 'package:v4_career_app/core/theme/app_theme.dart';

// Enum definition remains the same
enum NeumorphicEffect { raised, pressed }

class NeumorphicContainer extends StatelessWidget {
  final Widget child;
  final NeumorphicEffect effect;

  const NeumorphicContainer({
    super.key,
    required this.child,
    this.effect = NeumorphicEffect.raised,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // CORRECTED: Use the new theme extension for shadows
    final themeExtension = theme.extension<AppThemeExtension>()!;
    final shadowLight = themeExtension.shadowLight;
    final shadowDark = themeExtension.shadowDark;
    final backgroundColor = theme.colorScheme.surface;

    List<BoxShadow> boxShadows;
    Gradient? gradient;

    if (effect == NeumorphicEffect.raised) {
      boxShadows = [
        BoxShadow(
          color: shadowDark,
          offset: const Offset(4, 4),
          blurRadius: 8,
          spreadRadius: 1,
        ),
        BoxShadow(
          color: shadowLight,
          offset: const Offset(-4, -4),
          blurRadius: 8,
          spreadRadius: 1,
        ),
      ];
    } else { // pressed
      boxShadows = [];
      gradient = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          shadowDark,
          backgroundColor,
          backgroundColor,
          shadowLight,
        ],
        stops: const [0.0, 0.1, 0.9, 1.0],
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: boxShadows,
        gradient: gradient,
      ),
      child: child,
    );
  }
}