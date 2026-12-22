import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/support/row_highlight_splash.dart';

final _noPressedTint = WidgetStateProperty.resolveWith<Color?>(
  (states) => states.contains(WidgetState.pressed) ? Colors.transparent : null,
);

class MyTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      splashFactory: Platform.isIOS ? RowHighlightSplash.splashFactory : null,
      splashColor: Platform.isIOS ? AppColors.light.textPrimary.withValues(alpha: 0.12) : null,
      highlightColor: Platform.isIOS ? Colors.transparent : null,
      primaryColor: Colors.green,
      colorScheme: const ColorScheme.light().copyWith(
        primary: const Color.fromARGB(255, 43, 128, 46),
      ),
      scaffoldBackgroundColor: AppColors.light.background,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        foregroundColor: Colors.black,
        backgroundColor: AppColors.light.background,
        elevation: 0.5,
        scrolledUnderElevation: 0.5,
        shadowColor: Colors.black,
        surfaceTintColor: Colors.transparent,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          splashFactory: NoSplash.splashFactory,
          backgroundColor: AppColors.light.accent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: textTheme.labelLarge,
          iconColor: Colors.white,
          foregroundColor: Colors.white,
          elevation: 1,
        ).copyWith(overlayColor: _noPressedTint),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          splashFactory: NoSplash.splashFactory,
          backgroundColor: AppColors.light.accent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: textTheme.labelLarge,
          elevation: 0,
        ).copyWith(overlayColor: _noPressedTint),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          splashFactory: NoSplash.splashFactory,
          foregroundColor: AppColors.light.textPrimary,
          backgroundColor: AppColors.light.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: BorderSide(color: AppColors.light.border, width: 0.65),
          textStyle: textTheme.labelLarge!.copyWith(fontWeight: FontWeight.w500),
          elevation: 0,
        ).copyWith(overlayColor: _noPressedTint),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.light.accent; // Selected color
            }
            return Colors.transparent; // Unselected color
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white; // Selected text color
            }
            return Colors.black; // Unselected text color
          }),
          side: WidgetStateProperty.resolveWith<BorderSide>((Set<WidgetState> states) {
            if (states.contains(WidgetState.selected)) {
              return BorderSide(
                color: Colors.grey[300]!,
                width: 0.5,
              ); // Selected border
            }
            return BorderSide(
              color: Colors.grey[300]!,
              width: 0.5,
            ); // Unselected border
          }),
          shape: WidgetStateProperty.all<RoundedRectangleBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(
                color: Colors.grey[300]!,
                width: 0.5,
              ),
            ),
          ),
          textStyle: WidgetStateProperty.all<TextStyle>(textTheme.labelLarge!),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.light.divider,
        thickness: 1,
        space: 1,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.light.accent,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.light.accent,
        indicatorColor: AppColors.light.accent,
        unselectedLabelColor: AppColors.light.textSubtitle,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge?.copyWith(
          color: AppColors.light.textSubtitle,
          fontWeight: FontWeight.w400,
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: UnderlineTabIndicator(
          insets: const EdgeInsets.symmetric(horizontal: 8),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(3),
            topRight: Radius.circular(3),
          ),
          borderSide: BorderSide(
            color: AppColors.light.accent,
            width: 3,
          ),
        ),
        dividerColor: AppColors.light.border,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.light.accent,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        headerBackgroundColor: Colors.white,
        headerForegroundColor: AppColors.light.textPrimary,
        dayStyle: TextStyle(color: AppColors.light.textPrimary, fontSize: 16, fontWeight: FontWeight.w300),
        yearStyle: TextStyle(color: AppColors.light.textPrimary, fontSize: 16, fontWeight: FontWeight.w500),
        cancelButtonStyle: TextButton.styleFrom(
          foregroundColor: AppColors.light.textPrimary,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
        confirmButtonStyle: TextButton.styleFrom(
          foregroundColor: AppColors.light.textPrimary,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.0), // Rounded corners
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.0), // Rounded corners
        ),
        cancelButtonStyle: TextButton.styleFrom(
          foregroundColor: AppColors.light.textPrimary,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
        confirmButtonStyle: TextButton.styleFrom(
          foregroundColor: AppColors.light.textPrimary,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
        dialBackgroundColor: Colors.white,
        dialTextStyle: TextStyle(color: AppColors.light.textPrimary, fontSize: 16, fontWeight: FontWeight.w300),
        dialHandColor: AppColors.light.accent,
        hourMinuteColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.light.accent.withValues(alpha: 0.15);
          }
          return AppColors.light.surface;
        }),
        hourMinuteTextColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.light.accent;
          }
          return AppColors.light.textPrimary;
        }),
        dayPeriodColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.light.accent.withValues(alpha: 0.15);
          }
          return AppColors.light.surface;
        }),
        dayPeriodTextColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.light.accent;
          }
          return AppColors.light.textPrimary;
        }),
        entryModeIconColor: AppColors.light.accent,
        padding: const EdgeInsets.all(20),
      ),
      iconTheme: IconThemeData(color: AppColors.light.accent),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.light.border, width: 0.65),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.light.border, width: 0.65),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.light.accent, width: 0.65),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.red, width: 0.65),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.red, width: 0.65),
        ),
        filled: true,
        fillColor: AppColors.light.surface,
        contentPadding: const EdgeInsets.all(10),
        hintStyle: textTheme.bodyLarge!.copyWith(color: AppColors.light.textMuted),
        suffixIconColor: AppColors.light.textMuted,
        prefixIconColor: AppColors.light.textMuted,
      ),
      cardColor: AppColors.light.surface,
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: AppColors.light.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(15)),
          side: BorderSide(color: AppColors.light.border, width: 0.65),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.light.background,
        selectedItemColor: AppColors.light.accent,
        unselectedItemColor: Colors.black45,
        type: BottomNavigationBarType.fixed,
      ),
      fontFamily: 'Inter',
      textTheme: textTheme.apply(
        bodyColor: AppColors.light.textPrimary,
        displayColor: AppColors.light.textPrimary,
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle:
            TextStyle(color: AppColors.light.textPrimary, fontSize: 16, fontWeight: FontWeight.w400, height: 1.2),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.light.accent; // On color
          }
          return Colors.grey; // Off color
        }),
        trackColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.light.accent.withValues(alpha: 0.5); // On color
          }
          return Colors.grey.withValues(alpha: 0.5); // Off color
        }),
        overlayColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.light.accent.withValues(alpha: 0.2); // On color
          }
          return Colors.grey.withValues(alpha: 0.2); // Off color
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.light.accent; // On color
          }
          return Colors.white; // Off color
        }),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        modalBackgroundColor: AppColors.light.surface,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      splashFactory: Platform.isIOS ? RowHighlightSplash.splashFactory : null,
      splashColor: Platform.isIOS ? AppColors.dark.textPrimary.withValues(alpha: 0.12) : null,
      highlightColor: Platform.isIOS ? Colors.transparent : null,
      primaryColor: Colors.green,
      colorScheme: const ColorScheme.dark().copyWith(
        primary: AppColors.dark.accent,
      ),
      scaffoldBackgroundColor: AppColors.dark.background,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        foregroundColor: Colors.white,
        backgroundColor: AppColors.dark.background,
        elevation: 0.5,
        scrolledUnderElevation: 0.5,
        shadowColor: Colors.black,
        surfaceTintColor: Colors.transparent,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          splashFactory: NoSplash.splashFactory,
          backgroundColor: AppColors.dark.accent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: textTheme.labelLarge,
          iconColor: Colors.white,
          foregroundColor: Colors.white,
          elevation: 1,
        ).copyWith(overlayColor: _noPressedTint),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          splashFactory: NoSplash.splashFactory,
          backgroundColor: AppColors.dark.accent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: textTheme.labelLarge,
          elevation: 0,
        ).copyWith(overlayColor: _noPressedTint),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          splashFactory: NoSplash.splashFactory,
          foregroundColor: AppColors.dark.textPrimary,
          backgroundColor: AppColors.dark.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: BorderSide(color: AppColors.dark.border, width: 0.65),
          textStyle: textTheme.labelLarge!.copyWith(fontWeight: FontWeight.w500),
          elevation: 0,
        ).copyWith(overlayColor: _noPressedTint),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.dark.accent; // Selected color
            }
            return Colors.transparent; // Unselected color
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white; // Selected text color
            }
            return Colors.white70; // Unselected text color
          }),
          side: WidgetStateProperty.resolveWith<BorderSide>((Set<WidgetState> states) {
            return const BorderSide(color: Color(0x33FFFFFF), width: 0.5);
          }),
          shape: WidgetStateProperty.all<RoundedRectangleBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: const BorderSide(color: Color(0x33FFFFFF), width: 0.5),
            ),
          ),
          textStyle: WidgetStateProperty.all<TextStyle>(textTheme.labelLarge!),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.dark.divider,
        thickness: 1,
        space: 1,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.dark.accent,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.dark.accent,
        indicatorColor: AppColors.dark.accent,
        unselectedLabelColor: AppColors.dark.textSubtitle,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge?.copyWith(
          color: AppColors.dark.textSubtitle,
          fontWeight: FontWeight.w400,
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: UnderlineTabIndicator(
          insets: const EdgeInsets.symmetric(horizontal: 8),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(3),
            topRight: Radius.circular(3),
          ),
          borderSide: BorderSide(
            color: AppColors.dark.accent,
            width: 3,
          ),
        ),
        dividerColor: AppColors.dark.border,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.dark.accent,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        headerBackgroundColor: AppColors.dark.surface,
        headerForegroundColor: AppColors.dark.textPrimary,
        dayStyle: TextStyle(color: AppColors.dark.textPrimary, fontSize: 16, fontWeight: FontWeight.w300),
        yearStyle: TextStyle(color: AppColors.dark.textPrimary, fontSize: 16, fontWeight: FontWeight.w500),
        cancelButtonStyle: TextButton.styleFrom(
          foregroundColor: AppColors.dark.textPrimary,
          textStyle: const TextStyle(fontWeight: FontWeight.w500),
        ),
        confirmButtonStyle: TextButton.styleFrom(
          foregroundColor: AppColors.dark.textPrimary,
          textStyle: const TextStyle(fontWeight: FontWeight.w500),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.0),
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: AppColors.dark.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.0),
        ),
        cancelButtonStyle: TextButton.styleFrom(
          foregroundColor: AppColors.dark.textPrimary,
          textStyle: const TextStyle(fontWeight: FontWeight.w500),
        ),
        confirmButtonStyle: TextButton.styleFrom(
          foregroundColor: AppColors.dark.textPrimary,
          textStyle: const TextStyle(fontWeight: FontWeight.w500),
        ),
        dialBackgroundColor: AppColors.dark.surface,
        dialTextStyle: TextStyle(color: AppColors.dark.textPrimary, fontSize: 16, fontWeight: FontWeight.w300),
        dialHandColor: AppColors.dark.accent,
        hourMinuteColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.dark.accent.withValues(alpha: 0.15);
          }
          return AppColors.dark.background;
        }),
        hourMinuteTextColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.dark.accent;
          }
          return AppColors.dark.textPrimary;
        }),
        dayPeriodColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.dark.accent.withValues(alpha: 0.15);
          }
          return AppColors.dark.background;
        }),
        dayPeriodTextColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.dark.accent;
          }
          return AppColors.dark.textPrimary;
        }),
        entryModeIconColor: AppColors.dark.accent,
        padding: const EdgeInsets.all(20),
      ),
      iconTheme: IconThemeData(color: AppColors.dark.accent),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.dark.border, width: 0.65),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.dark.border, width: 0.65),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.dark.accent, width: 0.65),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.red, width: 0.65),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.red, width: 0.65),
        ),
        filled: true,
        fillColor: AppColors.dark.surface,
        contentPadding: const EdgeInsets.all(10),
        hintStyle: textTheme.bodyLarge!.copyWith(color: AppColors.dark.textMuted),
        suffixIconColor: AppColors.dark.textMuted,
        prefixIconColor: AppColors.dark.textMuted,
      ),
      cardColor: AppColors.dark.surface,
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: AppColors.dark.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(15)),
          side: BorderSide(color: AppColors.dark.border, width: 0.65),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.dark.background,
        selectedItemColor: AppColors.dark.accent,
        unselectedItemColor: Colors.white38,
        type: BottomNavigationBarType.fixed,
      ),
      fontFamily: 'Inter',
      textTheme: textTheme.apply(
        bodyColor: AppColors.dark.textPrimary,
        displayColor: AppColors.dark.textPrimary,
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle:
            TextStyle(color: AppColors.dark.textPrimary, fontSize: 16, fontWeight: FontWeight.w400, height: 1.2),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.dark.accent;
          }
          return Colors.grey;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.dark.accent.withValues(alpha: 0.5);
          }
          return Colors.grey.withValues(alpha: 0.5);
        }),
        overlayColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.dark.accent.withValues(alpha: 0.2);
          }
          return Colors.grey.withValues(alpha: 0.2);
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.dark.accent;
          }
          return AppColors.dark.surface;
        }),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        modalBackgroundColor: AppColors.dark.surface,
      ),
    );
  }
}

