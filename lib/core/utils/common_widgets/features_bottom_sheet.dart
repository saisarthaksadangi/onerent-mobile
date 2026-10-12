import 'package:flutter/material.dart';
import '../theme/project_colors.dart';
import '../theme/theme_style.dart';
import '../translate.dart';
import 'common_helpers.dart';

Row featuresbox(
    {required String txt,
    required String image,
    required BuildContext context}) {
  return Row(
    children: [
      Container(
        height: 8,
        width: 8,
        decoration: BoxDecoration(
            color: getColorBasedOnActiveModuleId(), shape: BoxShape.circle),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          txt.translate(context),
          style: plusJakartaRegular(context)
              .copyWith(fontSize: 12, color: notifires.getPureBlackWhiteColor),
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
      ),
    ],
  );
}

featuresBottomSheet(BuildContext context, {final String? title, dynamic list}) {
  showModalBottomSheet(
    enableDrag: true,
    useRootNavigator: true,
    backgroundColor: notifires.getblackwhiteColor,
    isScrollControlled: true,
    useSafeArea: false,
    constraints: const BoxConstraints.expand(width: double.infinity),
    context: context,
    builder: (BuildContext context) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSizeDefault,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 60),
            InkWell(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: notifires.getblackwhiteColor,
                  border: Border.all(
                    width: 1.0,
                    color: notifires.getgreywhite,
                  ),
                ),
                child: Icon(
                  Icons.close,
                  color: notifires.getwhiteblackColor,
                ),
              ),
            ),
            const SizedBox(height: 25),
            Text(title!.translate(context),
                style: headingH4.copyWith(color: notifires.getwhiteblackColor)),
            const SizedBox(
              height: 10,
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (var x in list)
                      Column(
                        children: [
                          featuresbox(
                            txt: '${x.name}'.translate(context),
                            context: context,
                            image: "${x.imageUrl}",
                          ),
                          const SizedBox(
                              height:
                                  10), // Adjust the height according to your needs
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

rulesBottomSheet(BuildContext context, {final String? title, dynamic list}) {
  showModalBottomSheet(
    enableDrag: true,
    useRootNavigator: true,
    backgroundColor: notifires.getblackwhiteColor,
    isScrollControlled: true,
    useSafeArea: false,
    constraints: const BoxConstraints.expand(width: double.infinity),
    context: context,
    builder: (BuildContext context) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSizeDefault,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 80),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                InkWell(
                  onTap: () {
                    Navigator.of(context).pop();
                  },
                  child: Icon(
                    Icons.close,
                    color: notifires.getwhiteblackColor,
                    size: 24,
                  ),
                ),
                const SizedBox(
                  width: 20,
                )
              ],
            ),
            const SizedBox(height: 25),
            Text(title!.translate(context),
                style: boldstyle(context).copyWith(
                    color: notifires.getGrey2whiteColor, fontSize: 24)),
            const SizedBox(
              height: 15,
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (var x in list)
                      Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 10),
                            child: featuresbox(
                                txt: '${x}'.translate(context),
                                image: "${x}",
                                context: context),
                          ),
                          const SizedBox(
                              height:
                                  10), // Adjust the height according to your needs
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
