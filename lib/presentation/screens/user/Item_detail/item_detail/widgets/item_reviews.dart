import 'package:flutter/material.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import 'package:unibooker_classify/presentation/screens/user/Item_detail/reviews/item_review_screen.dart';
import '../item_detail_screen.dart';

Widget buildReviews(
  BuildContext context,
  ColorNotifires notifiers,
  ItemDetailScreen widget,
) {
  final reviews = widget.itemInfo?.reviewData ?? [];

  if (reviews.isEmpty) {
    return const SizedBox();
  }

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Header
        Row(
          children: [
            Text(
              "Reviews".translate(context),
              style: plusJakartaSemiBold(context).copyWith(
                fontSize: 15,
                color: getColorBasedOnActiveModuleId(),
              ),
            ),
            const Spacer(),
            InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: () => goTo(
                YourReview(id: widget.id.toString()),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: getColorBasedOnActiveModuleId().withOpacity(.08),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  "View All (${reviews.length})",
                  style: plusJakartaSemiBold(context).copyWith(
                    fontSize: 10,
                    color: getColorBasedOnActiveModuleId(),
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 9),

        // Compact review carousel with accent-driven rating badges.
        SizedBox(
          height: 116,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: reviews.take(3).length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final review = reviews[index];

              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  showReviewBottomSheet(
                    context,
                    review: review,
                    notifiers: notifiers,
                  );
                },
                child: Container(
                  width: MediaQuery.sizeOf(context).width * .72,
                  constraints: const BoxConstraints(maxWidth: 270),
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: notifiers.getboxcolor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: getColorBasedOnActiveModuleId()
                          .withValues(alpha: .12),
                      width: .7,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: notifiers.getPureBlackWhiteColor
                            .withValues(alpha: .035),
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
                              color: notifiers.getBaseColor,
                              border: Border.all(
                                color: getColorBasedOnActiveModuleId()
                                    .withOpacity(.25),
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: notifiers.getBaseColor,
                              child: (review["guest_profile_image"] ?? "")
                                      .isEmpty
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
                                            review["guest_profile_image"],
                                            BoxFit.cover),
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
                                  review["guest_name"] ?? "",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      plusJakartaSemiBold(context).copyWith(
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  review["created_at"] ?? "",
                                  style: plusJakartaRegular(context).copyWith(
                                    fontSize: 10,
                                    color: notifiers.getFooterGrayWhiteColor,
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
                              color: getColorBasedOnActiveModuleId()
                                  .withValues(alpha: .10),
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
                                  review["rating"].toString(),
                                  style:
                                      plusJakartaSemiBold(context).copyWith(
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
                        review["message"] ?? "",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: plusJakartaRegular(context).copyWith(
                          fontSize: 11,
                          height: 1.35,
                          color: notifiers.getFooterGrayWhiteColor,
                        ),
                      ),

                      const Spacer(),

                      Row(
                        children: [
                          Icon(
                            Icons.touch_app_rounded,
                            size: 12,
                            color: getColorBasedOnActiveModuleId(),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "Tap to read more".translate(context),
                            style: plusJakartaMedium(context).copyWith(
                              fontSize: 9.5,
                              color: getColorBasedOnActiveModuleId(),
                            ),
                          ),
                        ],
                      ),
                    ],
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

void showReviewBottomSheet(
  BuildContext context, {
  required Map review,
  required ColorNotifires notifiers,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) {
      return Padding(
        padding: const EdgeInsets.only(
          left: 14,
          right: 14,
          bottom: 18, // Bottom se upar floating
        ),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * .30,
          ),
          decoration: BoxDecoration(
            color: notifiers.getBoxColor,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.15),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 55,
                height: 5,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50),
                  gradient: LinearGradient(
                    colors: [
                      getColorBasedOnActiveModuleId(),
                      getColorBasedOnActiveModuleId().withOpacity(.35),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.grey.shade100,
                      child: (review["guest_profile_image"] ?? "").isEmpty
                          ? const Icon(Icons.person, size: 28)
                          : ClipOval(
                              child: SizedBox(
                                height: 50,
                                width: 50,
                                child: myNetworkImageFitWidth(
                                    review["guest_profile_image"],
                                    BoxFit.cover),
                              ),
                            ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            review["guest_name"] ?? "",
                            style: plusJakartaBold(context)
                                .copyWith(fontSize: 16),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            review["created_at"] ?? "",
                            style: plusJakartaRegular(context).copyWith(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xffFFB300),
                            Color(0xffFF9800),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            review["rating"].toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 20),
              (review["message"] ?? "").isEmpty
                  ? SizedBox()
                  : Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: getColorBasedOnActiveModuleId()
                                .withOpacity(.05),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            review["message"] ?? "",
                            style: plusJakartaRegular(context).copyWith(
                              fontSize: 14,
                              height: 1.8,
                              color: notifiers.getFooterGrayWhiteColor,
                            ),
                          ),
                        ),
                      ),
                    ),
            ],
          ),
        ),
      );
    },
  );
}
