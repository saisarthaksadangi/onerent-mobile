import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:unibooker_classify/core/utils/translate.dart';

import '../../../core/utils/common_widgets.dart';
import '../../../core/utils/theme/theme_style.dart';



Widget buildNoDataWidget(BuildContext context, String? name,
    {String? dynamicText}) {
  return TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0, end: 1),
    duration: Duration(seconds: 1),
    builder: (BuildContext context, double opacity, Widget? child) {
      return Opacity(
        opacity: opacity,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Image.asset(
                "assets/images/itemNotFound.png",
                width: 150,
                height: 150,
              ),
              SizedBox(height: 20),
              Text(
                "${name}".translate(context),
                textAlign: TextAlign.center,
                style: heading3Grey1(context),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget connectionError(BuildContext context, String? name,
    {String? dynamicText}) {
  return TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0, end: 1),
    duration: Duration(seconds: 1),
    builder: (BuildContext context, double opacity, Widget? child) {
      return Opacity(
        opacity: opacity,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              SvgPicture.asset("assets/images/offline.svg"),
              SizedBox(
                height: 30,
              ),
              Text(
                "${name}",
                textAlign: TextAlign.center,
                style: heading2(context),
              ),
              SizedBox(
                height: 20,
              ),
              InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    "Back",
                    style: boldstyle(context).copyWith(
                        color: getColorBasedOnActiveModuleId(),
                        fontSize: 18,
                        decoration: TextDecoration.underline,
                        decorationColor: getColorBasedOnActiveModuleId()),
                  )),
            ],
          ),
        ),
      );
    },
  );
}

Widget buildNoDataWidgetforDetail(BuildContext context, String? name,
    {String? dynamicText}) {
  return TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0, end: 1),
    duration: Duration(seconds: 1),
    builder: (BuildContext context, double opacity, Widget? child) {
      return Opacity(
        opacity: opacity,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Image.asset(
                "assets/images/noData.webp",
                width: 150,
                height: 150,
              ),
              SizedBox(height: 20),
              Text(
                "${name}",
                textAlign: TextAlign.center,
                style: heading3Grey1(context),
              ),
              SizedBox(
                height: 20,
              ),
              InkWell(
                  onTap: () {
                    // if (isWeb()) {
                    //   if (isHostMode.value == true) {
                    //     generalController.currentIndexHost.value = 0;
                    //     Get.toNamed(
                    //       WebRoutes.buttomHost,
                    //     );
                    //   } else {
                    //     generalController.currentIndex.value = 0;
                    //     Get.toNamed(
                    //       WebRoutes.homeMain,
                    //     );
                    //   }
                    // } else {
                    //   Navigator.pop(context);
                    // }
                    Navigator.pop(context);
                  },
                  child: Text(
                    "Back",
                    style: boldstyle(context).copyWith(
                        color: getColorBasedOnActiveModuleId(),
                        fontSize: 18,
                        decoration: TextDecoration.underline,
                        decorationColor: getColorBasedOnActiveModuleId()),
                  )),
            ],
          ),
        ),
      );
    },
  );
}
