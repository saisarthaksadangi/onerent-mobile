import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/core/extensions/workspace.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';
import '../../cubits/user/home/bottom_bar_cubit.dart';
import '../../widgets/user/custom_active_module_widget.dart';
import '../../../core/services/data_store.dart';

class SwitchSplashScreen extends StatefulWidget {
  final bool isHostMode;

  SwitchSplashScreen({super.key, required this.isHostMode});
  @override
  State<SwitchSplashScreen> createState() => _SwitchSplashScreenState();
}

class _SwitchSplashScreenState extends State<SwitchSplashScreen>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();

    Future.delayed(Duration(milliseconds: 600), () {
      context.read<BottomBarCubit>().changeTabIndex(0);
      switchHostFunction(context);
    });
  }

  bool darkMode = box.get("getDarkValue") ?? false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomRight,
            colors: [
              // blackColor,
              // themeColor.withValues(alpha: .7),

              getColorBasedOnActiveModuleId(),
              getColorBasedOnActiveModuleId(),

              blackColor
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              bottom: 0,
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset(
                      fullAppLogo,
                      height: 120,
                    ),
                    SizedBox(
                      height: 15,
                    ),
                    Text(
                        "${widget.isHostMode ? "Switch to Rent".translate(context) : "Switch to Lead".translate(context)}",
                        style: heading1(context).copyWith(color: whiteColor))
                  ]),
            ),
          ],
        ),
      ),
    );
  }
}