final textTheme = TextTheme(
  headlineLarge: TextStyle(fontSize: 30, fontWeight: FontWeight.w600, height: 1.25), // Hero heading
  headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 1.33), // Page title
  headlineSmall: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, height: 1.25), // Section header
  displaySmall: TextStyle(fontSize: 48, fontWeight: FontWeight.w600, height: 1.05),
  titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, height: 1.56), // Subheader
  titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, height: 1.50), // Subsection header / card title
  titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.43), // Secondary text / subtitle
  bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, height: 1.50), // Body text default (Base)
  bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.43), // Body text / secondary (SM)
  bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, height: 1.33), // Timestamps / small labels (XS)
  labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1), // Buttons / interactive
  labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, height: 1.15),
  labelSmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, height: 1.33),
);

abstract class AppTextStyles {
  // Year in review styles carry no colour; the screen sets white as the default text colour.
  static const TextStyle yearInReviewHero = TextStyle(
    fontSize: 132,
    fontWeight: FontWeight.w800,
    height: 0.95,
    letterSpacing: -6,
  );
  static const TextStyle yearInReviewDisplay = TextStyle(
    fontSize: 96,
    fontWeight: FontWeight.w800,
    height: 0.95,
    letterSpacing: -4,
  );
  static const TextStyle yearInReviewHeadlineLarge = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );
  static const TextStyle yearInReviewHeadline = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.33,
  );
  static const TextStyle yearInReviewStat = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1,
  );
  static const TextStyle yearInReviewTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );
  static const TextStyle yearInReviewSubtitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.5,
  );
  static const TextStyle yearInReviewBody = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );
  static const TextStyle yearInReviewBodySmall = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.43,
  );
  static const TextStyle yearInReviewCaption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.33,
  );
  static const TextStyle yearInReviewEyebrow = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.33,
    letterSpacing: 2,
  );
}

