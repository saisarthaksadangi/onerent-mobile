import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/profile/profile_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/booking/book_item_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/booking/get_booking_data_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/check_availability/check_availability_cubit.dart';
import 'package:unibooker_classify/presentation/screens/user/payment_screen/payment_screen.dart';
import '../../../../../core/services/data_store.dart';
import '../../../../../domain/entities/login_model.dart' as logmod;
import '../../../../../core/extensions/workspace.dart';
import '../../../../../core/utils/common_widgets.dart';
import '../../../../../core/utils/theme/project_colors.dart';
import '../../../../../core/utils/theme/theme_style.dart';
import '../../../../../domain/entities/get_item_prices.dart';
import '../../../../../domain/entities/item_details_model.dart';
import '../../../../../domain/entities/login_model.dart';
 import '../../../../cubits/user/wallet/wallet_cubit.dart';
import '../../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../../../widgets/user/project_bar.dart';
import 'widgets/booking_summary_shared.dart';
import 'widgets/booking_item_card.dart';
import 'widgets/booking_date_time_section.dart';
import 'widgets/booking_price_breakdown.dart';
import 'widgets/booking_policy_cards.dart';

class ItemsBookingSummeryScreen extends StatefulWidget {
  final dynamic idFeatured;
  final dynamic startTime;
  final dynamic endTime;
  final int? totalNight;
  final ItemDetails? itemDetails;
  final dynamic itemId;
  final dynamic hostFirstname;
  final dynamic hostId;
  final dynamic itemTitle;
  final dynamic imageUrl;
  final dynamic itemRating;
  final dynamic address;
  final dynamic distance;
  final List<dynamic>? rulesList;
  final dynamic cancellationTitle;
  final dynamic cancellationDescription;
  final dynamic startDate;
  final dynamic endDate;

  const ItemsBookingSummeryScreen({
    super.key,
    this.idFeatured,
    required this.startTime,
    required this.endTime,
    this.totalNight,
    this.itemDetails,
    required this.itemId,
    this.hostFirstname,
    required this.hostId,
    required this.itemTitle,
    required this.imageUrl,
    required this.itemRating,
    required this.address,
    this.distance,
    this.rulesList,
    required this.cancellationTitle,
    required this.cancellationDescription,
    required this.startDate,
    required this.endDate,
  });

  @override
  State<ItemsBookingSummeryScreen> createState() =>
      _ItemsBookingSummeryScreenState();
}

class _ItemsBookingSummeryScreenState extends State<ItemsBookingSummeryScreen> {
  final TextEditingController _couponController = TextEditingController();
  final ValueNotifier<bool> _isCouponFieldNotEmpty = ValueNotifier(false);

  GetItemPrices? _getItemPrices;
  bool _switchWallet = false;
  bool _isLoading = false;
  bool _isCouponLoading = false;
  bool _isCouponApplied = false;
  bool _isApplyingCouponRequest = false;
  String _appliedCouponCode = "";

  @override
  void initState() {
    super.initState();

    _couponController.addListener(() {
      final currentCoupon = _couponController.text.trim();
      _isCouponFieldNotEmpty.value = currentCoupon.isNotEmpty;

      // Mark coupon as not applied when user edits the field after applying.
      if (_isCouponApplied && currentCoupon != _appliedCouponCode) {
        setState(() {
          _isCouponApplied = false;
        });
      }
    });

    _loadInitialData();
  }

  void _loadInitialData() {
    if (token.isNotEmpty) {
      context.read<GetBookingDataCubit>().getBookingSummery(
            itemId: widget.itemId.toString(),
            startTime: widget.startTime,
            endTime: widget.endTime,
            startDate: widget.startDate,
            endDate: widget.endDate,
            walletAmount: "",
            couponCode: "",
          );

      context.read<UserWalletDataCubit>().getWallet();
    }
  }

