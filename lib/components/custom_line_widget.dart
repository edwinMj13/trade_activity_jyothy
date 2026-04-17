import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CustomLineWidget extends StatelessWidget {
  const CustomLineWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: Theme.of(context).colorScheme.inverseSurface.withAlpha(20),
      width: double.infinity,
    );
  }
}