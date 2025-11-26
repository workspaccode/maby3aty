import 'package:fluent_ui/fluent_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ============ Colors ============

  // Light Theme Colors
  static const Color primaryLight = Color(0xFF0078D4); // Fluent Blue
  static const Color primaryLightHover = Color(0xFF106EBE);
  static const Color accentLight = Color(0xFF00B7C3); // Teal
  static const Color successLight = Color(0xFF107C10); // Green
  static const Color warningLight = Color(0xFFF7630C); // Orange
  static const Color dangerLight = Color(0xFFD13438); // Red
  static const Color backgroundLight = Color(0xFFF3F3F3);
  static const Color surfaceLight = Colors.white;
  static const Color textPrimaryLight = Color(0xFF1F1F1F);
  static const Color textSecondaryLight = Color(0xFF605E5C);

  // Dark Theme Colors
  static const Color primaryDark = Color(0xFF60CDFF);
  static const Color primaryDarkHover = Color(0xFF4FB3E3);
  static const Color accentDark = Color(0xFF00C7D4);
  static const Color successDark = Color(0xFF6CCB5F);
  static const Color warningDark = Color(0xFFF7630C);
  static const Color dangerDark = Color(0xFFE74856);
  static const Color backgroundDark = Color(0xFF1F1F1F);
  static const Color surfaceDark = Color(0xFF2D2D2D);
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFCCCCCC);

  // ============ Typography ============

  static TextStyle get displayLarge =>
      GoogleFonts.cairo(fontSize: 32, fontWeight: FontWeight.bold, height: 1.2);

  static TextStyle get displayMedium =>
      GoogleFonts.cairo(fontSize: 28, fontWeight: FontWeight.bold, height: 1.2);

  static TextStyle get headlineLarge =>
      GoogleFonts.cairo(fontSize: 24, fontWeight: FontWeight.w600, height: 1.3);

  static TextStyle get headlineMedium =>
      GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w600, height: 1.3);

  static TextStyle get titleLarge =>
      GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w500, height: 1.4);

  static TextStyle get titleMedium =>
      GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w500, height: 1.4);

  static TextStyle get bodyLarge => GoogleFonts.cairo(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    height: 1.5,
  );

  static TextStyle get bodyMedium => GoogleFonts.cairo(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    height: 1.5,
  );

  static TextStyle get bodySmall => GoogleFonts.cairo(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    height: 1.5,
  );

  static TextStyle get labelLarge =>
      GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w500, height: 1.4);

  static TextStyle get labelMedium =>
      GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w500, height: 1.4);

  static TextStyle get labelSmall =>
      GoogleFonts.cairo(fontSize: 10, fontWeight: FontWeight.w500, height: 1.4);

  // ============ Themes ============

  static FluentThemeData lightTheme(BuildContext context) {
    return FluentThemeData(
      brightness: Brightness.light,
      accentColor: AccentColor.swatch({
        'normal': primaryLight,
        'dark': primaryLightHover,
        'light': primaryLight.withOpacity(0.1),
      }),
      scaffoldBackgroundColor: backgroundLight,
      typography: Typography.fromBrightness(
        brightness: Brightness.light,
        color: textPrimaryLight,
      ),

      navigationPaneTheme: NavigationPaneThemeData(
        backgroundColor: surfaceLight,
        highlightColor: primaryLight.withOpacity(0.1),
        selectedIconColor: ButtonState.all(primaryLight),
        selectedTextStyle: ButtonState.all(
          titleMedium.copyWith(color: primaryLight),
        ),
        unselectedIconColor: ButtonState.all(textSecondaryLight),
        unselectedTextStyle: ButtonState.all(
          titleMedium.copyWith(color: textSecondaryLight),
        ),
      ),
      cardColor: surfaceLight,
      visualDensity: VisualDensity.standard,
    );
  }

  static FluentThemeData darkTheme(BuildContext context) {
    return FluentThemeData(
      brightness: Brightness.dark,
      accentColor: AccentColor.swatch({
        'normal': primaryDark,
        'dark': primaryDarkHover,
        'light': primaryDark.withOpacity(0.1),
      }),
      scaffoldBackgroundColor: backgroundDark,
      typography: Typography.fromBrightness(
        brightness: Brightness.dark,
        color: textPrimaryDark,
      ),
      navigationPaneTheme: NavigationPaneThemeData(
        backgroundColor: surfaceDark,
        highlightColor: primaryDark.withOpacity(0.1),
        selectedIconColor: ButtonState.all(primaryDark),
        selectedTextStyle: ButtonState.all(
          titleMedium.copyWith(color: primaryDark),
        ),
        unselectedIconColor: ButtonState.all(textSecondaryDark),
        unselectedTextStyle: ButtonState.all(
          titleMedium.copyWith(color: textSecondaryDark),
        ),
      ),
      cardColor: surfaceDark,
      visualDensity: VisualDensity.standard,
    );
  }

  // ============ Common Sizes ============

  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;

  // Modern radius values for curves
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 20.0;
  static const double radiusXXLarge = 24.0;

  static const double iconSizeSmall = 16.0;
  static const double iconSizeMedium = 20.0;
  static const double iconSizeLarge = 24.0;
  static const double iconSizeXLarge = 32.0;

  // Modern shadows and elevation
  static const double elevationSmall = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationLarge = 8.0;

  // Card decoration helper
  static BoxDecoration modernCard(BuildContext context, {Color? color}) {
    final isDark = FluentTheme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: color ?? (isDark ? surfaceDark : surfaceLight),
      borderRadius: BorderRadius.circular(radiusLarge),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  // Elevated card decoration
  static BoxDecoration elevatedCard(BuildContext context, {Color? color}) {
    final isDark = FluentTheme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: color ?? (isDark ? surfaceDark : surfaceLight),
      borderRadius: BorderRadius.circular(radiusXLarge),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(isDark ? 0.4 : 0.12),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
}
