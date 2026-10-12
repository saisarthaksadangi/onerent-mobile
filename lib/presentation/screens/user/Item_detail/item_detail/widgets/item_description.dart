import 'package:flutter/material.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import '../item_detail_screen.dart';
import 'item_features_list.dart';

Widget buildAboutAndFeatures(
  BuildContext context,
  ColorNotifires notifiers,
  ItemDetailScreen widget,
) {
  final description = widget.itemInfo?.description?.translate(context) ??
      "No description available.";

  final bool showViewMore = description.length > 250;
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "About".translate(context),
          style: plusJakartaSemiBold(context).copyWith(
            fontSize: 15,
            color: getColorBasedOnActiveModuleId(),
          ),
        ),

        const SizedBox(height: 7),

        // Refined description surface with theme-aware depth.
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: notifiers.getboxcolor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: getColorBasedOnActiveModuleId().withValues(alpha: .12),
              width: .7,
            ),
            boxShadow: [
              BoxShadow(
                color:
                    notifiers.getPureBlackWhiteColor.withValues(alpha: .035),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                showViewMore
                    ? "${description.substring(0, 200)}..."
                    : description,
                style: plusJakartaRegular(context).copyWith(
                  fontSize: 12,
                  height: 1.45,
                  color: notifiers.getFooterGrayWhiteColor,
                ),
              ),
              if (showViewMore)
                Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => showDescriptionSheet(context, description),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        "View More".translate(context),
                        style: plusJakartaSemiBold(context).copyWith(
                          fontSize: 11,
                          color: getColorBasedOnActiveModuleId(),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        /// Features
        Text(
          "Features".translate(context),
          style: plusJakartaSemiBold(context).copyWith(
            fontSize: 15,
            color: getColorBasedOnActiveModuleId(),
          ),
        ),

        const SizedBox(height: 8),

        if (widget.itemInfo?.featuresData?.isNotEmpty == true)
          buildFeaturesList(context, notifiers, widget),
      ],
    ),
  );
}

void showDescriptionSheet(
  BuildContext context,
  String description,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) {
      return DraggableScrollableSheet(
        initialChildSize: .55,
        maxChildSize: .85,
        minChildSize: .45,
        expand: false,
        builder: (context, controller) {
          return Container(
            decoration: BoxDecoration(
              color: notifires.getboxcolor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: Row(
                    children: [
                      Icon(
                        Icons.description_outlined,
                        color: getColorBasedOnActiveModuleId(),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Description".translate(context),
                          style: plusJakartaSemiBold(context).copyWith(
                            fontSize: 17,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: SingleChildScrollView(
                    controller: controller,
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      description,
                      style: plusJakartaRegular(context).copyWith(
                        fontSize: 14,
                        height: 1.7,
                        color: notifires.getFooterGrayWhiteColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