abstract class AppColors {
  const AppColors();

  static const AppColors light = MyLightColors();
  static const AppColors dark = MyDarkColors();

  Color get background;
  Color get surface;
  Color get accent;
  Color get textPrimary;
  Color get textSubtitle;
  Color get textMuted;
  Color get middleGrey;
  Color get border;
  Color get divider;
  Color get starColor;
  Color get stravaBackground;
  Color get stravaOrange;
  Color get onStrava;
  Color get warning;
  Color get warningBackground;
  Color get authButtonBackground;
  Color get authButtonBorder;
  Color get authButtonText;
  // LinearGradient get overlayGradient;
  Color get placeholderBackground;
  Color get placeholderMountain;

  // Year in review has its own palette that is the same in light and dark mode.
  Color get yearInReviewAccent => const Color(0xFF6EE7B7); // emerald-300
  Color get yearInReviewAccentMuted => const Color(0x736EE7B7); // emerald-300 at 45% opacity
  Color get yearInReviewAccentFaint => const Color(0x146EE7B7); // emerald-300 at 8% opacity
  Color get yearInReviewDeep => const Color(0xFF064E3B); // emerald-900
  Color get yearInReviewGradientStart => const Color(0xFF065F46); // emerald-800
  Color get yearInReviewGradientEnd => const Color(0xFF0F172A); // slate-900
  Color get yearInReviewShadow => const Color(0xFF020617); // slate-950
  Color get yearInReviewText => const Color(0xFFFFFFFF); // white
  Color get yearInReviewTextMuted => const Color(0xB3FFFFFF); // white at 70% opacity
  Color get yearInReviewSurface => const Color(0x1FFFFFFF); // white at 12% opacity
}

