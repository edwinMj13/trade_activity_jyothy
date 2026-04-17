import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../res/app_colors.dart';

class CustomTextFormFieldWidget extends StatefulWidget {
  CustomTextFormFieldWidget({
    super.key,
    required this.label,
    this.height = 35,
    this.maxLength,
    this.maxLines,
    this.labelStyle,
    this.valueStyle,
    required this.controller,
    required this.controllerListener,
    this.keyboardType = TextInputType.text,
    this.showRupeeSign = true,
    this.showCommas = true,
  });

  final String label;
  final bool showRupeeSign;
  final bool showCommas;
  final int height;
  final int? maxLength;
  final int? maxLines;
  TextStyle? labelStyle;
  TextStyle? valueStyle;
  TextInputType keyboardType;
  TextEditingController controller;
  Function(String) controllerListener;

  @override
  State<CustomTextFormFieldWidget> createState() =>
      _CustomTextFormFieldWidgetState();
}

class _CustomTextFormFieldWidgetState extends State<CustomTextFormFieldWidget> {
  // final formatter = NumberFormat('#,##,##0', 'en_IN');

  @override
  void initState() {
    // TODO: implement initState
    widget.controller.addListener(() {
      widget.controllerListener(widget.controller.text);
    });
    // widget.controller.addListener(() {
    //   String text = widget.controller.text.replaceAll(',', '');
    //
    //   if (text.isEmpty) return;
    //
    //   int value = int.tryParse(text) ?? 0;
    //   String newText = formatter.format(value);
    //
    //   if (newText != widget.controller.text) {
    //     widget.controller.value = TextEditingValue(
    //       text: newText,
    //       selection: TextSelection.collapsed(offset: newText.length),
    //     );
    //   }
    //   widget.controllerListener(widget.controller.text);
    // });
    super.initState();
  }

  //
  // @override
  // void didChangeDependencies() {
  //   widget.labelStyle =
  //       widget.labelStyle ?? Theme.of(context).textTheme.labelSmall;
  //   widget.valueStyle =
  //       widget.valueStyle ?? Theme.of(context).textTheme.bodyMedium;
  //
  //   super.didChangeDependencies();
  // }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("${widget.label}", style: widget.labelStyle),
        SizedBox(
          height: widget.height.toDouble(),
          child: TextFormField(
            style: widget.valueStyle,
            controller: widget.controller,
            // maxLines: maxLines,
            maxLength: widget.maxLength,
            // onFieldSubmitted: (value) {
            //   print("User pressed enter: $value");
            //   submitData();
            // },
            inputFormatters: widget.keyboardType == TextInputType.text
                ? []
                : [
              FilteringTextInputFormatter.digitsOnly,
              if (widget.showCommas) IndianNumberFormatter(),
            ],
            keyboardType: widget.keyboardType,
            decoration: InputDecoration(
              suffixIcon: widget.showRupeeSign == true
                  ? widget.keyboardType != TextInputType.text
                        ? Icon(Icons.currency_rupee, size: 15)
                        : null
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 0.5,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 0.5,
                ),
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 5),
            ),
          ),
        ),
      ],
    );
  }
}

class IndianNumberFormatter extends TextInputFormatter {
  final NumberFormat _formatter = NumberFormat('#,##,##0', 'en_IN');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    String cleanText = newValue.text.replaceAll(',', '');

    if (cleanText.isEmpty) return newValue;

    int number = int.parse(cleanText);

    String formatted = _formatter.format(number);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
