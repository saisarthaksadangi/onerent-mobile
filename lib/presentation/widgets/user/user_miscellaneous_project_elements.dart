import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/auth/logout_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/check_availability/check_availability_cubit.dart';
import 'package:unibooker_classify/presentation/widgets/user/project_bar.dart';

import '../../../core/extensions/workspace.dart';
import '../../../core/utils/common_widgets.dart';
import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';
import '../../../domain/entities/login_model.dart';
import '../../cubits/auth/delete_account_cubit.dart';
import '../../cubits/user/home/bottom_bar_cubit.dart';
import '../../screens/seller/request_admin_to_become_host.dart';
import '../../screens/seller/switch_splash_screen.dart';
import 'form_validation.dart';

class CustomToastMessages extends StatefulWidget {
  final String message;
  final bool? error;

  const CustomToastMessages({
    super.key,
    required this.message,
    this.error,
  });

  @override
  _CustomToastMessagesState createState() => _CustomToastMessagesState();
}

class _CustomToastMessagesState extends State<CustomToastMessages>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isError = widget.error ?? false;
    final Color color = isError ? redColor : gradientColor;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Material(
          color: Colors.transparent,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                margin:
                    const EdgeInsets.only(top: 20), // Space for floating text
                decoration: BoxDecoration(
                  color: whiteColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: color.withValues(alpha: 0.1),
                      child: Icon(
                        isError ? Icons.warning_amber : Icons.check,
                        size: 16,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.message.translate(context),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => BotToast.removeAll(),
                      child: CircleAvatar(
                        backgroundColor: color,
                        radius: 14,
                        child: Icon(
                          Icons.close,
                          color: whiteColor,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Floating "Error!" or "Success!" text
              Positioned(
                top: 0,
                left: 16,
                child: Text(
                  isError
                      ? "Error!".translate(context)
                      : "Success!".translate(context),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: color.withValues(alpha: 0.9),
                    shadows: [
                      Shadow(
                        color: whiteColor.withValues(alpha: 0.9),
                        blurRadius: 5,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BackIconButton extends StatelessWidget {
  final Color backgroundColor;
  final Color iconColor;
  final double padding;
  final VoidCallback? onTap;

  const BackIconButton({
    super.key,
    this.backgroundColor = Colors.white,
    this.iconColor = Colors.black,
    this.padding = 8,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => Navigator.pop(context),
      child: Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: Offset(2, 2),
            ),
          ],
        ),
        child: Icon(
          Icons.arrow_back,
          color: iconColor,
        ),
      ),
    );
  }
}

showErrorToastMessage(message) {
  BotToast.showCustomText(
    toastBuilder: (toastBuilder) {
      return CustomToastMessages(
        message: message.toString(),
        error: true,
      );
    },
  );
}

showToastMessage(message) {
  BotToast.showCustomText(
    toastBuilder: (_) => CustomToastMessages(
      message: message,
    ),
    duration: const Duration(seconds: 3),
    align: Alignment.bottomCenter,
  );
}

buildShowDialog(BuildContext context) {
  return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Center(
            child: Image.asset(
          'assets/images/loader.gif',
          color: getColorBasedOnActiveModuleId(),
        ));
      });
}

class Widgets {
  static bool isLoadingShowing = false;

  static void showLoader(BuildContext context) async {
    if (isLoadingShowing) {
      return;
    }
    isLoadingShowing = true;
    showDialog(
        context: context,
        barrierDismissible: false,
        useSafeArea: true,
        builder: (BuildContext context) {
          return AnnotatedRegion(
            value: SystemUiOverlayStyle(
              statusBarColor: Colors.black.withValues(alpha: 0),
            ),
            child: SafeArea(
              child: PopScope(
                canPop: false,
                onPopInvokedWithResult: (didPop, result) {
                  return;
                },
                child: Center(
                    child: Image.asset(
                  'assets/images/loader_new.gif',
                  color: getColorBasedOnActiveModuleId(),
                  height: 50,
                  width: 50,
                )),
              ),
            ),
          );
        });
  }

  static void hideLoder(BuildContext context) {
    if (isLoadingShowing) {
      isLoadingShowing = false;
      Navigator.of(context).pop();
    }
  }
}

bottomSheet(context) {
  return SizedBox(
    height: 400,
    child: Column(
      children: [
        const SizedBox(
          height: 5,
        ),
        Container(
          height: 4,
          width: 60,
          decoration: BoxDecoration(
              color: grey4, borderRadius: BorderRadius.circular(12)),
        ),
        const SizedBox(
          height: 20,
        ),
        Image.asset(
          "assets/images/userNot.png",
          width: 200,
          height: 200,
        ),
        Text(
          'User not exist'.translate(context),
          style: heading_02.copyWith(color: grey1),
        ),
        const SizedBox(
          height: 10,
        ),
        Text(
          "Do you want to Sign Up".translate(context),
          style: regular_2,
        ),
        const SizedBox(
          height: 35,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              child: Container(
                padding: const EdgeInsets.only(
                    left: 32, right: 32, top: 14, bottom: 14),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13), color: grey5),
                child: Text("Cancel".translate(context!),
                    style: heading_03.copyWith(color: grey2)),
              ),
            ),
            const SizedBox(
              width: 50,
            ),
            InkWell(
              onTap: () {
                // Get.toNamed(WebRoutes.signUpScreen);
              },
              child: Container(
                padding: const EdgeInsets.only(
                    left: 32, right: 32, top: 14, bottom: 14),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13), color: themeColor),
                child: Text("Sign Up".translate(context!),
                    style: heading_03.copyWith(color: whiteColor)),
              ),
            ),
          ],
        )
      ],
    ),
  );
}

