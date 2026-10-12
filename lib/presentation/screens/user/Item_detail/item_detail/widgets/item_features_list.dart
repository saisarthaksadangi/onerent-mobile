import 'package:flutter/material.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import '../item_detail_screen.dart';

Widget buildFeaturesList(
  BuildContext context,
  ColorNotifires notifiers,
  ItemDetailScreen widget,
) {
  final features = widget.itemInfo!.featuresData!;

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(10),
    margin: const EdgeInsets.only(bottom: 8),
    decoration: BoxDecoration(
      color: notifiers.getboxcolor,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: getColorBasedOnActiveModuleId().withValues(alpha: .12),
        width: .7,
      ),
      boxShadow: [
        BoxShadow(
          color: notifiers.getPureBlackWhiteColor.withValues(alpha: .035),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: features.take(8).map((feature) {
            return Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: getColorBasedOnActiveModuleId().withValues(alpha: .09),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color:
                      getColorBasedOnActiveModuleId().withValues(alpha: .16),
                  width: .6,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle,
                    size: 14,
                    color: getColorBasedOnActiveModuleId(),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    feature.name ?? "",
                    style: plusJakartaMedium(context).copyWith(
                      fontSize: 11,
                      color: notifiers.getPureBlackWhiteColor,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        if (features.length > 8) ...[
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: () {
                featuresBottomSheet(
                  context,
                  title: "Features".translate(context),
                  list: features,
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: getColorBasedOnActiveModuleId(),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      "View All",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 5),
                    Icon(
                      Icons.arrow_forward,
                      color: Colors.white,
                      size: 15,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ]
      ],
    ),
  );
}
