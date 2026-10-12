import 'package:flutter/material.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import 'package:unibooker_classify/core/utils/translate.dart';

class CustomsButtons extends StatelessWidget {
  final String text;
  final Color? textColor;
  final Color backgroundColor;
  final IconData? icon;
  final VoidCallback onPressed;

  const CustomsButtons(
      {super.key,
      required this.text,
      required this.backgroundColor,
      required this.onPressed,
      this.icon,
      this.textColor});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints:
          const BoxConstraints.expand(width: double.infinity, height: 50.0),
      child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
              padding:
                  const EdgeInsets.only(left: 5, right: 5, top: 10, bottom: 10),
              backgroundColor: backgroundColor,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                text.translate(context),
                style:
                    heading3(context).copyWith(color: textColor ?? whiteColor),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              if (icon != null) const SizedBox(width: 10),
              if (icon != null) Icon(icon, color: bgColor),
            ],
          )),
    );
  }
}
