import 'package:calculator/app_view.dart';
import 'package:flutter/material.dart';

const _lightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF5546C7),
  onPrimary: Colors.white,
  primaryContainer: Color(0xFFE9E5FF),
  onPrimaryContainer: Color(0xFF21165F),
  secondary: Color(0xFF625D79),
  onSecondary: Colors.white,
  secondaryContainer: Color(0xFFE9E3F5),
  onSecondaryContainer: Color(0xFF201B30),
  tertiary: Color(0xFF8A5268),
  onTertiary: Colors.white,
  error: Color(0xFFBA1A1A),
  onError: Colors.white,
  surface: Color(0xFFFAF9FF),
  onSurface: Color(0xFF191824),
  surfaceContainerLowest: Colors.white,
  surfaceContainerLow: Color(0xFFF5F3FA),
  surfaceContainer: Color(0xFFF0EEF6),
  surfaceContainerHigh: Color(0xFFEAE7F0),
  surfaceContainerHighest: Color(0xFFE3E0E9),
  outline: Color(0xFF797583),
  outlineVariant: Color(0xFFCAC5D3),
);

const _darkScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF5546C7),

  onPrimary: Colors.white,

  primaryContainer: Color(0xFF42358C),
  onPrimaryContainer: Color(0xFFE9E5FF),
  secondary: Color(0xFFC9C1DC),
  onSecondary: Color(0xFF302B40),
  secondaryContainer: Color(0xFF484258),
  onSecondaryContainer: Color(0xFFE9E3F5),
  tertiary: Color(0xFFE7B8CC),
  onTertiary: Color(0xFF512B3D),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  surface: Color(0xFF000000),
  onSurface: Color(0xFFE7E1EF),
  surfaceContainerLowest: Color(0xFF0E0D13),
  surfaceContainerLow: Color(0xFF1B1922),
  surfaceContainer: Color.fromARGB(255, 11, 11, 11),
  surfaceContainerHigh: Color(0xFF2B2933),
  surfaceContainerHighest: Color(0xFF36343E),
  outline: Color(0xFF938F9D),
  outlineVariant: Color(0xFF494550),
);

ThemeData _buildTheme(ColorScheme scheme) {
  return ThemeData(
    useMaterial3: true,
    brightness: scheme.brightness,
    colorScheme: scheme,
    fontFamily: 'IBMPlexMono',
    scaffoldBackgroundColor: scheme.surface,

    appBarTheme: AppBarTheme(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),

    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 57,
        fontWeight: FontWeight.w500,
        color: scheme.onSurface,
      ),
      displayMedium: TextStyle(
        fontSize: 45,
        fontWeight: FontWeight.w500,
        color: scheme.onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      bodyLarge: TextStyle(fontSize: 16, color: scheme.onSurface),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
    ),

    dividerTheme: DividerThemeData(color: scheme.outlineVariant, thickness: 1),

    splashFactory: InkRipple.splashFactory,
  );
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(_lightScheme),
      darkTheme: _buildTheme(_darkScheme),
      themeMode: ThemeMode.system,
      home: const AppView(),
    );
  }
}
