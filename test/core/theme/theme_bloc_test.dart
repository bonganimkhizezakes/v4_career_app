import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:v4_career_app/core/theme/app_theme.dart';
import 'package:v4_career_app/core/theme/theme_bloc.dart';

void main() {
  group('ThemeBloc', () {
    test('initial state is dark theme', () {
      expect(ThemeBloc().state.themeData, AppThemes.darkTheme);
    });

    blocTest<ThemeBloc, ThemeState>(
      'emits light theme when toggled from dark',
      build: () => ThemeBloc(),
      // Seed is not needed as it starts with dark theme by default
      act: (bloc) => bloc.add(ThemeToggled()),
      expect: () => [isA<ThemeState>().having((s) => s.themeData, 'themeData', AppThemes.lightTheme)],
    );

    blocTest<ThemeBloc, ThemeState>(
      'emits dark theme when toggled from light',
      build: () => ThemeBloc(),
      // Start the bloc in the light theme state
      seed: () => ThemeState(AppThemes.lightTheme),
      act: (bloc) => bloc.add(ThemeToggled()),
      expect: () => [isA<ThemeState>().having((s) => s.themeData, 'themeData', AppThemes.darkTheme)],
    );
  });
}