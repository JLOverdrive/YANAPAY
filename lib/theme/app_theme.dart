import 'package:material_ui/material_ui.dart';

/// Paleta de colores centralizada del proyecto YANAPAY.
/// Basada en la dirección "Tierra y Maíz" (sección 2 de DISENO.md).
class AppColors {
  AppColors._();

  // Colores principales de la paleta
  static const Color cream = Color(0xFFFAF3E6); // Fondo de la app
  static const Color lightCream = Color(0xFFFFFBF3); // Superficie y tarjetas
  static const Color sand = Color(0xFFE6DAC3); // Bordes y separadores
  static const Color deepGreen = Color(0xFF1F4D3A); // Color primario de marca
  static const Color terracotta = Color(0xFFB34A25); // Acento de promociones
  static const Color corn = Color(0xFFE8B33C); // Acento de víveres prepagados
  static const Color darkCoffee = Color(0xFF2B2118); // Texto principal
  static const Color softCoffee = Color(0xFF6B5E50); // Texto secundario
  static const Color warmGray = Color(
    0xFF8A8175,
  ); // Estado agotado o finalizado
  static const Color error = Color(0xFFB3261E); // Mensajes y bordes de error

  // Colores fijos por tipo de apoyo en toda la app (sección 2)
  static const Color promotion = terracotta; // Promociones de alimentos
  static const Color donation = deepGreen; // Donaciones directas
  static const Color prepaidSupplies = corn; // Víveres prepagados
  static const Color prepaidSuppliesOnColor =
      darkCoffee; // Texto legible sobre maíz
}

/// Dimensiones y formas estándar del proyecto YANAPAY.
/// Basadas en la sección 4 de DISENO.md (esquinas de 12 a 16 px).
class AppDimensions {
  AppDimensions._();

  // Radio de esquinas (moderadas, no burbuja)
  static const double radiusSmall = 12.0;
  static const double radiusMedium = 16.0;

  // Bordes redondeados listos para componentes
  static const BorderRadius borderRadiusSmall = BorderRadius.all(
    Radius.circular(radiusSmall),
  );
  static const BorderRadius borderRadiusMedium = BorderRadius.all(
    Radius.circular(radiusMedium),
  );

  // Tamaño de texto mínimo permitido en toda la app
  static const double minFontSize = 16.0;
}

/// Configuración global del tema visual de YANAPAY.
/// Define tipografías (Fraunces y Nunito Sans), componentes y esquinas.
class AppTheme {
  AppTheme._();

  static const String bodyFontFamily = 'Nunito Sans';
  // Todos los encabezados reutilizan la misma familia sans serif.
  static const String titleFontFamily = bodyFontFamily;

  /// Tema claro de la aplicación.
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.cream,

