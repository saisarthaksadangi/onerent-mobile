import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/profile/review_cubit.dart';

import '../../../../../core/utils/common_widgets.dart';
import '../../../../../core/utils/theme/project_colors.dart';
import '../../../../../core/utils/theme/theme_style.dart';
import '../../../../../domain/entities/item_reviews_model.dart';
 import '../../../../widgets/user/project_bar.dart';

class YourReview extends StatefulWidget {
  final String? id;
  final String? userId;
  const YourReview({super.key, this.id, this.userId});
  @override
  State<YourReview> createState() => _YourReviewState();
}

class _YourReviewState extends State<YourReview> {
  ItemReviewsModel? itemReviewsModel;
  List<Reviews> list = [];
  num offset = 0;
  bool isLoading = false;
  RefreshController refreshController = RefreshController();
  @override
  void initState() {
    super.initState();
    isLoading = true;
    context
        .read<ReviewCubit>()
        .getYourReviews(itemId: widget.id, offset: offset.toString());
  }

  @override
  void dispose() {
    refreshController.dispose();
    super.dispose();
  }

  onLoading() {
    isLoading = false;
    context
        .read<ReviewCubit>()
        .getYourReviews(itemId: widget.id, offset: offset.toString());
    refreshController.loadComplete();
  }

  onRefresh() {
    isLoading = true;
    itemReviewsModel = null;
    list = [];
    setState(() {});
    offset = 0;
    context
        .read<ReviewCubit>()
        .getYourReviews(itemId: widget.id, offset: offset.toString());
    refreshController.refreshCompleted();
  }

  bool isReviewExpanded = false;
  @override
  Widget build(BuildContext context) {
    return Align(
        alignment: Alignment.center,
        child: SizedBox(
          width: Dimensions.containerWidth,
          child: Scaffold(
              backgroundColor: notifires.getbgcolor,
              appBar: CustomAppBars(
                  title: "Review".translate(context),
                  backgroundColor: getColorBasedOnActiveModuleId(),
                  iconColor: notifires.getwhiteblackColor,
                  titleColor: whiteColor),
              body: BlocBuilder<ReviewCubit, ReviewState>(
                  builder: (context, state) {
                if (state is ReviewLoadingState) {
                  if (isLoading == true) {
                    return Center(
                        child: CircularProgressIndicator(
                      color: getColorBasedOnActiveModuleId(),
                    ));
                  }
                } else if (state is ReviewSuccessState) {
                  itemReviewsModel = state.itemReviewsModel;
                  list.addAll(state.itemReviewsModel.data!.reviews!);
                  offset = state.itemReviewsModel.data!.offset!;
                  context.read<ReviewCubit>().clear();
                }
                return SmartRefresher(
                    controller: refreshController,
                    onRefresh: onRefresh,
                    onLoading: onLoading,
                    enablePullUp: offset == -1 ? false : true,
                    child: ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.all(8),
                          child: reviewWidget(
                              profileUrl: list[index].guestImage,
                              name: list[index].guestName ?? "",
                              reviewText: list[index].message ?? "",
                              rating: list[index].rating ?? "",
                              createdAt: list[index].createdAt ?? ""),
                        );
                      },
                    ));
              })),
        ));
  }

  Widget reviewWidget({
    required String? profileUrl,
    required String name,
    required String reviewText,
    required String rating,
    required String createdAt,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: notifires.getBoxColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: getColorBasedOnActiveModuleId().withOpacity(.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 15,
            offset: const Offset(0, 6),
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
                    color: getColorBasedOnActiveModuleId().withOpacity(.25),
                  ),
                ),
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: notifires.getBaseColor,
                  child: (profileUrl == null ||
                          profileUrl.isEmpty ||
                          profileUrl == "null")
                      ? Icon(
                          Icons.person,
                          color: getColorBasedOnActiveModuleId(),
                          size: 26,
                        )
                      : ClipOval(
                          child: SizedBox(
                            height: 48,
                            width: 48,
                            child: myNetworkImageFitWidth(
                              profileUrl,
                              BoxFit.cover,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: plusJakartaSemiBold(context).copyWith(
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      createdAt,
                      style: plusJakartaRegular(context).copyWith(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      rating,
                      style: plusJakartaSemiBold(context).copyWith(
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Text(
            reviewText,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: plusJakartaRegular(context).copyWith(
              fontSize: 13,
              height: 1.7,
              color: notifires.getFooterGrayWhiteColor,
            ),
          ),

          const SizedBox(height: 14),

          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              showReviewBottomSheet(
                context,
                review: {
                  "guest_profile_image": profileUrl,
                  "guest_name": name,
                  "created_at": createdAt,
                  "rating": rating,
                  "message": reviewText,
                },
                notifiers: notifires,
              );
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.touch_app_rounded,
                  size: 15,
                  color: getColorBasedOnActiveModuleId(),
                ),
                const SizedBox(width: 5),
                Text(
                  "Tap to read more".translate(context),
                  style: plusJakartaMedium(context).copyWith(
                    fontSize: 12,
                    color: getColorBasedOnActiveModuleId(),
                  ),
                ),
              ],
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
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: getColorBasedOnActiveModuleId().withOpacity(.05),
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
}
