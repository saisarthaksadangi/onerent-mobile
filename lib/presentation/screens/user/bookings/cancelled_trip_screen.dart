import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:unibooker_classify/presentation/cubits/user/booking/booking_cubit.dart';
import 'package:unibooker_classify/presentation/widgets/user/data_not_found.dart';
import 'package:unibooker_classify/core/utils/translate.dart';

import '../../../../core/utils/theme/project_colors.dart';
import '../../../../domain/entities/booking_model.dart';
 import '../../../widgets/user/shimmer_widget.dart';
import 'booking_list_wiget.dart';

class CancelledBooking extends StatefulWidget {
  final bool? fromPropBooking;
  const CancelledBooking({super.key, this.fromPropBooking});
  @override
  State<CancelledBooking> createState() => _CancelledBookingState();
}

class _CancelledBookingState extends State<CancelledBooking> {
  RefreshController refreshController = RefreshController();

  List<Bookings> listCancelledbookingList = [];
  num offset = 0;
  bool isShimmer = false;
  @override
  void initState() {
    super.initState();
    isShimmer = true;

    context
        .read<BookingCubit>()
        .getBookingRecord(bookingType: "Cancelled", offset: offset.toString());
  }

  onLoading() {
    isShimmer = false;
    context
        .read<BookingCubit>()
        .getBookingRecord(bookingType: "Cancelled", offset: offset.toString());
    refreshController.loadComplete();
  }

  onRefresh() {
    isShimmer = true;
    listCancelledbookingList = [];
    setState(() {});
    offset = 0;
    context
        .read<BookingCubit>()
        .getBookingRecord(bookingType: "Cancelled", offset: offset.toString());
  }

  void onItemCancelled() {}

  @override
  void dispose() {
    refreshController.dispose();
    super.dispose();
  }

  stateSetter(fn) => setState(() {});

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
              state.type == "Cancelled") {
            if (offset == 0) {
              listCancelledbookingList =
                  (state.bookingModel.data!.bookings ?? []);
              offset = state.bookingModel.data!.offset!;
            } else {
              listCancelledbookingList
                  .addAll(state.bookingModel.data!.bookings!);
            }
            context.read<BookingCubit>().clear();
          } else if (state is BookingFailureState) {
            return buildNoDataWidget(
                context, "No Cancelled Available".translate(context));
          }

          return SmartRefresher(
            controller: refreshController,
            onRefresh: onRefresh,
            onLoading: onLoading,
            enablePullUp: offset == -1 ? false : true,
            child: listCancelledbookingList.isEmpty
                ? buildNoDataWidget(
                    context, "No Cancelled Available".translate(context))
                : myBookingList(
                    listCancelledbookingList,
                    "Cancelled",
                    setState,
                    widget.fromPropBooking ?? false,
                    "Cancelled",
                    onItemCancelled),
          );
        }));
  }
}
