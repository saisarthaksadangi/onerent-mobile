import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import '../items_booking_summary_screen.dart';
import 'booking_summary_shared.dart';

Widget buildDateTimeSection(
  BuildContext context,
  ColorNotifires notifires,
  ItemsBookingSummeryScreen widget,
) {
  return buildClassicSectionContainer(
    context: context,
    notifires: notifires,
    title: "Booking Details".translate(context),
    icon: Icons.calendar_month_rounded,
    accentColor: const Color(0xFF4F7DF3),
    child: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: notifires.getbgcolor.withValues(alpha: .45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: notifires.getGrey3whiteColor.withValues(alpha: .12),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: buildDateRow(
              context: context,
              icon: Icons.event_available_rounded,
              label: "Start".translate(context),
              date: widget.startDate,
              time: widget.startTime,
              color: const Color(0xFF28A86B),
              notifires: notifires,
            ),
          ),
          divider(notifires),
          Expanded(
            child: buildDateRow(
              context: context,
              icon: Icons.event_busy_rounded,
              label: "End".translate(context),
              date: widget.endDate,
              time: widget.endTime,
              color: const Color(0xFFEB6170),
              notifires: notifires,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget buildDateRow({
  required BuildContext context,
  required IconData icon,
  required String label,
  required String date,
  required String time,
  required Color color,
  required ColorNotifires notifires,
}) {
  return Container(
    height: 80,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    decoration: BoxDecoration(
      color: notifires.getBoxColor,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: color.withOpacity(.15),
      ),
    ),
    child: Row(
      children: [
        Container(
          height: 38,
          width: 38,
          decoration: BoxDecoration(
            color: color.withOpacity(.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: color,
            size: 18,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: plusJakartaMedium(context).copyWith(
                  fontSize: 10,
                  color: color,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                formatBookingDateTime(date, time),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: plusJakartaSemiBold(context).copyWith(
                  fontSize: 12,
                  height: 1.35,
                  color: notifires.getPureBlackWhiteColor,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

String formatBookingDateTime(String date, String time) {
  try {
    final parsedDate = DateFormat("yyyy-MM-dd").parse(date);
    final parsedTime = DateFormat("hh:mm a").parse(time);

    final dateTime = DateTime(
      parsedDate.year,
      parsedDate.month,
      parsedDate.day,
      parsedTime.hour,
      parsedTime.minute,
    );

    return DateFormat("dd MMM yyyy • hh:mm a").format(dateTime);
  } catch (e) {
    return "$date • $time";
  }
}
