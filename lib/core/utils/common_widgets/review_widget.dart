import 'package:flutter/material.dart';
import '../theme/project_colors.dart';
import '../theme/theme_style.dart';
import 'common_helpers.dart';
import 'network_image_widgets.dart';

Widget reviewWidget({
  required String? profileUrl,
  required String name,
  required String reviewText,
  required String rating,
  required String createdAt,
  required BuildContext context,
}) {
  return Container(
    width: MediaQuery.sizeOf(context).width * .72,
    constraints: const BoxConstraints(maxWidth: 270),
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      color: notifires.getboxcolor,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: getColorBasedOnActiveModuleId().withValues(alpha: .12),
        width: .7,
      ),
      boxShadow: [
        BoxShadow(
          color: notifires.getPureBlackWhiteColor.withValues(alpha: .035),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Header
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: notifires.getBaseColor,
                border: Border.all(
                  color: getColorBasedOnActiveModuleId().withValues(alpha: .25),
                ),
              ),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: notifires.getBaseColor,
                child: profileUrl == null ||
                        profileUrl.isEmpty ||
                        profileUrl == "null"
                    ? Icon(
                        Icons.person,
                        color: getColorBasedOnActiveModuleId(),
                        size: 18,
                      )
                    : ClipOval(
                        child: SizedBox(
                          height: 36,
                          width: 36,
                          child: myNetworkImageFitWidth(
                            profileUrl,
                            BoxFit.cover,
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: plusJakartaSemiBold(context).copyWith(
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    createdAt,
                    style: plusJakartaRegular(context).copyWith(
                      fontSize: 10,
                      color: notifires.getFooterGrayWhiteColor,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 7,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: getColorBasedOnActiveModuleId().withValues(alpha: .10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.star_rounded,
                    size: 13,
                    color: getColorBasedOnActiveModuleId(),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    rating,
                    style: plusJakartaSemiBold(context).copyWith(
                      fontSize: 10,
                      color: getColorBasedOnActiveModuleId(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 6),

        Text(
          reviewText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: plusJakartaRegular(context).copyWith(
            fontSize: 11,
            height: 1.35,
            color: notifires.getFooterGrayWhiteColor,
          ),
        ),

        const Spacer(),
      ],
    ),
  );
}
