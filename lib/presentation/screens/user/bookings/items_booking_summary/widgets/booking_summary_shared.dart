import 'package:flutter/material.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';

Widget buildShimmerLoader({double? height, double? width}) {
  return Container(
    height: height,
    width: width,
    decoration: BoxDecoration(
      color: Colors.grey.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(10),
    ),
    child: const SizedBox(),
  );
}

Widget buildClassicSectionContainer({
  required BuildContext context,
  required ColorNotifires notifires,
  required String title,
  required Widget child,
  IconData? icon,
  Color? accentColor,
}) {
  final sectionColor = accentColor ?? getColorBasedOnActiveModuleId();
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: notifires.getboxcolor,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: notifires.getGrey3whiteColor.withValues(alpha: 0.14),
        width: 0.7,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.035),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Container(
                height: 30,
                width: 30,
                decoration: BoxDecoration(
                  color: sectionColor.withValues(alpha: .11),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 16, color: sectionColor),
              ),
              const SizedBox(width: 9),
            ],
            Expanded(
              child: Text(
                title,
                style: plusJakartaSemiBold(context).copyWith(
                  fontSize: 13,
                  color: notifires.getPureBlackWhiteColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );
}

Widget divider(ColorNotifires notifires) {
  return SizedBox(
    width: 34,
    child: Row(
      children: [
        Expanded(
          child: Divider(
            height: 1,
            thickness: .7,
            color: notifires.getGrey3whiteColor.withValues(alpha: .18),
          ),
        ),
        Container(
          height: 20,
          width: 20,
          decoration: BoxDecoration(
            color: getColorBasedOnActiveModuleId().withValues(alpha: .10),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.arrow_forward_rounded,
            size: 12,
            color: getColorBasedOnActiveModuleId(),
          ),
        ),
        Expanded(
          child: Divider(
            height: 1,
            thickness: .7,
            color: notifires.getGrey3whiteColor.withValues(alpha: .18),
          ),
        ),
      ],
    ),
  );
}
