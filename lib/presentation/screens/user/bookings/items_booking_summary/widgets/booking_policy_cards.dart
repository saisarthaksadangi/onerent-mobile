import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import '../items_booking_summary_screen.dart';

Widget buildCancellationPolicyCard(
  BuildContext context,
  ColorNotifires notifires,
  ItemsBookingSummeryScreen widget,
) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: GestureDetector(
      onTap: () => rulesBottomSheet(
        context,
        title: widget.cancellationTitle,
        list: widget.cancellationDescription,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: notifires.getboxcolor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: notifires.getGrey3whiteColor.withValues(alpha: .14),
            width: .7,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                height: 36,
                width: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFEB6170).withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(11),
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  "assets/images/hash.svg",
                  height: 17,
                  width: 17,
                  colorFilter: const ColorFilter.mode(
                    Color(0xFFEB6170),
                    BlendMode.srcIn,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  "Cancellation Policy".translate(context),
                  style: plusJakartaSemiBold(context).copyWith(
                    fontSize: 12,
                    color: notifires.getPureBlackWhiteColor,
                  ),
                ),
              ),
              Container(
                height: 28,
                width: 28,
                decoration: BoxDecoration(
                  color: notifires.getbgcolor.withValues(alpha: .7),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: notifires.getGrey2whiteColor,
                  size: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget buildRulesCard(
  BuildContext context,
  ColorNotifires notifires,
  ItemsBookingSummeryScreen widget,
) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: GestureDetector(
      onTap: () => rulesBottomSheet(
        context,
        title: 'Rules'.translate(context),
        list: widget.rulesList,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: notifires.getboxcolor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: notifires.getGrey3whiteColor.withValues(alpha: .14),
            width: .7,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                height: 36,
                width: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFF4F7DF3).withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(11),
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  "assets/images/hash.svg",
                  height: 17,
                  width: 17,
                  colorFilter: const ColorFilter.mode(
                    Color(0xFF4F7DF3),
                    BlendMode.srcIn,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  "Rules".translate(context),
                  style: plusJakartaSemiBold(context).copyWith(
                    fontSize: 12,
                    color: notifires.getPureBlackWhiteColor,
                  ),
                ),
              ),
              Container(
                height: 28,
                width: 28,
                decoration: BoxDecoration(
                  color: notifires.getbgcolor.withValues(alpha: .7),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: notifires.getGrey2whiteColor,
                  size: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
