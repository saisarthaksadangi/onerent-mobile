import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/presentation/cubits/user/home/bottom_bar_cubit.dart';
import 'package:unibooker_classify/presentation/screens/common_use/my_account/account_screen.dart';
import '../../../core/extensions/helper/push_notifications.dart';
import '../../../core/services/data_store.dart';
import '../../../core/utils/common_widgets.dart';
import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';
import '../../../core/extensions/workspace.dart';
import '../../cubits/user/home/general_cubit.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';
import '../user/chats/inbox_screen.dart';
import 'calender/calendar_common_screen.dart';
import 'dash_board_screen.dart';
import 'initial_host_common_screen.dart';
import 'orders/orders_screen.dart';

class HomeMainScreen extends StatefulWidget {
  final int? initialIndex;
  HomeMainScreen({super.key, required this.initialIndex});
  @override
  State<HomeMainScreen> createState() => _BottomHostScreenState();
}

class _BottomHostScreenState extends State<HomeMainScreen>
    with TickerProviderStateMixin {
  late TabController tabController;
  AnimationController? controller;
  List<Widget> list = [
    const DashBoardScreen(mode: ScreenMode.edit),
    const CalendarCommonScreen(),
    OrdersScreen(fromPropBooking: false),
    const InboxScreen(),
    const AccountScreen(),
  ];
  bool darkMode = box.get("getDarkValue") ?? false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showNotification(context);
      context.read<GeneralCubit>().fetchGeneralSetting(false);
      getUserDataLocallyToHandleTheState(context);
    });

    tabController = TabController(
        length: 5, vsync: this, initialIndex: widget.initialIndex!);
    context.read<BottomBarCubit>().stream.listen((state) {
      if (tabController.index != state.index) {
        tabController.animateTo(state.index);
      }
    });
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  bool failed = false;
  bool hasGeneralData = false;
  bool hasGeneralDataForBanner = false;

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return BlocBuilder<GeneralCubit, GeneralState>(builder: (context, state) {
      if (state is GeneralLoading) {
        failed = state.failed;
      }
      if (state is GeneralSuccess) {
        hasGeneralData = state.hasGeneralData;
        hasGeneralDataForBanner = state.hasGeneralDataForBanner;
        var generalDataModel = state.generalDataModel;
        maxPriceRange = generalDataModel.data?.metaData?.generalMaximumPrice;
        minPricerange = generalDataModel.data?.metaData?.generalMinimumPrice;
        currency = generalDataModel.data?.metaData?.generalDefaultCurrency;
        paymentStatus =
            generalDataModel.data?.metaData?.onlinepayment.toString();
      }
      if (state is GeneralFailed) {
        failed = state.failed;
        hasGeneralData = state.hasGeneralData;
        hasGeneralDataForBanner = state.hasGeneralDataForBanner;
        showErrorToastMessage(state.error);
      }
      if (failed == true) {
        return buildErrorScreen(notifires);
      } else if (hasGeneralData == true) {
        return buildLoadingScreen(notifires);
      } else {
        return BlocBuilder<BottomBarCubit, BottomBarChangeState>(
            builder: (context, state) {
          return PopScope(
            canPop: state.index == 0,
            // ignore: deprecated_member_use
            onPopInvoked: (didPop) async {
              if (didPop) {
                return;
              }

              if (state.index != 0) {
                context.read<BottomBarCubit>().changeTabIndex(0);
              }
            },
            child: Scaffold(
              resizeToAvoidBottomInset: false,
              backgroundColor: notifires.getbgcolor,
              body: BlocBuilder<BottomBarCubit, BottomBarChangeState>(
                  builder: (context, state) {
                return TabBarView(
                  physics: const NeverScrollableScrollPhysics(),
                  controller: tabController,
                  children: list,
                  // children: vehicleListHost,
                );
              }),
              floatingActionButtonAnimator:
                  FloatingActionButtonAnimator.scaling,
              floatingActionButton:
                  BlocBuilder<BottomBarCubit, BottomBarChangeState>(
                      builder: (context, state) {
                return InkWell(
                  onTap: () {
                    if (showerrorWhenloginwithOtherDevice ==
                            "token not match" ||
                        showerrorWhenloginwithOtherDevice ==
                            "The token field is required.") {
                      showErrorToastMessage(
                          "Please login again".translate(context));

                      return;
                    }
                    if (checkItemPiblicationLimit.toString() == "0") {
                      showErrorToastMessage(
                          "You have reached the limit for publishing items. Please contact the admin for further assistance.");
                      return;
                    }
                    goTo(InitialHostCommonScreen());
                  },
                  child: Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                            color: notifires.getblackwhiteColor,
                            offset: const Offset(0, 5),
                            blurRadius: 6)
                      ],
                      shape: BoxShape.circle,
                      color: getColorBasedOnActiveModuleId(),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.add,
                        size: 30,
                        color: whiteColor,
                      ),
                    ),
                  ),
                );
              }),
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.centerDocked,
              bottomNavigationBar:
                  BlocBuilder<BottomBarCubit, BottomBarChangeState>(
                      builder: (context, state) {
                return Container(
                  child: BottomAppBar(
                    shape: const CircularNotchedRectangle(),
                    height: 80,
                    padding: EdgeInsets.zero,
                    surfaceTintColor: notifires.getboxcolor,
                    color: notifires.getboxcolor,
                    child: TabBar(
                      onTap: (index) {
                        context.read<BottomBarCubit>().changeTabIndex(index);
                      },
                      labelPadding: EdgeInsets.zero,
                      controller: tabController,
                      indicator: BoxDecoration(),
                      tabs: [
                        Tab(
                          child: SizedBox(
                            width: 80,
                            child: Column(
                              children: [
                                Icon(
                                  Icons.home_outlined,
                                  size: 26,
                                  color: state.index == 0
                                      ? getColorBasedOnActiveModuleId()
                                      : grey4,
                                ),
                                Text(
                                  "Dashboard".translate(context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: interMedium(context).copyWith(
                                    color: state.index == 0
                                        ? getColorBasedOnActiveModuleId()
                                        : grey4,
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                        Tab(
                          child: SizedBox(
                            // width: 80,
                            child: Column(
                              children: [
                                Icon(
                                  Icons.calendar_month,
                                  size: 26,
                                  color: state.index == 1
                                      ? getColorBasedOnActiveModuleId()
                                      : grey4,
                                ),
                                Text(
                                  "Calendar".translate(context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: interMedium(context).copyWith(
                                    color: state.index == 1
                                        ? getColorBasedOnActiveModuleId()
                                        : grey4,
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                        Tab(
                          child: SizedBox(
                            width: 60,
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 26,
                                ),
                                Text(
                                  "Orders".translate(context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: interMedium(context).copyWith(
                                    color: state.index == 2
                                        ? getColorBasedOnActiveModuleId()
                                        : grey4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Tab(
                          child: SizedBox(
                            width: 60,
                            child: Column(
                              children: [
                                Icon(
                                  Icons.chat_outlined,
                                  size: 26,
                                  color: state.index == 3
                                      ? getColorBasedOnActiveModuleId()
                                      : grey4,
                                ),
                                Expanded(
                                  child: Text(
                                    "Chat".translate(context),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: interMedium(context).copyWith(
                                      color: state.index == 3
                                          ? getColorBasedOnActiveModuleId()
                                          : grey4,
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                        Tab(
                          child: SizedBox(
                            width: 80,
                            child: Column(
                              children: [
                                Icon(
                                  Icons.person,
                                  size: 26,
                                  color: state.index == 4
                                      ? getColorBasedOnActiveModuleId()
                                      : grey4,
                                ),
                                Text(
                                  "Profile".translate(context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: interMedium(context).copyWith(
                                    color: state.index == 4
                                        ? getColorBasedOnActiveModuleId()
                                        : grey4,
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          );
        });
      }
    });
  }

  Widget buildErrorScreen(ColorNotifires notifires) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            commonlyUserLogo(),
            const SizedBox(height: 30),
            Text(
              "Something went wrong".translate(context),
              style: TextStyle(color: notifires.getwhiteblackColor),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () {
                context.read<GeneralCubit>().fetchGeneralSetting(false);
              },
              child: Text(
                "Reload",
                style: heading_03.copyWith(
                  color: getColorBasedOnActiveModuleId(),
                  decorationColor: getColorBasedOnActiveModuleId(),
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildLoadingScreen(ColorNotifires notifires) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                commonlyUserLogo(),
                const SizedBox(height: 15),
                Text(
                  "Unibooker Classify".translate(context),
                  style: bigHeadingH1.copyWith(
                      color: notifires.getwhiteblackColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
