import 'package:unibooker_classify/app/routes.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';

class AppText extends StatelessWidget {
  final String? txt;
  final VoidCallback? backTap;
  const AppText({super.key, this.txt, this.backTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        child: AppBar(
          toolbarHeight: 74,
          elevation: 0,
          shadowColor: Colors.transparent,
          automaticallyImplyLeading: false,
          leadingWidth: 60,
          centerTitle: true,
          leading: Padding(
            padding: const EdgeInsets.only(left: 15, top: 14, bottom: 12),
            child: BackIconButton(
              backgroundColor:
                  getColorBasedOnActiveModuleId().withValues(alpha: .92),
              iconColor: whiteColor,
              onTap: backTap ??
                  () {
                    goBack();
                  },
            ),
          ),
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  notifires.getboxcolor,
                  getColorBasedOnActiveModuleId().withValues(alpha: .10),
                ],
              ),
            ),
          ),
          backgroundColor: notifires.getboxcolor,
          surfaceTintColor: notifires.getAppBarColor,
          title: Text(
            txt ?? "",
            textAlign: TextAlign.center,
            style: plusJakartaSemiBold(context).copyWith(
              fontSize: 15,
              color: getColorBasedOnActiveModuleId(),
              letterSpacing: .2,
            ),
          ),
        ),
      ),
    );
  }
}
