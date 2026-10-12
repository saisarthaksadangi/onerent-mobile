import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/profile/user_profile_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/profile/vendor_review_cubit.dart';
import 'package:unibooker_classify/presentation/screens/common_use/my_account/publicProfile/public_profile_review_screen.dart';
import 'package:unibooker_classify/presentation/screens/user/home_screen/recommendation_screen.dart';

import '../../../../../core/utils/common_widgets.dart';
import '../../../../../core/utils/theme/project_colors.dart';
import '../../../../../core/utils/theme/theme_style.dart';
import '../../../../../domain/entities/get_user_profile.dart' as profile_entity;
import '../../../../../domain/entities/get_vendor_items_reviews.dart'
    as review_entity;
import '../../../../../domain/entities/items_model.dart';
import '../../../../cubits/user/items/items_cubit.dart';
import '../../../../widgets/user/shimmer_widget.dart';
 
class PublicProfile extends StatefulWidget {
  final String? userid;
  final String? userName;
  final String? photo;

  const PublicProfile({
    super.key,
    this.userid,
    this.userName,
    this.photo,
  });

  @override
  State<PublicProfile> createState() => _PublicProfileState();
}

class _PublicProfileState extends State<PublicProfile> {
  final PageController _reviewPageController =
      PageController(viewportFraction: .91);
  int pageValue = 0;
  ItemModel? itemModel;
  profile_entity.GetUserProfile? getUserProfile;
  review_entity.GetVendorItemsReviews? getVendorItemsReviews;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = widget.userid.toString();
      context.read<UserProfileCubit>().getUserProfileData(userId: userId);
      context
          .read<VendorReviewCubit>()
          .getVendorReviews(userId: userId, offset: '0');
      context
          .read<ItemsCubit>()
          .getUserProfileItems(userId: userId, offset: '0');
    });
  }

  void stateSetter(dynamic fn) {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _reviewPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: SizedBox(
        width: Dimensions.containerWidth,
        child: Scaffold(
          backgroundColor: notifires.getbgcolor,
          body: BlocBuilder<UserProfileCubit, UserProfileState>(
            builder: (context, state) {
              if (state is UserProfileLoadingState ||
                  state is UserProfileInitialState) {
                return publicProfileScreenShimmer();
              }
              if (state is UserProfileFailureState && getUserProfile == null) {
                return SafeArea(child: _buildFailureState(state.error));
              }
              if (state is UserProfileSuccessState) {
                getUserProfile = state.getUserProfile;
              }

              final profile = getUserProfile?.data;
              return SafeArea(
                child: Stack(
                  children: [
                    CustomScrollView(
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(child: _buildProfileHeader(profile)),
                        SliverToBoxAdapter(
                            child: _buildProfileDetails(profile)),
                        SliverToBoxAdapter(child: _buildReviews(profile)),
                        SliverToBoxAdapter(child: _buildListings(profile)),
                        const SliverToBoxAdapter(child: SizedBox(height: 48)),
                      ],
                    ),
                    _buildBackButton(),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(profile_entity.Data? profile) {
    final profileImage = profile?.profileImage ?? '';
    final joined = profile?.joinIn?.trim() ?? '';

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            SizedBox(
              height: 88,
              width: double.infinity,
            ),
            Positioned(
              bottom: -58,
              child: Container(
                height: 120,
                width: 120,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: notifires.getbgcolor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .16),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: getColorBasedOnActiveModuleId(),
                      width: 2,
                    ),
                  ),
                  child: ClipOval(child: myNetworkImageFillBox(profileImage)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 65),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      profile?.name ?? 'Name Not Available'.translate(context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: heading2Grey1(context).copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (profile?.verifiedIdentity == '1') ...[
                    const SizedBox(width: 7),
                    Icon(
                      Icons.verified_rounded,
                      color: getColorBasedOnActiveModuleId(),
                      size: 22,
                    ),
                  ],
                ],
              ),
              if (profile?.liveCity?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 8),
                _buildInfoChip(
                  Icons.location_on_outlined,
                  '${'Live in'.translate(context)} ${profile!.liveCity}',
                ),
              ],
              if (profile?.languages?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 8),
                _buildInfoChip(
                  Icons.translate_rounded,
                  '${'language'.translate(context)}: ${profile!.languages}',
                ),
              ],
              if (joined.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      size: 15,
                      color: getColorBasedOnActiveModuleId(),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${'Joined in'.translate(context)} $joined',
                      style: regular(context).copyWith(
                        color: getColorBasedOnActiveModuleId(),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: getColorBasedOnActiveModuleId().withValues(alpha: .09),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: getColorBasedOnActiveModuleId()),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: regular(context).copyWith(
                color: notifires.getGrey2whiteColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileDetails(profile_entity.Data? profile) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: _cardDecoration()
                .copyWith(borderRadius: BorderRadius.all(Radius.circular(8))),
            child: Row(
              children: [
                _buildStat(
                  profile?.totalReviewsOnItems?.toString() ?? '0',
                  'Reviews'.translate(context),
                  Icons.chat_bubble_outline_rounded,
                ),
                _verticalDivider(),
                _buildStat(
                  profile?.yearsOfHosting?.toString() ?? '0',
                  'Hosting'.translate(context),
                  Icons.home_work_outlined,
                ),
                _verticalDivider(),
                _buildStat(
                  _formatRating(profile?.averageRatingOnItems),
                  'Rating'.translate(context),
                  Icons.star_rounded,
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            decoration: _cardDecoration()
                .copyWith(borderRadius: BorderRadius.all(Radius.circular(8))),
            child: Row(
              children: [
                Expanded(
                  child: _buildSmallVerification(
                    icon: Icons.email_outlined,
                    title: "Email",
                    verified: profile?.verifiedEmail == "1",
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildSmallVerification(
                    icon: Icons.phone_outlined,
                    title: "Phone",
                    verified: profile?.verifiedPhone == "1",
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStat(String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
        child: Row(
          children: [
            Container(
              height: 25,
              width: 25,
              decoration: BoxDecoration(
                color: getColorBasedOnActiveModuleId().withValues(alpha: .10),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Icon(
                icon,
                size: 14,
                color: getColorBasedOnActiveModuleId(),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: boldstyle(context).copyWith(
                      fontSize: 12,
                      color: notifires.getwhiteblackColor,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: regular(context).copyWith(
                      fontSize: 10,
                      color: notifires.getGrey3whiteColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(
      height: 42,
      width: 1,
      color: notifires.getGrey5whiteColor.withValues(alpha: .5),
    );
  }

  Widget _buildSmallVerification({
    required IconData icon,
    required String title,
    required bool verified,
  }) {
    final color = verified
        ? getColorBasedOnActiveModuleId()
        : notifires.getGrey3whiteColor;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: plusJakartaMedium(context).copyWith(
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  verified ? "Verified" : "Not Verified",
                  style: plusJakartaSemiBold(context).copyWith(
                    fontSize: 10,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            verified ? Icons.verified_rounded : Icons.cancel_outlined,
            size: 16,
            color: color,
          ),
        ],
      ),
    );
  }

  Widget _buildReviews(profile_entity.Data? profile) {
    return BlocBuilder<VendorReviewCubit, VendorReviewState>(
      builder: (context, state) {
        if (state is VendorReviewSuccessState &&
            ModalRoute.of(context)?.isCurrent == true) {
          getVendorItemsReviews = state.getVendorItemsReviews;
        }
        if (state is VendorReviewLoadingState &&
            getVendorItemsReviews == null) {
          return _buildReviewShimmer();
        }

        final reviews = getVendorItemsReviews?.data?.reviews ?? [];
        if (reviews.isEmpty) return const SizedBox.shrink();
        if (pageValue >= reviews.length) pageValue = 0;

        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            children: [
              _buildSectionHeader(
                title: 'Reviews'.translate(context),
                subtitle:
                    '${profile?.totalReviewsOnItems ?? reviews.length} ${'Reviews'.translate(context)}',
                action: 'View All Review'.translate(context),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PublicProfileReviewScreen(
                        userId: widget.userid.toString(),
                        name: profile?.name ?? widget.userName ?? '',
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 110,
                child: PageView.builder(
                  padEnds: false,
                  controller: _reviewPageController,
                  itemCount: reviews.length,
                  onPageChanged: (value) {
                    if (mounted) setState(() => pageValue = value);
                  },
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.only(
                        left: index == 0 ? 20 : 7,
                        right: 7,
                        bottom: 12,
                      ),
                      child: reviewWidget(
                          profileUrl:
                              reviews[index].guestResponse?.guestProfile ?? "",
                          name: reviews[index].guestResponse?.guestName ?? "",
                          reviewText:
                              reviews[index].guestResponse?.guestMessage ?? "",
                          rating:
                              reviews[index].guestResponse?.guestRating ?? "0",
                          createdAt: reviews[index].createdAt ?? "",
                          context: context),
                    );
                  },
                ),
              ),
              if (reviews.length > 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    reviews.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 7,
                      width: pageValue == index ? 22 : 7,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: pageValue == index
                            ? getColorBasedOnActiveModuleId()
                            : notifires.getGrey4whiteColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildReviewCard(review_entity.Reviews review) {
    final guest = review.guestResponse;
    final rating = double.tryParse(guest?.guestRating ?? '') ?? 0;
    final message = guest?.guestMessage?.trim() ?? '';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(
        shadow: true,
        borderColor: getColorBasedOnActiveModuleId().withValues(alpha: .15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 50,
                width: 50,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color:
                        getColorBasedOnActiveModuleId().withValues(alpha: .55),
                    width: 1.5,
                  ),
                ),
                child: ClipOval(
                  child: myNetworkImageFillBox(guest?.guestProfile),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guest?.guestName?.toString() ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: heading3Grey1(context)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        RatingBarIndicator(
                          rating: rating.clamp(0, 5).toDouble(),
                          itemBuilder: (_, __) =>
                              Icon(Icons.star_rounded, color: appyellow),
                          itemCount: 5,
                          itemSize: 17,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          rating.toStringAsFixed(1),
                          style: regular(context).copyWith(
                            color: notifires.getGrey2whiteColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: getColorBasedOnActiveModuleId().withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  review.createdAt ?? '',
                  style: regular(context).copyWith(
                    color: getColorBasedOnActiveModuleId(),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Expanded(
            child: Stack(
              children: [
                Icon(
                  Icons.format_quote_rounded,
                  color: getColorBasedOnActiveModuleId().withValues(alpha: .16),
                  size: 38,
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 13),
                  child: Text(
                    message,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: regular2(context).copyWith(
                      color: notifires.getGrey2whiteColor,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (review.itemName?.trim().isNotEmpty == true)
            Row(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 15,
                  color: notifires.getGrey3whiteColor,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    review.itemName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: regular(context)
                        .copyWith(color: notifires.getGrey3whiteColor),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildReviewShimmer() {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(height: 22, child: shimmerContainer()),
                ),
                const SizedBox(width: 90),
                Expanded(
                  child: SizedBox(height: 18, child: shimmerContainer()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: SizedBox(height: 210, child: shimmerContainer()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListings(profile_entity.Data? profile) {
    return BlocBuilder<ItemsCubit, ItemsState>(
      builder: (context, state) {
        if (state is UserProfileItemsSuccessState) {
          itemModel = state.itemModel;
        }

        final items = itemModel?.data?.items;
        if (items == null) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 30, 20, 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(height: 180, child: shimmerContainer()),
            ),
          );
        }

        final title =
            '${profile?.name ?? widget.userName ?? ''} ${'Listing'.translate(context)}';
        return Padding(
          padding: const EdgeInsets.only(top: 30),
          child: Column(
            children: [
              _buildSectionHeader(
                title: title,
                action: 'View All Listing'.translate(context),
                onTap: () {
                  goTo(
                    RecommendationScreen(
                      title: title,
                      userId: widget.userid,
                      dataItemList: items,
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: itemVerticalView(items, true, false, stateSetter, false),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader({
    required String title,
    String? subtitle,
    required String action,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: heading2Grey1(context).copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: regular(context)
                        .copyWith(color: notifires.getGrey3whiteColor),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(30),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: getColorBasedOnActiveModuleId().withValues(alpha: .1),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  Text(
                    action,
                    style: regular(context).copyWith(
                      color: getColorBasedOnActiveModuleId(),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color: getColorBasedOnActiveModuleId(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackButton() {
    return PositionedDirectional(
      top: 6,
      start: 14,
      child: Material(
        color: getColorBasedOnActiveModuleId(),
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.maybePop(context),
          child: const SizedBox(
            height: 44,
            width: 44,
            child: Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 23,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFailureState(String error) {
    return Stack(
      children: [
        Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 72,
                  width: 72,
                  decoration: BoxDecoration(
                    color:
                        getColorBasedOnActiveModuleId().withValues(alpha: .1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person_off_outlined,
                    color: getColorBasedOnActiveModuleId(),
                    size: 34,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  error,
                  textAlign: TextAlign.center,
                  style: regular2(context).copyWith(
                    color: notifires.getGrey2whiteColor,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () {
                    context.read<UserProfileCubit>().getUserProfileData(
                          userId: widget.userid.toString(),
                        );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: getColorBasedOnActiveModuleId(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 19),
                  label: Text('Retry'.translate(context)),
                ),
              ],
            ),
          ),
        ),
        _buildBackButton(),
      ],
    );
  }

  BoxDecoration _cardDecoration({
    bool shadow = false,
    Color? borderColor,
  }) {
    return BoxDecoration(
      color: notifires.getboxcolor,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(
        color:
            borderColor ?? notifires.getGrey5whiteColor.withValues(alpha: .45),
      ),
      boxShadow: shadow
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: .07),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ]
          : null,
    );
  }

  String _formatRating(num? value) {
    if (value == null) return '0.0';
    return value.toDouble().toStringAsFixed(1);
  }
}
