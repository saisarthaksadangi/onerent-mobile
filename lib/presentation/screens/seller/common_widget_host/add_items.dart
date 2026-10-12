import 'package:flutter/material.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';

class AddItems extends StatelessWidget {
  final String? title;
  final String? subTitle;
  final String? btnTxt;
  final VoidCallback? onTap;
  const AddItems(
      {super.key, this.btnTxt, this.subTitle, this.title, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Center(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            height: 10,
          ),
          Image.asset(
            "assets/images/productAddimage.png",
            height: 110,
            color: notifires.getwhiteblackColor,
          ),
          Text(
            title!,
            style: heading3Grey1(context)
                .copyWith(color: notifires.getwhiteblackColor),
            textAlign: TextAlign.center,
            softWrap: true,
          ),
          const SizedBox(height: 10),
          Text(
            subTitle!,
            style:
                regular2(context).copyWith(color: notifires.getwhiteblackColor),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: MediaQuery.of(context).size.width / 2,
            child: CustomsButtons(
                text: btnTxt!,
                backgroundColor: getColorBasedOnActiveModuleId(),
                onPressed: onTap!),
          )
        ],
      )),
    );
  }
}