class PasswordStrengthIndicator extends StatelessWidget {
  final double strengthPercentage;
  const PasswordStrengthIndicator(this.strengthPercentage, {super.key});

  @override
  Widget build(BuildContext context) {
    Color strengthColor;
    if (strengthPercentage >= 75) {
      strengthColor = Colors.green;
    } else if (strengthPercentage >= 50) {
      strengthColor = Colors.orange;
    } else {
      strengthColor = acentColor;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        PasswordStrengthContainer(
            color: strengthPercentage >= 25
                ? strengthColor
                : notifires.getGrey5whiteColor),
        const SizedBox(
          width: 5,
        ),
        PasswordStrengthContainer(
            color: strengthPercentage >= 50
                ? strengthColor
                : notifires.getGrey5whiteColor),
        const SizedBox(
          width: 5,
        ),
        PasswordStrengthContainer(
            color: strengthPercentage >= 75
                ? strengthColor
                : notifires.getGrey5whiteColor),
        const SizedBox(
          width: 5,
        ),
        PasswordStrengthContainer(
            color: strengthPercentage >= 90
                ? strengthColor
                : notifires.getGrey5whiteColor),
        const SizedBox(
          width: 15,
        ),
        Text(
          strengthPercentage < 25
              ? "Very Poor"
              : strengthPercentage < 70
                  ? "Weak"
                  : 'Strong'.translate(context),
          style: regular3(context)
              .copyWith(color: notifires.getGrey2whiteColor, fontSize: 16),
        )
      ],
    );
  }
}

class PasswordStrengthContainer extends StatelessWidget {
  final Color color;
  const PasswordStrengthContainer({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      width: 50,
      height: 8,
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(30)),
      duration: const Duration(milliseconds: 300),
    );
  }
}

class HeaderTextWidget extends StatelessWidget {
  final String headingText;

  const HeaderTextWidget({super.key, required this.headingText});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                headingText.translate(context),
                style: robotoSemiBold(context).copyWith(
                    color: getColorBasedOnActiveModuleId(), fontSize: 16),
              ),
            ],
          ),
        )
      ],
    );
  }
}

class ForwardActionTile extends StatelessWidget {
  final VoidCallback onTap;
  final String bookingText;
  final TextStyle textStyle;
  final IconData leadingIcon; // Added this for dynamic icon
  final Color iconColor; // Added this for dynamic icon color