class MyLightColors extends AppColors {
  const MyLightColors();

  @override
  Color get background => const Color(0xFFF9FAFB); // gray-50
  @override
  Color get surface => const Color(0xFFFFFFFF); // white
  @override
  Color get accent => const Color(0xFF10B981); // emerald-500
  @override
  Color get textPrimary => const Color(0xFF111827); // gray-900
  @override
  Color get textSubtitle => const Color(0xFF4B5563); // gray-600
  @override
  Color get textMuted => const Color(0xFF6B7280); // gray-500
  @override
  Color get middleGrey => const Color(0xFF9CA3AF); // gray-400
  @override
  Color get border => const Color(0xFFD1D5DC);
  @override
  Color get divider => const Color(0xFFE5E7EB); // gray-200
  @override
  Color get starColor => const Color(0xFFF59E0B); // amber-400
  @override
  Color get stravaBackground => const Color.fromRGBO(255, 237, 232, 1);
  @override
  Color get stravaOrange => const Color(0xFFFC5200);
  @override
  Color get onStrava => const Color(0xFFFFFFFF);
  @override
  Color get warning => const Color(0xFFF87171); // red-400
  @override
  Color get warningBackground => const Color(0xFFFFEBEB); // red-100
  @override
  Color get authButtonBackground => const Color(0xFFFFFFFF);
  @override
  Color get authButtonBorder => const Color(0xFF747775);
  @override
  Color get authButtonText => const Color(0xFF1F1F1F);
  @override
  Color get placeholderBackground => const Color(0xFFE5E7EB); // gray-200
  @override
  Color get placeholderMountain => const Color(0xFFFFFFFF); // white
  // @override
  // LinearGradient get overlayGradient => const LinearGradient(
  //       begin: Alignment.topCenter,
  //       end: Alignment.bottomCenter,
  //       colors: [Colors.transparent, Color(0x99000000)],
  //     );
}

