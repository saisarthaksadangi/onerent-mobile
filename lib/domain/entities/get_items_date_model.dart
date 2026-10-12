class GetItemDatesModel  {
  final int status;
  final String message;
  final ItemDates data;
  final String error;

  GetItemDatesModel ({
    required this.status,
    required this.message,
    required this.data,
    required this.error,
  });

  factory GetItemDatesModel .fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;
    return GetItemDatesModel(
      status: json['status'],
      message: json['message'],
      data: ItemDates.fromJson(
          (data?['ItemDates'] as Map<String, dynamic>?) ?? {}),
      error: json['error'],
    );
  }
}

class ItemDates {
  final List<DateItem> availableDates;
  final List<DateItem> notAvailableDates;
  final List<DateItem> bookedDates;

  ItemDates({
    required this.availableDates,
    required this.notAvailableDates,
    required this.bookedDates,
  });

  factory ItemDates.fromJson(Map<String, dynamic> json) {
    return ItemDates(
      availableDates: ((json['available_dates'] as List?) ?? [])
          .map((e) => DateItem.fromJson(e))
          .toList(),
      notAvailableDates: ((json['not_available_dates'] as List?) ?? [])
          .map((e) => DateItem.fromJson(e))
          .toList(),
      bookedDates: ((json['booked_dates'] as List?) ?? [])
          .map((e) => DateItem.fromJson(e))
          .toList(),
    );
  }
}

class DateItem {
  final String date;
  final double price;

  DateItem({
    required this.date,
    required this.price,
  });

  factory DateItem.fromJson(Map<String, dynamic> json) {
    return DateItem(
      date: json['date'] ?? '',
      price: double.tryParse(json['price']?.toString() ?? '') ?? 0,
    );
  }
}
