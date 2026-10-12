
class DashboardStatsResponse {
  int? status;
  String? message;
  DashboardDataContainer? data;
  String? error;

  DashboardStatsResponse({
    this.status,
    this.message,
    this.data,
    this.error,
  });

  DashboardStatsResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'] as int?;
    message = json['message'] as String?;
    data = json['data'] != null ? DashboardDataContainer.fromJson(json['data']) : null;
    error = json['error'] as String?;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['error'] = error;
    return data;
  }
}

class DashboardDataContainer {
  DashboardData? data;

  DashboardDataContainer({
    this.data,
  });

  DashboardDataContainer.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? DashboardData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class DashboardData {
  num? totalSales;
  int? todayOrders;
  int? newProducts;
  int? pendingOrders;
  int? confirmedOrders;
  int? cancelledOrders;
  WeeklyIncomeReport? weeklyIncomeReport;
  int? weeklyTotalBookings;
  num? weeklyTotalEarnings;

  DashboardData({
    this.totalSales,
    this.todayOrders,
    this.newProducts,
    this.pendingOrders,
    this.confirmedOrders,
    this.cancelledOrders,
    this.weeklyIncomeReport,
    this.weeklyTotalBookings,
    this.weeklyTotalEarnings,
  });

  DashboardData.fromJson(Map<String, dynamic> json) {
    totalSales = json['total_sales'] as num? ?? 0;
    todayOrders = json['today_orders'] as int? ?? 0;
    newProducts = json['new_products'] as int? ?? 0;
    pendingOrders = json['pending_orders'] as int? ?? 0;
    confirmedOrders = json['confirmedOrders'] as int? ?? 0;
    cancelledOrders = json['cancelledOrders'] as int? ?? 0;
    weeklyIncomeReport = json['weekly_income_report'] != null
        ? WeeklyIncomeReport.fromJson(json['weekly_income_report'])
        : WeeklyIncomeReport();
    weeklyTotalBookings = json['weekly_total_bookings'] as int? ?? 0;
    weeklyTotalEarnings = json['weekly_total_earnings'] as num? ?? 0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['total_sales'] = totalSales ?? 0;
    data['today_orders'] = todayOrders ?? 0;
    data['new_products'] = newProducts ?? 0;
    data['pending_orders'] = pendingOrders ?? 0;
    data['confirmedOrders'] = confirmedOrders ?? 0;
    data['cancelledOrders'] = cancelledOrders ?? 0;
    if (weeklyIncomeReport != null) {
      data['weekly_income_report'] = weeklyIncomeReport!.toJson();
    } else {
      data['weekly_income_report'] = WeeklyIncomeReport().toJson();
    }
    data['weekly_total_bookings'] = weeklyTotalBookings ?? 0;
    data['weekly_total_earnings'] = weeklyTotalEarnings ?? 0;
    return data;
  }
}

class WeeklyIncomeReport {
  num? monday;
  num? tuesday;
  num? wednesday;
  num? thursday;
  num? friday;
  num? saturday;
  num? sunday;

  WeeklyIncomeReport({
    this.monday,
    this.tuesday,
    this.wednesday,
    this.thursday,
    this.friday,
    this.saturday,
    this.sunday,
  });

  WeeklyIncomeReport.fromJson(Map<String, dynamic> json) {
    monday = json['monday'] as num? ?? 0;
    tuesday = json['tuesday'] as num? ?? 0;
    wednesday = json['wednesday'] as num? ?? 0;
    thursday = json['thursday'] as num? ?? 0;
    friday = json['friday'] as num? ?? 0;
    saturday = json['saturday'] as num? ?? 0;
    sunday = json['sunday'] as num? ?? 0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['monday'] = monday ?? 0;
    data['tuesday'] = tuesday ?? 0;
    data['wednesday'] = wednesday ?? 0;
    data['thursday'] = thursday ?? 0;
    data['friday'] = friday ?? 0;
    data['saturday'] = saturday ?? 0;
    data['sunday'] = sunday ?? 0;
    return data;
  }

  // Helper method to get income for a specific day
  num getIncomeForDay(String dayName) {
    switch (dayName.toLowerCase()) {
      case 'monday': return monday ?? 0;
      case 'tuesday': return tuesday ?? 0;
      case 'wednesday': return wednesday ?? 0;
      case 'thursday': return thursday ?? 0;
      case 'friday': return friday ?? 0;
      case 'saturday': return saturday ?? 0;
      case 'sunday': return sunday ?? 0;
      default: return 0;
    }
  }

  // Get total weekly income
  num get totalWeeklyIncome {
    return (monday ?? 0) +
        (tuesday ?? 0) +
        (wednesday ?? 0) +
        (thursday ?? 0) +
        (friday ?? 0) +
        (saturday ?? 0) +
        (sunday ?? 0);
  }
}