class MyDarkColors extends AppColors {
  const MyDarkColors();

  @override
  Color get background => const Color(0xFF111827); // gray-900
  @override
  Color get surface => const Color(0xFF1F2937); // gray-800
  @override
  Color get accent => const Color(0xFF11A071);
  @override
  Color get textPrimary => const Color(0xFFFFFFFF); // white
  @override
  Color get textSubtitle => const Color(0xFF9CA3AF); // gray-400
  @override
  Color get textMuted => const Color(0xFF6B7280); // gray-500
  @override
  Color get middleGrey => const Color(0xFF9CA3AF); // gray-400
  @override
  Color get border => const Color(0x33FFFFFF); // white at 20% opacity
  @override
  Color get divider => const Color(0xFF364153); // gray-800
  @override
  Color get starColor => const Color(0xFFF59E0B); // amber-400
  @override
  Color get stravaBackground => const Color.fromARGB(61, 247, 73, 25);
  @override
  Color get stravaOrange => const Color(0xFFFC5200);
  @override
  Color get onStrava => const Color(0xFFFFFFFF);
  @override
  Color get warning => const Color(0xFFF87171); // red-400
  @override
  Color get warningBackground => const Color.fromARGB(56, 232, 129, 33); // red-100
  @override
  Color get authButtonBackground => const Color(0xFF131314);
  @override
  Color get authButtonBorder => const Color(0xFF8E918F);
  @override
  Color get authButtonText => const Color(0xFFE3E3E3);
  @override
  Color get placeholderBackground => const Color(0xFF111827); // gray-900
  @override
  Color get placeholderMountain => const Color(0xFF364153);
  // @override
  // LinearGradient get overlayGradient => const LinearGradient(
  //       begin: Alignment.topCenter,
  //       end: Alignment.bottomCenter,
  //       colors: [Colors.transparent, Color(0xCC000000)],
  //     );
}

class AppMotion {
  final bool isReduced;
  const AppMotion._(this.isReduced);

  static const AppMotion reduced = AppMotion._(true);
  static const AppMotion normal = AppMotion._(false);

  Duration get fast => _duration(100);
  Duration get base => _duration(200);
  Duration get slow => _duration(320);
  Duration get celebrate => _duration(600);

  Curve get standard => Curves.easeOutCubic;
  Curve get emphasised => Curves.easeOutBack;
  Curve get exit => Curves.easeInCubic;

  Duration _duration(int milliseconds) {
    return isReduced ? Duration.zero : Duration(milliseconds: milliseconds);
  }
}

extension AppMotionExtension on BuildContext {
  AppMotion get motion => MediaQuery.disableAnimationsOf(this) ? AppMotion.reduced : AppMotion.normal;
}
