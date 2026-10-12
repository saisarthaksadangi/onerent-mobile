import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/core/extensions/workspace.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import 'package:unibooker_classify/presentation/cubits/user/home/general_cubit.dart';
import 'package:unibooker_classify/presentation/screens/auth/login_screen.dart';
import 'package:unibooker_classify/presentation/screens/user/Item_detail/item_check_avaliablity.dart';
import 'package:url_launcher/url_launcher.dart';
import '../item_detail_screen.dart';

Widget buildBottomBar(
  BuildContext context,
  ColorNotifires notifiers,
  ItemDetailScreen widget,
) {
  final serviceType = widget.itemInfo?.serviceType;
  // Compact elevated checkout surface with responsive action space.
  return Container(
    decoration: BoxDecoration(
      color: notifiers.getboxcolor,
      border: Border(
        top: BorderSide(
          color: getColorBasedOnActiveModuleId().withValues(alpha: .10),
          width: .7,
        ),
      ),
      boxShadow: [
        BoxShadow(
          color: notifiers.getPureBlackWhiteColor.withValues(alpha: .06),
          blurRadius: 12,
          offset: const Offset(0, -3),
        ),
      ],
    ),
    child: BottomAppBar(
      elevation: 0,
      surfaceTintColor: notifiers.getboxcolor,
      color: notifiers.getboxcolor,
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Align(
        alignment: Alignment.center,
        child: SizedBox(
          width: Dimensions.containerWidth,
          child: Row(
            children: [
              buildPriceSection(context, notifiers, widget),
              const Spacer(),
              if (loginModel?.data?.id.toString() != widget.itemInfo?.hostId)
                buildActionButtons(context, notifiers, serviceType, widget),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget buildPriceSection(
  BuildContext context,
  ColorNotifires notifiers,
  ItemDetailScreen widget,
) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        "Price".translate(context),
        style: plusJakartaRegular(context).copyWith(
          fontSize: 14,
          color: notifiers.getFooterGrayWhiteColor,
        ),
      ),
      const SizedBox(height: 2),
      Row(
        children: [
          Text(
            "${currency ?? ''} ${widget.price ?? '0'} ",
            style: plusJakartaBold(context).copyWith(
              color: getColorBasedOnActiveModuleId(),
              fontSize: 18,
            ),
          ),
          Text(
            widget.itemInfo?.serviceType == "booking"
                ? " / day".translate(context)
                : " / ${widget.itemInfo?.serviceType ?? ''}",
            style: regular2(context).copyWith(
              color: notifiers.getGrey3whiteColor,
              fontSize: 12,
            ),
          ),
        ],
      ),
    ],
  );
}

Widget buildActionButtons(
  BuildContext context,
  ColorNotifires notifiers,
  String? serviceType,
  ItemDetailScreen widget,
) {
  if (serviceType == "sale" || serviceType == "rent") {
    return Row(
      children: [
        buildActionButton(
          Icons.call,
          () => launchUrl(Uri.parse('tel:${widget.itemInfo!.hostPhone}')),
          notifiers,
        ),
        const SizedBox(width: 10),
        buildActionButton(
          Icons.email,
          () => launchUrl(Uri.parse('mailto:${widget.itemInfo!.hostEmail}')),
          notifiers,
        ),
      ],
    );
  } else if (serviceType == "booking" && token.isNotEmpty) {
    return SizedBox(
      height: 46,
      child: ElevatedButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CheckAvailability(
              idFeatured: widget.id,
              hostId: widget.itemInfo!.hostId,
              hostFirstname: widget.itemInfo!.hostFirstName,
              itemId: widget.id,
              itemTitle: widget.itemName,
              imageUrl: widget.itemImage,
              itemRating: widget.itemRating,
              address: widget.address,
              rulesList: widget.itemInfo!.rules,
              cancellationTitle: widget.itemInfo!.cancellationReasonTitle,
              cancellationDescription:
                  widget.itemInfo!.cancellationReasonDescription,
              distance: widget.distance,
            ),
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: getColorBasedOnActiveModuleId(),
          foregroundColor: whiteColor,
          elevation: 2,
          shadowColor: getColorBasedOnActiveModuleId().withValues(alpha: .22),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          'Check Availability'.translate(context),
          style: plusJakartaSemiBold(context).copyWith(
            color: whiteColor,
            fontSize: 11,
          ),
        ),
      ),
    );
  } else if ((context.watch<UserTokenCubit>().state.value ?? "").isEmpty) {
    return SizedBox(
      height: 46,
      child: ElevatedButton(
        onPressed: () {
          LoginRequiredDialog.show(
            context,
            onLogin: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LoginScreen(
                    fromInside: true,
                  ),
                ),
              );
            },
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: getColorBasedOnActiveModuleId(),
          foregroundColor: whiteColor,
          elevation: 2,
          shadowColor: getColorBasedOnActiveModuleId().withValues(alpha: .22),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          'Check Availability'.translate(context),
          style: plusJakartaSemiBold(context).copyWith(
            color: whiteColor,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
  return const SizedBox();
}

Widget buildActionButton(
    IconData icon, VoidCallback onPressed, ColorNotifires notifiers) {
  return Container(
    height: 40,
    width: 40,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: getColorBasedOnActiveModuleId().withValues(alpha: .09),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: getColorBasedOnActiveModuleId().withValues(alpha: .16),
        width: .7,
      ),
      boxShadow: [
        BoxShadow(
          color: getColorBasedOnActiveModuleId().withValues(alpha: .10),
          blurRadius: 7,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: IconButton(
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(height: 40, width: 40),
      icon: Icon(
        icon,
        color: getColorBasedOnActiveModuleId(),
        size: 18,
      ),
    ),
  );
}
