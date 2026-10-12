import 'package:flutter/material.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import '../item_detail_screen.dart';

Widget buildItemHeader(
  BuildContext context,
  ColorNotifires notifiers,
  ItemDetailScreen widget,
) {
  // Premium compact title and rating card.
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 16),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: notifiers.getboxcolor,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: getColorBasedOnActiveModuleId().withValues(alpha: .14),
        width: .7,
      ),
      boxShadow: [
        BoxShadow(
          color: notifiers.getPureBlackWhiteColor.withValues(alpha: .04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            (widget.itemName?.length ?? 0) > 50
                ? "${widget.itemName!.substring(0, 19)}..."
                : widget.itemName ?? '',
            style: robotoSemiBold(context).copyWith(
              color: notifiers.getPureBlackWhiteColor,
              fontSize: 16,
              height: 1.25,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: getColorBasedOnActiveModuleId(),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star, color: whiteColor, size: 14),
                  const SizedBox(width: 3),
                  Text(
                    widget.itemRating ?? "No rating",
                    style: interBold(context).copyWith(
                      color: whiteColor,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "${widget.itemInfo?.totalReviews} ${"Reviews".translate(context)}",
              style: robotoRegular(context).copyWith(
                fontSize: 10,
                color: notifiers.getFooterGrayWhiteColor,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
