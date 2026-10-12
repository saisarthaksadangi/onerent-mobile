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

class LiveBooking extends StatefulWidget {
  final bool? fromPropBooking;

  const LiveBooking({
    super.key,
    this.fromPropBooking,
  });

  @override
  State<LiveBooking> createState() => _LiveBookingState();
}

class _LiveBookingState extends State<LiveBooking> {
  RefreshController refreshController = RefreshController();

  num offset = 0;
  bool isShimmer = false;
  @override
  void initState() {
    super.initState();
    isShimmer = true;
    context
        .read<BookingCubit>()
        .getBookingRecord(bookingType: "ongoing", offset: offset.toString());
  }

  onLoading() {
    isShimmer = false;
    context
        .read<BookingCubit>()
        .getBookingRecord(bookingType: "ongoing", offset: offset.toString());
    refreshController.loadComplete();
  }

  onRefresh() {
    isShimmer = true;

    list = [];
    setState(() {});
    offset = 0;

    context
        .read<BookingCubit>()
        .getBookingRecord(bookingType: "ongoing", offset: offset.toString());
  }

  List<Bookings> list = [];

  stateSetter(fn) => setState(() {});

  void onItemCancelled() {}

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
              state.type.toString() == "ongoing") {
            if (offset == 0) {
              list = (state.bookingModel.data!.bookings ?? []);
              offset = state.bookingModel.data!.offset!;
            } else {
              list.addAll(state.bookingModel.data!.bookings!);
            }

            context.read<BookingCubit>().clear();
          } else if (state is BookingFailureState) {
            return buildNoDataWidget(
                context, "No Live Booking Availability".translate(context));
          }

          return SmartRefresher(
              controller: refreshController,
              onRefresh: onRefresh,
              onLoading: onLoading,
              enablePullUp: offset == -1 ? false : true,
              child: list.isEmpty
                  ? buildNoDataWidget(context,
                      "No Live Booking Availability".translate(context))
                  : myBookingList(
                      list,
                      "ongoing",
                      setState,
                      widget.fromPropBooking ?? false,
                      "ongoing",
                      onItemCancelled));
        }));
  }
}