  ForwardActionTile({
    required this.onTap,
    this.bookingText = "", // You can provide default values if needed.
    required this.textStyle,
    this.leadingIcon = Icons.calendar_month, // Default icon
    this.iconColor = Colors.black, // Default color
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(left: 5, right: 5),
        child: Container(
          height: 65,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: notifires.getBoxColor,
              borderRadius: BorderRadius.circular(13)),
          child: Row(
            children: [
              const SizedBox(
                width: 15,
              ),
              Icon(
                leadingIcon,
                color: notifires.getGrey3whiteColor,
                size: 24,
              ),
              const SizedBox(
                width: 15,
              ),
              Text(
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                bookingText.translate(context).length > 28
                    ? '${bookingText.translate(context).substring(0, 25)}...'
                    : bookingText.translate(context),
                style: regular3(context).copyWith(
                    color: notifires.getGrey2whiteColor, fontSize: 16),
              ),
              const Spacer(),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: notifires.getGrey4whiteColor,
              ),
              const SizedBox(
                width: 20,
              )
            ],
          ),
        ),
      ),
    );
  }
}

class TimePickerPopup extends StatefulWidget {
  final String hintText;
  final List<String> timesList;
  final Function(String) onSelected;
  final Color checkmarkColor;
  final String? initialValue;

  const TimePickerPopup({
    super.key,
    required this.timesList,
    required this.onSelected,
    this.hintText = 'Select Time',
    required this.checkmarkColor,
    this.initialValue,
  });

  @override
  _TimePickerPopupState createState() => _TimePickerPopupState();
}

