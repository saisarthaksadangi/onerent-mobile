import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/extensions/workspace.dart';
import 'package:unibooker_classify/domain/entities/dashboard_host.dart';
import 'package:unibooker_classify/domain/entities/my_items_model.dart';
import 'package:unibooker_classify/presentation/cubits/user/home/bottom_bar_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/seller/home/dash_board_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/seller/host_search/host_search_cubit.dart';
import 'package:unibooker_classify/presentation/screens/auth/login_screen.dart';
import 'package:unibooker_classify/presentation/screens/seller/financial_report_screen.dart';
import 'package:unibooker_classify/presentation/widgets/user/check_internet_connection.dart';
import 'package:unibooker_classify/presentation/widgets/user/user_miscellaneous_project_elements.dart';
import 'package:unibooker_classify/presentation/widgets/user/shimmer_widget.dart';
import 'package:unibooker_classify/presentation/screens/seller/host_search/host_search_screen.dart';
import 'package:unibooker_classify/presentation/screens/seller/initial_host_common_screen.dart';
import 'package:unibooker_classify/presentation/screens/seller/items_host/editItems/edit_first_screen.dart';
import 'package:unibooker_classify/presentation/screens/seller/common_widget_host.dart';

class DashBoardScreen extends StatefulWidget {
  final ScreenMode mode;
  const DashBoardScreen({
    super.key,
    required this.mode,
  });

  @override
  State<DashBoardScreen> createState() => _DashBoardScreenState();
}

class _DashBoardScreenState extends State<DashBoardScreen> {
  final RefreshController _refreshController = RefreshController();
  final GlobalKey _vehiclesSectionKey = GlobalKey();

  MyItemsModel? _myItemsModels;
  DashboardData? dashboardData;
  List<Items> _itemsList = [];
  num _offset = 0;

