import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class TableUtils {
  static bool isNullOrEmpty(String? value) {
    return value == null || value.trim().isEmpty;
  }

  static bool hasError(List<Map<String, dynamic>> itemList) {
    final hasError = itemList.any((element) {
      final error = element[AddActivityTableFields.errors];

      print("Checking error: $error");

      return error != null && error.toString().trim().isNotEmpty;
    });

    print("HAS ERROR RESULT: $hasError");

    return hasError;
  }

  static String validateWholeRow({
    required Map<String, dynamic> map,
    required List<Map<String, dynamic>> columnDefs,
  }) {
    final List<String> errors = [];

    for (final col in columnDefs) {
      final String colName = col['name'];

      // skip non-data columns
      if (colName == 'actions') continue;

      print("colName -- $colName");

      final dynamic text = _getCellText(colName, map);

      final (hasError, message) = TableUtils().hasCellError(
        colName: colName,
        // isEdit: true,
        text: text ?? "",
        model: map,
      );
      print("ERR  -- ${message}");
      // if(colName == 'remarks*') {
      //   print("remarks* - $text");
      //   print("hasError, message - $hasError $message");
      // }

      if (hasError && message.isNotEmpty) {
        errors.add(message);
      }
    }

    final numberedErrors = errors
        .asMap()
        .entries
        .map((e) => "${e.key + 1}. ${e.value}")
        .toList();

    print("Errors - $numberedErrors");

    /// Remove duplicates and join
    return numberedErrors.toSet().join('\n');
  }

  static dynamic _getCellText(String colName, Map<String, dynamic> model) {
    switch (colName) {
      case AddActivityTableFields.col1:
        return (model[AddActivityTableFields.col1] ?? "").toString();
      case AddActivityTableFields.col2:
        return model[AddActivityTableFields.col2] ?? "";
      case AddActivityTableFields.colQ3:
        return (model[AddActivityTableFields.colQ3] ?? "").toString();
      case AddActivityTableFields.colU4:
        return model[AddActivityTableFields.colU4] ?? "";
      case AddActivityTableFields.colL5:
        return model[AddActivityTableFields.colL5] ?? "";
      case AddActivityTableFields.colBr6:
        return model[AddActivityTableFields.colBr6] ?? "";
      case AddActivityTableFields.colSp7:
        return model[AddActivityTableFields.colSp7] ?? "";
      case AddActivityTableFields.colAW8:
        return model[AddActivityTableFields.colAW8] ?? false;
      default:
        return '';
    }
  }

  (bool, String) hasCellError({
    required String colName,
    required dynamic text,
    required Map<String, dynamic> model,
    // required bool isEdit,
  }) {
    // bool hasDecimal(String v) => v.contains('.');
    int? parse(String v) => int.tryParse(v);
    //
    // final popupOne = model[AddActivityTableFields.col1].trim();
    // final popupTwo = model[AddActivityTableFields.col2].trim();
    // final popupThree = model[AddActivityTableFields.colQ3].trim();
    //
    // final itemQuantity = model[AddActivityTableFields.quantity].text.trim();
    // final itemPrice = model[AddActivityTableFields.itemPrice].text.trim();
    // final d3 = model.scheduleDate3Controller.text.trim();
    //
    // /// ---------- REQUIRED TEXT FIELDS ----------
    if (colName == AddActivityTableFields.col1) {
      if (text.isEmpty) return (true, "Item Code cannot be empty");
    }
    //
    if (colName == AddActivityTableFields.col2) {
      if (text.isEmpty) return (true, "Item Description cannot be empty");
    }
    //
    // if (colName == AddActivityTableFields.col3) {
    //   if (text.isEmpty) return (true, "Popup Three cannot be empty");
    // }
    //
    // /// ---------- MONTH ----------
    // if (colName == 'month*') {
    //   if (text.isEmpty) return (true, "Month cannot be empty");
    //   if (!isValidMonthYearString(text))
    //     return (true, "Month cannot be invalid");
    // }
    //
    // /// ---------- ORDER QTY ----------
    if (colName == AddActivityTableFields.colQ3) {
      if (text.isEmpty) return (true, "Quantity cannot be empty");
      if (hasDecimal(text)) return (true, "Quantity cannot have decimal");

      final oq = parse(text);
      if (oq == null || oq <= 0) return (true, "Quantity must be greater than 0");

      // if (hasDecimal(q1Text) || hasDecimal(q2Text) || hasDecimal(q3Text)) {
      //   return (true, "Please remove decimal from the Q1, Q2, Q3");
      // }
    }

    if (colName == AddActivityTableFields.colU4) {
      if (text.isEmpty) return (true, "UOM cannot be empty");
      // if (hasDecimal(text)) return (true, "UAM cannot have decimal");
      //
      // final oq = parse(text);
      // if ((!isEdit) && (oq == null || oq <= 0)) return (true, "UAM must be greater than 0");

      // if (hasDecimal(q1Text) || hasDecimal(q2Text) || hasDecimal(q3Text)) {
      //   return (true, "Please remove decimal from the Q1, Q2, Q3");
      // }
    }

    if (colName == AddActivityTableFields.colL5) {
      if (text.isEmpty) return (true, "Depos cannot be empty");
    }

    if (colName == AddActivityTableFields.colBr6) {
      if (text.isEmpty) return (true, "Brands cannot be empty");
    }

    if (colName == AddActivityTableFields.colSp7) {
      final attachments =
          model[AddActivityTableFields.speciAttachment] as List?;
      final hasAttachments = attachments != null && attachments.isNotEmpty;
      if (text.isEmpty && !hasAttachments) {
        return (
          true,
          "Specification text or at least 1 attachment is required",
        );
      }
    }

    // if (colName == AddActivityTableFields.colAW8) {
    //   if (text == false) return (true, "Artwork cannot be empty");
    // }
    //   final q1 = parse(q1Text) ?? 0;
    //   final q2 = parse(q2Text) ?? 0;
    //   final q3 = parse(q3Text) ?? 0;
    //   // print("q1 + q2 + q3 --- ${q1 + q2 + q3} , Q1-$q1, Q2-$q2, Q3-$q3  -- OQ-$oq");
    //   if ((q1 + q2 + q3) != oq)
    //     return (true, "Order Qty should be Sum of Q1 + Q2 + Q3");
    // }
    //
    // /// ---------- MOQ ----------
    // if (colName == 'moq*') {
    //   if (text.isEmpty) return (true, "MOQ cannot be empty");
    //   if (hasDecimal(text)) return (true, "MOQ cannot have decimal");
    //
    //   // return (parse(text) == null,"Please enter a valid MOQ");
    // }
    //
    // /// ---------- DATE 1 ----------
    // if (colName == 'scheduleddate1*') {
    //   if (text.isEmpty) return (true, "Scheduled Date 1 cannot be empty");
    //   if (!isValidFlexibleFullDate(text, isMandatory: true))
    //     return (true, "Please enter valid Scheduled Date 1");
    //   // if (q1Text.isEmpty)return (true,"Please enter Quantity 1");
    // }
    //
    // /// ---------- QTY 1 ----------
    // if (colName == 'quantity1*') {
    //   if (text.isEmpty) return (true, "Quantity 1 cannot be empty");
    //   if (hasDecimal(text)) return (true, "Quantity 1 cannot have decimal");
    //
    //   final q1 = parse(text);
    //   if (q1 == null) return (true, "Please enter a valid Quantity 1");
    //   if ((!isEdit)&& (q1 <= 0)) return (true, "Quantity 1 must be greater than 0");
    //   if (d1.isEmpty) return (true, "Please enter a valid Scheduled Date 1");
    // }
    //
    // /// ---------- QTY 2 ----------
    // if (colName == 'quantity2') {
    //   if (text.isEmpty) return (false, ""); // optional
    //   if (hasDecimal(text)) return (true, "Quantity 2 cannot have decimal");
    //
    //   final q2 = parse(text);
    //   if (q2 == null) return (true, "Please enter a valid Quantity 2");
    //     if ((!isEdit)&&  q2 <= 0) return (true, "Quantity 2 must be greater than 0");
    //   if (d2.isEmpty) return (true, "Scheduled Date 2 cannot be empty");
    //   if (q1Text.isEmpty) return (true, "Please enter a valid Quantity 1");
    // }
    //
    // /// ---------- DATE 2 ----------
    // if (colName == 'scheduleddate2') {
    //   if (text.isEmpty) return (false, "");
    //   if (!isValidFlexibleFullDate(text)) return (true, "Please enter valid Scheduled Date 2");
    //   // if (d1.isEmpty) return (true, "Please enter Scheduled Date 1");
    //   if (q2Text.isEmpty) return (true, "Quantity 2 cannot be empty");
    //   // return d1.isEmpty || q2Text.isEmpty;
    // }
    //
    // /// ---------- QTY 3 ----------
    // if (colName == 'quantity3') {
    //   if (text.isEmpty) return (false, "");
    //   if (hasDecimal(text)) return (true, "Quantity 3 cannot have decimal");
    //
    //   final q3 = parse(text);
    //   if ((!isEdit)&& (q3 == null || q3 <= 0)) return (true, "Quantity 3 must be greater than 0");
    //   if (d3.isEmpty) return (true, "Scheduled Date 3 cannot be empty");
    //   // if (q2Text.isEmpty) return (true, "Please enter a valid Quantity 2");
    //   // return q3 == null || q3 <= 0 || d3.isEmpty || q2Text.isEmpty;
    // }
    //
    // /// ---------- DATE 3 ----------
    // if (colName == 'scheduleddate3') {
    //   if (text.isEmpty) return (false, "");
    //   if (!isValidFlexibleFullDate(text))
    //     return (true, "Please enter valid Scheduled Date 3");
    //   if (q3Text.isEmpty) return (true, "Quantity 3 cannot be empty");
    //   // if (d2.isEmpty) return (true, "Please enter Scheduled Date 1");
    //   // return d1.isEmpty || d2.isEmpty;
    // }
    // print("ERROR CHECK");
    return (false, ""); // ✅ valid
  }

  static bool hasDecimal(String text) {
    bool hasDecimal = false;
    try {
      if (text.trim().isEmpty) {
        hasDecimal = false;
      } else if (RegExp(r'^-?\d*\.\d+$').hasMatch(text.trim())) {
        hasDecimal = true;
      }
    } catch (e) {
      print("Excp - ${e.toString()}");
    }
    return hasDecimal;
  }

  static bool isValidMonthYearString(String text) {
    if (text.trim().isEmpty) return false;

    final cleaned = text
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll('–', '-') // en-dash safety
        .trim();

    final regex = RegExp(r'^([A-Za-z]+)\s*(?:-| )\s*(\d{4})$');
    final match = regex.firstMatch(cleaned);

    if (match == null) return false;

    final monthText = match.group(1)!.toLowerCase();
    final year = int.parse(match.group(2)!);

    if (year < 1900 || year > 2100) return false;

    return _resolveMonthMonthYear(monthText) != null;
  }

  static int? _resolveMonthMonthYear(String input) {
    const months = {
      'january': 1,
      'february': 2,
      'march': 3,
      'april': 4,
      'may': 5,
      'june': 6,
      'july': 7,
      'august': 8,
      'september': 9,
      'october': 10,
      'november': 11,
      'december': 12,
    };

    // Full match
    if (months.containsKey(input)) return months[input];

    // Short / prefix match
    final matches = months.entries
        .where((e) => e.key.startsWith(input))
        .toList();

    // Ambiguous → invalid (ju, ma, ja)
    if (matches.length != 1) return null;

    return matches.first.value;
  }

  static bool isValidFlexibleFullDate(
    String input, {
    bool isMandatory = false,
  }) {
    if (isMandatory) if (input.trim().isEmpty) return false;

    final cleaned = input
        .replaceAll(',', '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    final dmy = RegExp(r'^(\d{1,2})[\/\-](\d{1,2})[\/\-](\d{4})$');
    final ymd = RegExp(r'^(\d{4})[\/\-](\d{1,2})[\/\-](\d{1,2})$');
    final textMonth1 = RegExp(r'^(\d{1,2}) ([a-zA-Z]+) (\d{4})$');
    final textMonth2 = RegExp(r'^(\d{4}) ([a-zA-Z]+) (\d{1,2})$');

    Match? m;

    if ((m = dmy.firstMatch(cleaned)) != null) {
      final a = int.parse(m!.group(1)!);
      final b = int.parse(m.group(2)!);
      final year = int.parse(m.group(3)!);

      // dd/MM/yyyy
      if (_isValidDate(a, b, year)) return true;

      // MM/dd/yyyy
      if (_isValidDate(b, a, year)) return true;

      return false;
    }

    if ((m = ymd.firstMatch(cleaned)) != null) {
      return _isValidDate(
        int.parse(m!.group(3)!),
        int.parse(m.group(2)!),
        int.parse(m.group(1)!),
      );
    }

    if ((m = textMonth1.firstMatch(cleaned)) != null) {
      final month = resolveFullMonthForFlexValidator(m!.group(2)!);
      if (month == null) return false;

      return _isValidDate(
        int.parse(m.group(1)!),
        month,
        int.parse(m.group(3)!),
      );
    }

    if ((m = textMonth2.firstMatch(cleaned)) != null) {
      final month = resolveFullMonthForFlexValidator(m!.group(2)!);
      if (month == null) return false;

      return _isValidDate(
        int.parse(m.group(3)!),
        month,
        int.parse(m.group(1)!),
      );
    }

    return false;
  }

  static int? resolveFullMonthForFlexValidator(String input) {
    final value = input.toLowerCase().trim();

    const months = {
      'january': 1,
      'february': 2,
      'march': 3,
      'april': 4,
      'may': 5,
      'june': 6,
      'july': 7,
      'august': 8,
      'september': 9,
      'october': 10,
      'november': 11,
      'december': 12,
    };

    if (months.containsKey(value)) return months[value];

    final matches = months.entries
        .where((e) => e.key.startsWith(value))
        .toList();

    // Ambiguous → invalid
    if (matches.length != 1) return null;

    return matches.first.value;
  }

  static bool _isValidDate(int day, int month, int year) {
    if (month < 1 || month > 12) return false;
    if (day < 1) return false;

    final lastDay = DateTime(year, month + 1, 0).day;
    return day <= lastDay;
  }

  // static Future<DateTime?> selectDateAndTime(BuildContext context,
  //     DateTime? initialDateTime, DateTime? minTime, maxTime, bool isDateOnly,
  //     {bool isMonthOnly = false}) async {
  //   DateTime? selectedDate;
  //
  //   if (isMonthOnly) {
  //     final DateTime now = DateTime.now();
  //     DateTime initialDate = initialDateTime ?? now;
  //
  //     final DateTime? picked = await showCustomMonthYearPicker(
  //       context: context,
  //       initialDate: initialDate,
  //       firstDate: minTime ?? DateTime(1900),
  //       lastDate: maxTime ?? DateTime(2101),
  //     );
  //
  //     return picked != null ? DateTime(picked.year, picked.month) : null;
  //   }
  //
  //   final DateTime? pickedDate = await showDatePicker(
  //     context: context,
  //     initialDate: initialDateTime ?? DateTime.now(),
  //     firstDate: minTime ?? DateTime(1900),
  //     lastDate: maxTime ?? DateTime(2101),
  //     builder: (BuildContext context, Widget? child) {
  //       return child!;
  //     },
  //   );
  //   if (isDateOnly) {
  //     return pickedDate;
  //   }
  //   if (pickedDate != null) {
  //     final TimeOfDay? pickedTime = await showTimePicker(
  //       context: context,
  //       initialTime: TimeOfDay(
  //           hour: initialDateTime?.hour ?? 0,
  //           minute: initialDateTime?.minute ?? 0),
  //     );
  //     if (pickedTime != null) {
  //       selectedDate = DateTime(
  //         pickedDate.year,
  //         pickedDate.month,
  //         pickedDate.day,
  //         pickedTime.hour,
  //         pickedTime.minute,
  //       );
  //     }
  //   }
  //   return selectedDate;
  // }

  // static Future<DateTime?> showCustomMonthYearPicker({
  //   required BuildContext context,
  //   DateTime? initialDate,
  //   required DateTime firstDate,
  //   required DateTime lastDate,
  // }) async {
  //   final now = DateTime.now();
  //   final int selectedYear = initialDate?.year ?? now.year;
  //   final int selectedMonth = initialDate?.month ?? now.month;
  //
  //   return showDialog<DateTime>(
  //     context: context,
  //     builder: (context) {
  //       return AlertDialog(
  //         title: const Text('Select Month and Year'),
  //         content: MonthYearPickerContent(
  //           initialMonth: selectedMonth,
  //           initialYear: selectedYear,
  //           firstDate: firstDate,
  //           lastDate: lastDate,
  //         ),
  //       );
  //     },
  //   );
  // }

  List<Map<String, dynamic>> columnDefs(String type) {
    return type.toLowerCase() == "item" ? itemLabels() : serviceLabels();
  }

  List<Map<String, dynamic>> serviceLabels() => [
    // {
    //   'name': AddActivityTableFields.col1,
    //   'label': 'Item Code',
    //   'isClickable': false,
    //   'enableFilter': false,
    //   'inputType': ''
    // },
    {
      'name': AddActivityTableFields.col2,
      'label': 'Item Description*',
      'icon': Icons.list,
      'isClickable': false,
      'enableFilter': false,
      'inputType': '',
    },
    {
      'name': AddActivityTableFields.colQ3,
      'label': 'Quantity*',
      'icon': CupertinoIcons.cube,
      'isClickable': false,
      'enableFilter': false,
      'inputType': '',
    },
    // {
    //   'name': AddActivityTableFields.colU4,
    //   'label': 'UOM',
    //   'icon': Icons.merge_type,
    //   'isClickable': false,
    //   'enableFilter': true,
    //   'inputType': 'num',
    // },
    // {
    //   'name': AddActivityTableFields.colL5,
    //   'label': 'Depos',
    //   'isClickable': false,
    //   'enableFilter': false,
    //   'inputType': 'num'
    // },
    {
      'name': AddActivityTableFields.colBr6,
      'label': 'Brands*',
      'icon': Icons.label_important_outlined,
      'isClickable': false,
      'enableFilter': false,
      'inputType': 'text',
    },
    {
      'name': AddActivityTableFields.colSp7,
      'label': 'Specification*',
      'icon': Icons.account_tree,
      'isClickable': false,
      'enableFilter': false,
      'inputType': 'text',
    },
    {
      'name': AddActivityTableFields.actions,
      'label': 'Actions',
      'isClickable': true,
      'inputType': 'info',
    },
  ];

  List<Map<String, dynamic>> itemLabels() => [
    {
      'name': AddActivityTableFields.col1,
      'label': 'Item Code*',
      'icon': Icons.code,
      'isClickable': false,
      'enableFilter': false,
      'inputType': '',
    },
    {
      'name': AddActivityTableFields.col2,
      'label': 'Item Description*',
      'icon': Icons.list,
      'isClickable': false,
      'enableFilter': false,
      'inputType': '',
    },
    {
      'name': AddActivityTableFields.colQ3,
      'label': 'Quantity*',
      'icon': CupertinoIcons.cube,
      'isClickable': false,
      'enableFilter': false,
      'inputType': '',
    },
    {
      'name': AddActivityTableFields.colU4,
      'label': 'UOM',
      'icon': Icons.merge_type,
      'isClickable': false,
      'enableFilter': true,
      'inputType': 'num',
    },
    {
      'name': AddActivityTableFields.colL5,
      'label': 'Depos*',
      'icon': Icons.location_on,
      'isClickable': false,
      'enableFilter': false,
      'inputType': 'num',
    },
    {
      'name': AddActivityTableFields.colBr6,
      'label': 'Brands*',
      'icon': Icons.label_important_outlined,
      'isClickable': false,
      'enableFilter': false,
      'inputType': 'num',
    },
    {
      'name': AddActivityTableFields.colSp7,
      'label': 'Specification*',
      'icon': Icons.account_tree,
      'isClickable': false,
      'enableFilter': false,
      'inputType': 'text',
    },
    {
      'name': AddActivityTableFields.actions,
      'label': 'Actions',
      'isClickable': true,
      'inputType': 'info',
    },
    {
      'name': AddActivityTableFields.colAW8,
      'label': 'Art Work Needed*',
      'icon': Icons.art_track,
      'isClickable': false,
      'enableFilter': false,
      'inputType': 'text',
    },
  ];

  static Map<String, dynamic> emptyListMap(String type) {
    return type != "Item"
        ? {
            // AddActivityTableFields.col1: "",
            AddActivityTableFields.col2: "",
            AddActivityTableFields.colQ3: "0",
            AddActivityTableFields.colU4: "",
            // AddActivityTableFields.colL5: "",
            AddActivityTableFields.colBr6: "",
            AddActivityTableFields.colSp7: "",
            AddActivityTableFields.speciAttachment: [],
            AddActivityTableFields.colAW8: "No",
            AddActivityTableFields.multipleArtworkNeeded: "No",
            AddActivityTableFields.actions: "",
            AddActivityTableFields.isSelected: false,
            AddActivityTableFields.errors: "",
            AddActivityTableFields.itemId: 0,
            AddActivityTableFields.depoId: [],
            AddActivityTableFields.brandIds: [],
          }
        : {
            AddActivityTableFields.col1: "0",
            AddActivityTableFields.col2: "",
            AddActivityTableFields.colQ3: "0",
            AddActivityTableFields.colU4: "",
            AddActivityTableFields.colL5: "",
            AddActivityTableFields.colBr6: "",
            AddActivityTableFields.colSp7: "",
            AddActivityTableFields.speciAttachment: [],
            AddActivityTableFields.colAW8: "No",
            AddActivityTableFields.multipleArtworkNeeded: "No",
            AddActivityTableFields.actions: "",
            AddActivityTableFields.isSelected: false,
            AddActivityTableFields.errors: "",
            AddActivityTableFields.itemId: 0,
            AddActivityTableFields.depoId: [],
            AddActivityTableFields.brandIds: [],
          };
  }
}

class AddActivityTableFields {
  static const col1 = 'popupItemCode';
  static const col2 = 'popupItemDescription';
  static const colQ3 = 'quantity';
  static const colU4 = 'uom';
  static const colL5 = 'popupLocation';
  static const colBr6 = 'popupBrands';
  static const colSp7 = 'popupspecification';
  static const colAW8 = 'popupArtWork';
  static const isSelected = 'isSelected';
  static const actions = 'actions';
  static const errors = 'errors';
  static const itemId = 'itemId';
  static const depoId = 'depoId';
  static const brandIds = 'brandIds';
  static const speciAttachment = 'attachSpeci';
  static const multipleArtworkNeeded = 'multipleArtworkNeeded';
}
