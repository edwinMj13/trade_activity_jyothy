import 'package:flutter/material.dart';

class AppColors {
  /// App primary color
  static const Color primary = Color(0xff2F6FED);
  static const Color secondary = Color(0xff5B8DEF);

  // static const Color primaryLight = Color(0xff4D94FF);

  //
  // static const Color secondary = Color(0xff20C997);
  // static const Color secondaryLight = Color(0xff9BE8CF);


  static const Color backgroundColor = Color(0xffF8F9FA);

  static const Color error = Color(0xffFC698C);
  static const Color black = Color(0xff14171A);
  static const Color white = Color(0xffF5F7FA);
  static const Color lightGrey = Color(0xffAAB8C2);
  static const Color extraLightGrey = Color(0xffE1E8ED);

  /// Light mode colors
  static const Color lightGrey1 = Color(0xff657786);
  static Color lightGrey2 = Color.fromARGB(255, 46, 106, 166).withOpacity(0.6);
  static const Color lightGrey3 = Color(0xff657786);

  /// Dark mode colors
  static const Color darkGrey1 = Color(0xffffffff);
  static const Color darkGrey2 = Color(0xffE1E8ED);
  static const Color darkGrey3 = Color(0xffF5F8FA);

  static const Color openPo = Color(0XFF0071CA);
  static const Color scheduleDelivery = Color(0XFFE9C46A);
  static const Color dispatchDelivery = Color(0XFFF4A261);
  static const Color delivered = Color(0XFF36BA98);
  static const Color rejected = Color(0XFFE76F51);

  static const Color openPoHeadColor = Color(0XFF0071CA);
  static const Color scheduleHeadColor = Color(0XFFfff9ae);
  static const Color dispatchHeadColor = Color(0XFFffd7b5);
  static const Color deliveredHeadColor = Color(0XFF83de9d);
  static const Color rejectedHeadColor = Color(0XFFfb6767);
  static const Color lightLavender = Color(0xFFF5F6FC);
  static LinearGradient get scheduleHead => LinearGradient(
        colors: const [Color(0XFFfffec8), Color(0XFFf8ed62), Color(0XFFfffd8d)],
      );
  static LinearGradient get dispatchHead => LinearGradient(
        colors: const [Color(0XFFffd7b5), Color(0XFFffb38a), Color(0XFFffbe6d)],
      );
  static LinearGradient get deliveredHead => LinearGradient(
        colors: const [Color(0XFFd3f3dd), Color(0XFFabe8bd), Color(0XFF83de9d)],
      );
  static LinearGradient get rejectedHead => LinearGradient(
        colors: const [Color(0XFFf4c1c1), Color(0XFFfdaaaa), Color(0XFFf97c7c)],
      );
}
