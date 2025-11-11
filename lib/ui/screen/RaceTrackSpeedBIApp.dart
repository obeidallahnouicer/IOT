import 'package:chronos/ui/screen/DashboardScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RaceTrackSpeedBIApp extends StatelessWidget {
  const RaceTrackSpeedBIApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    return MaterialApp(
      title: 'Race Track Speed BI',
      debugShowCheckedModeBanner: false,
      theme: _buildModernRacingTheme(),
      home: const DashboardScreen(),
    );
  }

  ThemeData _buildModernRacingTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,

      // Modern Color Scheme inspired by racing/automotive themes
      colorScheme: const ColorScheme.dark(
        // Primary: Racing Red with gradient feel
        primary: Color(0xFFFF3B30),
        primaryContainer: Color(0xFF2A0A0A),
        onPrimary: Colors.white,
        onPrimaryContainer: Color(0xFFFFB3B3),

        // Secondary: Electric Blue for speed/technology
        secondary: Color(0xFF007AFF),
        secondaryContainer: Color(0xFF0A1A2A),
        onSecondary: Colors.white,
        onSecondaryContainer: Color(0xFFB3D9FF),

        // Tertiary: Neon Green for acceleration/performance
        tertiary: Color(0xFF30D158),
        tertiaryContainer: Color(0xFF0A2A0A),
        onTertiary: Colors.black,
        onTertiaryContainer: Color(0xFFB3FFB3),

        // Background: Deep automotive blacks
        surface: Color(0xFF111318),
        // Slightly warmer than pure black
        surfaceContainerLowest: Color(0xFF0A0C0F),
        surfaceContainerLow: Color(0xFF191C21),
        surfaceContainer: Color(0xFF1D2026),
        surfaceContainerHigh: Color(0xFF272A30),
        surfaceContainerHighest: Color(0xFF32353B),

        onSurface: Color(0xFFE5E5E7),
        onSurfaceVariant: Color(0xFFBDBDBD),

        // Error: Bright warning red
        error: Color(0xFFFF453A),
        onError: Colors.white,
        errorContainer: Color(0xFF2A0A0A),
        onErrorContainer: Color(0xFFFFB3B3),

        // Outline colors for borders and dividers
        outline: Color(0xFF48484A),
        outlineVariant: Color(0xFF2C2C2E),

        // Inverse colors
        inverseSurface: Color(0xFFE5E5E7),
        onInverseSurface: Color(0xFF111318),
        inversePrimary: Color(0xFFCC0000),
      ),

      // Background colors
      scaffoldBackgroundColor: const Color(0xFF0A0C0F),
      canvasColor: const Color(0xFF111318),
      cardColor: const Color(0xFF1D2026),
      dividerColor: const Color(0xFF48484A),

      // Typography with modern racing feel
      fontFamily: 'SF Pro Display',
      // Fallback to system font if not available
      textTheme: const TextTheme(
        // Display styles - for large hero text
        displayLarge: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 57,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.25,
          height: 1.12,
        ),
        displayMedium: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 45,
          fontWeight: FontWeight.w400,
          letterSpacing: 0,
          height: 1.16,
        ),
        displaySmall: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 36,
          fontWeight: FontWeight.w400,
          letterSpacing: 0,
          height: 1.22,
        ),

        // Headline styles - for section headers
        headlineLarge: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 32,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
          height: 1.25,
        ),
        headlineMedium: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 28,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          height: 1.29,
        ),
        headlineSmall: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 24,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          height: 1.33,
        ),

        // Title styles - for card titles
        titleLarge: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          height: 1.27,
        ),
        titleMedium: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.15,
          height: 1.50,
        ),
        titleSmall: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          height: 1.43,
        ),

        // Body styles - for content
        bodyLarge: TextStyle(
          color: Color(0xFFBDBDBD),
          fontSize: 16,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.5,
          height: 1.50,
        ),
        bodyMedium: TextStyle(
          color: Color(0xFFBDBDBD),
          fontSize: 14,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.25,
          height: 1.43,
        ),
        bodySmall: TextStyle(
          color: Color(0xFF8E8E93),
          fontSize: 12,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.4,
          height: 1.33,
        ),

        // Label styles - for buttons and small text
        labelLarge: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          height: 1.43,
        ),
        labelMedium: TextStyle(
          color: Color(0xFFBDBDBD),
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          height: 1.33,
        ),
        labelSmall: TextStyle(
          color: Color(0xFF8E8E93),
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          height: 1.45,
        ),
      ),

      // AppBar theme
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF111318),
        foregroundColor: Color(0xFFE5E5E7),
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Color(0xFF1D2026),
        titleTextStyle: TextStyle(
          color: Color(0xFFE5E5E7),
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: Color(0xFF0A0C0F),
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      ),
      // Elevated button theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF3B30),
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: const Color(0xFFFF3B30).withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),

      // Floating action button theme
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Color(0xFFFF3B30),
        foregroundColor: Colors.white,
        elevation: 6,
        shape: CircleBorder(),
      ),

      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1D2026),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF48484A), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF48484A), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF007AFF), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFF453A), width: 1),
        ),
        labelStyle: const TextStyle(color: Color(0xFFBDBDBD), fontSize: 16),
        hintStyle: const TextStyle(color: Color(0xFF8E8E93), fontSize: 16),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),

      // Bottom navigation bar theme
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF111318),
        selectedItemColor: Color(0xFFFF3B30),
        unselectedItemColor: Color(0xFF8E8E93),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),

      // Switch theme
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return const Color(0xFF8E8E93);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Color(0xFF30D158);
          }
          return const Color(0xFF48484A);
        }),
      ),

      // Slider theme
      sliderTheme: const SliderThemeData(
        activeTrackColor: Color(0xFFFF3B30),
        inactiveTrackColor: Color(0xFF48484A),
        thumbColor: Colors.white,
        overlayColor: Color(0x1FFF3B30),
        valueIndicatorColor: Color(0xFFFF3B30),
        valueIndicatorTextStyle: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