      // Esquema de colores Material 3
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.deepGreen,
        onPrimary: AppColors.lightCream,
        secondary: AppColors.terracotta,
        onSecondary: AppColors.lightCream,
        tertiary: AppColors.corn,
        onTertiary: AppColors.darkCoffee,
        surface: AppColors.lightCream,
        onSurface: AppColors.darkCoffee,
        error: AppColors.error,
        onError: AppColors.lightCream,
        outline: AppColors.sand,
      ),

      // Tipografía general con mínimo de 16 px en lectura
      textTheme: const TextTheme(
        // Títulos en Nunito Sans para mantener una sola identidad tipográfica.
        displayLarge: TextStyle(
          fontFamily: titleFontFamily,
          fontSize: 32.0,
          fontWeight: FontWeight.w700,
          color: AppColors.darkCoffee,
        ),
        displayMedium: TextStyle(
          fontFamily: titleFontFamily,
          fontSize: 28.0,
          fontWeight: FontWeight.w700,
          color: AppColors.darkCoffee,
        ),
        displaySmall: TextStyle(
          fontFamily: titleFontFamily,
          fontSize: 24.0,
          fontWeight: FontWeight.w700,
          color: AppColors.darkCoffee,
        ),
        headlineLarge: TextStyle(
          fontFamily: titleFontFamily,
          fontSize: 24.0,
          fontWeight: FontWeight.w700,
          color: AppColors.darkCoffee,
        ),
        headlineMedium: TextStyle(
          fontFamily: titleFontFamily,
          fontSize: 22.0,
          fontWeight: FontWeight.w700,
          color: AppColors.darkCoffee,
        ),
        headlineSmall: TextStyle(
          fontFamily: titleFontFamily,
          fontSize: 20.0,
          fontWeight: FontWeight.w700,
          color: AppColors.darkCoffee,
        ),
        titleLarge: TextStyle(
          fontFamily: titleFontFamily,
          fontSize: 20.0,
          fontWeight: FontWeight.w700,
          color: AppColors.darkCoffee,
        ),
        titleMedium: TextStyle(
          fontFamily: titleFontFamily,
          fontSize: 18.0,
          fontWeight: FontWeight.w700,
          color: AppColors.darkCoffee,
        ),
        titleSmall: TextStyle(
          fontFamily: titleFontFamily,
          fontSize: 16.0,
          fontWeight: FontWeight.w700,
          color: AppColors.darkCoffee,
        ),

        // Textos de lectura en Nunito Sans (mínimo 16 px)
        bodyLarge: TextStyle(
          fontFamily: bodyFontFamily,
          fontSize: 18.0,
          fontWeight: FontWeight.w400,
          color: AppColors.darkCoffee,
        ),
        bodyMedium: TextStyle(
          fontFamily: bodyFontFamily,
          fontSize: 16.0,
          fontWeight: FontWeight.w400,
          color: AppColors.darkCoffee,
        ),
        bodySmall: TextStyle(
          fontFamily: bodyFontFamily,
          fontSize: 16.0, // Regla de diseño: mínimo 16 px
          fontWeight: FontWeight.w400,
          color: AppColors.softCoffee,
        ),

        // Botones y etiquetas destacadas en Nunito Sans
        labelLarge: TextStyle(
          fontFamily: bodyFontFamily,
          fontSize: 16.0,
          fontWeight: FontWeight.w600,
          color: AppColors.darkCoffee,
        ),
        labelMedium: TextStyle(
          fontFamily: bodyFontFamily,
          fontSize: 16.0,
          fontWeight: FontWeight.w600,
          color: AppColors.darkCoffee,
        ),
        labelSmall: TextStyle(
          fontFamily: bodyFontFamily,
          fontSize: 16.0,
          fontWeight: FontWeight.w600,
          color: AppColors.softCoffee,
        ),
      ),

      // Barra superior (AppBar)
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.darkCoffee,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: titleFontFamily,
          fontSize: 22.0,
          fontWeight: FontWeight.w700,
          color: AppColors.darkCoffee,
        ),
      ),

      // Tarjetas planas con borde arena y sin sombras fuertes (sección 4)
      cardTheme: const CardThemeData(
        color: AppColors.lightCream,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: AppColors.sand, width: 1.0),
          borderRadius: AppDimensions.borderRadiusMedium,
        ),
      ),

      // Botón principal elevado (grande y accesible)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.deepGreen,
          foregroundColor: AppColors.lightCream,
          elevation: 0,
          minimumSize: const Size.fromHeight(52.0),
          textStyle: const TextStyle(
            fontFamily: bodyFontFamily,
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppDimensions.borderRadiusMedium,
          ),
        ),
      ),

      // Botón secundario con borde
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.deepGreen,
          side: const BorderSide(color: AppColors.deepGreen, width: 1.5),
          minimumSize: const Size.fromHeight(52.0),
          textStyle: const TextStyle(
            fontFamily: bodyFontFamily,
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppDimensions.borderRadiusMedium,
          ),
        ),
      ),

      // Campos de texto y formularios
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightCream,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        hintStyle: TextStyle(
          fontFamily: bodyFontFamily,
          fontSize: 16.0,
          color: AppColors.softCoffee,
        ),
        labelStyle: TextStyle(
          fontFamily: bodyFontFamily,
          fontSize: 16.0,
          color: AppColors.softCoffee,
        ),
        border: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.sand, width: 1.0),
          borderRadius: AppDimensions.borderRadiusMedium,
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.sand, width: 1.0),
          borderRadius: AppDimensions.borderRadiusMedium,
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.deepGreen, width: 2.0),
          borderRadius: AppDimensions.borderRadiusMedium,
        ),
        errorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.error, width: 1.0),
          borderRadius: AppDimensions.borderRadiusMedium,
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.error, width: 2.0),
          borderRadius: AppDimensions.borderRadiusMedium,
        ),
      ),

      // Divisores
      dividerTheme: const DividerThemeData(
        color: AppColors.sand,
        thickness: 1.0,
        space: 1.0,
      ),
    );
  }
}
