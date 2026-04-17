import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CustomDefaultButton extends StatelessWidget {
  CustomDefaultButton({
    super.key,
    required this.borderColor,
    required this.backgroundColor,
    // required this.textColor,
    required this.calBack,
    required this.text,
    this.textStyle,
  });

  final Color borderColor;
  final Color backgroundColor;
  // final Color textColor;
  final VoidCallback calBack;
  final String text;
  final TextStyle? textStyle;


  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: ()=>calBack(),
      customBorder: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: borderColor,
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            text,
            style: textStyle,
          ),
        ),
      ),
    );
  }
}
