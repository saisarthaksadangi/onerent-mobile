import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/screens/user/bookings/live_booking_screen.dart';
import 'package:unibooker_classify/presentation/screens/user/bookings/previous_trip_screen.dart';
import 'package:unibooker_classify/presentation/screens/user/bookings/upcomming_trip.dart';
import '../../../../core/extensions/workspace.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../cubits/user/home/bottom_bar_cubit.dart';
import 'cancelled_trip_screen.dart';

class MyBooking extends StatefulWidget {
  final bool? fromPropBooking;
  const MyBooking({super.key, this.fromPropBooking});
  @override
  State<MyBooking> createState() => _MyBookingState();
}

class _MyBookingState extends State<MyBooking> with TickerProviderStateMixin {
  TabController? tabController;
  int index = 0;
  @override
  void initState() {
    super.initState();
    tabController = TabController(initialIndex: 0, vsync: this, length: 4);

    tabController = TabController(length: 4, vsync: this, initialIndex: 0);
    context.read<BookingTapCubit>().stream.listen((state) {
      if (tabController?.index != state.index) {
        tabController?.animateTo(state.index);
      }
    });
  }

  @override
  void dispose() {
    tabController?.removeListener(() {});
    tabController?.dispose();
    super.dispose();
  }

  void _handleBackNavigation() {
    if (widget.fromPropBooking == false) {
      context.read<BottomBarCubit>().changeTabIndex(0);
      return;
    }

    goBack();
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        _handleBackNavigation();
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
                          goBack();
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(
                              left: 20, top: 8, bottom: 8, right: 20),
                          child: PhysicalModel(
                            color: Colors.transparent,
                            shadowColor: notifires.getGrey4whiteColor,
                            elevation: 5.0,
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
                  child: Text("My Bookings".translate(context),
                      style: plusJakartaSemiBold(context).copyWith(
                          fontSize: 18,
                          color: getColorBasedOnActiveModuleId())),
                ),
              ),
              body: token.isEmpty
                  ? Center(child: notLoginWidget(context))
                  : SafeArea(
                      child: Column(children: <Widget>[
                      TabBar(
                        onTap: (index) {
                          context.read<BookingTapCubit>().changeTabIndex(index);
                        },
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
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Expanded(
                        child: TabBarView(
                          controller: tabController,
                          children: const [
                            MyUpComingBooking(),
                            LiveBooking(),
                            PreviousBooking(),
                            CancelledBooking(),
                          ],
                        ),
                      ),
                    ]))),
        ),
      ),
    );
  }
}
