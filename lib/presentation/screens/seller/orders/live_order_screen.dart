import 'package:flutter/material.dart';

import 'order_list_tab.dart';

class LiveOrders extends StatelessWidget {
  final bool fromPropBooking;

  LiveOrders({
    super.key,
    required this.fromPropBooking,
  });

  @override
  Widget build(BuildContext context) {
    return OrderListTab(
      fromPropBooking: fromPropBooking,
      type: "ongoing",
      emptyMessage: "No Ongoing Order Availability",
      cancelButtonLabel: "Cancel",
    );
  }
}
