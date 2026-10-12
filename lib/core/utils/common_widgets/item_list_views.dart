import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import '../theme/project_colors.dart';
import '../theme/theme_style.dart';
import '../translate.dart';
import '../../extensions/workspace.dart';
import '../../../domain/entities/home_items_model.dart';
import '../../../presentation/cubits/user/wishlist/add_to_wishlist_cubit.dart';
import '../../../presentation/widgets/user/user_miscellaneous_project_elements.dart';
import 'common_helpers.dart';
import 'item_navigation.dart';
import 'network_image_widgets.dart';

bool isSelected = false;

int wishListLoading = -1;
Widget itemHorizontalView(List<dynamic>? list, StateSetter setState, notifir) {
  if (list == null || list.isEmpty) {
    return SizedBox(
      height: 200,
      child: Container(
        decoration: BoxDecoration(
          color: notifires.getbgcolor,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder(
                duration: const Duration(milliseconds: 800),
                tween: Tween<double>(begin: 0, end: 1),
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: getColorBasedOnActiveModuleId()
                            .withValues(alpha: .12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.shopping_bag_outlined,
                        size: 56,
                        color: getColorBasedOnActiveModuleId(),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              Text(
                "No data found".translate(navigatorKey.currentContext!),
                style: TextStyle(
                  color: notifires.getwhiteblackColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  return SizedBox(
    height: 290,
    child: ListView.separated(
      itemCount: (list.length) > 5 ? 5 : (list.length),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      scrollDirection: Axis.horizontal,
      separatorBuilder: (context, index) => const SizedBox(width: 14),
      itemBuilder: (context, index) {
        String? serviceType = "";
        ItemInfo? itemInfo;
        if (list.length > index) {
          String? city = list[index]!.city;
          String? cityy = list[index]!.city;
          String? metaData = list[index]!.itemInfo;
          if (metaData != null) {
            Map<String, dynamic> itemInfos = jsonDecode(metaData);
            itemInfo = ItemInfo.fromJson(itemInfos);
            serviceType = itemInfos["service_type"];
          }
          if (city != null) {
            city = cityy;
          }

          double rating =
              double.tryParse(list[index].itemRating?.toString() ?? "0") ?? 0.0;
          double? distance =
              double.tryParse(list[index].distance?.toString() ?? "0");

          return GestureDetector(
            onTap: () {
              commonRouteForItemsDetails(
                  context,
                  list[index].id,
                  itemInfo,
                  list[index].name,
                  list[index].itemRating,
                  list[index].address,
                  list[index].city,
                  list[index].stateRegion,
                  list[index].latitude,
                  list[index].longitude,
                  list[index].isInWishlist,
                  list[index].price,
                  list[index].image,
                  list[index].distance);
            },
            child: Container(
              width: 190,
              decoration: BoxDecoration(
                color: notifires.getboxcolor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image Section with Badges
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                        child: Container(
                          height: 140,
                          width: double.infinity,
                          color: whiteColor,
                          child: myNetworkImageFitWidth(
                              list[index]!.image, BoxFit.contain),
                        ),
                      ),
                      // Gradient Overlay
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                          ),
                        ),
                      ),
                      // "New" Badge (if present)
                      // Assuming you have a flag; adjust if needed
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: honeyGold,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SvgPicture.asset("assets/images/new_svg_icon.svg",
                                  height: 12, width: 12),
                              const SizedBox(width: 4),
                              Text(
                                "New",
                                style: plusJakartaMedium(context)
                                    .copyWith(fontSize: 10, color: blackColor),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Service Type Badge (bottom right)
                      if (serviceType != null &&
                          serviceType != "booking" &&
                          serviceType.isNotEmpty)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(12),
                                bottomRight: Radius.circular(12),
                              ),
                              color: getColorBasedOnActiveModuleId(),
                            ),
                            child: Text(
                              serviceType,
                              style: regular2(context)
                                  .copyWith(color: Colors.white, fontSize: 10),
                            ),
                          ),
                        ),
                      // Wishlist Button
                      Positioned(
                        top: 12,
                        right: 12,
                        child:
                            BlocBuilder<AddToWishlistCubit, AddToWishlistState>(
                          builder: (context, state) {
                            if (state is AddToWishlistLoadingState &&
                                wishListLoading == index) {
                              return Container(
                                height: 36,
                                width: 36,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.red),
                                    ),
                                  ),
                                ),
                              );
                            } else if (state is AddWishListSuccess) {
                              if (state.itemId.toString() ==
                                  list[index].id.toString()) {
                                list[index].wishlistSetter = true;
                              }
                              context.read<AddToWishlistCubit>().clear();
                            } else if (state is RemoveToListSuccess) {
                              if (state.itemId.toString() ==
                                  list[index].id.toString()) {
                                list[index].wishlistSetter = false;
                              }
                              context.read<AddToWishlistCubit>().clear();
                            } else if (state is AddToWishlistFailureState) {
                              showErrorToastMessage(state.error);
                              context.read<AddToWishlistCubit>().clear();
                            }
                            return GestureDetector(
                              onTap: () {
                                if (token.isEmpty) {
                                  showErrorToastMessage(
                                      "You are not Login Yet Please Login ");
                                  return;
                                }
                                if (list[index].isInWishlist == false) {
                                  wishListLoading = index;
                                  context
                                      .read<AddToWishlistCubit>()
                                      .addToWishList(
                                          itemId: "${list[index].id}");
                                } else {
                                  context
                                      .read<AddToWishlistCubit>()
                                      .removeToWishList(
                                          itemId: "${list[index].id}");
                                  wishListLoading = index;
                                }
                              },
                              child: Container(
                                height: 36,
                                width: 36,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.15),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 200),
                                    child: Icon(
                                      list[index].isInWishlist == false ||
                                              list[index].isInWishlist == null
                                          ? Icons.favorite_border_rounded
                                          : Icons.favorite_rounded,
                                      key: ValueKey(list[index].isInWishlist),
                                      color: Colors.red.shade500,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  Divider(
                    color: grey3,
                  ),
                  // Content Section
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          list[index]?.name != null
                              ? (list[index]!.name!.length > 28
                                  ? list[index]!.name!.substring(0, 27) + '...'
                                  : list[index]!.name!)
                              : "N/A",
                          style: plusJakartaSemiBold(context).copyWith(
                            fontSize: 14,
                            color: notifires.getPureBlackWhiteColor,
                            height: 1.3,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        // Rating
                        if (rating > 0) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: getColorBasedOnActiveModuleId()
                                  .withValues(alpha: .1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: List.generate(5, (starIndex) {
                                    if (rating >= starIndex + 1) {
                                      return const Icon(Icons.star_rounded,
                                          color: Color(0xFFFFA500), size: 12);
                                    } else if (rating > starIndex &&
                                        rating < starIndex + 1) {
                                      return const Icon(Icons.star_half_rounded,
                                          color: Color(0xFFFFA500), size: 12);
                                    } else {
                                      return const Icon(Icons.star_outline,
                                          color: Colors.grey, size: 12);
                                    }
                                  }),
                                ),
                                const SizedBox(width: 6),
                                if (itemInfo?.totalReviews != null &&
                                    int.tryParse(itemInfo!.totalReviews
                                            .toString()) !=
                                        null &&
                                    int.parse(
                                            itemInfo.totalReviews.toString()) >
                                        0)
                                  Text(
                                    "(${itemInfo.totalReviews})",
                                    style: regular2(context).copyWith(
                                      fontSize: 10,
                                      color: notifires.getGrey4whiteColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  )
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        // Location
                        Row(
                          children: [
                            SvgPicture.asset(
                                "assets/images/green_location_icon.svg",
                                height: 12,
                                width: 12),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                "${list[index]!.address ?? ""},$cityy"
                                    .translate(context),
                                style: regular2(context).copyWith(
                                  fontSize: 11,
                                  color: notifires.getGrey4whiteColor,
                                  height: 1.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Price and Distance
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Price Section
                            Expanded(
                              child: RichText(
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text:
                                          "$currency ${list[index]!.price ?? ""} ",
                                      style:
                                          plusJakartaSemiBold(context).copyWith(
                                        fontSize: 14,
                                        color: getColorBasedOnActiveModuleId(),
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    if (serviceType == "booking")
                                      TextSpan(
                                        text: nightCommon,
                                        style: regular2(context).copyWith(
                                          fontSize: 11,
                                          color: notifires.getGrey3whiteColor,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            // Distance Chip
                            if (distance != null && distance > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: getColorBasedOnActiveModuleId()
                                      .withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.navigation_rounded,
                                      size: 10,
                                      color: getColorBasedOnActiveModuleId(),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      "${distance.toStringAsFixed(1)} km",
                                      style: regular2(context).copyWith(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: getColorBasedOnActiveModuleId(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        } else {
          return Container();
        }
      },
    ),
  );
}

int wishListLoadingHorizontal = -1;

Widget itemVerticalView(
    list, shrink, fromWishList, StateSetter setState, openDetailInButtMSheet) {
  return GridView.builder(
    shrinkWrap: shrink,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisExtent: 270, // increased for better spacing
      mainAxisSpacing: 12,
    ),
    physics: shrink == false
        ? const BouncingScrollPhysics()
        : const NeverScrollableScrollPhysics(),
    itemCount: shrink == true
        ? (list != null && list!.length > 4 ? 4 : (list?.length ?? 0))
        : (list?.length ?? 0),
    itemBuilder: (context, index) {
      String? serviceType = "";
      ItemInfo? itemInfo;

      if (list != null && list.length > index && list[index] != null) {
        String? jsonSliders = list[index]!.itemInfo;
        if (jsonSliders != null) {
          Map<String, dynamic> itemInfos = jsonDecode(jsonSliders);
          itemInfo = ItemInfo.fromJson(itemInfos);
          serviceType = itemInfos["service_type"];
        }

        double rating =
            double.tryParse(list[index].itemRating?.toString() ?? "0") ?? 0.0;
        double? distance =
            double.tryParse(list[index].distance?.toString() ?? "0");

        return InkWell(
          onTap: () {
            commonRouteForItemsDetails(
                context,
                list[index].id ?? "",
                itemInfo,
                list[index].name ?? "",
                list[index].itemRating ?? "",
                list[index].address ?? "",
                list[index].city ?? "",
                list[index].stateRegion ?? "",
                list[index].latitude ?? "",
                list[index].longitude ?? "",
                list[index].isInWishlist ?? "",
                list[index].price ?? "",
                list[index].image ?? "",
                list[index].distance ?? "");
          },
          child: Container(
            decoration: BoxDecoration(
              color: notifires.getboxcolor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Section with Badges
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                      child: Container(
                        height: 140,
                        width: double.infinity,
                        color: whiteColor,
                        child: myNetworkImageFitWidth(
                          list.elementAt(index).image,
                          BoxFit.contain,
                        ),
                      ),
                    ),
                    // Gradient Overlay
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        
                        ),
                      ),
                    ),
                    // Service Type Badge (top-left)
                    if (serviceType != null &&
                        serviceType != "booking" &&
                        serviceType.isNotEmpty)
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: getColorBasedOnActiveModuleId(),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            serviceType,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    // Distance Badge (bottom-right)
                    if (distance != null && distance > 0)
                      Positioned(
                        bottom: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: getColorBasedOnActiveModuleId(),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.navigation_rounded,
                                size: 10,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "${distance.toStringAsFixed(1)} km",
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    // Wishlist Button
                    Positioned(
                      top: 10,
                      right: 10,
                      child:
                          BlocBuilder<AddToWishlistCubit, AddToWishlistState>(
                        builder: (context, state) {
                          if (state is AddToWishlistLoadingState &&
                              wishListLoading == index) {
                            return Container(
                              height: 32,
                              width: 32,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.red),
                                  ),
                                ),
                              ),
                            );
                          } else if (state is AddWishListSuccess) {
                            if (state.itemId.toString() ==
                                list[index].id.toString()) {
                              list![index].wishlistSetter = true;
                            }
                          } else if (state is RemoveToListSuccess) {
                            if (state.itemId.toString() ==
                                list[index].id.toString()) {
                              list![index].wishlistSetter = false;
                            }
                          } else if (state is AddToWishlistFailureState) {
                            showErrorToastMessage(state.error);
                          }
                          return GestureDetector(
                            onTap: () {
                              if (token.isEmpty) {
                                showErrorToastMessage(
                                    "You are not Login Yet Please Login ");
                                return;
                              }
                              if (list[index].isInWishlist == false) {
                                wishListLoading = index;
                                context
                                    .read<AddToWishlistCubit>()
                                    .addToWishList(itemId: "${list[index].id}");
                              } else {
                                context
                                    .read<AddToWishlistCubit>()
                                    .removeToWishList(
                                        itemId: "${list[index].id}");
                                wishListLoading = index;
                              }
                            },
                            child: Container(
                              height: 32,
                              width: 32,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.15),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  child: Icon(
                                    list[index].isInWishlist == false ||
                                            list[index].isInWishlist == null
                                        ? Icons.favorite_border_rounded
                                        : Icons.favorite_rounded,
                                    key: ValueKey(list[index].isInWishlist),
                                    color: Colors.red.shade500,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                // Content Section
                Divider(
                  color: grey3,
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        list.elementAt(index)!.name!.length > 21
                            ? list.elementAt(index)!.name!.substring(0, 20) +
                                '...'
                            : list.elementAt(index)!.name!,
                        style: plusJakartaSemiBold(context).copyWith(
                          fontSize: 13,
                          color: notifires.getPureBlackWhiteColor,
                          height: 1.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      // Rating
                      if (rating > 0) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: getColorBasedOnActiveModuleId()
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: List.generate(5, (starIndex) {
                                  if (rating >= starIndex + 1) {
                                    return const Icon(Icons.star_rounded,
                                        color: Color(0xFFFFA500), size: 10);
                                  } else if (rating > starIndex &&
                                      rating < starIndex + 1) {
                                    return const Icon(Icons.star_half_rounded,
                                        color: Color(0xFFFFA500), size: 10);
                                  } else {
                                    return const Icon(Icons.star_outline,
                                        color: Colors.grey, size: 10);
                                  }
                                }),
                              ),
                              const SizedBox(width: 4),
                              if (itemInfo?.totalReviews != null &&
                                  int.tryParse(
                                          itemInfo!.totalReviews.toString()) !=
                                      null &&
                                  int.parse(itemInfo.totalReviews.toString()) >
                                      0)
                                Text(
                                  "(${itemInfo.totalReviews})",
                                  style: regular2(context).copyWith(
                                    fontSize: 9,
                                    color: notifires.getGrey4whiteColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                )
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      // Location
                      Row(
                        children: [
                          SvgPicture.asset(
                              "assets/images/green_location_icon.svg",
                              height: 12,
                              width: 12),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              "${list.elementAt(index)!.address ?? ""}",
                              style: regular2(context).copyWith(
                                fontSize: 10,
                                color: notifires.getGrey3whiteColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Price
                      Row(
                        children: [
                          Text(
                            "$currency ${list.elementAt(index)!.price}",
                            style: plusJakartaBold(context).copyWith(
                              fontSize: 14,
                              color: getColorBasedOnActiveModuleId(),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            nightCommon,
                            style: regular(context).copyWith(
                              fontSize: 10,
                              color: notifires.getGrey3whiteColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        return Container();
      }
    },
  );
}

Widget itemRowView(list, shrink, StateSetter setState) {
  return ListView.builder(
    shrinkWrap: shrink,
    physics: shrink == false
        ? const BouncingScrollPhysics()
        : const NeverScrollableScrollPhysics(),
    itemCount: shrink == true
        ? (list != null && list.length > 4 ? 4 : (list?.length ?? 0))
        : (list?.length ?? 0),
    itemBuilder: (context, index) {
      if (list == null || list[index] == null) return const SizedBox();

      ItemInfo? itemInfo;
      String? serviceType = "";
      String? jsonSliders = list[index]!.itemInfo;
      if (jsonSliders != null) {
        Map<String, dynamic> itemInfos = jsonDecode(jsonSliders);
        itemInfo = ItemInfo.fromJson(itemInfos);
        serviceType = itemInfos["service_type"];
      }

      double rating =
          double.tryParse(list[index].itemRating?.toString() ?? "0") ?? 0.0;
      double? distance =
          double.tryParse(list[index].distance?.toString() ?? "0");

      return InkWell(
        onTap: () {
          commonRouteForItemsDetails(
            context,
            list[index].id ?? "",
            itemInfo,
            list[index].name ?? "",
            list[index].itemRating ?? "",
            list[index].address ?? "",
            list[index].city ?? "",
            list[index].stateRegion ?? "",
            list[index].latitude ?? "",
            list[index].longitude ?? "",
            list[index].isInWishlist ?? "",
            list[index].price ?? "",
            list[index].image ?? "",
            list[index].distance ?? "",
          );
        },
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: notifires.getboxcolor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image with badges
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  color: notifires.getboxcolor,
                  width: 110,
                  height: 110,
                  child: Stack(
                    children: [
                      SizedBox(
                        width: 110,
                        height: 110,
                        child: myNetworkImageFitWidth(
                          list[index].image,
                          BoxFit.contain,
                        ),
                      ),
                      // Service Type Badge
                      if (serviceType != null &&
                          serviceType.isNotEmpty &&
                          serviceType != "booking")
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: getColorBasedOnActiveModuleId(),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              serviceType,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      // Distance Badge
                      if (distance != null && distance > 0)
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: getColorBasedOnActiveModuleId(),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.navigation_rounded,
                                  size: 10,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  "${distance.toStringAsFixed(1)} km",
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.white,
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
              const SizedBox(width: 16),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Title row with wishlist
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            list[index].name ?? "",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: plusJakartaSemiBold(context).copyWith(
                              fontSize: 15,
                              color: notifires.getPureBlackWhiteColor,
                            ),
                          ),
                        ),
                        BlocBuilder<AddToWishlistCubit, AddToWishlistState>(
                          builder: (context, state) {
                            if (state is AddToWishlistLoadingState &&
                                wishListLoading == index) {
                              return const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.red,
                                  strokeWidth: 2,
                                ),
                              );
                            } else if (state is AddWishListSuccess) {
                              if (state.itemId.toString() ==
                                  list[index].id.toString()) {
                                list[index].wishlistSetter = true;
                              }
                            } else if (state is RemoveToListSuccess) {
                              if (state.itemId.toString() ==
                                  list[index].id.toString()) {
                                list[index].wishlistSetter = false;
                              }
                            } else if (state is AddToWishlistFailureState) {
                              showErrorToastMessage(state.error);
                            }
                            return GestureDetector(
                              onTap: () {
                                if (token.isEmpty) {
                                  showErrorToastMessage(
                                      "You are not Login Yet Please Login ");
                                  return;
                                }
                                if (list[index].isInWishlist == false) {
                                  wishListLoading = index;
                                  context
                                      .read<AddToWishlistCubit>()
                                      .addToWishList(
                                          itemId: "${list[index].id}");
                                } else {
                                  context
                                      .read<AddToWishlistCubit>()
                                      .removeToWishList(
                                          itemId: "${list[index].id}");
                                  wishListLoading = index;
                                }
                              },
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                child: Icon(
                                  list[index].isInWishlist == true
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  key: ValueKey(list[index].isInWishlist),
                                  color: Colors.red.shade500,
                                  size: 20,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Rating
                    if (rating > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: getColorBasedOnActiveModuleId()
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: List.generate(5, (starIndex) {
                                if (rating >= starIndex + 1) {
                                  return const Icon(Icons.star_rounded,
                                      color: Color(0xFFFFA500), size: 12);
                                } else if (rating > starIndex &&
                                    rating < starIndex + 1) {
                                  return const Icon(Icons.star_half_rounded,
                                      color: Color(0xFFFFA500), size: 12);
                                } else {
                                  return const Icon(Icons.star_outline,
                                      color: Colors.grey, size: 12);
                                }
                              }),
                            ),
                            const SizedBox(width: 6),
                            if (itemInfo?.totalReviews != null &&
                                int.tryParse(
                                        itemInfo!.totalReviews.toString()) !=
                                    null &&
                                int.parse(itemInfo.totalReviews.toString()) > 0)
                              Text(
                                "(${itemInfo.totalReviews})",
                                style: regular2(context).copyWith(
                                  fontSize: 10,
                                  color: notifires.getGrey4whiteColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              )
                          ],
                        ),
                      ),
                    const SizedBox(height: 8),
                    // Location
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined,
                            size: 14, color: getColorBasedOnActiveModuleId()),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            list[index].address ?? "",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: regular2(context).copyWith(
                              fontSize: 12,
                              color: notifires.getGrey4whiteColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Price
                    Row(
                      children: [
                        Text(
                          "$currency ${list[index].price}",
                          style: plusJakartaBold(context).copyWith(
                            fontSize: 16,
                            color: getColorBasedOnActiveModuleId(),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (serviceType == "booking")
                          Text(
                            " $nightCommon",
                            style: regular(context).copyWith(
                              fontSize: 12,
                              color: notifires.getGrey4whiteColor,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget itemHorizontalMostView(
    List<dynamic>? list, StateSetter setState, notifir) {
  if (list == null || list.isEmpty) {
    return SizedBox(
      height: 250,
      child: Container(
        decoration: BoxDecoration(
          color: notifires.getbgcolor,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Animated illustration
              TweenAnimationBuilder(
                duration: const Duration(milliseconds: 800),
                tween: Tween<double>(begin: 0, end: 1),
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: getColorBasedOnActiveModuleId()
                            .withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.shopping_bag_outlined,
                        size: 56,
                        color: getColorBasedOnActiveModuleId(),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              Text(
                "No data found".translate(navigatorKey.currentContext!),
                style: TextStyle(
                  color: notifires.getwhiteblackColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  return SizedBox(
    height: 280,
    child: ListView.separated(
      itemCount: (list.length) > 5 ? 5 : (list.length),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      scrollDirection: Axis.horizontal,
      separatorBuilder: (context, index) => const SizedBox(width: 14),
      itemBuilder: (context, index) {
        ItemInfo? itemInfo;
        if (list.length > index) {
          String? city = list[index]!.city;
          String? cityy = list[index]!.city;
          String? metaData = list[index]!.itemInfo;
          if (metaData != null) {
            Map<String, dynamic> itemInfos = jsonDecode(metaData);
            itemInfo = ItemInfo.fromJson(itemInfos);
          }
          if (city != null) {
            city = cityy;
          }

          double rating =
              double.tryParse(list[index].itemRating?.toString() ?? "0") ?? 0.0;
          double? distance =
              double.tryParse(list[index].distance?.toString() ?? "0");

          return GestureDetector(
            onTap: () {
              commonRouteForItemsDetails(
                  context,
                  list[index].id,
                  itemInfo,
                  list[index].name,
                  list[index].itemRating,
                  list[index].address,
                  list[index].city,
                  list[index].stateRegion,
                  list[index].latitude,
                  list[index].longitude,
                  list[index].isInWishlist,
                  list[index].price,
                  list[index].image,
                  list[index].distance);
            },
            child: Container(
              width: 190,
              decoration: BoxDecoration(
                color: notifires.getboxcolor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image container with modern styling
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                        child: Container(
                          height: 140,
                          width: double.infinity,
                          color: whiteColor,
                          child: myNetworkImageFitWidth(
                            list[index]!.image,
                            BoxFit.contain,
                          ),
                        ),
                      ),
                      // Modern gradient overlay
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                          ),
                        ),
                      ),
                      // Wishlist button with modern design
                      Positioned(
                        top: 12,
                        right: 12,
                        child:
                            BlocBuilder<AddToWishlistCubit, AddToWishlistState>(
                          builder: (context, state) {
                            if (state is AddToWishlistLoadingState &&
                                wishListLoading == index) {
                              return Container(
                                height: 36,
                                width: 36,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.red),
                                    ),
                                  ),
                                ),
                              );
                            } else if (state is AddWishListSuccess) {
                              if (state.itemId.toString() ==
                                  list[index].id.toString()) {
                                list[index].wishlistSetter = true;
                              }
                            } else if (state is RemoveToListSuccess) {
                              if (state.itemId.toString() ==
                                  list[index].id.toString()) {
                                list[index].wishlistSetter = false;
                              }
                            } else if (state is AddToWishlistFailureState) {
                              showErrorToastMessage(state.error);
                            }
                            return GestureDetector(
                              onTap: () {
                                if (token.isEmpty) {
                                  showErrorToastMessage(
                                      "Please login to save items");
                                  return;
                                }
                                if (list[index].isInWishlist == false) {
                                  wishListLoading = index;
                                  context
                                      .read<AddToWishlistCubit>()
                                      .addToWishList(
                                          itemId: "${list[index].id}");
                                } else {
                                  context
                                      .read<AddToWishlistCubit>()
                                      .removeToWishList(
                                          itemId: "${list[index].id}");
                                  wishListLoading = index;
                                }
                              },
                              child: Container(
                                height: 36,
                                width: 36,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.15),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 200),
                                    child: Icon(
                                      list[index].isInWishlist == false ||
                                              list[index].isInWishlist == null
                                          ? Icons.favorite_border_rounded
                                          : Icons.favorite_rounded,
                                      key: ValueKey(list[index].isInWishlist),
                                      color: Colors.red.shade500,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  Divider(
                    color: grey3,
                  ),
                  // Content section with improved spacing
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title with modern font
                        Text(
                          list[index]?.name != null
                              ? (list[index]!.name!.length > 28
                                  ? list[index]!.name!.substring(0, 27) + '...'
                                  : list[index]!.name!)
                              : "N/A",
                          style: plusJakartaSemiBold(context).copyWith(
                            fontSize: 14,
                            color: notifires.getPureBlackWhiteColor,
                            height: 1.3,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        // Rating with modern design
                        if (rating > 0) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: getColorBasedOnActiveModuleId()
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: List.generate(5, (starIndex) {
                                    if (rating >= starIndex + 1) {
                                      return const Icon(Icons.star_rounded,
                                          color: Color(0xFFFFA500), size: 12);
                                    } else if (rating > starIndex &&
                                        rating < starIndex + 1) {
                                      return const Icon(Icons.star_half_rounded,
                                          color: Color(0xFFFFA500), size: 12);
                                    } else {
                                      return const Icon(Icons.star_outline,
                                          color: Colors.grey, size: 12);
                                    }
                                  }),
                                ),
                                const SizedBox(width: 6),
                                if (itemInfo?.totalReviews != null &&
                                    int.tryParse(itemInfo!.totalReviews
                                            .toString()) !=
                                        null &&
                                    int.parse(
                                            itemInfo.totalReviews.toString()) >
                                        0)
                                  Text(
                                    "(${itemInfo.totalReviews})",
                                    style: regular2(context).copyWith(
                                      fontSize: 10,
                                      color: notifires.getGrey4whiteColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  )
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 12,
                              color: getColorBasedOnActiveModuleId()
                                  .withValues(alpha: 0.8),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                "${list[index]!.address ?? "Location"}",
                                style: regular2(context).copyWith(
                                  fontSize: 11,
                                  color: notifires.getGrey3whiteColor,
                                  height: 1.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Price and distance row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Price section
                            Expanded(
                              child: RichText(
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text:
                                          "$currency ${list[index]!.price ?? "0"} ",
                                      style:
                                          plusJakartaSemiBold(context).copyWith(
                                        fontSize: 13,
                                        color: getColorBasedOnActiveModuleId(),
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    TextSpan(
                                      text: nightCommon,
                                      style: regular2(context).copyWith(
                                        fontSize: 11,
                                        color: notifires.getGrey3whiteColor,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Distance chip with icon
                            if (distance != null && distance > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: getColorBasedOnActiveModuleId()
                                      .withValues(alpha: .08),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.navigation_rounded,
                                      size: 10,
                                      color: getColorBasedOnActiveModuleId(),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      "${distance.toStringAsFixed(1)} km",
                                      style: regular2(context).copyWith(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: getColorBasedOnActiveModuleId(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        } else {
          return Container();
        }
      },
    ),
  );
}
