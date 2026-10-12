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

class PreviousBooking extends StatefulWidget {
  final bool? fromPropBooking;
  const PreviousBooking({super.key, this.fromPropBooking});

  @override
  State<PreviousBooking> createState() => _PreviousBookingState();
}

class _PreviousBookingState extends State<PreviousBooking> {
  List<Bookings> listpreview = [];
  num offset = 0;

  RefreshController refreshController = RefreshController();

  void onItemCancelled() {}

  bool isShimmer = false;

  @override
  void initState() {
    super.initState();
    isShimmer = true;
    context
        .read<BookingCubit>()
        .getBookingRecord(bookingType: "previous", offset: offset.toString());
  }

  onLoading() {
    isShimmer = false;
    context
        .read<BookingCubit>()
        .getBookingRecord(bookingType: "previous", offset: "$offset");
    refreshController.loadComplete();
  }

  onRefresh() {
    isShimmer = true;
    listpreview = [];
    setState(() {});
    offset = 0;
    context
        .read<BookingCubit>()
        .getBookingRecord(bookingType: "previous", offset: offset.toString());
  }

  stateSetter(fn) => setState(() {});
  @override
  void dispose() {
    refreshController.dispose(); // Dispose the RefreshController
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
          } else if (state is BookingSuccessState && state.type == "previous") {
            if (offset == 0) {
              listpreview = (state.bookingModel.data!.bookings ?? []);
              offset = state.bookingModel.data!.offset!;
            } else {
              listpreview.addAll(state.bookingModel.data!.bookings!);
            }
            context.read<BookingCubit>().clear();
          } else if (state is BookingFailureState) {
            return buildNoDataWidget(
                context, "No Completed Available".translate(context));
          }

          return SmartRefresher(
              controller: refreshController,
              onRefresh: onRefresh,
              onLoading: onLoading,
              enablePullUp: offset == -1 ? false : true,
              child: listpreview.isEmpty
                  ? buildNoDataWidget(
                      context, "No Completed Available".translate(context))
                  : myBookingList(
                      listpreview,
                      "Add Review",
                      setState,
                      widget.fromPropBooking ?? false,
                      "Previous",
                      onItemCancelled));
        }));
  }
}
