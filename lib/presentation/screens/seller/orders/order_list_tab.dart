import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../domain/entities/booking_model.dart';
import '../../../cubits/seller/orders/orders_cubit.dart';
import '../../../widgets/user/data_not_found.dart';
import '../../../widgets/user/shimmer_widget.dart';

import 'order_list_wiget.dart';

class OrderListTab extends StatefulWidget {
  final bool fromPropBooking;
  final String type;
  final String emptyMessage;
  final String cancelButtonLabel;

  const OrderListTab({
    super.key,
    required this.fromPropBooking,
    required this.type,
    required this.emptyMessage,
    required this.cancelButtonLabel,
  });

  @override
  State<OrderListTab> createState() => _OrderListTabState();
}

class _OrderListTabState extends State<OrderListTab> {
  RefreshController refreshController = RefreshController();
  BookingModel? bookingModel;
  List<Bookings> list = [];
  num offset = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    context
        .read<MyOrderCubit>()
        .getOrders(type: widget.type, offset: '$offset');
  }

  @override
  void dispose() {
    refreshController.dispose();
    super.dispose();
  }

  onLoading() {
    isLoading = false;
    context
        .read<MyOrderCubit>()
        .getOrders(type: widget.type, offset: '$offset');
    refreshController.loadComplete();
  }

  onRefresh() {
    isLoading = true;
    bookingModel = null;
    list = [];
    setState(() {});
    offset = 0;
    context
        .read<MyOrderCubit>()
        .getOrders(type: widget.type, offset: '$offset');
    refreshController.refreshCompleted();
  }

  stateSetter(fn) => setState(() {});

  void onItemCancelled(int index) {
    setState(() {
      list.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: notifires.getbgcolor,
        body:
            BlocBuilder<MyOrderCubit, MyOrdersState>(builder: (context, state) {
          if (state is OrderLoading) {
            if (isLoading == true) {
              return myBookingScreenShimmer();
            }
          } else if (state is OrderSuccess && state.type == widget.type) {
            bookingModel = state.bookingModel;

            if (bookingModel != null &&
                bookingModel!.data != null &&
                bookingModel!.data!.bookings != null) {
              if (isLoading) {
                list = (bookingModel!.data!.bookings!);
                offset = bookingModel!.data!.offset!;
              } else {
                list.addAll(bookingModel!.data!.bookings!);
                offset = bookingModel!.data!.offset!;
              }
            }
          }

          return SmartRefresher(
            controller: refreshController,
            onRefresh: onRefresh,
            onLoading: onLoading,
            enablePullUp: offset == -1 ? false : true,
            child: list.isEmpty
                ? Center(
                    child: buildNoDataWidget(
                      context,
                      widget.emptyMessage.translate(context),
                    ),
                  )
                : myBookingHostList(
                    list,
                    widget.cancelButtonLabel,
                    stateSetter,
                    widget.fromPropBooking,
                    widget.type,
                    onItemCancelled,
                  ),
          );
        }));
  }
}
