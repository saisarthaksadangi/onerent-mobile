import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../core/extensions/workspace.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';

class EditContainer extends StatelessWidget {
  final String? subtitle;
  final VoidCallback? onTap;
  final String? title;
  final Icon? icon;
  final Color? bgcolor;
  final ScreenMode? mode;
  final EditOptions? op1;
  final EditOptions? op2;
  final EditOptions? op3;

  const EditContainer(
      {super.key,
      this.icon,
      this.onTap,
      this.subtitle,
      this.bgcolor,
      this.title,
      this.mode,
      this.op1,
      this.op2,
      this.op3});

  @override
  Widget build(BuildContext context) {
    final accentColor = getColorBasedOnActiveModuleId();
    return Card(
      elevation: 0,
      color: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              notifires.getBoxColor,
              bgcolor ?? notifires.getboxcolor,
            ],
          ),
          border: Border.all(
            color: accentColor.withValues(alpha: .18),
          ),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: .08),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      accentColor,
                      accentColor.withValues(alpha: .72),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withValues(alpha: .22),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Center(
                  child: icon ??
                      SvgPicture.asset(
                        "assets/images/capture.svg",
                        colorFilter: const ColorFilter.mode(
                            Colors.white, BlendMode.srcIn),
                      ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: .10),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Edit flow'.translate(context),
                        style: plusJakartaSemiBold(context).copyWith(
                          fontSize: 9,
                          color: accentColor,
                          letterSpacing: .2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      overflow: TextOverflow.ellipsis,
                      title ?? "",
                      style: heading3Grey1(context).copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 8),
          Text(
            subtitle ?? "",
            style: regular2(context).copyWith(
              fontSize: 11,
              height: 1.4,
              color: notifires.getGrey1whiteColor.withValues(alpha: .9),
            ),
          ),
          const SizedBox(height: 10),
          Column(
            children: [
              Divider(
                color: accentColor.withValues(alpha: .14),
              ),
              const SizedBox(height: 4),
              InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Open Step'.translate(context),
                        style: boldstyle(context).copyWith(
                          color: accentColor,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 15,
                        color: accentColor,
                      ),
                    ],
                  ),
                ),
              )
            ],
          )
        ]),
      ),
    );
  }
}
