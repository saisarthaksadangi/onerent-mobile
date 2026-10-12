import 'package:flutter/material.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import 'package:unibooker_classify/presentation/widgets/user/user_miscellaneous_project_elements.dart';

Widget mapPreviewCard({
  required BuildContext context,
  required String lat,
  required String lng,
  double height = 200,
  double borderRadius = 12,
}) {
  return GestureDetector(
    onTap: () => goTo(FullMapScreen(latitude: lat, longitude: lng)),
    child: Stack(
      children: [
        SizedBox(
          height: height,
          width: double.maxFinite,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: Image.asset("assets/images/map_blur.jpeg",
                fit: BoxFit.cover, scale: 5),
          ),
        ),
        Container(
          width: double.infinity,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            color: Colors.black.withValues(alpha: 0.3),
          ),
        ),
        Positioned.fill(
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.map, color: Colors.white, size: 28),
                const SizedBox(width: 8),
                Text(
                  "Click to view map",
                  style: plusJakartaRegular(context)
                      .copyWith(color: whiteColor, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
