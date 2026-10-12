import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/core/extensions/workspace.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import 'package:unibooker_classify/domain/entities/home_items_model.dart';
import 'package:unibooker_classify/presentation/cubits/user/home/general_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/items/related_items_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/search/search_variable_cubit.dart';
import 'package:unibooker_classify/presentation/screens/auth/login_screen.dart';
import 'package:unibooker_classify/presentation/screens/user/search/after_search.dart';
import 'package:unibooker_classify/presentation/widgets/user/full_screen_image_view.dart';
import 'package:unibooker_classify/presentation/widgets/user/user_miscellaneous_project_elements.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../cubits/user/wishlist/add_to_wishlist_cubit.dart';
import 'widgets/item_header.dart';
import 'widgets/item_description.dart';
import 'widgets/item_image_section.dart';
import 'widgets/item_location.dart';
import 'widgets/item_reviews.dart';
import 'widgets/user_profile_card.dart';
import 'widgets/item_bottom_bar.dart';

class ItemDetailScreen extends StatefulWidget {
  final dynamic id;
  final bool? handleBack;
  final ItemInfo? itemInfo;
  final String? itemName;
  final String? itemRating;
  final String? address;
  final String? city;
  final String? region;
  final String? latitude;
  final String? longitude;
  final bool? isWishlist;
  final String? price;
  final String? itemImage;
  final String? distance;

  const ItemDetailScreen({
    super.key,
    this.id,
    this.handleBack,
    this.itemInfo,
    this.itemName,
    this.itemRating,
    this.address,
    this.city,
    this.region,
    this.latitude,
    this.longitude,
    this.isWishlist,
    this.price,
    this.itemImage,
    this.distance,
  });

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  final ValueNotifier<int> _currentPageNotifier = ValueNotifier<int>(0);
  final PageController _pageReviewController = PageController();
  final PageController _itemPageController = PageController();
  late bool _isWishlist;
  int _showWishlist = -1;
  bool switchWallet = false;
  List<NearbyItem> relatedItems = [];

  @override
  void initState() {
    super.initState();
    _isWishlist = widget.isWishlist ?? false;
    context.read<RelatedItemCubit>().getRelatedItem(widget.id.toString());
  }

  @override
  void dispose() {
    _currentPageNotifier.dispose();
    _pageReviewController.dispose();
    _itemPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifiers = Provider.of<ColorNotifires>(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      backgroundColor: notifiers.getbgcolor,
      body: Stack(
        children: [
          buildMainContent(context, notifiers),
          buildTopBar(context, notifiers),
        ],
      ),
      bottomNavigationBar: buildBottomBar(context, notifiers, widget),
    );
  }

