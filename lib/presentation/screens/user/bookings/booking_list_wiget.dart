import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinput/pinput.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/seller/orders/signature_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/booking/add_booking_image_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/booking/booking_cubit.dart';
import 'package:unibooker_classify/presentation/screens/user/Item_detail/item_detail_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../app/routes.dart';
import '../../../../core/extensions/workspace.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../../domain/entities/booking_model.dart';
import '../../../../domain/entities/cancellation_reason_model.dart';
import '../../../../domain/entities/home_items_model.dart';
import '../../../cubits/user/home/bottom_bar_cubit.dart';
import '../../../widgets/user/custom_bottom_sheet.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../seller/orders/digital_signature_screen.dart';
import '../../../cubits/user/home/general_cubit.dart';
import '../chats/conversation_screen.dart';
import 'e_reciept.dart';
import 'item_booking_image.dart';

Widget myBookingList(
  List<Bookings> list,
  String btnText,
  StateSetter setState,
  bool fromPropBooking,
  String listType,
  VoidCallback onItemCancelled,
) {
  CancellationReasonModel? model;
  TextEditingController pickUpOtpText = TextEditingController();
  TextEditingController dropOffOtpText = TextEditingController();

  void cancelBooking(BuildContext context, int index, bool back) {
    showModalBottomSheet(
      showDragHandle: true,
      backgroundColor: notifires.getbgcolor,
      enableDrag: true,
      context: context,
      builder: (context) {
        return BlocBuilder<BookingCubit, BookingState>(
          builder: (context, state) {
            if (state is CancelReasonLoading) {
              return Center(
                  child: CircularProgressIndicator(
                color: getColorBasedOnActiveModuleId(),
              ));
            }
            if (state is CancellationSuccess) {
              model = state.cancellationReasonModel;
              context.read<BookingCubit>().updateBookingStatusIfExists(
                    bookingId: list[index].id.toString(),
                    hostId: list[index].hostId.toString(),
                    userId: userId.toString(),
                    newStatus: "Cancelled",
                  );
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
                            "Your booking is confirmed. Do you still want to cancel it?"
                                .translate(context),
                            textAlign: TextAlign.center,
                            style: regular2(context),
                          )
                        : Text(
                            "Do you want to cancel this booking?"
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
                              margin: const EdgeInsets.symmetric(horizontal: 8),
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
                              context.read<BookingCubit>().cancelBooking(
                                    bookingId: list[index].id.toString(),
                                    cancellationReason: value.toString(),
                                  );
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: getColorBasedOnActiveModuleId()),
                                color: getColorBasedOnActiveModuleId(),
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
          backgroundColor: notifires.getbgcolor,
          isDismissible: true,
          showDragHandle: true,
          enableDrag: true,
          context: context,
          builder: (context) => bottomSheetReviewed(
            list[index].reviewRating,
            list[index].review,
            context,
          ),
        );
      } else {
        textEditingControllerReviewByUser.text = "";
        await showModalBottomSheet(
          isScrollControlled: true,
          enableDrag: true,
          context: context,
          builder: (context) => BottomSheetUserReview(
            id: list[index].id.toString(),
            bookings: list[index],
          ),
        );
      }
    } else {
      context.read<BookingCubit>().getCancellationReasons();
      cancelBooking(context, index, true);
    }
  }

  return BlocListener<BookingCubit, BookingState>(
    listener: (context, state) {
      if (state is CancelBookingLoading ||
          state is GiveReviewLoading ||
          state is IsReceivedLoadingState) {
        Widgets.showLoader(context);
      } else if (state is CancellationSuccess) {
        Widgets.hideLoder(context);
      } else if (state is GiveReviewSuccess) {
        Widgets.hideLoder(context);
        final index =
            list.indexWhere((b) => b.id.toString() == state.bookingId);
        if (index != -1) {
          list[index].reviewStatusSetter = "1";
          list[index].reviewRatingSetter = state.ratingValue;
          list[index].reviewSetter = state.msg;
          textEditingControllerReviewByUser.text = "";
          setState(() {});
        }
      } else if (state is CancelBookingSuccess) {
        Widgets.hideLoder(context);
        final index =
            list.indexWhere((b) => b.id.toString() == state.bookingId);
        if (index != -1) {
          list.removeWhere((e) => e.id == list[index].id);
          Navigator.pop(context);
        }
      } else if (state is IsReceivedSuccess) {
        Widgets.hideLoder(context);
        final index =
            list.indexWhere((b) => b.id.toString() == state.bookingId);
        if (index != -1) {
          if (state.msg == "1") {
            context.read<BookingCubit>().updateBookingStatusIfExists(
                  bookingId: list[index].id.toString(),
                  hostId: list[index].hostId.toString(),
                  userId: userId.toString(),
                  newStatus: "Live",
                );
            list[index].isItemReceivedSetter = "1";

            context.read<BookingTapCubit>().changeTabIndex(3);
            if (context.read<AppUserDigitalSignatureActive>().state.value ==
                "Active") {
              goBack();
            }
            context.read<BookingTapCubit>().changeTabIndex(1);
            setState(() {});
          }
        }
      } else if (state is IsReturnSuccess) {
        Widgets.hideLoder(context);
        final index =
            list.indexWhere((b) => b.id.toString() == state.bookingId);
        if (index != -1) {
          if (state.msg.toString() == "1") {
            context.read<BookingCubit>().updateBookingStatusIfExists(
                  bookingId: list[index].id.toString(),
                  hostId: list[index].hostId.toString(),
                  userId: userId.toString(),
                  newStatus: "Completed",
                );
            context.read<BookingTapCubit>().changeTabIndex(2);

            list.removeWhere((e) => e.id.toString() == state.bookingId);

            setState(() {});
          }
        }
      } else if (state is BookingFailureState) {
        Widgets.hideLoder(context);
        showErrorToastMessage(state.error);
      } else if (state is IsReceivedFailureState) {
        Widgets.hideLoder(context);
        showErrorToastMessage(state.error);
      }
    },
    child: BlocBuilder<BookingImageCubit, BookingImageState>(
        builder: (context, stateImage) {
      if (stateImage is BookingImageSuccessState) {
        final index =
            list.indexWhere((b) => b.id.toString() == stateImage.bookingId);
        if (index != -1) {}
      }
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final itemData = jsonDecode(list[index].itemData);
          final String address =
              itemData[0]['address'] ?? 'N/A'.translate(context);
          final dynamic latitude =
              itemData[0]['latitude'] ?? 'N/A'.translate(context);
          final dynamic longitude =
              itemData[0]['longitude'] ?? 'N/A'.translate(context);
          final String totalNights =
              "${list[index].currencyCode} ${list[index].total}";
          final Map<String, dynamic> itemInfoMap =
              jsonDecode(itemData[0]['item_info']);
          final ItemInfo itemInfoData = ItemInfo.fromJson(itemInfoMap);
          final dynamic proType =
              itemData[0]['image'] ?? 'N/A'.translate(context);
          final String statusText =
              list[index].status?.translate(context) ?? "";

          bool isShow = false;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EReceiptScreen(
                      bookings: list[index],
                      fromPropBooking: fromPropBooking,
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
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      notifires.getBoxColor,
                      notifires.getbgcolor,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: notifires.getwhiteblackColor.withValues(alpha: 0.12),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 14,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () {
                        showPopUpScreen(
                          context,
                          ItemDetailScreen(
                            id: list[index].itemid,
                            itemInfo: itemInfoData,
                            itemName: list[index].propTitle,
                            itemRating: list[index].rating,
                            address: address,
                            latitude: latitude,
                            longitude: longitude,
                            price: list[index].basePrice,
                            itemImage: proType,
                          ),
                        );
                      },
                      child: Stack(
                        children: [
                          SizedBox(
                            height: 180,
                            width: double.infinity,
                            child: ClipRRect(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(14),
                                topRight: Radius.circular(14),
                              ),
                              child:
                                  myNetworkImageFitWidth(proType, BoxFit.cover),
                            ),
                          ),
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.55),
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.55),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 10,
                            top: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: getColorBasedOnActiveModuleId(),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.qr_code_2,
                                      color: Colors.white, size: 16),
                                  const SizedBox(width: 6),
                                  Text(
                                    "#${list[index].token}",
                                    style: plusJakartaBold(context).copyWith(
                                      color: whiteColor,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            right: 10,
                            top: 10,
                            child: InkWell(
                              onTap: () {
                                if (latitude != null &&
                                    latitude != "N/A" &&
                                    longitude != null &&
                                    longitude != "N/A") {
                                  final url =
                                      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
                                  launchUrl(Uri.parse(url));
                                } else {
                                  showErrorToastMessage(
                                      "Location not found".translate(context));
                                }
                              },
                              child: Container(
                                height: 38,
                                width: 38,
                                decoration: BoxDecoration(
                                  color: whiteColor.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: whiteColor.withValues(alpha: 0.35),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.location_on_outlined,
                                  size: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 16,
                            left: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.black.withValues(alpha: 0.65),
                                    Colors.black.withValues(alpha: 0.35),
                                  ],
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.payments_outlined,
                                      color: Colors.white, size: 16),
                                  const SizedBox(width: 6),
                                  Text(
                                    totalNights,
                                    style: plusJakartaBold(context).copyWith(
                                      color: whiteColor,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 16,
                            right: 12,
                            child: Row(
                              children: [
                                Container(
                                  height: 36,
                                  width: 36,
                                  decoration: BoxDecoration(
                                    color: whiteColor.withValues(alpha: 0.14),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: whiteColor.withValues(alpha: 0.2),
                                    ),
                                  ),
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(
                                      Icons.chat_bubble_outline,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                    onPressed: () {
                                      goTo(ConversationScreen(
                                        bookingStatus: list[index].status,
                                        bookingId: '${list[index].id}',
                                        image: proType ?? "",
                                        title: list[index].propTitle!,
                                        conversationId:
                                            "${userId}_${list[index].id}_${list[index].hostId}",
                                        from: "${list[index].hostName}",
                                        senderId: "$userId",
                                        reciverId: "${list[index].hostId}",
                                      ));
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: whiteColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color:
                                            whiteColor.withValues(alpha: 0.18)),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.star,
                                          color: Colors.orange, size: 16),
                                      const SizedBox(width: 4),
                                      Text(
                                        list[index].rating ?? "5.0",
                                        style: plusJakartaBold(context)
                                            .copyWith(
                                                color: whiteColor,
                                                fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          if (list[index].propTitle != null)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    list[index].propTitle!.length > 20
                                        ? '${list[index].propTitle!.substring(0, 19)}..'
                                        : list[index].propTitle!,
                                    style: plusJakartaBold(context),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: getColorBasedOnActiveModuleId()
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: getColorBasedOnActiveModuleId()
                                          .withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.verified_outlined,
                                          size: 16),
                                      const SizedBox(width: 6),
                                      Text(
                                        statusText,
                                        style:
                                            plusJakartaMedium(context).copyWith(
                                          color:
                                              getColorBasedOnActiveModuleId(),
                                          fontSize: 12,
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
                    Divider(
                      color:
                          notifires.getwhiteblackColor.withValues(alpha: 0.2),
                      thickness: 1,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      color: getColorBasedOnActiveModuleId(),
                                      size: 16,
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        address.length > 40
                                            ? '${address.substring(0, 39)}..'
                                            : address,
                                        style:
                                            plusJakartaMedium(context).copyWith(
                                          color: notifires.getGrey1whiteColor,
                                          fontSize: 12,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: list[index].status == "Confirmed"
                                      ? gradientColor
                                      : list[index].status == "Pending"
                                          ? yelloColor
                                          : list[index].status == "Completed"
                                              ? blueColor
                                              : list[index].status == "Live"
                                                  ? greenback
                                                  : redColor,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: list[index].status == "Confirmed" ||
                                        list[index].status == "Pending" ||
                                        (list[index].status == "Declined" &&
                                            listType == "UpComing") ||
                                        listType == "Previous" ||
                                        list[index].status == "Live"
                                    ? Text(
                                        list[index].status!.translate(context),
                                        style: regular(context)
                                            .copyWith(color: whiteColor),
                                      )
                                    : listType == 'Cancelled'
                                        ? Padding(
                                            padding: const EdgeInsets.all(0),
                                            child: Text(
                                              list[index]
                                                  .status!
                                                  .translate(context),
                                              style: regular(context)
                                                  .copyWith(color: whiteColor),
                                            ),
                                          )
                                        : const SizedBox(),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.calendar_month,
                                    size: 15,
                                    color: getColorBasedOnActiveModuleId(),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    list[index].checkIn ?? "",
                                    style: plusJakartaMedium(context)
                                        .copyWith(fontSize: 12),
                                  ),
                                ],
                              ),
                              Text(
                                list[index].checkOut ?? "",
                                style: plusJakartaMedium(context)
                                    .copyWith(fontSize: 12),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Icon(
                                      CupertinoIcons.person,
                                      size: 16,
                                      color: getColorBasedOnActiveModuleId(),
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        list[index].hostName == null
                                            ? "User Not Found"
                                                .translate(context)
                                            : list[index].hostName!,
                                        style: plusJakartaMedium(context)
                                            .copyWith(fontSize: 12),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (list[index].hostNumber != null &&
                                  list[index].hostNumber!.isNotEmpty)
                                Row(
                                  children: [
                                    Icon(
                                      Icons.phone,
                                      size: 16,
                                      color: getColorBasedOnActiveModuleId(),
                                    ),
                                    const SizedBox(width: 8),
                                    InkWell(
                                      onTap: () => launchUrl(Uri.parse(
                                          'tel:${list[index].hostPhoneCountry}${list[index].hostNumber}')),
                                      child: Text(
                                        "${list[index].hostPhoneCountry} ${list[index].hostNumber!}",
                                        style: plusJakartaMedium(context)
                                            .copyWith(fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              if (listType != 'Cancelled' &&
                                  listType != 'ongoing' &&
                                  list[index].isItemReturned == 1)
                                Expanded(
                                  child: InkWell(
                                    onTap: () async {
                                      if (list[index].hostName == null) {
                                        showErrorToastMessage("Owner not found"
                                            .translate(context));
                                        return;
                                      }
                                      await innerMethod(context, index);
                                    },
                                    child: Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10),
                                      decoration: BoxDecoration(
                                        color: list[index].reviewStatus !=
                                                    null &&
                                                list[index].reviewStatus != "0"
                                            ? Colors.blue
                                            : getColorBasedOnActiveModuleId(),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        list[index].reviewStatus != null &&
                                                list[index].reviewStatus == "1"
                                            ? "View Review".translate(context)
                                            : btnText.translate(context),
                                        style:
                                            plusJakartaBold(context).copyWith(
                                          color: whiteColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                              if (listType != 'Cancelled' &&
                                  listType != 'ongoing' &&
                                  list[index].isItemReturned == 1 &&
                                  listType != 'Previous' &&
                                  list[index].isItemReceived != 1)
                                const SizedBox(width: 10),

                              if (listType != 'Cancelled' &&
                                  listType != 'Previous' &&
                                  listType != 'ongoing' &&
                                  list[index].isItemReceived != 1)
                                Expanded(
                                  child: InkWell(
                                    onTap: () async {
                                      if (list[index].hostName == null) {
                                        showErrorToastMessage("Owner not found"
                                            .translate(context));
                                        return;
                                      }
                                      await innerMethod(context, index);
                                    },
                                    child: Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10),
                                      decoration: BoxDecoration(
                                        color: redColor,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        "Cancel".translate(context),
                                        style:
                                            plusJakartaBold(context).copyWith(
                                          color: whiteColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                              if ((listType != 'Cancelled' &&
                                      listType != 'Previous' &&
                                      listType != 'ongoing' &&
                                      list[index].isItemReceived != 1) &&
                                  (list[index].isItemDelivered == 1 &&
                                      list[index].isItemRecivedButton == "yes"))
                                const SizedBox(width: 10),

                              if (list[index].isItemDelivered == 1 &&
                                  list[index].isItemRecivedButton == "yes")
                                Expanded(
                                  child: InkWell(
                                    onTap: () async {
                                      context.read<SignatureCubit>().clear();
                                      if (list[index].iteriorImage.isNotEmpty) {
                                        showModalBottomSheet<String>(
                                          context: context,
                                          isScrollControlled: true,
                                          shape: const RoundedRectangleBorder(
                                            borderRadius: BorderRadius.vertical(
                                                top: Radius.circular(20)),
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
                                                builder: (context,
                                                    setBottomSheetState) {
                                                  return SingleChildScrollView(
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Text(
                                                          'Enter OTP'.translate(
                                                              context),
                                                          style: TextStyle(
                                                            fontSize: 18,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            height: 10),
                                                        Text(
                                                          "Enter the pickup OTP given by the vendor"
                                                              .translate(
                                                                  context),
                                                          style:
                                                              plusJakartaRegular(
                                                                      context)
                                                                  .copyWith(
                                                            color:
                                                                getColorBasedOnActiveModuleId(),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            height: 10),
                                                        Pinput(
                                                          length: 4,
                                                          controller:
                                                              pickUpOtpText,
                                                          keyboardType:
                                                              TextInputType
                                                                  .number,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          defaultPinTheme:
                                                              PinTheme(
                                                            width: 50,
                                                            height: 50,
                                                            textStyle:
                                                                const TextStyle(
                                                              fontSize: 22,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                            ),
                                                            decoration:
                                                                BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8),
                                                              border: Border.all(
                                                                  color:
                                                                      getColorBasedOnActiveModuleId()),
                                                            ),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            height: 20),
                                                        CustomsButtons(
                                                          text: "Submit"
                                                              .translate(
                                                                  context),
                                                          backgroundColor:
                                                              getColorBasedOnActiveModuleId(),
                                                          onPressed: () async {
                                                            if (pickUpOtpText
                                                                .text.isEmpty) {
                                                              showErrorToastMessage(
                                                                  "Please fill the OTP"
                                                                      .translate(
                                                                          context));
                                                              return;
                                                            }
                                                            context
                                                                .read<
                                                                    BookingCubit>()
                                                                .updateItemReceivedStatus(
                                                                    bookingId: list[
                                                                            index]
                                                                        .id
                                                                        .toString(),
                                                                    otp: pickUpOtpText
                                                                        .text);
                                                          },
                                                        ),
                                                        const SizedBox(
                                                            height: 10),
                                                      ],
                                                    ),
                                                  );
                                                },
                                              ),
                                            );
                                          },
                                        );
                                      } else {
                                        final isDigitalSigActive = context
                                                .read<
                                                    AppUserDigitalSignatureActive>()
                                                .state
                                                .value ==
                                            "Active";
                                        if (isDigitalSigActive) {
                                          context
                                              .read<SignatureCubit>()
                                              .getYourSignature(
                                                  bookingId: list[index]
                                                      .id
                                                      .toString());
                                        } else {
                                          showPickupOtpBottomSheet(
                                              context: context,
                                              id: list[index].id.toString());
                                          return;
                                        }
                                      }
                                    },
                                    child: BlocListener<SignatureCubit,
                                        AddSignatureState>(
                                      listener: (context, signatureState) {
                                        if (signatureState
                                            is SignatureLoadingState) {
                                          Widgets.showLoader(context);
                                        }
                                        if (signatureState
                                                is SignatureSuccessState &&
                                            signatureState.bookingId
                                                    .translate(context) ==
                                                list[index].id.toString()) {
                                          Widgets.hideLoder(context);

                                          final sinatureData = signatureState
                                              .signatureDataResponse;

                                          if (sinatureData.data?.userSigned
                                                      .toString() ==
                                                  "1" &&
                                              sinatureData.data?.vendorSigned
                                                      .toString() ==
                                                  "1") {
                                            if (list[index]
                                                .iteriorImage
                                                .isNotEmpty) {
                                              showPickupOtpBottomSheet(
                                                  context: context,
                                                  id: list[index]
                                                      .id
                                                      .toString());
                                            } else {
                                              showInteriorImageRequiredSheet(
                                                  context: context,
                                                  id: list[index].id.toString(),
                                                  onGoBack: onItemCancelled);
                                            }
                                          } else if (sinatureData
                                                      .data?.vendorSigned
                                                      .toString() ==
                                                  "0" &&
                                              isShow == false) {
                                            showErrorToastMessage(
                                              "${list[index].hostName} ${"has not signed yet. Please wait for their signature before proceeding.".translate(context)}",
                                            );
                                            return;
                                          } else {
                                            isShow = true;

                                            showModalBottomSheet<String>(
                                              context: context,
                                              backgroundColor:
                                                  notifires.getbgcolor,
                                              isScrollControlled: true,
                                              shape:
                                                  const RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.vertical(
                                                  top: Radius.circular(20),
                                                ),
                                              ),
                                              builder: (context) {
                                                return Padding(
                                                  padding: EdgeInsets.only(
                                                    left: 20,
                                                    right: 20,
                                                    top: 20,
                                                    bottom:
                                                        MediaQuery.of(context)
                                                            .viewInsets
                                                            .bottom,
                                                  ),
                                                  child: StatefulBuilder(
                                                    builder: (context,
                                                        setBottomSheetState) {
                                                      return SingleChildScrollView(
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                              "Item Delivery Confirmation"
                                                                  .translate(
                                                                      context),
                                                              style: plusJakartaBold(
                                                                      context)
                                                                  .copyWith(
                                                                      fontSize:
                                                                          18),
                                                            ),
                                                            const SizedBox(
                                                                height: 12),
                                                            Column(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                // Bullet points
                                                                Text(
                                                                  "Before proceeding with the item delivery, you are required to sign the booking’s Terms & Conditions.\n\nThis step ensures full transparency between vendor and customer, protecting both parties from any disputes related to:"
                                                                      .translate(
                                                                          context),
                                                                  style: plusJakartaBold(
                                                                          context)
                                                                      .copyWith(
                                                                          color:
                                                                              getColorBasedOnActiveModuleId(),
                                                                          fontSize:
                                                                              12),
                                                                ),
                                                                Text(
                                                                  "Item usage"
                                                                      .translate(
                                                                          context),
                                                                  style: plusJakartaBold(
                                                                          context)
                                                                      .copyWith(
                                                                          color:
                                                                              getColorBasedOnActiveModuleId(),
                                                                          fontSize:
                                                                              12),
                                                                ),
                                                                Text(
                                                                  "Responsibilities and liabilities"
                                                                      .translate(
                                                                          context),
                                                                  style: plusJakartaBold(
                                                                          context)
                                                                      .copyWith(
                                                                          color:
                                                                              getColorBasedOnActiveModuleId(),
                                                                          fontSize:
                                                                              12),
                                                                ),

                                                                const SizedBox(
                                                                    height: 12),

                                                                Text(
                                                                  "Signing the Terms & Conditions helps establish a clear agreement, ensuring a smooth and fair transaction."
                                                                      .translate(
                                                                          context),
                                                                  style: plusJakartaBold(
                                                                          context)
                                                                      .copyWith(
                                                                          color:
                                                                              getColorBasedOnActiveModuleId(),
                                                                          fontSize:
                                                                              12),
                                                                ),
                                                              ],
                                                            ),
                                                            const SizedBox(
                                                                height: 20),
                                                            Row(
                                                              children: [
                                                                Expanded(
                                                                  child:
                                                                      CustomsButtons(
                                                                    textColor:
                                                                        notifires
                                                                            .getGrey1whiteColor,
                                                                    text: "Cancel"
                                                                        .translate(
                                                                            context),
                                                                    backgroundColor:
                                                                        notifires
                                                                            .getBaseColor,
                                                                    onPressed:
                                                                        () {
                                                                      Navigator.pop(
                                                                          context);
                                                                    },
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                    width: 12),
                                                                Expanded(
                                                                  child:
                                                                      CustomsButtons(
                                                                    text: "Sign T&C"
                                                                        .translate(
                                                                            context),
                                                                    backgroundColor:
                                                                        getColorBasedOnActiveModuleId(),
                                                                    onPressed:
                                                                        () async {
                                                                      Navigator.pop(
                                                                          context);
                                                                      goTo(
                                                                          DigitalSignatureScreen(
                                                                        bookings:
                                                                            list[index],
                                                                        onGoBack:
                                                                            onItemCancelled,
                                                                      ));
                                                                    },
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            const SizedBox(
                                                                height: 30),
                                                          ],
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                );
                                              },
                                            );
                                          }
                                        }
                                        if (signatureState
                                            is SignatureFailureState) {
                                          Widgets.hideLoder(context);
                                          showErrorToastMessage(
                                              signatureState.error);
                                        }
                                      },
                                      child: Container(
                                        alignment: Alignment.center,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10),
                                        decoration: BoxDecoration(
                                          color:
                                              getColorBasedOnActiveModuleId(),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          "Pickup OTP?".translate(context),
                                          style:
                                              plusJakartaBold(context).copyWith(
                                            color: whiteColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                              // spacing agar previous button hai
                              if ((list[index].isItemDelivered == 1 &&
                                      list[index].isItemRecivedButton ==
                                          "yes") &&
                                  (list[index].isItemReceived == 1 &&
                                      listType == "ongoing" &&
                                      list[index].isItemReturned == 0 &&
                                      list[index].status == "Live"))
                                const SizedBox(width: 10),

                              if (list[index].isItemReceived == 1 &&
                                  listType == "ongoing" &&
                                  list[index].isItemReturned == 0 &&
                                  list[index].status == "Live")
                                Expanded(
                                  child: InkWell(
                                    onTap: () async {
                                      showModalBottomSheet<String>(
                                        context: context,
                                        isScrollControlled: true,
                                        shape: const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(20)),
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
                                              builder: (context,
                                                  setBottomSheetState) {
                                                return SingleChildScrollView(
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Text(
                                                        "Enter OTP"
                                                            .translate(context),
                                                        style: TextStyle(
                                                          fontSize: 18,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                      const SizedBox(
                                                          height: 10),
                                                      Text(
                                                        "Enter the drop-off OTP given by the vendor"
                                                            .translate(context),
                                                        style:
                                                            plusJakartaRegular(
                                                                    context)
                                                                .copyWith(
                                                          color:
                                                              getColorBasedOnActiveModuleId(),
                                                        ),
                                                      ),
                                                      const SizedBox(
                                                          height: 10),
                                                      Pinput(
                                                        length: 4,
                                                        controller:
                                                            dropOffOtpText,
                                                        keyboardType:
                                                            TextInputType
                                                                .number,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        defaultPinTheme:
                                                            PinTheme(
                                                          width: 50,
                                                          height: 50,
                                                          textStyle:
                                                              const TextStyle(
                                                            fontSize: 22,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                            border: Border.all(
                                                                color:
                                                                    getColorBasedOnActiveModuleId()),
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(
                                                          height: 20),
                                                      CustomsButtons(
                                                        text: "Submit"
                                                            .translate(context),
                                                        backgroundColor:
                                                            getColorBasedOnActiveModuleId(),
                                                        onPressed: () async {
                                                          if (dropOffOtpText
                                                              .text.isEmpty) {
                                                            showErrorToastMessage(
                                                                "Please fill the OTP"
                                                                    .translate(
                                                                        context));
                                                            return;
                                                          }
                                                          goBack();
                                                          context
                                                              .read<
                                                                  BookingCubit>()
                                                              .updateItemReturnStatusByUser(
                                                                  bookingId: list[
                                                                          index]
                                                                      .id
                                                                      .toString(),
                                                                  otp: dropOffOtpText
                                                                      .text);
                                                        },
                                                      ),
                                                      const SizedBox(
                                                          height: 10),
                                                    ],
                                                  ),
                                                );
                                              },
                                            ),
                                          );
                                        },
                                      );
                                    },
                                    child: Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10),
                                      decoration: BoxDecoration(
                                        color: getColorBasedOnActiveModuleId(),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        "DropOff?".translate(context),
                                        style:
                                            plusJakartaBold(context).copyWith(
                                          color: whiteColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              if ((listType == "ongoing" &&
                                      list[index].status == "Live" &&
                                      context
                                              .read<
                                                  AppUserDigitalSignatureActive>()
                                              .state
                                              .value ==
                                          "Active") ||
                                  (listType == "Previous" &&
                                      list[index].status == "Completed" &&
                                      context
                                              .read<
                                                  AppUserDigitalSignatureActive>()
                                              .state
                                              .value ==
                                          "Active"))
                                SizedBox(
                                  width: 10,
                                ),

                              if ((listType == "ongoing" &&
                                      list[index].status == "Live" &&
                                      context
                                              .read<
                                                  AppUserDigitalSignatureActive>()
                                              .state
                                              .value ==
                                          "Active") ||
                                  (listType == "Previous" &&
                                      list[index].status == "Completed" &&
                                      context
                                              .read<
                                                  AppUserDigitalSignatureActive>()
                                              .state
                                              .value ==
                                          "Active"))
                                Expanded(
                                  child: InkWell(
                                    onTap: () async {
                                      context.read<SignatureCubit>().clear();
                                      context
                                          .read<SignatureCubit>()
                                          .getYourSignature(
                                              bookingId:
                                                  list[index].id.toString());
                                    },
                                    child: BlocListener<SignatureCubit,
                                        AddSignatureState>(
                                      listener: (context, signatureState) {
                                        if (signatureState
                                            is SignatureLoadingState) {
                                          Widgets.showLoader(context);
                                        } else if (signatureState
                                                is SignatureSuccessState &&
                                            signatureState.bookingId
                                                    .translate(context) ==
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
                                      child: Container(
                                        alignment: Alignment.center,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10),
                                        decoration: BoxDecoration(
                                          color:
                                              getColorBasedOnActiveModuleId(),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          "Booking Agreement"
                                              .translate(context),
                                          style:
                                              plusJakartaBold(context).copyWith(
                                            color: whiteColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                            ],
                          ),
                          const SizedBox(height: 10),
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EReceiptScreen(
                                    bookings: list[index],
                                    fromPropBooking: fromPropBooking,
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
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: getColorBasedOnActiveModuleId()),
                                borderRadius: BorderRadius.circular(10),
                                color: getColorBasedOnActiveModuleId(),
                              ),
                              child: Text(
                                "Receipt".translate(context),
                                style: plusJakartaBold(context).copyWith(
                                  color: whiteColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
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
      );
    }),
  );
}

Future<void> showInteriorImageRequiredSheet({
  required BuildContext context,
  required String id,
  required VoidCallback onGoBack,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: notifires.getbgcolor,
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
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: StatefulBuilder(
          builder: (context, setBottomSheetState) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Interior Image Required'.translate(context),
                    style: plusJakartaBold(context).copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Please upload at least two interior image of the vehicle before entering the pickup OTP."
                            .translate(context),
                        style: plusJakartaRegular(context).copyWith(),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Note: Adding interior images helps verify the condition of the car before and after pickup. This ensures fair evaluation and avoids disputes regarding the vehicle’s condition."
                            .translate(context),
                        style: plusJakartaRegular(context).copyWith(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: CustomsButtons(
                          text: "Cancel".translate(context),
                          textColor: notifires.getGrey1whiteColor,
                          backgroundColor: notifires.getBaseColor,
                          onPressed: () {
                            goBack();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomsButtons(
                          text: "Add Image".translate(context),
                          backgroundColor: getColorBasedOnActiveModuleId(),
                          onPressed: () async {
                            bookingAgrinmentuser = false;
                            goBack();

                            await Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        ItemImageBooking(id: id)));
                            onGoBack();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}

Future<void> showPickupOtpBottomSheet({
  required BuildContext context,
  required String id,
}) async {
  final TextEditingController pickUpOtpText = TextEditingController();

  await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: StatefulBuilder(
          builder: (context, setBottomSheetState) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Enter OTP'.translate(context),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Enter the pickup OTP given by the vendor"
                        .translate(context),
                    style: plusJakartaRegular(context).copyWith(
                      color: getColorBasedOnActiveModuleId(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Pinput(
                    length: 4,
                    controller: pickUpOtpText,
                    keyboardType: TextInputType.number,
                    mainAxisAlignment: MainAxisAlignment.center,
                    defaultPinTheme: PinTheme(
                      width: 50,
                      height: 50,
                      textStyle: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border:
                            Border.all(color: getColorBasedOnActiveModuleId()),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  CustomsButtons(
                    text: "Submit".translate(context),
                    backgroundColor: getColorBasedOnActiveModuleId(),
                    onPressed: () async {
                      if (pickUpOtpText.text.isEmpty) {
                        showErrorToastMessage(
                            "Please fill the OTP".translate(context));
                        return;
                      }

                      context.read<BookingCubit>().updateItemReceivedStatus(
                            bookingId: id,
                            otp: pickUpOtpText.text,
                          );

                      Navigator.pop(context); // bottom sheet band karna
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}