  void _handleBooking() {
    if ((loginModel?.data?.firstName ?? "").isEmpty) {
      profileUpdate(context);
      return;
    }

    final bool shouldUseCoupon =
        _isCouponApplied && _appliedCouponCode.trim().isNotEmpty;

    context.read<BookItemCubit>().bookMethod(
          itemId: widget.itemId.toString(),
          checkIn: widget.startDate,
          checkOut: widget.endDate,
          totalDayNight: _getItemPrices!.data!.totalNights!.toString(),
          perNight: _getItemPrices!.data!.pricePerNight!.toString(),
          bookFor: "",
          hostId: widget.hostId,
          serviceCharge: _getItemPrices!.data!.serviceCharge!.toString(),
          serviceMoney: "",
          ivaText: _getItemPrices!.data!.tax!.toString(),
          total: _getItemPrices!.data!.grossPrice!.toString(),
          currencyCode: currency,
          paymentMethod: 'stripe',
          wallAmount: _getItemPrices!.data!.walletAmount!.toString(),
          totalGuest: "",
          couponCode: shouldUseCoupon ? _appliedCouponCode : "",
          discountPrice: _getItemPrices!.data!.discountPrice!.toString(),
          couponDiscount: shouldUseCoupon
              ? _getItemPrices!.data!.couponDiscount!.toString()
              : "0",
          discountType: shouldUseCoupon
              ? _getItemPrices!.data!.discountType!.toString()
              : "",
          cleaningCharges: _getItemPrices!.data!.cleaningCharge!.toString(),
          selectedStartTime: context.read<SelectedStartTimeCubit>().state,
          selectedEndTime: context.read<SelectedEndTimeCubit>().state,
          context: context,
          basePrice: _getItemPrices!.data!.priceBeforeDiscount!.toString(),
        );
  }

  @override
  void dispose() {
    _couponController.dispose();
    _couponFocusNode.dispose();
    _isCouponFieldNotEmpty.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifires = Provider.of<ColorNotifires>(context, listen: true);

    return Align(
      alignment: Alignment.center,
      child: SizedBox(
        width: Dimensions.containerWidth,
        child: Scaffold(
          backgroundColor: notifires.getbgcolor,
          appBar: CustomAppBars(
            title: "Confirm and pay".translate(context),
            backgroundColor: getColorBasedOnActiveModuleId(),
            titleColor: whiteColor,
          ),
          body: token.isEmpty
              ? Center(child: notLoginWidget(context))
              : _buildBookingSummaryContent(notifires),
        ),
      ),
    );
  }

