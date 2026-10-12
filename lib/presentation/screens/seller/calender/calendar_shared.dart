import 'dart:convert';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import '../../../../core/utils/common_widgets/common_helpers.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../../domain/entities/calendar_model.dart';

/// Shared building blocks for the host calendar screens
/// (calendar_common_screen.dart and edit_calander_third_step_common.dart).
///
/// Both screens render the exact same legend and calendar-cell UI and run
/// the exact same date-range processing, differing only in how the item
/// being edited is chosen (a picker vs a fixed item) and in surrounding
/// navigation/empty-state handling - so only that logic is duplicated here
/// as a set of pure helpers/widgets each screen wires up itself.

Widget buildCalendarLegend(BuildContext context) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: notifires.getbgcolor,
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: .08),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
      border: Border.all(
        color: notifires.getGrey3whiteColor,
        width: 1,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.info_outline,
              size: 15,
              color: notifires.getGrey3whiteColor,
            ),
            const SizedBox(width: 8),
            Text(
              "Availability Info".translate(context),
              style: heading3Grey1(context),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            buildCalendarLegendChip(context, greentext, "Booked"),
            buildCalendarLegendChip(context, redColor, "Not Available"),
            buildCalendarLegendChip(
              context,
              getColorBasedOnActiveModuleId(),
              "Available",
            ),
            buildCalendarLegendChip(context, yelloColor, "Selected"),
            buildCalendarLegendChip(
              context,
              greyColor2.withValues(alpha: 0.5),
              "Past Dates",
            ),
          ],
        ),
      ],
    ),
  );
}

Widget buildCalendarLegendChip(BuildContext context, Color color, String label) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(
        color: color.withValues(alpha: .6),
        width: 1,
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 10,
          width: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: .4),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label.translate(context),
          style: regular(context).copyWith(
            fontSize: 10,
          ),
        ),
      ],
    ),
  );
}

bool isDateInPickerRange(DateTime date, PickerDateRange range) {
  if (range.startDate != null && range.endDate != null) {
    return (date.isAfter(range.startDate!) ||
            date.isAtSameMomentAs(range.startDate!)) &&
        (date.isBefore(range.endDate!) ||
            date.isAtSameMomentAs(range.endDate!));
  }
  return false;
}

bool _rangeContainsDate(DateTime date, PickerDateRange range) {
  return range.startDate != null &&
      range.endDate != null &&
      (date.isAfter(range.startDate!) && date.isBefore(range.endDate!) ||
          date.isAtSameMomentAs(range.startDate!) ||
          date.isAtSameMomentAs(range.endDate!));
}

/// Builds one calendar cell, colored by whether the date is booked,
/// available, not-available, currently selected, or in the past.
Widget buildCalendarCell({
  required BuildContext context,
  required DateRangePickerCellDetails cellDetails,
  required List<PickerDateRange> bookedDates,
  required List<PickerDateRange> availableDates,
  required List<PickerDateRange> notAvailableDates,
  required List<PickerDateRange> selectedDates,
  required List<String> availablePrices,
  required dynamic bookedPrice,
  required String? currency,
}) {
  Color cellColor = notifires.getbgcolor;
  Color textColor = notifires.getGrey1whiteColor;
  String cellPrice = '';

  final bool isBookedDate =
      bookedDates.any((range) => _rangeContainsDate(cellDetails.date, range));
  if (isBookedDate) {
    cellColor = greentext;
    textColor = whiteColor;
    cellPrice = '$currency $bookedPrice';
  } else {
    final bool isAvailableDate = availableDates
        .any((range) => _rangeContainsDate(cellDetails.date, range));
    if (isAvailableDate) {
      cellColor = getColorBasedOnActiveModuleId();
      textColor = whiteColor;
      final int index = availableDates.indexWhere(
          (range) => isDateInPickerRange(cellDetails.date, range));
      if (index != -1 && index < availablePrices.length) {
        cellPrice = "$currency ${availablePrices[index]}";
      }
    } else {
      final bool isNotAvailableDate = notAvailableDates
          .any((range) => _rangeContainsDate(cellDetails.date, range));
      if (isNotAvailableDate) {
        cellColor = Colors.red;
        textColor = whiteColor;
      }
    }
    final bool isSelectedDate = selectedDates
        .any((range) => _rangeContainsDate(cellDetails.date, range));
    if (isSelectedDate) {
      cellColor = orangeColor;
      textColor = whiteColor;
      cellPrice = '';
    }
  }

  final bool isPastDate = cellDetails.date.isBefore(DateTime.now());
  if (isPastDate) {
    cellColor = greyColor2.withValues(alpha: 0.4);
    textColor = whiteColor;
  }

  return Padding(
    padding: const EdgeInsets.all(5.0),
    child: Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(
          color: isPastDate
              ? greyColor2.withValues(alpha: 0.5)
              : getColorBasedOnActiveModuleId(),
          width: 1.5,
          style: BorderStyle.solid,
        ),
        borderRadius: BorderRadius.circular(5),
        color: cellColor,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 5),
          Text(
            cellDetails.date.day.toString(),
            style: TextStyle(
              color: isPastDate ? whiteColor : textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Text(
              cellPrice,
              style: regular(context).copyWith(
                fontSize: 8,
                color: isPastDate ? whiteColor : textColor,
                overflow: TextOverflow.ellipsis,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    ),
  );
}

class ProcessedDateRanges {
  final List<PickerDateRange> availableDates;
  final List<PickerDateRange> notAvailableDates;
  final List<PickerDateRange> bookedDates;
  final List<String> availablePrices;
  final dynamic bookedPrice;

  ProcessedDateRanges({
    required this.availableDates,
    required this.notAvailableDates,
    required this.bookedDates,
    required this.availablePrices,
    required this.bookedPrice,
  });
}

/// Converts the raw [ItemDates] API model into the picker ranges/prices
/// the calendar cell builder needs.
ProcessedDateRanges processItemDateRanges(ItemDates itemDates) {
  final availableDates = <PickerDateRange>[];
  final notAvailableDates = <PickerDateRange>[];
  final bookedDates = <PickerDateRange>[];
  final availablePrices = <String>[];
  dynamic bookedPrice;

  if (itemDates.notAvailableDates != null) {
    final jsonList =
        jsonDecode(jsonEncode(itemDates.notAvailableDates!)) as List<dynamic>;
    for (var x in jsonList) {
      notAvailableDates.add(PickerDateRange(
        DateTime.tryParse(x['date']),
        DateTime.tryParse(x['date']),
      ));
    }
  }

  if (itemDates.availableDates != null) {
    final jsonList =
        jsonDecode(jsonEncode(itemDates.availableDates!)) as List<dynamic>;
    for (var x in jsonList) {
      availableDates.add(PickerDateRange(
        DateTime.tryParse(x['date']),
        DateTime.tryParse(x['date']),
      ));
      availablePrices.add(x['price']);
    }
  }

  if (itemDates.bookedDates != null) {
    final jsonList =
        jsonDecode(jsonEncode(itemDates.bookedDates!)) as List<dynamic>;
    for (var x in jsonList) {
      bookedDates.add(PickerDateRange(
        DateTime.tryParse(x['date']),
        DateTime.tryParse(x['date']),
      ));
      bookedPrice = x['price'];
    }
  }

  return ProcessedDateRanges(
    availableDates: availableDates,
    notAvailableDates: notAvailableDates,
    bookedDates: bookedDates,
    availablePrices: availablePrices,
    bookedPrice: bookedPrice,
  );
}
