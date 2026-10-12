import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:permission_handler/permission_handler.dart';
import '../theme/project_colors.dart';
import '../theme/theme_style.dart';
import '../translate.dart';
import '../../../app/routes.dart';
import '../../../presentation/screens/common_use/my_account/my_profile_screen.dart';
import 'common_helpers.dart';

Future showPopUpScreen(BuildContext context, var className) {
  return showModalBottomSheet(
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
            topRight: Radius.circular(15), topLeft: Radius.circular(15))),
    useSafeArea: true,
    context: context,
    builder: (BuildContext context) {
      return Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 70),
            child: className,
          ),
          Positioned(
              left: 0,
              right: 0,
              top: 10,
              child: IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(
                  Icons.cancel_outlined,
                  size: 40,
                  color: Colors.white,
                ),
              ))
        ],
      );
    },
  );
}


bottomSheetReviewed(rating, text, context) {
  return SingleChildScrollView(
    child: Column(
      children: [
        // Title: Review by you
        Text(
          "Review by you".translate(context!),
          style: plusJakartaBold(context).copyWith(fontSize: 16),
        ),
        const SizedBox(
          height: 30,
        ),
        Image.asset(
          "assets/images/review.png",
          scale: 2.3,
        ),

        const SizedBox(
          height: 20,
        ),

        // Divider line
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            height: 1,
            width: double.maxFinite,
            color: grey5,
          ),
        ),
        const SizedBox(
          height: 8,
        ),

        // Star rating
        RatingBar.builder(
          ignoreGestures: true,
          initialRating: double.parse(rating),
          minRating: 1,
          unratedColor: notifires.getBaseColor,
          direction: Axis.horizontal,
          itemCount: 5,
          itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
          itemBuilder: (context, _) => Icon(
            Icons.star,
            color: appyellow,
            // color: CustomTheme.theamColor,
          ),
          onRatingUpdate: (rating) {},
        ),
        const SizedBox(
          height: 10,
        ),

        // Review text
        Padding(
          padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
          child: Text(
            text,
            style: plusJakartaSemiBold(context).copyWith(),
          ),
        ),

        const SizedBox(
          height: 50,
        ),
      ],
    ),
  );
}

void showOpenAppSettingsDialog(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Platform.isIOS
          ? CupertinoAlertDialog(
              title: const Text("Permission Required"),
              content: Text(
                message,
              ),
              actions: <Widget>[
                CupertinoDialogAction(
                  child: const Text("Cancel"),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                CupertinoDialogAction(
                  child: const Text(
                    "Open Settings",
                    // style: regular2(context).copyWith()
                  ),
                  onPressed: () {
                    openAppSettings();
                    Navigator.of(context).pop();
                  },
                ),
              ],
            )
          : AlertDialog(
              backgroundColor: notifires.getbgcolor,
              title: Text(
                "Permission Required",
                style: plusJakartaBold(context).copyWith(
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              content: Text(
                message,
                style: regular2(context).copyWith(),
              ),
              actions: <Widget>[
                TextButton(
                  child: Text(
                    "Cancel",
                    style: heading3Grey1(context).copyWith(
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                TextButton(
                  child: Text(
                    "Open Settings",
                    style: heading3Grey1(context).copyWith(
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  onPressed: () {
                    openAppSettings();
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
    },
  );
}

Future<void> profileUpdate(BuildContext context) {
  return showDialog(
    context: context,
    barrierDismissible: true,
    builder: (_) {
      return Dialog(
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: notifires.getBoxColor,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Icon
              Container(
                height: 72,
                width: 72,
                decoration: BoxDecoration(
                  color: getColorBasedOnActiveModuleId().withOpacity(.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_outline_rounded,
                  color: getColorBasedOnActiveModuleId(),
                  size: 36,
                ),
              ),

              const SizedBox(height: 18),

              Text(
                "Profile Incomplete".translate(context),
                textAlign: TextAlign.center,
                style: plusJakartaBold(context).copyWith(
                  fontSize: 18,
                  color: notifires.getPureBlackWhiteColor,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                "Please update your profile information before continuing."
                    .translate(context),
                textAlign: TextAlign.center,
                style: plusJakartaRegular(context).copyWith(
                  fontSize: 13,
                  height: 1.5,
                  color: notifires.getGrey2whiteColor,
                ),
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        side: BorderSide(
                          color:
                              getColorBasedOnActiveModuleId().withOpacity(.25),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(
                        "Later".translate(context),
                        style: plusJakartaSemiBold(context).copyWith(
                          color: notifires.getGrey1whiteColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: getColorBasedOnActiveModuleId(),
                        elevation: 0,
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        goTo(const MyProfile());
                      },
                      child: Text(
                        "Update".translate(context),
                        style: plusJakartaSemiBold(context).copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

hostblocked(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        content: SingleChildScrollView(
          child: ListBody(
            children: <Widget>[
              Center(
                child: ClipOval(
                  child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(color: themeColor),
                      child: Image.asset('assets/images/plus_unibooker.jpg',
                          fit: BoxFit.fill)),
                ),
              ),
              const SizedBox(
                height: 5,
              ),
              Text(
                'You have been blocked from becoming a lend by the admin. Please request again.'
                    .translate(context),
                textAlign: TextAlign.center,
                style: smallHeadigAirBd.copyWith(
                    color: notifires.getwhiteblackColor),
              )
            ],
          ),
        ),
      );
    },
  );
}
