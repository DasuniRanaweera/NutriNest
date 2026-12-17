
import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  // NutriNest Premium Botanical colour palette
  static const Color deepForest = Color(0xFF123D2B);
  static const Color botanicalGreen = Color(0xFF246B45);
  static const Color naturalBeige = Color(0xFFD5B982);
  static const Color warmCream = Color(0xFFF5F0E5);
  static const Color softSage = Color(0xFFE8F2E5);

  // Compatibility names for existing screens
  static const Color warmIvory = warmCream;
  static const Color deepGreen = deepForest;
  static const Color sageGreen = botanicalGreen;
  static const Color paleSage = softSage;

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      scaffoldBackgroundColor: warmCream,

      colorScheme: ColorScheme.fromSeed(
        seedColor: deepForest,
        brightness: Brightness.light,
      ).copyWith(
        primary: deepForest,
        secondary: botanicalGreen,
        surface: warmCream,
        onPrimary: Colors.white,
        onSurface: deepForest,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: warmCream,
        foregroundColor: deepForest,
        elevation: 0,
        centerTitle: false,
      ),

      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: deepForest,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: deepForest,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: deepForest,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: deepForest,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: deepForest,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: deepForest,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: softSage,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: softSage,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: botanicalGreen,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
