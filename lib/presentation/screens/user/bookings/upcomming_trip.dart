import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/user/booking/booking_cubit.dart';

import '../../../../core/utils/theme/project_colors.dart';
import '../../../../domain/entities/booking_model.dart';
 import '../../../widgets/user/data_not_found.dart';
import '../../../widgets/user/shimmer_widget.dart';
import 'booking_list_wiget.dart';

class MyUpComingBooking extends StatefulWidget {
  final bool? fromPropBooking;

  const MyUpComingBooking({
    super.key,
    this.fromPropBooking,
  });

  @override
  State<MyUpComingBooking> createState() => _MyUpComingBookingState();
}

class _MyUpComingBookingState extends State<MyUpComingBooking> {
  RefreshController refreshController = RefreshController();

  num offset = 0;
  bool isShimmer = false;
  @override
  void initState() {
    super.initState();
    isShimmer = true;
    context
        .read<BookingCubit>()
        .getBookingRecord(bookingType: "upcoming", offset: offset.toString());
  }

  onLoading() {
    isShimmer = false;
    context
        .read<BookingCubit>()
        .getBookingRecord(bookingType: "upcoming", offset: offset.toString());
    refreshController.loadComplete();
  }

  onRefresh() {
    isShimmer = true;

    list = [];
    setState(() {});
    offset = 0;

    context
        .read<BookingCubit>()
        .getBookingRecord(bookingType: "upcoming", offset: offset.toString());
  }

  List<Bookings> list = [];

  stateSetter(fn) => setState(() {});

  void onItemCancelled() {
    isShimmer = true;

    list = [];
    setState(() {});
    offset = 0;

    context
        .read<BookingCubit>()
        .getBookingRecord(bookingType: "upcoming", offset: offset.toString());
  }

  @override
  void dispose() {
    refreshController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: notifires.getbgcolor,
        body:
            BlocBuilder<BookingCubit, BookingState>(builder: (context, state) {
          if (state is BookingLoadingState) {
            if (isShimmer == true) {
              return myBookingScreenShimmer();
            }
          } else if (state is BookingSuccessState &&
              state.type.toString() == "upcoming") {
            if (offset == 0) {
              list = (state.bookingModel.data!.bookings ?? []);
              offset = state.bookingModel.data!.offset!;
            } else {
              list.addAll(state.bookingModel.data!.bookings!);
            }

            context.read<BookingCubit>().clear();
          } else if (state is BookingFailureState) {
            return buildNoDataWidget(
                context, "No Upcoming Booking Availability".translate(context));
          }

          return SmartRefresher(
              controller: refreshController,
              onRefresh: onRefresh,
              onLoading: onLoading,
              enablePullUp: offset == -1 ? false : true,
              child: list.isEmpty
                  ? buildNoDataWidget(context,
                      "No Upcoming Booking Availability".translate(context))
                  : myBookingList(list, "Cancel", setState,
                      widget.fromPropBooking ?? false, "UpComing", onRefresh));
        }));
  }
}
