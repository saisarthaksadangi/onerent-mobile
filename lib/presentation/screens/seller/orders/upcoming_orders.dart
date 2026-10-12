import 'package:flutter/material.dart';

import 'order_list_tab.dart';

// ignore: must_be_immutable
class UpcomingOrders extends StatelessWidget {
  bool fromPropBooking;

  UpcomingOrders({
    super.key,
    required this.fromPropBooking,
  });

  @override
  Widget build(BuildContext context) {
    return OrderListTab(
      fromPropBooking: fromPropBooking,
      type: "upcoming",
      emptyMessage: "No upcoming Order Availability",
      cancelButtonLabel: "Cancel",
    );
  }
}
