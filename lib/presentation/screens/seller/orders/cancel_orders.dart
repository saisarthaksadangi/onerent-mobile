import 'package:flutter/material.dart';

import 'order_list_tab.dart';

// ignore: must_be_immutable
class CancelOrders extends StatelessWidget {
  bool fromPropBooking;
  CancelOrders({super.key, required this.fromPropBooking});

  @override
  Widget build(BuildContext context) {
    return OrderListTab(
      fromPropBooking: fromPropBooking,
      type: "Cancelled",
      emptyMessage: "No Cancelled Available",
      cancelButtonLabel: "Cancelled",
    );
  }
}
