import 'package:flutter/cupertino.dart';

class AppDimensions {
  AppDimensions._();

  // Margins
  static const double veryBigMargin = 40;
  static const double bigMargin = 20;
  static const double defaultMargin = 8;
  static const double mediumMargin = 10;
  static const double smallMargin = 4;
  static const double verySmallMargin = 2;

  // Elevations
  static const double highElevation = 16;
  static const double mediumElevation = 8;
  static const double lightElevation = 4;

  // Sizes
  static const double verySmallSize = 5;
  static const double smallSize = 10;
  static const double defaultSize = 20;
  static const double mediumSize = 30;
  static const double largeSize = 50;
  static const double veryLargeSize = 100;

  // Border Radius
  static const double bigBorderRadius = 40;
  static const double mediumBorderRadius = 20;
  static const double smallBorderRadius = 10;
  static const double verySmallBorderRadius = 5;

  // Animation-specific
  static const double logoSlideStart = 50.0;
  static const double logoSlideEnd = 0.0;
  static const double logoOpacityStart = 0.0;
  static const double logoOpacityEnd = 1.0;

  // Splash Screen Layout
  static const double logoWidthFactor = 0.4;
  static const double logoHeightFactor = 0.15;
  static const double lottieWidthFactor1 = 0.25;
  static const double lottieHeightFactor1 = 0.25;
  static const double lottieWidthFactor2 = 0.08;
  static const double lottieHeightFactor2 = 0.08;

  // Miscellaneous
  static const double mediumpadding = 16.0;
  static const double boxShadowSpreadRadius = 1.0;
  static const double boxShadowBlurRadius = 5.0;
  static const double boxShadowOffsetX = 0.0;
  static const double boxShadowOffsetY = 1.0;
  static const double columnWidth = 0.3;
  static const double columnSpacing = 0.3;
  static const double borderRadius = 10.0;

  static const double bigText = 22;
  static const double veryBigText = 24;
  static const double defaultText = 18;
  static const double mediumText = 16;
  static const double subMediumText = 14;
  static const double smallText = 12;
  static const double smallSubMediumText = 13;
  static const double verySmallText = 10;
  static const double veryVerySmallText = 8;
  static const double veryVeryBigText = 26;


  // static const double mobileWidth = 300;

  static const double defaultRadian = 0.01745329;
  static const double custCubGphDftHeight = 240;

  static const double mobileWidth = 600;
  static const double tabletWidth = 900;

  static bool isMobileSize(BuildContext context) =>
      MediaQuery.of(context).size.width < mobileWidth;

  static bool isTabletSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mobileWidth && width < tabletWidth;
  }

  static bool isWebSize(BuildContext context) =>
      MediaQuery.of(context).size.width >= tabletWidth;
}


class TextDimensions {
  TextDimensions._();
  static const double veryBigText = 18;
  static const double bigText = 16;
  static const double defaultText = 12;
  static const double mediumText = 14;
  static const double smallText = 10;
  static const double verySmallText = 8;
}
