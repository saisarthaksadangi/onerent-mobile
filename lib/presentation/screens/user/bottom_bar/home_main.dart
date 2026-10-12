import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/services.dart';
import 'package:unibooker_classify/presentation/screens/common_use/my_account/account_screen.dart';
import 'package:unibooker_classify/presentation/screens/user/home_screen/item_home_screen.dart';
import '../../../../core/extensions/helper/push_notifications.dart';
import '../../../../core/extensions/workspace.dart';
import '../../../../core/services/data_store.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../cubits/user/home/bottom_bar_cubit.dart';
import '../../../cubits/user/home/general_cubit.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../bookings/my_booking_screen.dart';
import '../chats/inbox_screen.dart';
import '../category/category_screen.dart';

class HomeMain extends StatefulWidget {
  final int? initialIndex;
  const HomeMain({super.key, required this.initialIndex});
  @override
  State<HomeMain> createState() => _HomeMainScreenState();
}

class _HomeMainScreenState extends State<HomeMain>
    with TickerProviderStateMixin {
  List<Widget> vehicleList = [
    const ItemHomeScreen(),
    const CategoryScreen(),
    const MyBooking(
      fromPropBooking: false,
    ),
    const InboxScreen(),
    AccountScreen()
  ];
  late TabController tabController;
  bool failed = false;
  bool hasGeneralData = false;
  bool msgUpdater = false;
  bool hasGeneralDataForBanner = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showNotification(context);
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

  bool darkMode = box.get("getDarkValue") ?? false;

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.black, // Change this to your desired color
      statusBarIconBrightness:
          Brightness.dark, // Brightness of status bar icons
    ));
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
              backgroundColor: notifires.getBoxColor,
              body: TabBarView(
                physics: const NeverScrollableScrollPhysics(),
                controller: tabController,
                children: vehicleList,
              ),
              floatingActionButton: Transform.translate(
                offset: Offset(0, 8),
                child: InkWell(
                  onTap: () {
                    context.read<BottomBarCubit>().changeTabIndex(2);
                  },
                  child: Container(
                    height: 60,
                    width: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          Colors.white,
                          Colors.grey.shade100,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                        BoxShadow(
                          color: Colors.white.withOpacity(0.8),
                          blurRadius: 6,
                          offset: const Offset(-2, -2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: ClipOval(
                        child: Image.asset(
                          onlyAppIcon,
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.miniCenterDocked,
              bottomNavigationBar: Container(
                decoration: BoxDecoration(
                    border: Border.all(width: 2, color: notifires.getBoxColor)),
                child: BottomAppBar(
                  shape: const CircularNotchedRectangle(),
                  height: 70,
                  padding: EdgeInsets.zero,
                  surfaceTintColor: notifires.getBoxColor,
                  color: notifires.getBoxColor,
                  child: TabBar(
                    onTap: (index) {
                      context.read<BottomBarCubit>().changeTabIndex(index);
                    },
                    labelPadding: EdgeInsets.zero,
                    controller: tabController,
                    indicator: BoxDecoration(),
                    tabs: [
                      Tab(
                        child:
                            BlocBuilder<BottomBarCubit, BottomBarChangeState>(
                          builder: (context, state) {
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                state.index == 0
                                    ? SvgPicture.asset(
                                        'assets/images/home_svg_2.svg',
                                        height: 23,
                                        colorFilter: ColorFilter.mode(
                                            getColorBasedOnActiveModuleId(),
                                            BlendMode.srcIn))
                                    : SvgPicture.asset(
                                        'assets/images/home_svg_1.svg',
                                        height: 23),
                                Text(
                                  "Home".translate(context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: regular2(context).copyWith(
                                    color: state.index == 0
                                        ? getColorBasedOnActiveModuleId()
                                        : grey3,
                                  ),
                                )
                              ],
                            );
                          },
                        ),
                      ),
                      Tab(
                        child:
                            BlocBuilder<BottomBarCubit, BottomBarChangeState>(
                          builder: (context, state) {
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                state.index == 1
                                    ? SvgPicture.asset(
                                        'assets/images/category_svg_2.svg',
                                        height: 23,
                                        colorFilter: ColorFilter.mode(
                                            getColorBasedOnActiveModuleId(),
                                            BlendMode.srcIn))
                                    : SvgPicture.asset(
                                        'assets/images/category_svg_1.svg',
                                        height: 23),
                                Text(
                                  "Category".translate(context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: regular2(context).copyWith(
                                      color: state.index == 1
                                          ? getColorBasedOnActiveModuleId()
                                          : grey3),
                                )
                              ],
                            );
                          },
                        ),
                      ),
                      Tab(
                        child:
                            BlocBuilder<BottomBarCubit, BottomBarChangeState>(
                          builder: (context, state) {
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  "Booking".translate(context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: regular2(context).copyWith(
                                      color: state.index == 2
                                          ? getColorBasedOnActiveModuleId()
                                          : grey3),
                                )
                              ],
                            );
                          },
                        ),
                      ),
                      Tab(
                        child:
                            BlocBuilder<BottomBarCubit, BottomBarChangeState>(
                          builder: (context, state) {
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                state.index == 3
                                    ? SvgPicture.asset(
                                        'assets/images/chat_svg_2.svg',
                                        height: 23,
                                        colorFilter: ColorFilter.mode(
                                            getColorBasedOnActiveModuleId(),
                                            BlendMode.srcIn))
                                    : SvgPicture.asset(
                                        'assets/images/chat_svg_1.svg',
                                        height: 23),
                                Text(
                                  "Chat".translate(context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: regular2(context).copyWith(
                                      color: state.index == 3
                                          ? getColorBasedOnActiveModuleId()
                                          : grey3),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      Tab(
                        child:
                            BlocBuilder<BottomBarCubit, BottomBarChangeState>(
                          builder: (context, state) {
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                state.index == 4
                                    ? SvgPicture.asset(
                                        'assets/images/profile_svg_2.svg',
                                        height: 23,
                                        colorFilter: ColorFilter.mode(
                                            getColorBasedOnActiveModuleId(),
                                            BlendMode.srcIn))
                                    : SvgPicture.asset(
                                        'assets/images/profile_svg_1.svg',
                                        height: 23),
                                Text(
                                  "Profile".translate(context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: regular2(context).copyWith(
                                      color: state.index == 4
                                          ? getColorBasedOnActiveModuleId()
                                          : grey3,
                                      overflow: TextOverflow.ellipsis),
                                )
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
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
                  "plus_unibooker".translate(context),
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