class _TimePickerPopupState extends State<TimePickerPopup> {
  @override
  void initState() {
    super.initState();
    if (widget.initialValue != null &&
        widget.timesList.contains(widget.initialValue)) {
      context
          .read<SelectedStartTimeCubit>()
          .setSelectedStartTime(widget.initialValue!);
    } else if (widget.timesList.isNotEmpty) {
      context
          .read<SelectedStartTimeCubit>()
          .setSelectedStartTime(widget.timesList.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SelectedStartTimeCubit, String>(
      builder: (context, selectedStartTime) {
        return GestureDetector(
          onTap: () {
            String startDate = context.read<StartDateCubit>().state;
            if (startDate.isEmpty) {
              showErrorToastMessage("Select Start date".translate(context));
              return;
            }
            _openBottomSheet(context);
          },
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: BoxDecoration(
              color: notifires.getboxcolor,
              border: Border.all(
                width: .7,
                color: getColorBasedOnActiveModuleId().withValues(alpha: .13),
              ),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                Container(
                  height: 32,
                  width: 32,
                  decoration: BoxDecoration(
                    color:
                        getColorBasedOnActiveModuleId().withValues(alpha: .10),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.access_time_rounded,
                    color: getColorBasedOnActiveModuleId(),
                    size: 17,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.hintText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: plusJakartaRegular(context).copyWith(
                          fontSize: 10,
                          color: notifires.getGrey3whiteColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        selectedStartTime.isNotEmpty
                            ? selectedStartTime
                            : '--:--',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: plusJakartaSemiBold(context).copyWith(
                          fontSize: 11,
                          color: notifires.getPureBlackWhiteColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: getColorBasedOnActiveModuleId(),
                  size: 17,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openBottomSheet(BuildContext context) {
    showModalBottomSheet(
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: (MediaQuery.sizeOf(context).height * .62)
              .clamp(360.0, 560.0)
              .toDouble(),
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 12),
          decoration: BoxDecoration(
            color: notifires.getboxcolor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
            border: Border.all(
              color: getColorBasedOnActiveModuleId().withValues(alpha: .10),
              width: .7,
            ),
          ),
          child: Column(
            children: <Widget>[
              Container(
                height: 4,
                width: 38,
                decoration: BoxDecoration(
                  color: getColorBasedOnActiveModuleId().withValues(alpha: .24),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                height: 48,
                decoration: BoxDecoration(
                  color: getColorBasedOnActiveModuleId().withValues(alpha: .07),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color:
                        getColorBasedOnActiveModuleId().withValues(alpha: .12),
                    width: .7,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      height: 30,
                      width: 30,
                      decoration: BoxDecoration(
                        color: getColorBasedOnActiveModuleId()
                            .withValues(alpha: .11),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.access_time_rounded,
                        color: getColorBasedOnActiveModuleId(),
                        size: 17,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Select time".translate(context),
                        style: plusJakartaSemiBold(context).copyWith(
                          fontSize: 14,
                          color: notifires.getPureBlackWhiteColor,
                        ),
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Container(
                        height: 30,
                        width: 30,
                        decoration: BoxDecoration(
                          color: notifires.getbgcolor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          color: getColorBasedOnActiveModuleId(),
                          size: 17,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: BlocBuilder<SelectedStartTimeCubit, String>(
                  builder: (context, selectedStartTime) {
                    return ListView.separated(
                      itemCount: widget.timesList.length,
                      itemBuilder: (BuildContext context, int index) {
                        bool isSelected =
                            widget.timesList[index] == selectedStartTime;

                        return Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? getColorBasedOnActiveModuleId()
                                    .withValues(alpha: .08)
                                : notifires.getboxcolor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? getColorBasedOnActiveModuleId()
                                      .withValues(alpha: .18)
                                  : notifires.getGrey3whiteColor
                                      .withValues(alpha: .08),
                              width: .7,
                            ),
                          ),
                          child: ListTile(
                            dense: true,
                            minTileHeight: 46,
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 10),
                            leading: Icon(
                              Icons.schedule_rounded,
                              color: isSelected
                                  ? getColorBasedOnActiveModuleId()
                                  : notifires.getGrey3whiteColor,
                              size: 17,
                            ),
                            title: Text(
                              widget.timesList[index],
                              style: plusJakartaMedium(context).copyWith(
                                fontSize: 12,
                                color: isSelected
                                    ? getColorBasedOnActiveModuleId()
                                    : notifires.getPureBlackWhiteColor,
                              ),
                            ),
                            trailing: isSelected
                                ? Icon(
                                    Icons.check_circle_rounded,
                                    color: widget.checkmarkColor,
                                    size: 18,
                                  )
                                : null,
                            onTap: () {
                              context
                                  .read<SelectedStartTimeCubit>()
                                  .setSelectedStartTime(
                                      widget.timesList[index]);
                              widget.onSelected(widget.timesList[index]);
                              Navigator.pop(context);
                            },
                          ),
                        );
                      },
                      separatorBuilder: (BuildContext context, int index) =>
                          const SizedBox(height: 6),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class TimePickerEndTime extends StatefulWidget {
  final String hintText;
  final List<String> timesList;
  final Function(String) onSelected;
  final Color checkmarkColor;
  final String? initialValue;

  const TimePickerEndTime({
    super.key,
    required this.timesList,
    required this.onSelected,
    this.hintText = 'Select Time',
    required this.checkmarkColor,
    this.initialValue,
  });

  @override
  State<TimePickerEndTime> createState() => _TimePickerEndTimeState();
}

class _TimePickerEndTimeState extends State<TimePickerEndTime> {
  @override
  void initState() {
    super.initState();
    if (widget.initialValue != null &&
        widget.timesList.contains(widget.initialValue)) {
      context
          .read<SelectedEndTimeCubit>()
          .setSelectedEndTime(widget.initialValue!);
    } else if (widget.timesList.isNotEmpty) {
      context
          .read<SelectedEndTimeCubit>()
          .setSelectedEndTime(widget.timesList.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SelectedEndTimeCubit, String>(
      builder: (context, selectedEndTime) {
        return GestureDetector(
          onTap: () {
            String selectedStartTime =
                context.read<SelectedStartTimeCubit>().state;
            if (selectedStartTime.isEmpty) {
              showErrorToastMessage("Select Start time".translate(context));
              return;
            }
            _openBottomSheet(context);
          },
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: BoxDecoration(
              color: notifires.getboxcolor,
              border: Border.all(
                width: .7,
                color: getColorBasedOnActiveModuleId().withValues(alpha: .13),
              ),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                Container(
                  height: 32,
                  width: 32,
                  decoration: BoxDecoration(
                    color:
                        getColorBasedOnActiveModuleId().withValues(alpha: .10),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.access_time_rounded,
                    color: getColorBasedOnActiveModuleId(),
                    size: 17,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.hintText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: plusJakartaRegular(context).copyWith(
                          fontSize: 10,
                          color: notifires.getGrey3whiteColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        selectedEndTime.isNotEmpty ? selectedEndTime : '--:--',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: plusJakartaSemiBold(context).copyWith(
                          fontSize: 11,
                          color: notifires.getPureBlackWhiteColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: getColorBasedOnActiveModuleId(),
                  size: 17,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openBottomSheet(BuildContext context) {
    showModalBottomSheet(
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: (MediaQuery.sizeOf(context).height * .62)
              .clamp(360.0, 560.0)
              .toDouble(),
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 12),
          decoration: BoxDecoration(
            color: notifires.getboxcolor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
            border: Border.all(
              color: getColorBasedOnActiveModuleId().withValues(alpha: .10),
              width: .7,
            ),
          ),
          child: Column(
            children: <Widget>[
              Container(
                height: 4,
                width: 38,
                decoration: BoxDecoration(
                  color: getColorBasedOnActiveModuleId().withValues(alpha: .24),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                height: 48,
                decoration: BoxDecoration(
                  color: getColorBasedOnActiveModuleId().withValues(alpha: .07),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color:
                        getColorBasedOnActiveModuleId().withValues(alpha: .12),
                    width: .7,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      height: 30,
                      width: 30,
                      decoration: BoxDecoration(
                        color: getColorBasedOnActiveModuleId()
                            .withValues(alpha: .11),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.access_time_rounded,
                        color: getColorBasedOnActiveModuleId(),
                        size: 17,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Select time".translate(context),
                        style: plusJakartaSemiBold(context).copyWith(
                          fontSize: 14,
                          color: notifires.getPureBlackWhiteColor,
                        ),
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Container(
                        height: 30,
                        width: 30,
                        decoration: BoxDecoration(
                          color: notifires.getbgcolor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          color: getColorBasedOnActiveModuleId(),
                          size: 17,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: BlocBuilder<SelectedEndTimeCubit, String>(
                  builder: (context, selectedEndTime) {
                    return ListView.separated(
                      itemCount: widget.timesList.length,
                      itemBuilder: (BuildContext context, int index) {
                        bool isSelected =
                            widget.timesList[index] == selectedEndTime;
                        return Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? getColorBasedOnActiveModuleId()
                                    .withValues(alpha: .08)
                                : notifires.getboxcolor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? getColorBasedOnActiveModuleId()
                                      .withValues(alpha: .18)
                                  : notifires.getGrey3whiteColor
                                      .withValues(alpha: .08),
                              width: .7,
                            ),
                          ),
                          child: ListTile(
                            dense: true,
                            minTileHeight: 46,
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 10),
                            leading: Icon(
                              Icons.schedule_rounded,
                              color: isSelected
                                  ? getColorBasedOnActiveModuleId()
                                  : notifires.getGrey3whiteColor,
                              size: 17,
                            ),
                            title: Text(
                              widget.timesList[index],
                              style: plusJakartaMedium(context).copyWith(
                                fontSize: 12,
                                color: isSelected
                                    ? getColorBasedOnActiveModuleId()
                                    : notifires.getPureBlackWhiteColor,
                              ),
                            ),
                            trailing: isSelected
                                ? Icon(
                                    Icons.check_circle_rounded,
                                    color: widget.checkmarkColor,
                                    size: 18,
                                  )
                                : null,
                            onTap: () {
                              context
                                  .read<SelectedEndTimeCubit>()
                                  .setSelectedEndTime(widget.timesList[index]);
                              widget.onSelected(widget.timesList[index]);
                              Navigator.pop(context);
                            },
                          ),
                        );
                      },
                      separatorBuilder: (BuildContext context, int index) =>
                          const SizedBox(height: 6),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

void showCustomSnackBar(
    {required String title,
    required String message,
    required Color color,
    required ContentType contentType,
    required BuildContext context}) {
  final overlay = Overlay.of(context);
  final overlayEntry = OverlayEntry(
    builder: (context) => Positioned(
      top: MediaQuery.of(context).padding.top + 10, // Show below the status bar
      left: 10,
      right: 10,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 5,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      message,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  overlay.insert(overlayEntry);

  // Automatically remove the snack bar after 3 seconds
  Future.delayed(const Duration(seconds: 3), () {
    overlayEntry.remove();
  });
}

var closeLoading;
showLoading() {
  closeLoading = BotToast.showLoading();
}

class DeleteConfirmationDialogs extends StatefulWidget {
  final String? title;
  final String? desc;
  final String? firstButtonText;
  final String? secondButtonText;
  final Color? accentColor;

  const DeleteConfirmationDialogs({
    Key? key,
    this.title,
    this.desc,
    this.firstButtonText,
    this.secondButtonText,
    this.accentColor,
  }) : super(key: key);

  @override
  _DeleteConfirmationDialogState createState() =>
      _DeleteConfirmationDialogState();
}

class _DeleteConfirmationDialogState extends State<DeleteConfirmationDialogs>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DeleteAccountCubit, DeleteAccountState>(
      listener: (context, state) {
        if (state is DeleteAccountLoading) {
          Widgets.showLoader(context);
        } else if (state is DeleteAccountSuccess) {
          Widgets.hideLoder(context);
          context.read<LogoutCubit>().logout(context);
          showToastMessage(state.msg);
        } else if (state is DeleteAccountFailure) {
          goBack();
          Widgets.hideLoder(context);
          showErrorToastMessage(state.error);
        }
      },
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: FadeTransition(
          opacity: _opacityAnimation,
          child: Dialog(
            insetPadding: const EdgeInsets.all(24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0),
            ),
            elevation: 0,
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: notifires.getbgcolor,
                borderRadius: BorderRadius.circular(20.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon with subtle animation
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: redColor.withValues(alpha: .1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.error_outline_rounded,
                      size: 36,
                      color: redColor,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    widget.title ?? "Delete Account?".translate(context),
                    style: plusJakartaSemiBold(context).copyWith(fontSize: 15),
                  ),

                  const SizedBox(height: 8),

                  // Description
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Text(
                      widget.desc ??
                          "This action cannot be undone. All data will be permanently removed.",
                      textAlign: TextAlign.center,
                      style: plusJakartaRegular(context).copyWith(fontSize: 13),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Buttons
                  Row(
                    children: [
                      // Cancel button
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: BorderSide(
                              color: notifires.getGrey3whiteColor,
                            ),
                          ),
                          child: Text(
                            widget.firstButtonText ??
                                "Cancel".translate(context),
                            style:
                                plusJakartaBold(context).copyWith(fontSize: 14),
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Delete button
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            context
                                .read<DeleteAccountCubit>()
                                .deleteAccount(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: redColor,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            widget.secondButtonText ??
                                "Delete".translate(context),
                            style: plusJakartaBold(context)
                                .copyWith(fontSize: 14, color: whiteColor),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LabelNames extends StatefulWidget {
  late final String labelName;
  LabelNames({required this.labelName});

  @override
  State<LabelNames> createState() => _LabelNamesState();
}

class _LabelNamesState extends State<LabelNames> {
  @override
  Widget build(BuildContext context) {
    return Text(
      widget.labelName.translate(context),
      style: plusJakartaRegular(context).copyWith(fontSize: 14),
      softWrap: true,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class FullMapScreen extends StatefulWidget {
  // String latitude,longitude;
  final dynamic latitude;
  final dynamic longitude;

  FullMapScreen({super.key, this.latitude, this.longitude});

  @override
  State<FullMapScreen> createState() => _FullMapScreenState();
}

class _FullMapScreenState extends State<FullMapScreen> {
  late GoogleMapController mapController;
  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  void _zoomIn() {
    mapController.animateCamera(
      CameraUpdate.zoomIn(),
    );
  }

  void _zoomOut() {
    mapController.animateCamera(
      CameraUpdate.zoomOut(),
    );
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return Scaffold(
        appBar: CustomAppBars(
            title: "Map",
            backgroundColor: getColorBasedOnActiveModuleId(),
            titleColor: whiteColor),
        body: Stack(
          children: [
            SizedBox(
              // height: 300,
              child: GoogleMap(
                  scrollGesturesEnabled: true,
                  rotateGesturesEnabled: true,
                  zoomControlsEnabled: true,
                  zoomGesturesEnabled: true,
                  compassEnabled: true,
                  onMapCreated: _onMapCreated,
                  markers: {
                    Marker(
                        markerId: const MarkerId("1"),
                        position: LatLng(double.parse(widget.latitude),
                            double.parse(widget.longitude)))
                  },
                  initialCameraPosition: CameraPosition(
                      target: LatLng(double.parse(widget.latitude),
                          double.parse(widget.longitude)),
                      zoom: 14)),
            ),
            Platform.isAndroid
                ? const SizedBox()
                : Positioned(
                    top: 58,
                    right: 16,
                    child: Material(
                        elevation: 2,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                            onTap: () {
                              _zoomOut();
                            },
                            child: Container(
                                padding:
                                    const EdgeInsets.only(left: 12, right: 12),
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8)),
                                child: const Text(
                                  "-",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 24),
                                ))))),
            Platform.isAndroid
                ? const SizedBox()
                : Positioned(
                    top: 16,
                    right: 16,
                    child: Material(
                        elevation: 2,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                            onTap: () {
                              _zoomIn();
                            },
                            child: Container(
                                padding: const EdgeInsets.only(
                                    left: 6, right: 6, top: 1, bottom: 1),
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8)),
                                child: const Icon(Icons.add))))),
          ],
        ));
  }
}

void setLoginModel(LoginModel model) {
  loginModel = model;
}

Future<String> compressAndUploadImage(String imagePath, String source) async {
  int fileSizeThreshold = 1024 * 1024;
  int goodQuality = 85;
  int badQuality = 50;
  int maxWidth = 800;
  int maxHeight = 600;
  var imageFile = File(imagePath);
  int originalSize = await imageFile.length();
  int quality = originalSize > fileSizeThreshold ? badQuality : goodQuality;
  var compressedImage = await FlutterImageCompress.compressWithFile(
    imagePath,
    quality: quality,
    minWidth: maxWidth,
    minHeight: maxHeight,
  );

  int compressedSize = compressedImage!.length;
  var base64Image = base64Encode(compressedImage);
  String format = '';
  if (compressedSize > 8) {
    if (compressedImage[0] == 0xFF && compressedImage[1] == 0xD8) {
      format = 'jpeg';
    } else if (compressedImage[0] == 0x89 && compressedImage[1] == 0x50) {
      format = 'png';
    }
  }
  return "data:image/$format;base64,$base64Image";
}

void validateAndNavigate({
  BuildContext? context,
  GlobalKey<FormState>? formKey,
  ScreenMode? mode,
  VoidCallback? onNextButtonPressed,
  TextEditingController? titleController,
  TextEditingController? descriptionController,
  dynamic navigateToScreens,
}) {
  String title = titleController!.text;
  String description = descriptionController!.text;
  ValidationService.validateAndNavigate(
    title: title,
    description: description,
    showErrorToastMessage: showErrorToastMessage,
    navigateToNextScreen: () {
      try {
        if (formKey!.currentState!.validate()) {
          if (mode == ScreenMode.edit) {
            onNextButtonPressed!();
          } else {
            goTo(navigateToScreens);
          }
        }
      } catch (e) {
        //
      }
    },
  );
}

class CustomProfileOptionTile extends StatelessWidget {
  final String title;
  final String iconPath;
  final VoidCallback onTap;

  const CustomProfileOptionTile({
    super.key,
    required this.title,
    required this.iconPath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 5, right: 5, top: 5, bottom: 5),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                  color: notifires.getBoxColor,
                  border: Border.all(color: notifires.getBoxColor),
                  shape: BoxShape.circle),
              child: Center(
                  child: SvgPicture.asset(
                iconPath,
                colorFilter: ColorFilter.mode(
                    getColorBasedOnActiveModuleId(), BlendMode.srcIn),
              )),
            ),
            SizedBox(
              width: 10,
            ),
            Text(
              title,
              style: robotoRegular(context).copyWith(
                  fontSize: 14, color: notifires.getDarkGreyWhiteColor),
            ),
            Spacer(),
            Icon(
              Icons.arrow_forward_ios_sharp,
              color: neutralGrey,
              size: 15,
            )
          ],
        ),
      ),
    );
  }
}