  Widget buildMainContent(BuildContext context, ColorNotifires notifiers) {
    return Positioned(
      top: 0,
      bottom: 70,
      left: 0,
      right: 0,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomImagesForDetails(
              imagesList: [
                if (widget.itemImage != null) widget.itemImage!,
                ...?widget.itemInfo?.galleryImageUrls,
              ],
            ),
            const SizedBox(height: 12),
            buildItemHeader(context, notifiers, widget),
            const SizedBox(height: 12),
            buildAboutAndFeatures(context, notifiers, widget),
            if (widget.itemInfo?.galleryImageUrls?.isNotEmpty == true)
              buildGallery(context, notifiers, widget),
            const SizedBox(height: 12),
            widget.itemInfo?.hostId.toString() ==
                    loginModel?.data?.id.toString()
                ? SizedBox()
                : const SizedBox(height: 6),
            widget.itemInfo?.hostId == loginModel?.data?.id.toString()
                ? SizedBox()
                : UserProfileCard(
                    hostId: widget.itemInfo?.hostId ?? "",
                    profileUrl: widget.itemInfo?.hostProfileImage ?? '',
                    name:
                        "${widget.itemInfo?.hostFirstName ?? ''} ${widget.itemInfo?.hostLastName ?? ''}",
                    role: "Owner".translate(context),
                    isVerified: true,
                    clickPhone: () => launchUrl(
                        Uri.parse('tel:${widget.itemInfo!.hostPhone}')),
                  ),
            const SizedBox(height: 12),
            buildLocation(context, notifiers, widget),
            if (widget.itemInfo?.reviewData?.isNotEmpty == true)
              buildReviews(context, notifiers, widget),
            relatedItems.isEmpty
                ? SizedBox()
                : buildRelatedItems(context, notifiers),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget buildTopBar(BuildContext context, ColorNotifires notifiers) {
    return Positioned(
      top: 8,
      left: 12,
      right: 12,
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Glass action keeps navigation visible over every hero image.
            ClipOval(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color:
                        notifiers.getPureBlackWhiteColor.withValues(alpha: .18),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: whiteColor.withValues(alpha: .30),
                      width: .7,
                    ),
                  ),
                  child: BackIconButton(
                    onTap: goBack,
                    iconColor: getColorBasedOnActiveModuleId(),
                  ),
                ),
              ),
            ),
            if (widget.isWishlist != null)
              BlocBuilder<AddToWishlistCubit, AddToWishlistState>(
                builder: (context, state) {
                  if (state is AddWishListSuccess &&
                      state.itemId.toString() == widget.id.toString()) {
                    _showWishlist = -1;
                    _isWishlist = true;
                  } else if (state is RemoveToListSuccess &&
                      state.itemId.toString() == widget.id.toString()) {
                    _showWishlist = -1;
                    _isWishlist = false;
                  } else if (state is AddToWishlistFailureState) {
                    _showWishlist = -1;
                    showErrorToastMessage(state.error);
                  }
                  return buildWishlistButton(context);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget buildWishlistButton(BuildContext context) {
    final notifiers = Provider.of<ColorNotifires>(context);
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          height: 40,
          width: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: notifiers.getBaseColor,
            shape: BoxShape.circle,
            border: Border.all(
              color: whiteColor.withValues(alpha: .30),
              width: .7,
            ),
          ),
          child:
              BlocBuilder<UserTokenCubit, dynamic>(builder: (contexe, statr) {
            return _showWishlist == 0
                ? SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: getColorBasedOnActiveModuleId(),
                    ),
                  )
                : InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () async {
                      if ((context.read<UserTokenCubit>().state.value ?? "")
                          .isEmpty) {
                        LoginRequiredDialog.show(
                          context,
                          onLogin: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LoginScreen(
                                  fromInside: true,
                                ),
                              ),
                            );
                          },
                        );

                        return;
                      }
                      setState(() => _showWishlist = 0);
                      if (_isWishlist) {
                        context
                            .read<AddToWishlistCubit>()
                            .removeToWishList(itemId: "${widget.id}");
                      } else {
                        context
                            .read<AddToWishlistCubit>()
                            .addToWishList(itemId: "${widget.id}");
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(9),
                      child: SvgPicture.asset(
                        _isWishlist
                            ? 'assets/images/redHeart.svg'
                            : 'assets/images/whitHeart.svg',
                        colorFilter: ColorFilter.mode(
                          _isWishlist
                              ? getColorBasedOnActiveModuleId()
                              : whiteColor,
                          BlendMode.srcIn,
                        ),
                        height: 18,
                      ),
                    ),
                  );
          }),
        ),
      ),
    );
  }

  Widget buildRelatedItems(BuildContext context, ColorNotifires notifiers) {
    return BlocBuilder<RelatedItemCubit, RelatedItemState>(
        builder: (context, state) {
      if (state is RelatedItemLoading) {
        return LinearProgressIndicator(color: getColorBasedOnActiveModuleId());
      }
      if (state is RelatedItemSuccess) {
        relatedItems = state.relatedItems;
        context.read<RelatedItemCubit>().clear();
      }
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Similar Items".translate(context),
                  style: plusJakartaSemiBold(context).copyWith(
                    fontSize: 15,
                    color: getColorBasedOnActiveModuleId(),
                  ),
                ),
                if (relatedItems.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      context.read<SearchVariablesCubit>().clearAll();
                      goTo(AfterSearch(itemList: relatedItems));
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
          ),
          itemHorizontalMostView(relatedItems, (fn) => setState(fn), notifires),
        ],
      );
    });
  }
}
