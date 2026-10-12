import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';

Widget analyticOverview(
    String imageapath, String tttle, String subtittle, BuildContext context) {
  return Container(
    decoration: BoxDecoration(
        color: neutralGrey.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: grey5)),
    child: Padding(
      padding: const EdgeInsets.only(left: 8, right: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(
            height: 10,
          ),
          Container(
            height: 27,
            width: 27,
            decoration: BoxDecoration(
                color: getColorBasedOnActiveModuleId().withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(5)),
            child: Padding(
              padding: const EdgeInsets.all(5.0),
              child: SvgPicture.asset(
                imageapath,
                colorFilter: ColorFilter.mode(
                    getColorBasedOnActiveModuleId(), BlendMode.srcIn),
              ),
            ),
          ),
          SizedBox(
            width: 10,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(tttle.translate(context),
                  style: poppinsBold(context).copyWith(
                      fontSize: 16, color: getColorBasedOnActiveModuleId())),
              Text(subtittle.translate(context),
                  style: plusJakartaMedium(context)
                      .copyWith(fontSize: 10, color: greycolor2)),
            ],
          )
        ],
      ),
    ),
  );
}
