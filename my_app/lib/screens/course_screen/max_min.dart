import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class   MinMaxTextInputFormatter extends TextInputFormatter {
  final int min;
  final int max;

  MinMaxTextInputFormatter(this.min, this.max);

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    final intValue = int.tryParse(newValue.text);
    if (intValue == null || intValue < min || intValue > max) {
      return oldValue;
    }

    return newValue;
  }
}
