import 'package:flutter/material.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import 'package:unibooker_classify/presentation/widgets/user/full_screen_image_view.dart';
import '../item_detail_screen.dart';

Widget buildGallery(
  BuildContext context,
  ColorNotifires notifiers,
  ItemDetailScreen widget,
) {
  final images = widget.itemInfo?.galleryImageUrls ?? [];

  if (images.isEmpty) return const SizedBox();

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Gallery".translate(context),
              style: plusJakartaSemiBold(context).copyWith(
                fontSize: 15,
                color: getColorBasedOnActiveModuleId(),
              ),
            ),
            if (images.length > 4)
              TextButton(
                onPressed: () {
                  goTo(
                    FullScreenGallery(
                      images: images,
                      imagesIndex: 0,
                    ),
                  );
                },
                child: Text(
                  "View All".translate(context),
                  style: plusJakartaSemiBold(context).copyWith(
                    color: getColorBasedOnActiveModuleId(),
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: 4),

        // Compact gallery cards preserve zoom and photo-count affordances.
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: images.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  goTo(
                    FullScreenGallery(
                      images: images,
                      imagesIndex: index,
                    ),
                  );
                },
                child: Hero(
                  tag: "gallery_$index",
                  child: Container(
                    width: index == 0 ? 138 : 104,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: getColorBasedOnActiveModuleId()
                            .withValues(alpha: .10),
                        width: .7,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: notifiers.getPureBlackWhiteColor
                              .withValues(alpha: .05),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        /// Image
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            images[index],
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey.shade100,
                              child: const Icon(
                                Icons.image_not_supported_outlined,
                                size: 40,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),

                        /// Gradient
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withOpacity(.30),
                                ],
                              ),
                            ),
                          ),
                        ),

                        /// Zoom Icon
                        Positioned(
                          right: 7,
                          top: 7,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: notifiers.getboxcolor
                                  .withValues(alpha: .90),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.zoom_in_rounded,
                              size: 16,
                              color: getColorBasedOnActiveModuleId(),
                            ),
                          ),
                        ),

                        /// Image Count
                        if (index == 0)
                          Positioned(
                            left: 7,
                            bottom: 7,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: getColorBasedOnActiveModuleId()
                                    .withValues(alpha: .88),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.photo_library_outlined,
                                    size: 13,
                                    color: whiteColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    "${images.length} Photos",
                                    style: TextStyle(
                                      color: whiteColor,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}
