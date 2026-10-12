import 'package:flutter/material.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import '../items_booking_summary_screen.dart';

Widget buildItemCard(
  BuildContext context,
  ColorNotifires notifires,
  ItemsBookingSummeryScreen widget,
) {
  return Container(
    margin: const EdgeInsets.fromLTRB(16, 8, 16, 10),
    decoration: BoxDecoration(
      color: notifires.getBoxColor,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: notifires.getGrey3whiteColor.withValues(alpha: 0.14),
        width: 0.7,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.055),
          blurRadius: 20,
          offset: const Offset(0, 7),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Image
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(20),
          ),
          child: Stack(
            children: [
              SizedBox(
                height: 172,
                width: double.infinity,
                child: myNetworkImageFitWidth(
                  widget.imageUrl ?? "",
                  BoxFit.cover,
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: .32),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .94),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFB020),
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.itemRating ?? "0.0",
                        style: plusJakartaBold(context).copyWith(
                          fontSize: 11,
                          color: const Color(0xFF171717),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 12,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .58),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        color: Colors.white,
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "Your rental".translate(context),
                        style: plusJakartaMedium(context).copyWith(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        /// Content
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.itemTitle ?? "",
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: plusJakartaBold(context).copyWith(
                  fontSize: 15,
                  color: notifires.getPureBlackWhiteColor,
                ),
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  Container(
                    height: 26,
                    width: 26,
                    decoration: BoxDecoration(
                      color: getColorBasedOnActiveModuleId()
                          .withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.location_on_rounded,
                      color: getColorBasedOnActiveModuleId(),
                      size: 14,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.address ?? "",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: plusJakartaRegular(context).copyWith(
                        fontSize: 11,
                        color: notifires.getFooterGrayWhiteColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
