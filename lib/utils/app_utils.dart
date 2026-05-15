import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:trade_activity/res/app_dimensions.dart';
import 'package:trade_activity/utils/multiple_selection_utils.dart';
import 'package:trade_activity/utils/routes/app_routes.dart';

import '../model/popup_response.dart';
import '../model/sales_popup_response.dart';

class AppUtils {
  static const int homeIndex = 0;
  static const int profileIndex = 1;
  static Widget verticalSpacer(double height) => SizedBox(height: height);
  static Widget horizontalSpacer(double width) => SizedBox(width: width);

  static oppositeThemeColor(BuildContext context) =>
      Theme.of(context).colorScheme.inverseSurface;
  static currentThemeColor(BuildContext context) =>
      Theme.of(context).colorScheme.surface;
  static oppositePrimaryColor(BuildContext context) =>
      Theme.of(context).colorScheme.inversePrimary;
  static lightThemeTextColor(BuildContext context) =>
      Theme.of(context).colorScheme.inverseSurface.withAlpha(100);

  static tabDetails() => [
    {
      "title": "Home",
      "index": homeIndex,
      "icon": Icons.home,
      "path": AppRoutes.homeRoute,
    },
    {
      "title": "Profile",
      "index": profileIndex,
      "icon": Icons.person,
      "path": AppRoutes.profileRoute,
    },
  ];

  static Border buildOutlinedBorder(BuildContext context) {
    return Border.all(color: Theme.of(context).colorScheme.primary, width: 0.5);
  }

  static bottomSheetModel(
    BuildContext context,
    Size size,
    Function(PopupDataList) callBack,
    List<PopupDataList> list,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        List<PopupDataList> filteredList = List.from(list);
        return StatefulBuilder(
          builder: (context, setRefresh) {
            return Container(
              height: size.height * 0.5,
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              decoration: BoxDecoration(),
              child: SingleChildScrollView(
                child: Column(
                  spacing: 10,
                  children: [
                    SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: TextField(
                        decoration: InputDecoration(
                          hint: Text("Search..."),
                          border: InputBorder.none,
                          suffixIcon: Icon(Icons.search),
                        ),
                        onChanged: (text) {
                          setRefresh(() {
                            filteredList = list
                                .where(
                                  (element) => (element.dropDownValue ?? "")
                                      .toLowerCase()
                                      .contains(text.toLowerCase()),
                                )
                                .toList();
                          });
                        },
                      ),
                    ),
                    Divider(
                      height: 0.5,
                      color: Theme.of(
                        context,
                      ).colorScheme.inverseSurface.withAlpha(100),
                    ),
                    Column(
                      children: List.generate(filteredList.length, (index) {
                        return InkWell(
                          onTap: () => callBack(filteredList[index]),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    filteredList[index].dropDownValue ?? "",
                                  ),
                                ),
                                const Icon(Icons.keyboard_arrow_right_outlined),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static Future<String> convertToBase64(PlatformFile file) async {
    if (file.bytes != null) {
      return base64Encode(file.bytes!);
    } else if (file.path != null) {
      final bytes = await File(file.path!).readAsBytes();
      return base64Encode(bytes);
    } else {
      throw Exception("File data not available");
    }
  }

  static Future<List<Map<String, String>>> prepareAttachments(
      List<PlatformFile>? files,
      ) async {
    return await Future.wait((files ?? []).map((file) async {
      final base64 = await convertToBase64(file);

      return {
        "fileName": file.name,
        "fileType": file.extension??"",
        "base64": base64,
      };
    }));
  }

  static Future<List<PlatformFile>> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowMultiple: true,
      allowedExtensions: ['jpg', 'png', 'pdf', 'doc', 'docx', 'xlsx'],
    );

    if (result != null) {
      List<PlatformFile> file = result.files;

      print("File name: ${file}");
      // print("File path: ${file.path}");
      // print("File size: ${file.size}");
      return file;
    } else {
      print("User cancelled");
      return [PlatformFile(name: "U-C", size: 0)];
    }
  }

  static Icon getFileIcon(String? fileName) {
    if (fileName == null) return const Icon(Icons.insert_drive_file, color: Colors.blue, size: 15);
    final ext = fileName.split('.').last.toLowerCase();
    switch (ext) {
      case 'jpg':
      case 'jpeg':
      case 'png':
        return const Icon(Icons.image, color: Colors.purple, size: 12);
      case 'pdf':
        return const Icon(Icons.picture_as_pdf, color: Colors.red, size: 12);
      case 'doc':
      case 'docx':
        return const Icon(Icons.description, color: Colors.blue, size: 12);
      case 'xls':
      case 'xlsx':
        return const Icon(Icons.table_chart, color: Colors.green, size: 12);
      default:
        return const Icon(
          Icons.insert_drive_file,
          color: Colors.blue,
          size: 12,
        );
    }
  }

  static PopupDataList getSelectedDropDown({
    required bool isEdit,
    required List<PopupDataList> list,
    required dynamic editValue,
    int defaultId = 1,
  }) {
    if (isEdit && editValue != null) {
      return list.singleWhere(
        (element) => element.dropDownValue == editValue,
        orElse: () => list.firstWhere((e) => e.dropDownId == defaultId),
      );
    }

    return list.firstWhere((element) => element.dropDownId == defaultId);
  }

  static bool checkListTrueFalse<T>(List<T>? list) =>
      list != null && list.isNotEmpty;

  static showSnackbar(
    String message,
    context, {
    int milliseconds = 1500,
    String title = "",
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "$title $message",
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: AppDimensions.subMediumText,
          ),
        ),
        duration: Duration(milliseconds: milliseconds),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: MultipleSelectionUtils.primSecColors()[0],
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

printMsg(dynamic message, {dynamic tag = "Default!"}) {
  if (kDebugMode) {
    debugPrint("$tag  -  $message");
  }
}

