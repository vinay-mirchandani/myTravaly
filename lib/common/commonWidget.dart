import 'dart:async';

import 'package:flutter/material.dart';

class TextWidget extends StatelessWidget {
  String? text;
  FontWeight? fontWeight;
  double? fontSize;
  Color? color;
  String? fontFamily;
  int? maxLines;
  TextOverflow? overflow;
  TextAlign? textAlign;
  TextDecoration? decoration;
  Color? backgroundColor;

  TextWidget({
    super.key,
    this.text,
    this.fontWeight = FontWeight.normal,
    this.fontSize,
    this.maxLines,
    this.color,
    this.fontFamily,
    this.overflow,
    this.textAlign,
    this.decoration,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text!,
      style: TextStyle(
          backgroundColor: backgroundColor,
          fontWeight: fontWeight,
          fontSize: fontSize,
          color: color,
          fontFamily: fontFamily,
          overflow: overflow,
          decoration: decoration,
          decorationThickness: 3),
      textAlign: textAlign,
      maxLines: maxLines,
    );
  }
}


class Debouncer {
  final int milliseconds;
  Timer? _timer;

  Debouncer({required this.milliseconds});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }

  void dispose() {
    _timer?.cancel();
  }
}
