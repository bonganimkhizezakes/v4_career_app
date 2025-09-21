import 'package:flutter/material.dart';

// CORRECTED: The theme extension now includes specific shadow colors.
@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.shadowLight,
    required this.shadowDark,
  });

  final Color shadowLight;
  final Color shadowDark;

  @override
  AppThemeExtension copyWith({Color? shadowLight, Color? shadowDark}) {
    return AppThemeExtension(
      shadowLight: shadowLight ?? this.shadowLight,
      shadowDark: shadowDark ?? this.shadowDark,
    );
  }

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) {
      return this;
    }
    return AppThemeExtension(
      shadowLight: Color.lerp(shadowLight, other.shadowLight, t)!,
      shadowDark: Color.lerp(shadowDark, other.shadowDark, t)!,
    );
  }
}

// ThemeData definitions are now separated into Light and Dark themes.
class AppThemes {
  static final lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF0F6FC), // Glacier
    colorScheme: const ColorScheme.light(
      surface: Color(0xFFFFFFFF), // White
      primary: Color(0xFFE94546), // Crimson Red
      onSurface: Color(0xFF1F2330), // Night Sky (for text)
    ),
    iconTheme: const IconThemeData(color: Color(0xFF1F2330)), // Night Sky icons
    extensions: <ThemeExtension<dynamic>>[
      AppThemeExtension(
        shadowLight: const Color(0xFFFFFFFF).withOpacity(0.25),
        shadowDark: const Color(0xFFDDE6F0).withOpacity(0.5),
      ),
    ],
  );

  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF1F2330), // Night Sky
    colorScheme: const ColorScheme.dark(
      surface: Color(0xFF1F2330), // Night Sky
      primary: Color(0xFFE94546), // Crimson Red
      onSurface: Color(0xFFFFFFFF), // White (for text)
    ),
    iconTheme: const IconThemeData(color: Color(0xFFE94546)), // Crimson Red icons
    extensions: <ThemeExtension<dynamic>>[
      AppThemeExtension(
        shadowLight: const Color(0xFFF0F6FC).withOpacity(0.05),
        shadowDark: const Color(0xFF000000).withOpacity(0.5),
      ),
    ],
  );
}