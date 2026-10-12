import 'package:flutter/material.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import 'package:url_launcher/url_launcher.dart';
import '../item_detail_screen.dart';
import 'map_preview_card.dart';

Widget buildLocation(
  BuildContext context,
  ColorNotifires notifiers,
  ItemDetailScreen widget,
) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Location".translate(context),
          style: plusJakartaSemiBold(context).copyWith(
            fontSize: 15,
            color: getColorBasedOnActiveModuleId(),
          ),
        ),
        const SizedBox(height: 8),
        // Tightened location card while retaining map and navigation actions.
        Container(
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
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Address
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 38,
                      width: 38,
                      decoration: BoxDecoration(
                        color: getColorBasedOnActiveModuleId()
                            .withValues(alpha: .10),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.location_on_rounded,
                        color: getColorBasedOnActiveModuleId(),
                        size: 19,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Pickup Location".translate(context),
                            style: plusJakartaSemiBold(context).copyWith(
                              fontSize: 13,
                              color: notifiers.getPureBlackWhiteColor,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.address ?? "",
                            style: plusJakartaRegular(context).copyWith(
                              fontSize: 11,
                              height: 1.4,
                              color: notifiers.getFooterGrayWhiteColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                /// Map
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    height: MediaQuery.sizeOf(context).width < 360 ? 128 : 145,
                    width: double.infinity,
                    child: mapPreviewCard(
                      context: context,
                      lat: widget.latitude ?? "0",
                      lng: widget.longitude ?? "0",
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                /// Button
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: getColorBasedOnActiveModuleId(),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      openMap(
                        widget.latitude ?? "0",
                        widget.longitude ?? "0",
                      );
                      // Open Map
                    },
                    icon: const Icon(
                      Icons.navigation_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    label: Text(
                      "Open in Maps".translate(context),
                      style: plusJakartaSemiBold(context).copyWith(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

Future<void> openMap(String lat, String lng) async {
  final latitude = double.tryParse(lat) ?? 0.0;
  final longitude = double.tryParse(lng) ?? 0.0;

  final Uri googleMapsUrl = Uri.parse(
    "https://www.google.com/maps/search/?api=1&query=$latitude,$longitude",
  );

  if (await canLaunchUrl(googleMapsUrl)) {
    await launchUrl(
      googleMapsUrl,
      mode: LaunchMode.externalApplication,
    );
  } else {
    throw "Could not launch Google Maps";
  }
}
