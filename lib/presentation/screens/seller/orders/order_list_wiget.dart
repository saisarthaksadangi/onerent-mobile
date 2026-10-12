// ignore_for_file: unnecessary_lambdas

import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/seller/orders/signature_cubit.dart';
import 'package:unibooker_classify/presentation/screens/user/Item_detail/item_detail_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/extensions/workspace.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../../domain/entities/booking_model.dart';
import '../../../../domain/entities/cancellation_reason_model.dart';
import '../../../../domain/entities/home_items_model.dart';
import '../../../cubits/seller/orders/orders_cubit.dart';
import '../../../widgets/user/custom_bottom_sheet.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../user/chats/conversation_screen.dart';
import '../common_widget_host.dart';
import '../host_ereciept.dart';
import 'digital_signature_screen.dart';
import '../../../cubits/user/home/general_cubit.dart';

Widget myBookingHostList(
  List<Bookings> list,
  String btnText,
  StateSetter setState,
  bool fromPropBooking,
  String listType,
  Function(int) onItemCancelled,
) {
  CancellationReasonModel? model;

  void cancelBooking(BuildContext context, int index, bool back) {
    showModalBottomSheet(
      showDragHandle: true,
      backgroundColor: notifires.getbgcolor,
      enableDrag: true,
      context: context,
      builder: (context) {
        return BlocBuilder<MyOrderCubit, MyOrdersState>(
          builder: (context, state) {
            if (state is ReasonLoading) {
              return Center(
                child: CircularProgressIndicator(
                  color: getColorBasedOnActiveModuleId(),
                ),
              );
            }
            if (state is CancelReasonSuccess) {
              model = state.cancellationReasonModel;
            }
            if (model == null) {
              return const Center(child: SizedBox());
            }
            return CustomBottomSheet(model: model!);
          },
        );
      },
    ).then((value) async {
      if (value != null) {
        showDialog<void>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: notifires.getbgcolor,
              content: SingleChildScrollView(
                child: ListBody(
                  children: <Widget>[
                    SizedBox(
                      height: 100,
                      child: Image.asset("assets/images/alert.png"),
                    ),
                    const SizedBox(height: 20),
                    Icon(
                      Icons.error,
                      size: 32,
                      color: getColorBasedOnActiveModuleId(),
                    ),
                    const SizedBox(height: 10),
                    list[index].status == "Confirmed" && listType == 'UpComing'
                        ? Text(
                            'Your booking is confirmed. Do you still want to cancel it?'
                                .translate(context),
                            textAlign: TextAlign.center,
                            style: regular2(context),
                          )
                        : Text(
                            'Do you want to cancel this booking?'
                                .translate(context),
                            textAlign: TextAlign.center,
                            style: regular2(context),
                          ),
                  ],
                ),
              ),
              actions: <Widget>[
                Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Container(
                              margin: const EdgeInsets.only(left: 8, right: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: notifires.getBaseColor,
                                border:
                                    Border.all(color: notifires.getBoxColor),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Text(
                                  "No".translate(context),
                                  style: heading3Grey1(context),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              context.read<MyOrderCubit>().cancelOrder(
                                    bookingId: "${list[index].id}",
                                    cancellationReason: "$value",
                                  );
                            },
                            child: Container(
                              margin: const EdgeInsets.only(left: 8, right: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: getColorBasedOnActiveModuleId(),
                                border: Border.all(
                                    color: getColorBasedOnActiveModuleId()),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Text(
                                  "Yes".translate(context),
                                  style: heading3(context)
                                      .copyWith(color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ],
            );
          },
        );
      }
    });
  }

  Future<void> innerMethod(BuildContext context, int index) async {
    if (btnText == "Add Review".translate(context)) {
      if (list[index].reviewStatus != null && list[index].reviewStatus != "0") {
        await showModalBottomSheet(
          isDismissible: true,
          showDragHandle: true,
          enableDrag: true,
          backgroundColor: notifires.getbgcolor,
          context: context,
          builder: (context) => bottomSheetHostReviewed(
            list[index].reviewRating,
            list[index].review,
            context,
          ),
        );
      } else {
        textEditingControllerReview.text = "";
        await showModalBottomSheet(
          isScrollControlled: true,
          enableDrag: true,
          context: context,
          builder: (context) => BottomSheetHostReview(
            id: list[index].id.toString(),
            fromPropBooking: fromPropBooking,
            bookings: list[index],
          ),
        );
      }
    } else {
      context.read<MyOrderCubit>().getCancelReason();
      cancelBooking(context, index, true);
    }
  }

  Color getStatusColor(String? status) {
    switch (status) {
      case "Confirmed":
        return gradientColor;
      case "Pending":
        return yelloColor;
      case "Completed":
        return blueColor;
      case "Live":
        return greenback;
      default:
        return redColor;
    }
  }

  Widget buildOverlayAction({
    required VoidCallback onTap,
    required IconData icon,
    required BuildContext context,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 38,
        width: 38,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: getColorBasedOnActiveModuleId().withValues(alpha: 0.18),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: getColorBasedOnActiveModuleId(),
          size: 18,
        ),
      ),
    );
  }

  Widget buildInfoTile({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
    Widget? trailing,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 14,
          color: getColorBasedOnActiveModuleId(),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: plusJakartaBold(context).copyWith(
              fontSize: 11,
              height: 1.1,
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing,
        ],
      ],
    );
  }

  Widget buildActionButton({
    required BuildContext context,
    required String text,
    required VoidCallback onTap,
    required Color backgroundColor,
    Color? foregroundColor,
    Color? borderColor,
  }) {
    final resolvedForeground = foregroundColor ?? whiteColor;
    final resolvedBorder = borderColor ?? backgroundColor;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: resolvedBorder),
        ),
        child: Text(
          text,
          style: plusJakartaBold(context).copyWith(
            color: resolvedForeground,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  return BlocListener<MyOrderCubit, MyOrdersState>(
    listener: (context, state) {
      if (state is AcceptOrderLoading ||
          state is ReviewSubmitLoading ||
          state is CancelOrderLoading ||
          state is OrderDeliverdLoading) {
        Widgets.showLoader(context);
      } else if (state is AcceptSuccess) {
        Widgets.hideLoder(context);
        showToastMessage(state.status);
        final index =
            list.indexWhere((b) => b.id.toString() == state.bookingId);
        if (index != -1) {
          list[index].statusSetter = "Confirmed";
          Navigator.pop(context);
          setState(() {});
        }
        context.read<MyOrderCubit>().updateBookingStatusIfExists(
              bookingId: list[index].id.toString(),
              hostId: list[index].userid.toString(),
              userId: userId.toString(),
              newStatus: "Confirmed",
            );
      } else if (state is OrderFailed) {
        Widgets.hideLoder(context);
        showErrorToastMessage(state.error);
      } else if (state is IsDeliverSuccess) {
        Widgets.hideLoder(context);
        final index =
            list.indexWhere((b) => b.id.toString() == state.bookingId);
        if (index != -1) {
          list[index].isItemDeliveredSetter = state.msg == "0" ? "yes" : "no";
          // Navigator.pop(context);
          setState(() {});
        }
      } else if (state is IsReturnSuccess) {
        final index = list.indexWhere((b) => b.id.toString() == state.msg);
        if (index != -1) {
          list[index].isItemReturnedSetter = state.msg == "0" ? "yes" : "no";
          setState(() {});
        }
      } else if (state is GiveReviewSuccess) {
        Widgets.hideLoder(context);
        final index =
            list.indexWhere((b) => b.id.toString() == state.bookingId);
        if (index != -1) {
          list[index].reviewStatusSetter = "1";
          list[index].reviewRatingSetter = state.ratingValue;
          list[index].reviewSetter = state.msg;
          textEditingControllerReview.text = "";
          setState(() {});
        }
      } else if (state is OrderCancelSuccess) {
        Widgets.hideLoder(context);
        final index =
            list.indexWhere((b) => b.id.toString() == state.bookingId);
        if (index != -1) {
          final bookingId = list[index].id.toString();
          final hostId = list[index].userid.toString();
          final userIdStr = userId.toString();
          list.removeAt(index);
          Navigator.pop(context);
          setState(() {});
          context.read<MyOrderCubit>().updateBookingStatusIfExists(
                bookingId: bookingId,
                hostId: hostId,
                userId: userIdStr,
                newStatus: "Declined",
              );
        }
      }
    },
    child: ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final itemData = jsonDecode(list[index].itemData);
        final String address = itemData[0]['address'] ?? '';
        final String image = itemData[0]['image'] ?? '';
        final dynamic latitude =
            itemData[0]['latitude'] ?? 'N/A'.translate(context);
        final dynamic longitude =
            itemData[0]['longitude'] ?? 'N/A'.translate(context);
        final String totalNights =
            "${list[index].currencyCode} ${list[index].total}";
        final Map<String, dynamic> itemInfoMap =
            jsonDecode(itemData[0]['item_info']);
        final ItemInfo itemInfoData = ItemInfo.fromJson(itemInfoMap);
        final isMatching = isStartDateMatchingCurrentDate(list[index].checkIn);
        final statusColor = getStatusColor(list[index].status);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => HostEreciept(
                    bookings: list[index],
                    fromPropBooking: fromPropBooking,
                    conformBooking: listType == "UpComing" ? "UpComing" : "",
                  ),
                ),
              ).then((value) {
                if (value != null) {
                  list[index].statusSetter = value;
                  setState(() {});
                }
              });
            },
            child: Container(
              decoration: BoxDecoration(
                color: notifires.getbgcolor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: notifires.getwhiteblackColor.withValues(alpha: 0.06),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 28,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      if (list[index].userName == null) {
                        showErrorToastMessage(
                            "User not found".translate(context));
                        return;
                      }
                      showPopUpScreen(
                        context,
                        ItemDetailScreen(
                          id: list.elementAt(index).itemid,
                          itemInfo: itemInfoData,
                          itemName: list[index].propTitle,
                          itemRating: list[index].rating,
                          address: address,
                          latitude: latitude,
                          longitude: longitude,
                          price: list[index].basePrice,
                          itemImage: image,
                        ),
                      );
                    },
                    child: Stack(
                      children: [
                        Container(
                          height: 196,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: grey5,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(24),
                              topRight: Radius.circular(24),
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(24),
                              topRight: Radius.circular(24),
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                myNetworkImageFitWidth(image, BoxFit.cover),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.black.withValues(alpha: 0.06),
                                        Colors.transparent,
                                        Colors.black.withValues(alpha: 0.42),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 14,
                          top: 14,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 13, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: getColorBasedOnActiveModuleId()
                                    .withValues(alpha: 0.12),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Text(
                              "#${list[index].token}",
                              style: plusJakartaBold(context).copyWith(
                                color: getColorBasedOnActiveModuleId(),
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 14,
                          right: 14,
                          child: Row(
                            children: [
                              buildOverlayAction(
                                context: context,
                                icon: Icons.location_on_rounded,
                                onTap: () {
                                  if (latitude != null &&
                                      latitude != "N/A" &&
                                      longitude != null &&
                                      longitude != "N/A") {
                                    final url =
                                        'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
                                    launchUrl(Uri.parse(url));
                                  } else {
                                    showErrorToastMessage("Location not found"
                                        .translate(context));
                                  }
                                },
                              ),
                              const SizedBox(width: 8),
                              buildOverlayAction(
                                context: context,
                                icon: Icons.chat_bubble_rounded,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ConversationScreen(
                                        bookingStatus: '${list[index].status}',
                                        bookingId: '${list[index].id}',
                                        image: image,
                                        title: list[index].propTitle!,
                                        conversationId:
                                            "${list[index].userid}_${list[index].id}_${list[index].hostId}",
                                        from: "${list[index].userName}",
                                        senderId: "$userId",
                                        reciverId: "${list[index].userid}",
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          bottom: 16,
                          right: 14,
                          child: Container(
                            decoration: BoxDecoration(
                              color:
                                  notifires.getbgcolor.withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.orange.withValues(alpha: 0.22),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 6),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: Colors.orange,
                                  size: 15,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  list[index].rating ?? "5.0",
                                  style: plusJakartaBold(context)
                                      .copyWith(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (listType == "UpComing" || listType == "ongoing")
                          Positioned(
                            bottom: 16,
                            left: 14,
                            child: Container(
                              constraints: const BoxConstraints(maxWidth: 210),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: notifires.getbgcolor
                                      .withValues(alpha: 0.96),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.4),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.08),
                                      blurRadius: 14,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        height: 24,
                                        width: 24,
                                        decoration: BoxDecoration(
                                          color: getColorBasedOnActiveModuleId()
                                              .withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          listType == "UpComing"
                                              ? Icons.lock_clock_rounded
                                              : Icons.verified_rounded,
                                          size: 13,
                                          color:
                                              getColorBasedOnActiveModuleId(),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: RichText(
                                          overflow: TextOverflow.ellipsis,
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text: listType == "UpComing"
                                                    ? "${"Pickup OTP".translate(context)}: "
                                                    : "${"Drop OTP".translate(context)}: ",
                                                style:
                                                    plusJakartaMedium(context)
                                                        .copyWith(
                                                  color: notifires
                                                      .getGrey1whiteColor,
                                                  fontSize: 10.5,
                                                ),
                                              ),
                                              TextSpan(
                                                text: listType == "UpComing"
                                                    ? "${list[index].pickOtp}"
                                                    : "${list[index].dropOtp}",
                                                style: plusJakartaBold(context)
                                                    .copyWith(
                                                  color:
                                                      getColorBasedOnActiveModuleId(),
                                                  fontSize: 11.5,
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
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: list[index].propTitle != null
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  list[index].propTitle!.length > 30
                                      ? '${list[index].propTitle!.substring(0, 29)}..'
                                      : list[index].propTitle!,
                                  style: plusJakartaBold(context).copyWith(
                                    fontSize: 15,
                                    height: 1.1,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      getColorBasedOnActiveModuleId()
                                          .withValues(alpha: 0.10),
                                      getColorBasedOnActiveModuleId()
                                          .withValues(alpha: 0.16),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  totalNights,
                                  style: plusJakartaBold(context).copyWith(
                                    color: getColorBasedOnActiveModuleId(),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                  Divider(
                    color: notifires.getwhiteblackColor.withValues(alpha: 0.08),
                    thickness: 1,
                    height: 1,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: buildInfoTile(
                                context: context,
                                icon: Icons.location_on_outlined,
                                label: "Address".translate(context),
                                value: address.length > 48
                                    ? '${address.substring(0, 47)}..'
                                    : address,
                              ),
                            ),
                            const SizedBox(width: 12),
                            if (list[index].status == "Confirmed" ||
                                list[index].status == "Live" ||
                                list[index].status == "Pending" ||
                                (list[index].status == "Declined" &&
                                    listType == "UpComing") ||
                                listType == "previous" ||
                                listType == 'Cancelled')
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 7),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      statusColor.withValues(alpha: 0.16),
                                      statusColor.withValues(alpha: 0.08),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: statusColor.withValues(alpha: 0.35),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          statusColor.withValues(alpha: 0.18),
                                      blurRadius: 12,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.circle,
                                      size: 7,
                                      color: statusColor,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      list[index].status!.translate(context),
                                      style: plusJakartaBold(context).copyWith(
                                        color: statusColor,
                                        fontSize: 10.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: buildInfoTile(
                                context: context,
                                icon: Icons.calendar_today_rounded,
                                label: "Check In".translate(context),
                                value: list[index].checkIn ?? "",
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: buildInfoTile(
                                context: context,
                                icon: Icons.event_available_rounded,
                                label: "Check Out".translate(context),
                                value: list[index].checkOut ?? "",
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: buildInfoTile(
                                context: context,
                                icon: CupertinoIcons.person_fill,
                                label: "Customer".translate(context),
                                value: list[index].userName == null
                                    ? "User Not Found".translate(context)
                                    : list[index].userName!,
                              ),
                            ),
                            if (list[index].userName != null &&
                                list[index].userNumber!.isNotEmpty) ...[
                              const SizedBox(width: 12),
                              Expanded(
                                child: InkWell(
                                  onTap: () => launchUrl(Uri.parse(
                                      'tel:${list[index].userPhoneCountry}${list[index].userNumber}')),
                                  borderRadius: BorderRadius.circular(8),
                                  child: buildInfoTile(
                                    context: context,
                                    icon: Icons.call_rounded,
                                    label: "Phone".translate(context),
                                    value:
                                        "${list[index].userPhoneCountry} ${list[index].userNumber!}",
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            if (list[index].status == "Pending" &&
                                listType == "UpComing") ...[
                              Expanded(
                                child: buildActionButton(
                                  context: context,
                                  text: "Accept".translate(context),
                                  onTap: () async {
                                    if (list[index].userName == null) {
                                      showErrorToastMessage(
                                          "User not found".translate(context));
                                      return;
                                    }
                                    final myOrderCubit =
                                        context.read<MyOrderCubit>();
                                    showDialog<void>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        backgroundColor: notifires.getboxcolor,
                                        content: SingleChildScrollView(
                                          child: ListBody(
                                            children: [
                                              const Icon(Icons.error,
                                                  size: 55, color: Colors.red),
                                              Text(
                                                'Do you want to Accept this Order?'
                                                    .translate(context),
                                                textAlign: TextAlign.center,
                                                style:
                                                    plusJakartaMedium(context),
                                              ),
                                            ],
                                          ),
                                        ),
                                        actions: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: InkWell(
                                                  onTap: () =>
                                                      Navigator.pop(context),
                                                  child: Container(
                                                    margin: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 8),
                                                    padding:
                                                        const EdgeInsets.all(
                                                            10),
                                                    decoration: BoxDecoration(
                                                      border: Border.all(
                                                          color: notifires
                                                              .getGrey2whiteColor),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                    ),
                                                    child: Center(
                                                      child: Text(
                                                        "No".translate(context),
                                                        style: plusJakartaBold(
                                                            context),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: InkWell(
                                                  onTap: () {
                                                    myOrderCubit.acceptOrder(
                                                        id: list[index]
                                                            .id
                                                            .toString());
                                                  },
                                                  child: Container(
                                                    margin: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 8),
                                                    padding:
                                                        const EdgeInsets.all(
                                                            10),
                                                    decoration: BoxDecoration(
                                                      border: Border.all(
                                                          color:
                                                              getColorBasedOnActiveModuleId()),
                                                      color:
                                                          getColorBasedOnActiveModuleId(),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                    ),
                                                    child: Center(
                                                      child: Text(
                                                        "Yes"
                                                            .translate(context),
                                                        style: plusJakartaBold(
                                                                context)
                                                            .copyWith(
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  backgroundColor: yelloColor,
                                  borderColor:
                                      yelloColor.withValues(alpha: 0.45),
                                ),
                              ),
                              if (listType != 'Cancelled' &&
                                  listType != 'ongoing' &&
                                  !(listType == 'UpComing' && isMatching) &&
                                  list[index].status != "Declined" &&
                                  !(list[index].status == "Confirmed"))
                                const SizedBox(width: 10),
                            ],
                            if (listType != 'Cancelled' &&
                                listType != 'ongoing' &&
                                !(listType == 'UpComing' && isMatching) &&
                                list[index].status != "Declined") ...[
                              Expanded(
                                child: buildActionButton(
                                  context: context,
                                  text: list[index].reviewStatus != null &&
                                          list[index].reviewStatus == "1"
                                      ? "View Review".translate(context)
                                      : btnText.translate(context),
                                  onTap: () async {
                                    if (list[index].userName == null) {
                                      showErrorToastMessage(
                                          "User not found".translate(context));
                                      return;
                                    }
                                    await innerMethod(context, index);
                                  },
                                  backgroundColor: btnText == "Cancelled"
                                      ? const Color.fromARGB(128, 128, 128, 128)
                                      : btnText == "Cancel".translate(context)
                                          ? Colors.red
                                          : list[index].reviewStatus != null &&
                                                  list[index].reviewStatus !=
                                                      "0"
                                              ? Colors.blue
                                              : getColorBasedOnActiveModuleId(),
                                ),
                              ),
                              if ((list[index].status == "Confirmed" &&
                                      listType == 'UpComing' &&
                                      list[index].isItemDeliveredButton ==
                                          "yes") ||
                                  (listType == "previous" &&
                                      list[index].status == "Completed"))
                                const SizedBox(width: 10),
                            ],
                            if (list[index].status == "Confirmed" &&
                                listType == 'UpComing' &&
                                list[index].isItemDeliveredButton == "yes") ...[
                              Expanded(
                                child: buildActionButton(
                                  context: context,
                                  text: "Is Deliver?".translate(context),
                                  onTap: () async {
                                    final isDigitalSigActive = context
                                            .read<
                                                AppUserDigitalSignatureActive>()
                                            .state
                                            .value ==
                                        "Active";
                                    if (list[index].userName == null) {
                                      showErrorToastMessage(
                                          "User not found".translate(context));
                                      return;
                                    }

                                    if (!isDigitalSigActive) {
                                      context
                                          .read<MyOrderCubit>()
                                          .updateIsDeliverStatus(
                                              bookingId:
                                                  list[index].id.toString());
                                      return;
                                    }

                                    showModalBottomSheet<String>(
                                      context: context,
                                      backgroundColor: notifires.getbgcolor,
                                      isScrollControlled: true,
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(20),
                                        ),
                                      ),
                                      builder: (context) {
                                        return Padding(
                                          padding: EdgeInsets.only(
                                            left: 20,
                                            right: 20,
                                            top: 20,
                                            bottom: MediaQuery.of(context)
                                                .viewInsets
                                                .bottom,
                                          ),
                                          child: StatefulBuilder(
                                            builder:
                                                (context, setBottomSheetState) {
                                              return SingleChildScrollView(
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'Item Delivery Confirmation'
                                                          .translate(context),
                                                      style: plusJakartaBold(
                                                              context)
                                                          .copyWith(
                                                              fontSize: 18),
                                                    ),
                                                    const SizedBox(height: 12),
                                                    Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          "Before proceeding with the item delivery, you are required to sign the booking’s Terms & Conditions.\n\nThis step ensures full transparency between vendor and customer, protecting both parties from any disputes related to:"
                                                              .translate(
                                                                  context),
                                                          style:
                                                              plusJakartaBold(
                                                                      context)
                                                                  .copyWith(
                                                            color:
                                                                getColorBasedOnActiveModuleId(),
                                                            fontSize: 12,
                                                          ),
                                                        ),
                                                        Text(
                                                          "Item usage"
                                                              .translate(
                                                                  context),
                                                          style:
                                                              plusJakartaBold(
                                                                      context)
                                                                  .copyWith(
                                                            color:
                                                                getColorBasedOnActiveModuleId(),
                                                            fontSize: 12,
                                                          ),
                                                        ),
                                                        Text(
                                                          "Responsibilities and liabilities"
                                                              .translate(
                                                                  context),
                                                          style:
                                                              plusJakartaBold(
                                                                      context)
                                                                  .copyWith(
                                                            color:
                                                                getColorBasedOnActiveModuleId(),
                                                            fontSize: 12,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            height: 12),
                                                        Text(
                                                          "Signing the Terms & Conditions helps establish a clear agreement, ensuring a smooth and fair transaction."
                                                              .translate(
                                                                  context),
                                                          style:
                                                              plusJakartaBold(
                                                                      context)
                                                                  .copyWith(
                                                            color:
                                                                getColorBasedOnActiveModuleId(),
                                                            fontSize: 12,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 20),
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: CustomsButtons(
                                                            textColor: notifires
                                                                .getGrey1whiteColor,
                                                            text: "Cancel"
                                                                .translate(
                                                                    context),
                                                            backgroundColor:
                                                                notifires
                                                                    .getBaseColor,
                                                            onPressed: () {
                                                              Navigator.pop(
                                                                  context);
                                                            },
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            width: 12),
                                                        Expanded(
                                                          child: CustomsButtons(
                                                            text: "Sign T&C"
                                                                .translate(
                                                                    context),
                                                            backgroundColor:
                                                                getColorBasedOnActiveModuleId(),
                                                            onPressed:
                                                                () async {
                                                              Navigator.pop(
                                                                  context);
                                                              context
                                                                  .read<
                                                                      SignatureCubit>()
                                                                  .clear();
                                                              goTo(
                                                                DigitalSignatureScreen(
                                                                  bookings: list[
                                                                      index],
                                                                  onGoBack:
                                                                      () {},
                                                                ),
                                                              );
                                                            },
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 30),
                                                  ],
                                                ),
                                              );
                                            },
                                          ),
                                        );
                                      },
                                    );
                                  },
                                  backgroundColor:
                                      getColorBasedOnActiveModuleId(),
                                ),
                              ),
                              if ((listType == "ongoing" &&
                                      list[index].status == "Live") ||
                                  (listType == "previous" &&
                                      list[index].status == "Completed"))
                                const SizedBox(width: 10),
                            ],
                            if ((listType == "ongoing" &&
                                    list[index].status == "Live") ||
                                (listType == "previous" &&
                                    list[index].status == "Completed"))
                              Builder(
                                builder: (context) {
                                  final isDigitalSigActive = context
                                          .read<AppUserDigitalSignatureActive>()
                                          .state
                                          .value ==
                                      "Active";
                                  if (!isDigitalSigActive)
                                    return const SizedBox.shrink();
                                  return Expanded(
                                    child: BlocListener<SignatureCubit,
                                        AddSignatureState>(
                                      listener: (context, signatureState) {
                                        if (signatureState
                                            is SignatureLoadingState) {
                                          Widgets.showLoader(context);
                                        } else if (signatureState
                                                is SignatureSuccessState &&
                                            signatureState.bookingId ==
                                                list[index].id.toString()) {
                                          Widgets.hideLoder(context);
                                          goTo(DigitalSignatureScreen(
                                              bookings: list[index],
                                              onGoBack: () {}));
                                        } else if (signatureState
                                            is SignatureFailureState) {
                                          Widgets.hideLoder(context);
                                          showErrorToastMessage(
                                              signatureState.error);
                                        }
                                      },
                                      child: buildActionButton(
                                        context: context,
                                        text: "Booking Agreement"
                                            .translate(context),
                                        onTap: () async {
                                          context
                                              .read<SignatureCubit>()
                                              .clear();
                                          context
                                              .read<SignatureCubit>()
                                              .getYourSignature(
                                                  bookingId: list[index]
                                                      .id
                                                      .toString());
                                        },
                                        backgroundColor:
                                            getColorBasedOnActiveModuleId(),
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        buildActionButton(
                          context: context,
                          text: "E Receipt".translate(context),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => HostEreciept(
                                  bookings: list[index],
                                  fromPropBooking: fromPropBooking,
                                  conformBooking:
                                      listType == "UpComing" ? "UpComing" : "",
                                ),
                              ),
                            ).then((value) {
                              if (value != null) {
                                list[index].statusSetter = value;
                                setState(() {});
                              }
                            });
                          },
                          backgroundColor: getColorBasedOnActiveModuleId(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