  String _totalSales = '0';
  String _todayOrder = '0';
  String _totalProduct = '0';
  String _pendingOrder = '0';
  String _confirmOrder = '0';
  String _cancelledOrder = '0';
  String totalWeekBooking = '0';
  String totalWeekEarning = '0';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _clearData();
      _initializeData();
    });
  }

  void _clearData() {
    _myItemsModels = null;
    _itemsList.clear();
    _offset = 0;
    setState(() {});
  }

  void _initializeData() async {
    await Future.delayed(const Duration(milliseconds: 800), () {
      context.read<DashBoardCubit>().getMyItems(offset: _offset.toString());
      context.read<DashBoardCubit>().getDashBordData();
    });
  }

  void _onLoading() {
    if (_myItemsModels == null) {
      _refreshController.loadComplete();
      return;
    }
    context.read<DashBoardCubit>().getMyItems(offset: _offset.toString());
    _refreshController.loadComplete();
  }

  void _onRefresh() {
    if (_myItemsModels == null) {
      _refreshController.refreshCompleted();
      return;
    }
    _clearData();
    context.read<DashBoardCubit>().getDashBordData();
    context.read<DashBoardCubit>().getMyItems(offset: _offset.toString());
    _refreshController.refreshCompleted();
  }

  void _scrollToVehiclesSection() {
    Scrollable.ensureVisible(
      _vehiclesSectionKey.currentContext!,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeIn,
    );
  }

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        dialogExit(context);
        return false;
      },
      child: CustomConnectionNotifier(
        child: Scaffold(
          backgroundColor: notifires.getbgcolor,
          appBar: _buildAppBar(context),
          body: BlocListener<HostSearchCubit, HostSearchState>(
            listener: (context, state) {
              if (state is SearchDeleteSuccess) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  Widgets.hideLoder(context);
                  _itemsList
                      .removeWhere((item) => item.id.toString() == state.id);

                  setState(() {});
                });
              }
            },
            child: BlocListener<DashBoardCubit, DashBoardState>(
              listener: _handleStateChanges,
              child: BlocBuilder<DashBoardCubit, DashBoardState>(
                builder: (context, state) {
                  return SmartRefresher(
                    controller: _refreshController,
                    onRefresh: _onRefresh,
                    onLoading: _onLoading,
                    enablePullUp: _offset == -1 ? false : true,
                    child: ListView(
                      children: [
                        _buildAnalyticsSection(context),
                        _buildWeeklyChartSection(),
                        _buildWeeklyStatsSection(),
                        _buildVehiclesSection(context),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(190),
      child: DashboardHeader(
        userName:
            "${loginModel?.data?.firstName ?? ''} ${loginModel?.data?.lastName ?? ''}",
        userEmail: loginModel?.data?.email ?? "",
        userImage: myImage,
        backgroundColor: getColorBasedOnActiveModuleId(),
        items: [
          DashboardItem(
            icon: Icons.add,
            label: "Add Item",
            onTap: () => goTo(InitialHostCommonScreen()),
          ),
          DashboardItem(
            icon: Icons.calendar_today,
            label: "My Booking",
            onTap: () => context.read<BottomBarCubit>().changeTabIndex(2),
          ),
          DashboardItem(
            icon: Icons.payment,
            label: "Pay Out",
            onTap: () {
              goTo(FinanceMainScreen(isFormHome: true));
            },
          ),
          DashboardItem(
            icon: Icons.list_alt,
            label: "Items List",
            onTap: _scrollToVehiclesSection,
          ),
        ],
      ),
    );
  }

  void _handleStateChanges(BuildContext context, DashBoardState state) {
    if (state is DeleteMyItemsLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Widgets.showLoader(context);
      });
    } else if (state is DeleteMyItemsSuccess) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Widgets.hideLoder(context);
        _itemsList.removeWhere((item) => item.id.toString() == state.id);
        showToastMessage(state.massege);
        setState(() {});
      });
    } else if (state is DeleteFailed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Widgets.hideLoder(context);
      });

      showErrorToastMessage(state.error);
    } else if (state is DashBoardMyItemsSuccess) {
      _myItemsModels = state.myItemsModel;
      _itemsList.addAll(_myItemsModels!.data!.items!);
      _offset = _myItemsModels!.data!.offset!;

      if (_myItemsModels!.data!.hoststatus == "0") {
        _handleHostBlocked(context);
      }
    } else if (state is DashBoardSuccess) {
      dashboardData = state.dashboardStatsResponse.data!.data;
      _updateDashboardData();
    } else if (state is DashBoardFailed) {
      showErrorToastMessage(state.error);
    }
  }

  void _handleHostBlocked(BuildContext context) {
    hostblocked(context);
    Future.delayed(const Duration(seconds: 5), () {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
            builder: (context) => LoginScreen(
                  fromInside: false,
                )),
        (Route<dynamic> route) => false,
      );
    });
  }

  void _updateDashboardData() {
    _totalSales = dashboardData?.totalSales.toString() ?? "NA";
    _todayOrder = dashboardData?.todayOrders.toString() ?? "NA";
    _totalProduct = dashboardData?.newProducts.toString() ?? "NA";
    _pendingOrder = dashboardData?.pendingOrders.toString() ?? "NA";
    _cancelledOrder = dashboardData?.cancelledOrders.toString() ?? "NA";
    _confirmOrder = dashboardData?.confirmedOrders.toString() ?? "NA";
    totalWeekBooking = dashboardData?.weeklyTotalBookings.toString() ?? "NA";
    totalWeekEarning = dashboardData?.weeklyTotalEarnings.toString() ?? "NA";
  }

  Widget _buildAnalyticsSection(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 15),
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeLarge),
          child: Row(
            children: [
              Text(
                'Analytics OverView'.translate(context),
                style: plusJakartaSemiBold(context).copyWith(
                  fontSize: 16,
                  color: getColorBasedOnActiveModuleId(),
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () {
                  goTo(FinanceMainScreen(isFormHome: true));
                },
                child: Text(
                  'See All'.translate(context),
                  style: plusJakartaMedium(context)
                      .copyWith(color: getColorBasedOnActiveModuleId()),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: GridView.builder(
            padding: const EdgeInsets.all(8),
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisExtent: 66,
              mainAxisSpacing: 8,
            ),
            itemCount: _getAnalyticsItems().length,
            itemBuilder: (context, index) {
              final item = _getAnalyticsItems()[index];
              return analyticOverview(
                item["image"]!,
                item["title"]!,
                item["subtitle"]!,
                context,
              );
            },
          ),
        ),
      ],
    );
  }

  List<Map<String, String>> _getAnalyticsItems() {
    return [
      {
        "title": _totalSales,
        "image": "assets/images/wallet-2.svg",
        "subtitle": "Total booking",
      },
      {
        "title": _totalProduct,
        "image": "assets/images/arrange-circle.svg",
        "subtitle": "Total Product",
      },
      {
        "title": _todayOrder,
        "image": "assets/images/box.svg",
        "subtitle": "Today Order",
      },
      {
        "title": _pendingOrder,
        "image": "assets/images/profile-2user.svg",
        "subtitle": "Pending Order",
      },
      {
        "title": _confirmOrder,
        "image": "assets/images/profile-2user.svg",
        "subtitle": "Confirm Order",
      },
      {
        "title": _cancelledOrder,
        "image": "assets/images/profile-2user.svg",
        "subtitle": "Cancelled Order",
      },
    ];
  }

  Widget _buildWeeklyChartSection() {
    return Column(
      children: [
        const SizedBox(height: 15),
        Padding(
          padding: const EdgeInsets.only(left: 15),
          child: Text(
            "Daily Earning Graph".translate(context),
            style: poppinsSemiBold(context).copyWith(
              fontSize: 16,
              color: getColorBasedOnActiveModuleId(),
            ),
          ),
        ),
        const SizedBox(height: 15),
        WeeklyBarChart(dashboardData?.weeklyIncomeReport),
      ],
    );
  }

  Widget _buildWeeklyStatsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildStatCard(
            title: "This Week".translate(context),
            value: "$totalWeekBooking",
            subtitle: "Total Booking".translate(context),
          ),
          _buildStatCard(
            title: "This Week".translate(context),
            value: "$currency $totalWeekEarning",
            subtitle: "Total Earning".translate(context),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
      {required String title,
      required String value,
      required String subtitle}) {
    return Container(
      height: 83,
      width: MediaQuery.of(context).size.width / 2.3,
      decoration: BoxDecoration(
        color: notifires.getLightGrayWhiteColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: pureBlack.withValues(alpha: 0.1)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: plusJakartaMedium(context).copyWith(
              fontSize: 12,
              color: notifires.getRichBlackWhiteColor,
            ),
          ),
          Text(
            value,
            style: poppinsMedium(context).copyWith(
              fontSize: 12,
              color: getColorBasedOnActiveModuleId(),
            ),
          ),
          Text(
            subtitle,
            style: plusJakartaMedium(context).copyWith(
              fontSize: 12,
              color: notifires.getRichBlackWhiteColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehiclesSection(BuildContext context) {
    return Column(
      key: _vehiclesSectionKey,
      children: [
        const SizedBox(height: 15),
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeLarge),
          child: Row(
            children: [
              Text(
                'My Vehicles'.translate(context),
                style: poppinsSemiBold(context).copyWith(
                  fontSize: 16,
                  color: getColorBasedOnActiveModuleId(),
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () => goTo(HostSearchScreen()),
                child: Text(
                  'See All'.translate(context),
                  style: plusJakartaMedium(context).copyWith(
                    color: getColorBasedOnActiveModuleId(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        _buildVehiclesList(context),
        const SizedBox(height: 70),
      ],
    );
  }

  Widget _buildVehiclesList(BuildContext context) {
    if (_myItemsModels == null) {
      return verticalForHome();
    }

    if (_itemsList.isEmpty) {
      return AddItems(
        title: "You don't have any List".translate(context),
        subTitle: staticContantForHost(context),
        btnTxt: "Add New List".translate(context),
        onTap: _handleAddNewItem,
      );
    }

    return ListView.builder(
      itemCount: _itemsList.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        var data = _itemsList[index];
        return MyItemWidget(context: context, item: data);
      },
    );
  }

  void _handleAddNewItem() {
    if (showerrorWhenloginwithOtherDevice == "token not match") {
      showErrorToastMessage("Please login again");
      return;
    }

    if (checkItemPiblicationLimit.toString() == "0") {
      showErrorToastMessage(
        "You have reached the limit for publishing items. Please contact the admin for further assistance.",
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const InitialHostCommonScreen()),
    );
  }

  Widget MyItemWidget({
    required BuildContext context,
    required Items item,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
      child: Container(
        decoration: BoxDecoration(
          color: notifires.getboxcolor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Item Image
            Container(
              height: 156,
              width: MediaQuery.of(context).size.width,
              child: item.frontImage?.thumbnail == null
                  ? getErrorImage()
                  : ClipRRect(
                      borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(12),
                          topLeft: Radius.circular(12)),
                      child: myNetworkImageFitWidth(
                          "${item.frontImage!.thumbnail}", BoxFit.cover)),
            ),
            const SizedBox(height: 10),

            // Title and Price
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.title.toString(),
                      maxLines: 1,
                      style: plusJakartaSemiBold(context).copyWith(
                        fontSize: 15,
                        color: notifires.getRichBlackWhiteColor,
                      ),
                    ),
                  ),
                  Text(
                    "$currency ${item.price}/day",
                    maxLines: 1,
                    style: plusJakartaRegular(context).copyWith(
                      fontSize: 14,
                      color: notifires.getRichBlackWhiteColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 3),
            const Divider(),
            const SizedBox(height: 3),

            // Location and Status
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                children: [
                  Icon(Icons.location_on,
                      color: notifires.getRichBlackWhiteColor, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      (item.address?.length ?? 0) > 38
                          ? "${item.address!.substring(0, 38)}..."
                          : (item.address ?? ''),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: poppinsMedium(context).copyWith(
                        fontSize: 11,
                        color: notifires.getRichBlackWhiteColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    height: 17,
                    width: 58,
                    decoration: BoxDecoration(
                      color: item.status == "0" ? scarletRed : vibrantGreen,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Center(
                      child: Text(
                        item.status == "0"
                            ? "UnPublish".translate(context)
                            : "Publish".translate(context),
                        style: poppinsRegular(context).copyWith(
                          fontSize: 9,
                          color: whiteColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Action Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildActionButton(
                    text: "Delete".translate(context),
                    backgroundColor: getColorBasedOnActiveModuleId(),
                    textColor: whiteColor,
                    onTap: () => _showDeleteDialog(context, item),
                  ),
                  _buildActionButton(
                    text: "EDIT".translate(context),
                    backgroundColor: softBlush,
                    textColor: getColorBasedOnActiveModuleId(),
                    onTap: () => _navigateToEditScreen(context, item),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String text,
    required Color backgroundColor,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 45,
        width: MediaQuery.of(context).size.width / 2.5,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Center(
          child: Text(
            text,
            style: poppinsSemiBold(context).copyWith(
              fontSize: 13,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToEditScreen(BuildContext context, Items itemdata) {
    navigatorKey.currentState!
        .push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            EditFirstScreen(mode: ScreenMode.edit),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      ),
    )
        .then((value) {
      _myItemsModels = null;
      _offset = 0;
      _itemsList = [];
      context.read<DashBoardCubit>().getMyItems(offset: _offset.toString());
      setState(() {});
    });

    if (widget.mode == ScreenMode.edit) {
      item = itemdata;
    }
  }

  Future<void> _showDeleteDialog(BuildContext context, Items itemData) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: notifires.getbgcolor,
          surfaceTintColor: notifires.getblackwhiteColor,
          content: SingleChildScrollView(
            child: Column(
              children: [
                const Icon(
                  Icons.error,
                  size: 75,
                  color: Colors.red,
                ),
                Text(
                  '${"Do you want to delete".translate(context)} ${itemData.title!.length > 15 ? itemData.title!.substring(0, 16) : itemData.title!} ?',
                  textAlign: TextAlign.center,
                  style: smallHeadigAirBd.copyWith(
                    color: notifires.getwhiteblackColor,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      backgroundColor: whiteColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side:
                            BorderSide(color: getColorBasedOnActiveModuleId()),
                      ),
                    ),
                    child: Text(
                      "Cancel".translate(context),
                      style: TextStyle(color: blackColor),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.read<DashBoardCubit>().deleteItem(
                            id: itemData.id.toString(),
                          );
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: getColorBasedOnActiveModuleId(),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      "Yes".translate(context),
                      style: TextStyle(color: whiteColor),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class WeeklyBarChart extends StatefulWidget {
  final WeeklyIncomeReport? weeklyIncomeReport;

  const WeeklyBarChart(this.weeklyIncomeReport, {super.key});

  @override
  State<WeeklyBarChart> createState() => _WeeklyBarChartState();
}

class _WeeklyBarChartState extends State<WeeklyBarChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  List<Map<String, dynamic>> data = [];

  @override
  void initState() {
    super.initState();
    _initializeData();
    _setupAnimation();
  }

  @override
  void didUpdateWidget(WeeklyBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.weeklyIncomeReport != widget.weeklyIncomeReport) {
      _initializeData();
      _animationController.reset();
      _animationController.forward();
    }
  }

  void _initializeData() {
    data = [
      {
        "day": "M",
        "amount": widget.weeklyIncomeReport?.monday?.toDouble() ?? 0.0,
        "fullDay": "Monday"
      },
      {
        "day": "T",
        "amount": widget.weeklyIncomeReport?.tuesday?.toDouble() ?? 0.0,
        "fullDay": "Tuesday"
      },
      {
        "day": "W",
        "amount": widget.weeklyIncomeReport?.wednesday?.toDouble() ?? 0.0,
        "fullDay": "Wednesday"
      },
      {
        "day": "T",
        "amount": widget.weeklyIncomeReport?.thursday?.toDouble() ?? 0.0,
        "fullDay": "Thursday"
      },
      {
        "day": "F",
        "amount": widget.weeklyIncomeReport?.friday?.toDouble() ?? 0.0,
        "fullDay": "Friday"
      },
      {
        "day": "S",
        "amount": widget.weeklyIncomeReport?.saturday?.toDouble() ?? 0.0,
        "fullDay": "Saturday"
      },
      {
        "day": "S",
        "amount": widget.weeklyIncomeReport?.sunday?.toDouble() ?? 0.0,
        "fullDay": "Sunday"
      },
    ];
  }

  void _setupAnimation() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );

    _animationController.forward();
  }

  double get maxAmount {
    final maxValue =
        data.map((e) => e['amount'] as double).reduce((a, b) => a > b ? a : b);
    return maxValue > 0 ? maxValue * 1.2 : 250.0; // Add 20% padding
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 15, right: 15),
      child: Container(
        height: 220,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: notifires.getGrey5BlackColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(width: 1, color: Colors.black12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: data.asMap().entries.map((entry) {
                final index = entry.key;
                final dayData = entry.value;
                final double amount = dayData['amount'];
                final double animatedAmount = amount * _animation.value;
                final double barHeightFactor = animatedAmount / maxAmount;
                final double delayedAnimation =
                    (_animation.value - (index * 0.1)).clamp(0.0, 1.0);

                return _buildBarChartItem(
                  dayData: dayData,
                  barHeightFactor: barHeightFactor,
                  animatedAmount: animatedAmount,
                  delayedAnimation: delayedAnimation,
                  index: index,
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBarChartItem({
    required Map<String, dynamic> dayData,
    required double barHeightFactor,
    required double animatedAmount,
    required double delayedAnimation,
    required int index,
  }) {
    return Tooltip(
      message: '${dayData['fullDay']}: \$${dayData['amount']}',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Animated Bar Container
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutBack,
            width: 20,
            height: 105,
            decoration: BoxDecoration(
              color: Colors.black12.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: barHeightFactor,
                child: Container(
                  width: 20,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        getColorBasedOnActiveModuleId().withValues(alpha: 0.9),
                        getColorBasedOnActiveModuleId(),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: getColorBasedOnActiveModuleId()
                            .withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Opacity(
                    opacity: delayedAnimation,
                    child: Center(
                        // child: Text(
                        //   '\$${animatedAmount.toStringAsFixed(0)}',
                        //   style: const TextStyle(
                        //     color: Colors.white,
                        //     fontSize: 8,
                        //     fontWeight: FontWeight.bold,
                        //   ),
                        // ),
                        ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Day Label with animation
          AnimatedOpacity(
            opacity: delayedAnimation,
            duration: const Duration(milliseconds: 300),
            child: Text(
              dayData['day'],
              style: poppinsMedium(context).copyWith(
                color: getColorBasedOnActiveModuleId(),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Separator line
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: 25 * delayedAnimation,
            height: 1,
            color: grey4,
          ),

          const SizedBox(height: 8),

          // Amount text with animation
          AnimatedOpacity(
            opacity: delayedAnimation,
            duration: const Duration(milliseconds: 500),
            child: Text(
              '${double.parse(dayData['amount'].toString()).toStringAsFixed(2)}',
              style: poppinsMedium(context).copyWith(
                color: getColorBasedOnActiveModuleId(),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardHeader extends StatelessWidget {
  final String userName;
  final String userEmail;
  final String userImage;
  final Color backgroundColor;
  final List<DashboardItem> items;

  const DashboardHeader({
    Key? key,
    required this.userName,
    required this.userEmail,
    required this.userImage,
    required this.backgroundColor,
    required this.items,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(170),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
        child: AppBar(
          toolbarHeight: 170,
          automaticallyImplyLeading: false,
          scrolledUnderElevation: 0,
          backgroundColor: getColorBasedOnActiveModuleId(),
          centerTitle: true,
          title: Column(
            children: [
              Row(
                children: [
                  // User Avatar
                  ClipOval(
                    child: Container(
                      height: 50,
                      width: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.white),
                        shape: BoxShape.circle,
                      ),
                      child: Image.network(
                        userImage,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Icon(Icons.person, color: backgroundColor),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // User Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName,
                          style: plusJakartaBold(context)
                              .copyWith(color: Colors.white, fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          userEmail,
                          style: plusJakartaSemiBold(context)
                              .copyWith(color: whiteColor, fontSize: 15),
                          overflow: TextOverflow.ellipsis,
                        )
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Notification Icon
                  GestureDetector(
                    onTap: () {
                      goTo(HostSearchScreen());
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(6),
                      child: Icon(
                        Icons.search,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Dashboard Items Grid
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: items.map((item) {
                  return _DashboardItemButton(
                    icon: item.icon,
                    label: item.label,
                    onTap: item.onTap,
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardItemButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DashboardItemButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Icon(
                icon,
                color: getColorBasedOnActiveModuleId(),
                size: 26,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label.translate(context),
            style: plusJakartaSemiBold(context)
                .copyWith(color: whiteColor, fontSize: 12),
            textAlign: TextAlign.center,
          )
        ],
      ),
    );
  }
}

class DashboardItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  DashboardItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}
