import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';

bottomSheetHostReviewed(rating, text, context) {
  return SingleChildScrollView(
    child: Column(
      children: [
        // Title: Review by you
        Text(
          "Review by you".translate(context!),
          style: plusJakartaBold(context).copyWith(fontSize: 16),
        ),
        const SizedBox(
          height: 30,
        ),
        Image.asset(
          "assets/images/review.png",
          scale: 2.3,
        ),

        const SizedBox(
          height: 20,
        ),

        // Divider line
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            height: 1,
            width: double.maxFinite,
            color: grey5,
          ),
        ),
        const SizedBox(
          height: 8,
        ),

        // Star rating
        RatingBar.builder(
          ignoreGestures: true,
          initialRating: double.parse(rating),
          minRating: 1,
          unratedColor: notifires.getBaseColor,
          direction: Axis.horizontal,
          itemCount: 5,
          itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
          itemBuilder: (context, _) => Icon(
            Icons.star,
            color: appyellow,
            // color: CustomTheme.theamColor,
          ),
          onRatingUpdate: (rating) {},
        ),
        const SizedBox(
          height: 10,
        ),

        // Review text
        Padding(
          padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
          child: Text(
            text,
            style: plusJakartaSemiBold(context).copyWith(),
          ),
        ),

        const SizedBox(
          height: 50,
        ),
      ],
    ),
  );
}

TextEditingController textEditingControllerReview = TextEditingController();
