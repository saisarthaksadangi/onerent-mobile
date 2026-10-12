import 'package:flutter/material.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/core/extensions/workspace.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import 'package:unibooker_classify/domain/entities/get_item_prices.dart';
import 'booking_summary_shared.dart';

Widget buildPriceBreakdownWithShimmer(
  BuildContext context,
  ColorNotifires notifires,
  bool isLoading,
  GetItemPrices? getItemPrices,
) {
  if (isLoading) {
    return buildPriceBreakdownShimmer(context, notifires);
  }

  if (getItemPrices == null) {
    return const SizedBox();
  }

  return buildPriceBreakdownContent(context, notifires, getItemPrices);
}

Widget buildPriceBreakdownShimmer(
  BuildContext context,
  ColorNotifires notifires,
) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    width: MediaQuery.of(context).size.width,
    decoration: BoxDecoration(
      color: notifires.getboxcolor,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildPriceRowShimmer(),
          buildPriceRowShimmer(),
          buildPriceRowShimmer(),
          buildPriceRowShimmer(),
          const SizedBox(height: 10),
          Divider(color: icySilver),
          const SizedBox(height: 5),
          buildPriceRowShimmer(isBold: true),
        ],
      ),
    ),
  );
}

Widget buildPriceRowShimmer({bool isBold = false}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        buildShimmerLoader(height: 16, width: 120),
        const Spacer(),
        buildShimmerLoader(height: 16, width: 60),
      ],
    ),
  );
}

Widget buildPriceBreakdownContent(
  BuildContext context,
  ColorNotifires notifires,
  GetItemPrices getItemPrices,
) {
  return buildClassicSectionContainer(
    context: context,
    notifires: notifires,
    title: "Price Details".translate(context),
    icon: Icons.receipt_long_rounded,
    accentColor: const Color(0xFFF29F38),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildPriceRow(
          context,
          "${"Price".translate(context)} (${getItemPrices.data!.totalNights ?? ""} "
              "${(int.tryParse(getItemPrices.data!.totalNights ?? "0") ?? 0) > 1 ? "days".translate(context) : "day".translate(context)})",
          "${currency ?? ''} ${getItemPrices.data!.priceBeforeDiscount ?? ''}",
          notifires.getDarkNeutralWhiteColor,
          notifires.getGrey2whiteColor,
        ),
        if (getItemPrices.data!.discountPrice != "0")
          buildPriceRow(
            context,
            getItemPrices.data!.discountType!,
            "- $currency ${getItemPrices.data!.discountPrice!}",
            notifires.getDarkNeutralWhiteColor,
            notifires.getGrey2whiteColor,
          ),
        if (getItemPrices.data!.couponDiscount != "0")
          buildPriceRow(
            context,
            "${"Coupon".translate(context)} (${getItemPrices.data!.couponCode ?? "NA"})",
            "- $currency ${getItemPrices.data!.couponDiscount}",
            notifires.getDarkNeutralWhiteColor,
            notifires.getGrey2whiteColor,
          ),
        if (getItemPrices.data!.serviceCharge != "0")
          buildPriceRow(
            context,
            "Service Charge".translate(context),
            "$currency ${getItemPrices.data!.serviceCharge!}",
            notifires.getDarkNeutralWhiteColor,
            notifires.getGrey2whiteColor,
          ),
        if (getItemPrices.data!.cleaningCharge != "0")
          buildPriceRow(
            context,
            "Cleaning Charge".translate(context),
            "$currency ${getItemPrices.data!.cleaningCharge!}",
            notifires.getDarkNeutralWhiteColor,
            notifires.getGrey2whiteColor,
          ),
        if (getItemPrices.data!.tax != "0")
          buildPriceRow(
            context,
            "Tax".translate(context),
            "$currency ${getItemPrices.data!.tax.toStringAsFixed(2)}",
            notifires.getDarkNeutralWhiteColor,
            notifires.getGrey2whiteColor,
          ),
        if (getItemPrices.data!.walletAmount != "0")
          buildPriceRow(
            context,
            "Wallet".translate(context),
            "$currency ${getItemPrices.data!.walletAmount!}",
            notifires.getDarkNeutralWhiteColor,
            notifires.getGrey2whiteColor,
          ),
        const SizedBox(height: 6),
        Divider(
          height: 1,
          color: notifires.getGrey3whiteColor.withValues(alpha: .14),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: getColorBasedOnActiveModuleId().withValues(alpha: .075),
            borderRadius: BorderRadius.circular(12),
          ),
          child: buildPriceRow(
            context,
            "Total Price".translate(context),
            "$currency ${getItemPrices.data!.payableAmount ?? "0.00"}",
            notifires.getDarkNeutralWhiteColor,
            getColorBasedOnActiveModuleId(),
            isBold: true,
            removeBottomPadding: true,
          ),
        ),
      ],
    ),
  );
}

Widget buildPriceRow(
    BuildContext context, String label, String value, Color labelColor, Color valueColor,
    {bool isBold = false, bool removeBottomPadding = false}) {
  return Padding(
    padding: EdgeInsets.only(bottom: removeBottomPadding ? 0 : 9),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: isBold
                ? plusJakartaMedium(context)
                    .copyWith(fontSize: 13, color: labelColor)
                : plusJakartaRegular(context)
                    .copyWith(fontSize: 12, color: labelColor),
          ),
        ),
        Text(
          value,
          style: isBold
              ? plusJakartaMedium(context)
                  .copyWith(fontSize: 13, color: valueColor)
              : plusJakartaRegular(context).copyWith(
                  fontSize: 12,
                  color: valueColor,
                ),
        ),
      ],
    ),
  );
}
