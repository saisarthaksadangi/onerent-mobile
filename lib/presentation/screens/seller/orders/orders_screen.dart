import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/presentation/cubits/user/home/bottom_bar_cubit.dart';
import 'package:unibooker_classify/presentation/screens/seller/orders/live_order_screen.dart';
import 'package:unibooker_classify/presentation/screens/seller/orders/previous_orders.dart';
import 'package:unibooker_classify/presentation/screens/seller/orders/upcoming_orders.dart';
import '../../../../../core/utils/common_widgets.dart';
import '../../../../../core/extensions/workspace.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import 'cancel_orders.dart';

class OrdersScreen extends StatefulWidget {
  final bool? fromPropBooking;
  OrdersScreen({super.key, this.fromPropBooking});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with TickerProviderStateMixin {
  int tabIndexOfMybooking = 0;

  TabController? tabController;
  int index = 0;
  @override
  void initState() {
    super.initState();
    tabController = TabController(initialIndex: 0, vsync: this, length: 4);
    tabController!.addListener(() {
      index = tabController!.index;
      setState(() {});
    });
  }

  @override
  void dispose() {
    tabController?.removeListener(() {});
    tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        if (widget.fromPropBooking == false) {
          context.read<BottomBarCubit>().changeTabIndex(0);
        } else {
          navigatorKey.currentState!.pop();

          ;
        }
        return false;
      },
      child: Align(
        alignment: Alignment.center,
        child: SizedBox(
          width: Dimensions.containerWidth,
          child: Scaffold(
              backgroundColor: notifires.getbgcolor,
              appBar: AppBar(
                automaticallyImplyLeading: false,
                backgroundColor: notifires.getbgcolor,
                elevation: 0,
                leadingWidth: 80,
                centerTitle: true,
                leading: widget.fromPropBooking == false
                    ? const SizedBox()
                    : GestureDetector(
                        onTap: () {
                          if (widget.fromPropBooking == true) {
                            navigatorKey.currentState!.pop();

                            ;
                            return;
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(
                              left: 20, top: 8, bottom: 8, right: 20),
                          child: PhysicalModel(
                            color: Colors.transparent,
                            shadowColor: notifires.getGrey4whiteColor,
                            elevation:
                                5.0, // Adjust the elevation value as needed
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              alignment: Alignment.center,
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(
                                  color: notifires.getboxcolor,
                                  borderRadius: BorderRadius.circular(8)),
                              child: Icon(Icons.arrow_back,
                                  color: getColorBasedOnActiveModuleId()),
                            ),
                          ),
                        )),
                title: Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Text("Orders".translate(context),
                      style: plusJakartaSemiBold(context).copyWith(
                          fontSize: 20,
                          color: getColorBasedOnActiveModuleId())),
                ),
              ),
              body: showerrorWhenloginwithOtherDevice == "token not match"
                  ? Center(child: showTokenExpirePlease(context))
                  : token.isEmpty
                      ? Center(child: notLoginWidget(context))
                      : SafeArea(
                          child: Column(children: <Widget>[
                          TabBar(
                            indicatorColor: getColorBasedOnActiveModuleId(),
                            dividerColor: notifires.getbgcolor,
                            controller: tabController,
                            labelColor: getColorBasedOnActiveModuleId(),
                            unselectedLabelStyle: plusJakartaMedium(context)
                                .copyWith(
                                    fontSize: 14,
                                    color: notifires.getGrey2whiteColor),
                            labelStyle:
                                plusJakartaBold(context).copyWith(fontSize: 14),
                            unselectedLabelColor: notifires.getGrey2whiteColor,
                            tabs: [
                              Tab(
                                text: "Upcoming".translate(context),
                              ),
                              Tab(
                                text: "Live".translate(context),
                              ),
                              Tab(
                                text: "Previous".translate(context),
                              ),
                              Tab(
                                text: "Cancelled".translate(context),
                              ),
                            ], // list of tabs
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          Expanded(
                            child: TabBarView(
                              controller: tabController,
                              children: [
                                UpcomingOrders(
                                    fromPropBooking: widget.fromPropBooking!),
                                LiveOrders(
                                    fromPropBooking: widget.fromPropBooking!),
                                PreviousOrders(
                                    fromPropBooking: widget.fromPropBooking!),
                                CancelOrders(
                                    fromPropBooking: widget.fromPropBooking!),
                              ],
                            ),
                          ),
                        ]))),
        ),
      ),
    );
  }
}
