import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import '../theme/project_colors.dart';

Color getColorBasedOnActiveModuleId() {
  return notifires.getThemeColor;
}

String toTitleCaseFromCamel(String text) {
  if (text.isEmpty) return text;
  final buffer = StringBuffer();
  for (int i = 0; i < text.length; i++) {
    var char = text[i];
    if (i == 0) {
      buffer.write(char.toUpperCase());
    } else if (char.toUpperCase() == char && char != ' ') {
      buffer.write(' ${char}');
    } else {
      buffer.write(char);
    }
  }
  return buffer.toString();
}

String formatAmount(String? value) {
  final sanitized = value?.replaceAll(',', '').trim() ?? '';
  if (sanitized.isEmpty) {
    return '0.00';
  }

  final parsedValue = num.tryParse(sanitized);
  if (parsedValue == null) {
    return sanitized;
  }

  return parsedValue.toStringAsFixed(2);
}

bool isStartDateMatchingCurrentDate(String? startDate) {
  if (startDate == null) {
    return false;
  }

  DateTime currentDate = DateTime.now();

  DateFormat format = DateFormat("dd-MM-yyyy hh:mm a");
  DateTime parsedStartDate = format.parse(startDate);

  return parsedStartDate.year == currentDate.year &&
      parsedStartDate.month == currentDate.month &&
      parsedStartDate.day == currentDate.day;
}
