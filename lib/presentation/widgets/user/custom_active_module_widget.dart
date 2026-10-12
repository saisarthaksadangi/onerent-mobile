import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/data_store.dart';

import '../../../core/utils/common_widgets.dart';
import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';
import '../../cubits/user/home/bottom_bar_cubit.dart';
import '../../cubits/seller/auth/check_host_status_cubit.dart';
import '../../screens/user/bottom_bar/home_main.dart';
import '../../screens/seller/bottom_bar_host.dart';

Widget switchToOwner(BuildContext context) {
  return SizedBox(
    width: 290,
    child: ElevatedButton(
      onPressed: () async {
        context.read<CheckHostStatusCubit>().checkHostStatus(context);
      },
      style: ElevatedButton.styleFrom(
          backgroundColor: getColorBasedOnActiveModuleId(),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          )),
      child: Text(
        context.read<IsHostModeCubit>().state
            ? "Become a Rent".translate(context)
            : "Become a Lead".translate(context),
        style: heading3(context).copyWith(color: whiteColor),
      ),
    ),
  );
}

void switchHostFunction(BuildContext context) {
  if (context.read<IsHostModeCubit>().state == true) {
    context.read<IsHostModeCubit>().updateHostMode(false);
    box.put("isHostMode", false);
    context.read<BottomBarCubit>().changeTabIndex(0);

    goToWithClear(HomeMain(
      initialIndex: 0,
    ));
  } else {
    context.read<IsHostModeCubit>().updateHostMode(true);
    box.put("isHostMode", true);

    context.read<BottomBarCubit>().changeTabIndex(0);
    goToWithClear(HomeMainScreen(
      initialIndex: 0,
    ));
  }
}
