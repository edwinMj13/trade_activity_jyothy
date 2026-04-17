
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_dimensions.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData.light().copyWith(
    brightness: Brightness.light,
    primaryColor: AppColors.primary,
    primaryColorLight: AppColors.primary,
    primaryColorDark: AppColors.primary,
    colorScheme: ColorScheme.light(
      secondary: AppColors.secondary,
      primary: AppColors.primary,
      surface: AppColors.white,
      brightness: Brightness.light,
      onPrimary: AppColors.primary,
      onSecondary: AppColors.secondary,
    ),
    textTheme: GoogleFonts.poppinsTextTheme(_textTheme(Colors.black)),
    cardColor: AppColors.white,
    dividerTheme: DividerThemeData(color: AppColors.lightGrey, thickness: 0.2),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(backgroundColor: Colors.white,),
    datePickerTheme: DatePickerThemeData(),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith<Color>(
            (states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.deepPurple; // selected color
          }
          return Colors.grey; // unselected color
        },
      ),
      overlayColor: WidgetStateProperty.all(Colors.deepPurple.withOpacity(0.1)),
      splashRadius: 20,
      visualDensity: VisualDensity.compact,
    ),
    bottomAppBarTheme:  BottomAppBarThemeData(
      color: AppColors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
  );

  static ThemeData darkTheme = ThemeData.dark().copyWith(
    brightness: Brightness.dark,
    primaryColor: AppColors.primary,
    primaryColorLight: AppColors.primary,
    primaryColorDark: AppColors.primary,
    colorScheme: const ColorScheme.dark(
      secondary: AppColors.secondary,
      primary: AppColors.primary,
      surface: AppColors.black,
      brightness: Brightness.dark,
      onPrimary: AppColors.primary,
      onSecondary: AppColors.secondary,
    ),
    textTheme: GoogleFonts.poppinsTextTheme(_textTheme(AppColors.white)),
    cardColor: AppColors.darkGrey1,
    dividerTheme: const DividerThemeData(color: AppColors.darkGrey1, thickness: 0.2),
    scaffoldBackgroundColor: Colors.black,
    appBarTheme: const AppBarTheme(backgroundColor: Colors.black),
    bottomAppBarTheme: const BottomAppBarThemeData(
      color: AppColors.black,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
  );

  static TextTheme _textTheme(Color textColor) => TextTheme(
    bodyLarge:
    TextStyle(fontSize: TextDimensions.mediumText, color: textColor),
    bodyMedium:
    TextStyle(fontSize: TextDimensions.defaultText, color: textColor),
    bodySmall:
    TextStyle(fontSize: TextDimensions.smallText, color: textColor),
    displayLarge:
    TextStyle(fontSize: TextDimensions.bigText, color: textColor),
    displayMedium:
    TextStyle(fontSize: TextDimensions.mediumText, color: textColor),
    displaySmall:
    TextStyle(fontSize: TextDimensions.smallText, color: textColor),
    headlineSmall:
    TextStyle(fontSize: TextDimensions.defaultText, color: textColor),
    headlineMedium:
    TextStyle(fontSize: TextDimensions.mediumText, color: textColor),
    headlineLarge: TextStyle(
        fontSize: TextDimensions.bigText,
        fontWeight: FontWeight.w500,
        color: textColor),
    titleLarge:
    TextStyle(fontSize: TextDimensions.bigText, color: textColor),
    titleMedium:
    TextStyle(fontSize: TextDimensions.mediumText, color: textColor),
    titleSmall:
    TextStyle(fontSize: TextDimensions.smallText, color: textColor),
    labelLarge:
    TextStyle(fontSize: TextDimensions.bigText, color: textColor),
    labelSmall:
    TextStyle(fontSize: TextDimensions.smallText, color: textColor),
    labelMedium:
    TextStyle(fontSize: TextDimensions.mediumText, color: textColor),
  );

  // Helper method for BoxDecoration based on theme
  static BoxDecoration getBoxDecoration(
      BuildContext context, {
        BorderRadius? borderRadius, // Allowing custom borderRadius if needed
      }) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return BoxDecoration(
      color: isDarkMode ? AppColors.lightGrey : AppColors.white,
      borderRadius: borderRadius ??
          BorderRadius.circular(AppDimensions.mediumBorderRadius),

      // boxShadow: [
      //   BoxShadow(
      //     color: Colors.grey.withOpacity(0.2),
      //     spreadRadius: AppDimensions.boxShadowSpreadRadius,
      //     blurRadius: AppDimensions.boxShadowBlurRadius,
      //     offset: const Offset(
      //       AppDimensions.boxShadowOffsetX,
      //       AppDimensions.boxShadowOffsetY,
      //     ),
      //   ),
      // ],
    );
  }
}













// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
//
// import 'app_colors.dart';
// import 'app_dimensions.dart';
//
// class AppTheme {
//   static ThemeData lightTheme = ThemeData.light().copyWith(
//     brightness: Brightness.light,
//     primaryColor: AppColors.primary,
//     primaryColorLight: AppColors.primary,
//     primaryColorDark: AppColors.primary,
//     colorScheme: ColorScheme.light(
//       secondary: AppColors.primary.withAlpha(100),
//       primary: AppColors.primary,
//       surface: AppColors.white,
//       brightness: Brightness.light,
//       onPrimary: AppColors.primary,
//       onSecondary: AppColors.primary.withAlpha(100),
//     ),
//     textTheme: GoogleFonts.poppinsTextTheme(_textTheme(Colors.black)),
//     cardColor: AppColors.white,
//     dividerTheme: DividerThemeData(color: AppColors.lightGrey, thickness: 0.2),
//     scaffoldBackgroundColor: Colors.white,
//     appBarTheme: const AppBarTheme(backgroundColor: Colors.white,),
//     datePickerTheme: DatePickerThemeData(),
//     radioTheme: RadioThemeData(
//       fillColor: WidgetStateProperty.resolveWith<Color>(
//         (states) {
//           if (states.contains(WidgetState.selected)) {
//             return Colors.deepPurple; // selected color
//           }
//           return Colors.grey; // unselected color
//         },
//       ),
//       overlayColor: WidgetStateProperty.all(Colors.deepPurple.withOpacity(0.1)),
//       splashRadius: 20,
//       visualDensity: VisualDensity.compact,
//     ),
//     bottomAppBarTheme:  BottomAppBarThemeData(
//       color: AppColors.white,
//       surfaceTintColor: Colors.transparent,
//       elevation: 0,
//     ),
//   );
//
//   static ThemeData darkTheme = ThemeData.dark().copyWith(
//     brightness: Brightness.dark,
//     primaryColor: AppColors.secondary,
//     primaryColorLight: AppColors.secondary,
//     primaryColorDark: AppColors.secondary,
//     colorScheme: ColorScheme.dark(
//       secondary: AppColors.secondary.withAlpha(100),
//       primary: AppColors.secondary,
//       surface: AppColors.black,
//       brightness: Brightness.dark,
//       onPrimary: AppColors.secondary,
//       onSecondary: AppColors.secondary.withAlpha(100),
//     ),
//     textTheme: GoogleFonts.poppinsTextTheme(_textTheme(AppColors.white)),
//     cardColor: AppColors.darkGrey1,
//     dividerTheme: const DividerThemeData(color: AppColors.darkGrey1, thickness: 0.2),
//     scaffoldBackgroundColor: Colors.black,
//     appBarTheme: const AppBarTheme(backgroundColor: Colors.black),
//     bottomAppBarTheme: const BottomAppBarThemeData(
//       color: AppColors.black,
//       surfaceTintColor: Colors.transparent,
//       elevation: 0,
//     ),
//   );
//
//   static TextTheme _textTheme(Color textColor) => TextTheme(
//         bodyLarge:
//             TextStyle(fontSize: TextDimensions.mediumText, color: textColor),
//         bodyMedium:
//             TextStyle(fontSize: TextDimensions.defaultText, color: textColor),
//         bodySmall:
//             TextStyle(fontSize: TextDimensions.smallText, color: textColor),
//         displayLarge:
//             TextStyle(fontSize: TextDimensions.bigText, color: textColor),
//         displayMedium:
//             TextStyle(fontSize: TextDimensions.mediumText, color: textColor),
//         displaySmall:
//             TextStyle(fontSize: TextDimensions.smallText, color: textColor),
//         headlineSmall:
//             TextStyle(fontSize: TextDimensions.defaultText, color: textColor),
//         headlineMedium:
//             TextStyle(fontSize: TextDimensions.mediumText, color: textColor),
//         headlineLarge: TextStyle(
//             fontSize: TextDimensions.bigText,
//             fontWeight: FontWeight.w500,
//             color: textColor),
//         titleLarge:
//             TextStyle(fontSize: TextDimensions.bigText, color: textColor),
//         titleMedium:
//             TextStyle(fontSize: TextDimensions.mediumText, color: textColor),
//         titleSmall:
//             TextStyle(fontSize: TextDimensions.smallText, color: textColor),
//         labelLarge:
//             TextStyle(fontSize: TextDimensions.bigText, color: textColor),
//         labelSmall:
//             TextStyle(fontSize: TextDimensions.smallText, color: textColor),
//         labelMedium:
//             TextStyle(fontSize: TextDimensions.mediumText, color: textColor),
//       );
//
//   // Helper method for BoxDecoration based on theme
//   static BoxDecoration getBoxDecoration(
//     BuildContext context, {
//     BorderRadius? borderRadius, // Allowing custom borderRadius if needed
//   }) {
//     bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
//
//     return BoxDecoration(
//       color: isDarkMode ? AppColors.lightGrey : AppColors.white,
//       borderRadius: borderRadius ??
//           BorderRadius.circular(AppDimensions.mediumBorderRadius),
//
//       // boxShadow: [
//       //   BoxShadow(
//       //     color: Colors.grey.withOpacity(0.2),
//       //     spreadRadius: AppDimensions.boxShadowSpreadRadius,
//       //     blurRadius: AppDimensions.boxShadowBlurRadius,
//       //     offset: const Offset(
//       //       AppDimensions.boxShadowOffsetX,
//       //       AppDimensions.boxShadowOffsetY,
//       //     ),
//       //   ),
//       // ],
//     );
//   }
// }


