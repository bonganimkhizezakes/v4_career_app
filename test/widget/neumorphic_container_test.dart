import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:v4_career_app/core/theme/app_theme.dart'; // Adjust import
import 'package:v4_career_app/core/widgets/neumorphic_container.dart'; // Adjust import

void main() {
  // CORRECTED: The test theme now must include the AppThemeExtension
  final testTheme = ThemeData(
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      surface: Color(0xFFF0F6FC),
      onSurface: Colors.grey,
    ),
    extensions: const <ThemeExtension<dynamic>>[
      AppThemeExtension(
        shadowLight: Colors.white,
        shadowDark: Color(0xFFA3B1C6),
      ),
    ],
  );

  Widget buildTestableWidget({
    required NeumorphicEffect effect,
    required Widget child,
  }) {
    return MaterialApp(
      theme: testTheme, // Use the corrected theme
      home: Scaffold(
        body: NeumorphicContainer(
          effect: effect,
          child: child,
        ),
      ),
    );
  }

  testWidgets('NeumorphicContainer renders its child', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestableWidget(
      effect: NeumorphicEffect.raised,
      child: const Text('Test Child'),
    ));

    expect(find.text('Test Child'), findsOneWidget);
  });

  testWidgets('NeumorphicContainer applies raised effect correctly', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestableWidget(
      effect: NeumorphicEffect.raised,
      child: const SizedBox(),
    ));

    final container = tester.widget<Container>(find.byType(Container).first);
    final decoration = container.decoration as BoxDecoration;

    expect(decoration.boxShadow, isNotNull);
    expect(decoration.boxShadow!.length, 2);
    expect(decoration.gradient, isNull);
  });

  testWidgets('NeumorphicContainer applies pressed effect correctly', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestableWidget(
      effect: NeumorphicEffect.pressed,
      child: const SizedBox(),
    ));

    final container = tester.widget<Container>(find.byType(Container).first);
    final decoration = container.decoration as BoxDecoration;

    expect(decoration.boxShadow, isEmpty);
    expect(decoration.gradient, isA<LinearGradient>());
  });
}