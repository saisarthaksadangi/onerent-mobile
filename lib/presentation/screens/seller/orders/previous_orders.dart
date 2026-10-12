import 'package:flutter/material.dart';

import 'order_list_tab.dart';

class PreviousOrders extends StatelessWidget {
  final bool fromPropBooking;
  PreviousOrders({super.key, required this.fromPropBooking});

  @override
  Widget build(BuildContext context) {
    return OrderListTab(
      fromPropBooking: fromPropBooking,
      type: "previous",
      emptyMessage: "No Completed Available",
      cancelButtonLabel: "Add Review",
    );
  }
}
