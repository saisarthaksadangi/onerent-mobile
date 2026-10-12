import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:unibooker_classify/presentation/cubits/user/booking/booking_cubit.dart';
import '../theme/project_colors.dart';
import '../theme/theme_style.dart';
import '../translate.dart';
import '../../../domain/entities/booking_model.dart';
import '../../../presentation/widgets/user/user_miscellaneous_project_elements.dart';
import 'common_helpers.dart';

TextEditingController textEditingControllerReviewByUser =
    TextEditingController();

class BottomSheetUserReview extends StatefulWidget {
  final String id;

  // final bool fromPropBooking;
  final Bookings bookings;

  const BottomSheetUserReview({
    Key? key,
    required this.id,

    // required this.fromPropBooking,
    required this.bookings,
  }) : super(key: key);

  @override
  State<BottomSheetUserReview> createState() => _BottomSheetUserReviewState();
}

class _BottomSheetUserReviewState extends State<BottomSheetUserReview> {
  double selectedRatingValue = 0.0;
  int count = 0;
  final TextEditingController textEditingControllerReview =
      TextEditingController();

  @override
  void dispose() {
    textEditingControllerReview.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 20,
        left: 16,
        right: 16,
      ),
      decoration: BoxDecoration(
        color: notifires.getboxcolor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 8,
            offset: const Offset(0, -2),
          )
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top indicator bar
            Container(
              height: 5,
              width: 50,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 20),

            // Title
            Text(
              "How was your experience?",
              style: plusJakartaBold(context).copyWith(fontSize: 20),
            ),
            const SizedBox(height: 5),
            Text(
              "Share your feedback to help us improve",
              style: plusJakartaMedium(context),
            ),

            const SizedBox(height: 20),

            // Rating Bar
            RatingBar.builder(
              minRating: 1,
              direction: Axis.horizontal,
              itemCount: 5,
              itemSize: 38,
              unratedColor: Colors.grey.shade300,
              itemPadding: const EdgeInsets.symmetric(horizontal: 6.0),
              itemBuilder: (context, _) => const Icon(
                Icons.star_rounded,
                color: Colors.amber,
              ),
              onRatingUpdate: (rating) {
                setState(() {
                  selectedRatingValue = rating;
                });
              },
            ),
            const SizedBox(height: 10),

            if (selectedRatingValue > 0)
              Text(
                "You gave ${selectedRatingValue.toStringAsFixed(1)} ★",
                style: plusJakartaMedium(context),
              ),

            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: notifires.getbgcolor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: grey4),
              ),
              child: TextFormField(
                controller: textEditingControllerReview,
                minLines: 4,
                maxLines: 6,
                cursorColor: Colors.black87,
                style: plusJakartaMedium(context),
                decoration: InputDecoration(
                  hintText: "Write your review here...",
                  hintStyle: plusJakartaMedium(context)
                      .copyWith(color: notifires.getGrey3whiteColor),
                  contentPadding: const EdgeInsets.all(12),
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  if (value.length > 150) {
                    textEditingControllerReview.text = value.substring(0, 150);
                    textEditingControllerReview.selection =
                        TextSelection.fromPosition(
                      TextPosition(
                        offset: textEditingControllerReview.text.length,
                      ),
                    );
                  }
                  count = value.length;
                  setState(() {});
                },
              ),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                "$count/150",
                style: plusJakartaRegular(context),
              ),
            ),

            const SizedBox(height: 24),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: Colors.grey.shade400),
                    ),
                    onPressed: () {
                      setState(() {
                        selectedRatingValue = 0.0;
                        textEditingControllerReview.clear();
                      });
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      "Maybe Later",
                      style: plusJakartaSemiBold(context),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: getColorBasedOnActiveModuleId(),
                    ),
                    onPressed: () {
                      if (selectedRatingValue == 0.0) {
                        showErrorToastMessage("Please select a rating");
                        return;
                      }
                      if (textEditingControllerReview.text.isEmpty) {
                        showErrorToastMessage("Please write a review");
                        return;
                      }

                      context.read<BookingCubit>().giveReviews(
                            ratingValue: "${selectedRatingValue.toInt()}",
                            msg: textEditingControllerReview.text,
                            bookingId: widget.id,
                          );

                      Navigator.of(context).pop("popped");
                    },
                    child: Text(
                      "Submit".translate(context),
                      style:
                          plusJakartaBold(context).copyWith(color: whiteColor),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