  Widget _buildBookingSummaryContent(ColorNotifires notifires) {
    return BlocConsumer<GetBookingDataCubit, GetBookingDataState>(
      listener: (context, state) {
        if (state is GetBookingSuccessState) {
          setState(() {
            _getItemPrices = state.getItemPrices;
            _isLoading = false;

            if (_isApplyingCouponRequest) {
              final trimmedCoupon = _couponController.text.trim();
              _isCouponApplied = trimmedCoupon.isNotEmpty;
              _appliedCouponCode = trimmedCoupon;
              _isCouponLoading = false;
              _isApplyingCouponRequest = false;
            }
          });
        } else if (state is GetBookingFailureState) {
          setState(() {
            _isLoading = false;

            if (_isApplyingCouponRequest) {
              _isCouponApplied = false;
              _appliedCouponCode = "";
              _isCouponLoading = false;
              _isApplyingCouponRequest = false;
            }
          });
          showErrorToastMessage(state.error);
        } else if (state is GetBookingLoadingState) {
          setState(() {
            _isLoading = true;
          });
        }
      },
      builder: (context, state) {
        return BlocBuilder<MyProfileCubit, MyProfileState>(
          builder: (context, profileState) {
            if (profileState is MyProfileSuccess) {
              loginModel = LoginModel(
                  data: logmod.Data.fromJson(
                      profileState.updateProfile.data!.user!.toJson()));
              UserData()
                  .saveLoginData("UserData", jsonEncode(loginModel!.toJson()));
              context.read<MyProfileCubit>().clear();
            }

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  buildItemCard(context, notifires, widget),
                  buildDateTimeSection(context, notifires, widget),
                  _buildCouponSection(notifires),
                  _buildWalletSectionWithShimmer(notifires),
                  buildPriceBreakdownWithShimmer(
                      context, notifires, _isLoading, _getItemPrices),
                  buildCancellationPolicyCard(context, notifires, widget),
                  if (widget.rulesList?.isNotEmpty ?? false)
                    buildRulesCard(context, notifires, widget),
                  _buildPaymentButtonWithShimmer(notifires),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  FocusNode _couponFocusNode = FocusNode();

  Widget _buildCouponSection(ColorNotifires notifires) {
    return buildClassicSectionContainer(
      context: context,
      notifires: notifires,
      title: "Coupon Code".translate(context),
      icon: Icons.local_offer_rounded,
      accentColor: getColorBasedOnActiveModuleId(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 48,
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              color: notifires.getbgcolor.withValues(alpha: .48),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: _isCouponApplied
                    ? getColorBasedOnActiveModuleId().withValues(alpha: .35)
                    : notifires.getGrey3whiteColor.withValues(alpha: .18),
              ),
            ),
            child: Row(
              children: [
                const SizedBox(width: 12),
                Icon(
                  _isCouponApplied
                      ? Icons.check_circle_rounded
                      : Icons.confirmation_number_outlined,
                  size: 17,
                  color: getColorBasedOnActiveModuleId(),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: TextField(
                    focusNode: _couponFocusNode,
                    controller: _couponController,
                    style: regular2(context).copyWith(
                      color: notifires.getGrey2whiteColor,
                      fontSize: 12,
                    ),
                    decoration: InputDecoration.collapsed(
                      hintText: "coupon code".translate(context),
                      hintStyle: regular2(context).copyWith(
                        fontSize: 11,
                        color: notifires.getFooterGrayWhiteColor,
                      ),
                    ),
                  ),
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: _isCouponFieldNotEmpty,
                  builder: (context, isNotEmpty, child) {
                    if (!isNotEmpty) return const SizedBox();

                    return InkWell(
                      onTap: _isCouponLoading
                          ? null
                          : () async {
                              final walletState =
                                  context.read<UserWalletDataCubit>().state;
                              final walletAmount = _switchWallet &&
                                      walletState is UserWalletDataSuccess
                                  ? walletState
                                          .userWallet?.data?.walletBalance ??
                                      ""
                                  : "";

                              setState(() {
                                _isCouponLoading = true;
                                _isApplyingCouponRequest = true;
                              });
                              if (_isCouponApplied) {
                                _couponController.clear();
                                _isCouponApplied = false;
                                _couponFocusNode.unfocus();
                                setState(() {
                                  _isCouponLoading = false;
                                  _isApplyingCouponRequest = false;
                                });
                              }

                              await getData(
                                _couponController.text.trim(),
                                walletAmount,
                              );
                            },
                      child: Container(
                        height: 38,
                        width: 82,
                        margin: const EdgeInsets.only(right: 5),
                        decoration: BoxDecoration(
                          color: _isCouponLoading
                              ? Colors.grey
                              : _isCouponApplied
                                  ? redColor
                                  : getColorBasedOnActiveModuleId(),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: _isCouponLoading
                              ? SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: whiteColor,
                                  ),
                                )
                              : _isCouponApplied
                                  ? Text(
                                      'Remove'.translate(context),
                                      style: poppinsMedium(context).copyWith(
                                        color: whiteColor,
                                        fontSize: 11,
                                      ),
                                    )
                                  : Text(
                                      'Apply'.translate(context),
                                      style: poppinsMedium(context).copyWith(
                                        color: whiteColor,
                                        fontSize: 11,
                                      ),
                                    ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          if (_isCouponApplied) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  size: 14,
                  color: Color(0xFF28A86B),
                ),
                const SizedBox(width: 6),
                Text(
                  "Coupon applied".translate(context),
                  style: plusJakartaMedium(context).copyWith(
                    fontSize: 10,
                    color: const Color(0xFF28A86B),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWalletSectionWithShimmer(ColorNotifires notifires) {
    return BlocBuilder<UserWalletDataCubit, UserWalletDataState>(
      builder: (context, walletState) {
        if (walletState is UserWalletDataLoading) {
          return _buildWalletShimmer(notifires);
        }

        if (walletState is UserWalletDataSuccess) {
          final walletModel = walletState.userWallet;
          final balance = walletModel?.data?.walletBalance ?? "0";
          final hasBalance = balance != "0" && balance != "0.00";

          if (!hasBalance) return const SizedBox();

          return _buildWalletContent(notifires, balance);
        }

        return const SizedBox();
      },
    );
  }

  Widget _buildWalletShimmer(ColorNotifires notifires) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: notifires.getboxcolor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildShimmerLoader(height: 20, width: 120),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                buildShimmerLoader(height: 42, width: 42),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildShimmerLoader(height: 14, width: 100),
                      const SizedBox(height: 8),
                      buildShimmerLoader(height: 20, width: 80),
                    ],
                  ),
                ),
                buildShimmerLoader(height: 30, width: 50),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletContent(ColorNotifires notifires, String balance) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: notifires.getboxcolor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: getColorBasedOnActiveModuleId().withValues(alpha: 0.18),
          width: 0.7,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .035),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 30,
                width: 30,
                decoration: BoxDecoration(
                  color: getColorBasedOnActiveModuleId().withValues(alpha: .11),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.account_balance_wallet_rounded,
                  color: getColorBasedOnActiveModuleId(),
                  size: 16,
                ),
              ),
              const SizedBox(width: 9),
              Text(
                "Wallet Payment".translate(context),
                style: plusJakartaSemiBold(context).copyWith(
                  color: notifires.getPureBlackWhiteColor,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: const Color(0xFF2BB7A9).withValues(alpha: .065),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: getColorBasedOnActiveModuleId().withValues(alpha: .16),
                width: 0.6,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    color:
                        getColorBasedOnActiveModuleId().withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    Icons.savings_rounded,
                    color: getColorBasedOnActiveModuleId(),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Available Balance".translate(context),
                        style: regular2(context).copyWith(
                          color: notifires.getGrey1whiteColor,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "$currency $balance",
                        style: boldstyle(context).copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: getColorBasedOnActiveModuleId(),
                        ),
                      ),
                    ],
                  ),
                ),
                _isLoading
                    ? SizedBox(
                        height: 30,
                        width: 30,
                        child: CircularProgressIndicator(
                          color: getColorBasedOnActiveModuleId(),
                        ))
                    : Transform.scale(
                        scale: 0.8,
                        child: Switch(
                          activeColor: getColorBasedOnActiveModuleId(),
                          inactiveThumbColor: Colors.grey.shade400,
                          activeTrackColor: getColorBasedOnActiveModuleId()
                              .withValues(alpha: 0.3),
                          inactiveTrackColor: Colors.grey.shade300,
                          value: _switchWallet,
                          onChanged: (onChanged) async {
                            if (balance == "0" || balance == "0.00") {
                              showErrorToastMessage(
                                  "Wallet balance is 0".translate(context));
                              return;
                            }

                            final appliedCoupon =
                                _isCouponApplied ? _appliedCouponCode : "";

                            if (onChanged) {
                              await getData(appliedCoupon, balance);
                            } else {
                              await getData(appliedCoupon, "0");
                            }

                            setState(() => _switchWallet = onChanged);
                          },
                        ),
                      ),
              ],
            ),
          ),
          if (_getItemPrices?.data?.remainingWalletBalance != '0' &&
              _switchWallet) ...[
            const SizedBox(height: 10),
            Center(
              child: Text(
                "Remaining Balance: $currency ${_getItemPrices?.data?.remainingWalletBalance ?? "0"}"
                    .translate(context),
                style: regular2(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: notifires.getGrey1whiteColor,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentButtonWithShimmer(ColorNotifires notifires) {
    if (_isLoading) {
      return Container(
        width: MediaQuery.of(context).size.width,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: buildShimmerLoader(height: 50, width: double.infinity),
        ),
      );
    }

    return _buildPaymentButton(notifires);
  }

  Widget _buildPaymentButton(ColorNotifires notifires) {
    return BlocListener<BookItemCubit, BookItemState>(
      listener: (context, state) {
        if (state is BookItemLoadingState) {
          Widgets.showLoader(context);
        } else if (state is BookItemSuccessState) {
          Widgets.hideLoder(context);
          goTo(PaymentScreen(
            url: state.url,
            bookingId: state.bookingId.toString(),
          ));
        } else if (state is BookItemFailureState) {
          showErrorToastMessage(state.error);
          Widgets.hideLoder(context);
        }
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        padding: const EdgeInsets.all(14),
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
          color: notifires.getboxcolor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: notifires.getGrey3whiteColor.withValues(alpha: .14),
            width: .7,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .045),
              blurRadius: 16,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 30,
                  width: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFF28A86B).withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    Icons.lock_rounded,
                    color: Color(0xFF28A86B),
                    size: 15,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Secure checkout".translate(context),
                        style: plusJakartaSemiBold(context).copyWith(
                          fontSize: 12,
                          color: notifires.getPureBlackWhiteColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Your payment information is protected"
                            .translate(context),
                        style: plusJakartaRegular(context).copyWith(
                          fontSize: 10,
                          color: notifires.getFooterGrayWhiteColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            BlocBuilder<UserCubit, UserState>(builder: (context, userState) {
              return CustomsButtons(
                onPressed: _getItemPrices == null ? () {} : _handleBooking,
                text: paymentStatus == "Inactive"
                    ? "Confirm".translate(context)
                    : "Pay now".translate(context),
                backgroundColor: _getItemPrices == null
                    ? Colors.grey
                    : getColorBasedOnActiveModuleId(),
              );
            }),
          ],
        ),
      ),
    );
  }

  // Helper method to reload data
  Future<void> getData(String coupon, String wallet) async {
    await context.read<GetBookingDataCubit>().getBookingSummery(
          itemId: widget.itemId.toString(),
          startTime: widget.startTime,
          endTime: widget.endTime,
          startDate: widget.startDate,
          endDate: widget.endDate,
          walletAmount: wallet,
          couponCode: coupon,
        );
  }
}
