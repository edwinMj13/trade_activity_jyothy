import 'package:flutter/material.dart';

extension WidgetExtension on Widget? {

  ClipRRect cornerRadiusWithClipRRect(double radius) {
    return ClipRRect(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: this,
    );
  }

  Future<T?> showAsModalBottomSheetTypeSelect<T>(BuildContext context) async {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: false,
      builder: (BuildContext context) {
        return this!.cornerRadiusWithClipRRect(
            10); // Return the current widget as the content
      },
    );
  }

}