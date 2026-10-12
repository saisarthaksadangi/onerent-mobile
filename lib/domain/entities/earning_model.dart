class VendorEarning {
  int? status;
  String? message;
  Data? data;
  String? error;

  VendorEarning({this.status, this.message, this.data, this.error});

  VendorEarning.fromJson(Map<String, dynamic> json) {
    status = json['status'] is double ? (json['status'] as double).toInt() : json['status'];
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
    error = json['error'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {};
    map['status'] = status;
    map['message'] = message;
    if (data != null) {
      map['data'] = data!.toJson();
    }
    map['error'] = error;
    return map;
  }
}

class Data {
  List<VendorBookings>? vendorBookings;
  int? offset;
  int? totalBookings;
  double? totalEarnings; // ✅ FIXED: double instead of int

  Data({this.vendorBookings, this.offset, this.totalBookings, this.totalEarnings});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['VendorBookings'] != null) {
      vendorBookings = <VendorBookings>[];
      json['VendorBookings'].forEach((v) {
        vendorBookings!.add(VendorBookings.fromJson(v));
      });
    }
    offset = json['offset'] is double ? (json['offset'] as double).toInt() : json['offset'];
    totalBookings = json['totalBookings'] is double ? (json['totalBookings'] as double).toInt() : json['totalBookings'];
    totalEarnings = json['totalEarnings']?.toDouble(); // ✅ FIXED
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {};
    if (vendorBookings != null) {
      map['VendorBookings'] = vendorBookings!.map((v) => v.toJson()).toList();
    }
    map['offset'] = offset;
    map['totalBookings'] = totalBookings;
    map['totalEarnings'] = totalEarnings;
    return map;
  }
}

class VendorBookings {
  int? id;
  String? checkIn;
  String? status;
  String? vendorCommission;
  String? adminCommission;
  String? basePrice;
  String? doorstepPrice;
  int? couponDiscount;
  int? total;

  VendorBookings({
    this.id,
    this.checkIn,
    this.status,
    this.vendorCommission,
    this.adminCommission,
    this.basePrice,
    this.doorstepPrice,
    this.couponDiscount,
    this.total,
  });

  VendorBookings.fromJson(Map<String, dynamic> json) {
    id = json['id'] is double ? (json['id'] as double).toInt() : json['id'];
    checkIn = json['check_in'];
    status = json['status'];
    vendorCommission = json['vendor_commission'];
    adminCommission = json['admin_commission'];
    basePrice = json['base_price'];
    doorstepPrice = json['doorstep_price'];
    couponDiscount = json['coupon_discount'] is double
        ? (json['coupon_discount'] as double).toInt()
        : json['coupon_discount'];
    total = json['total'] is double ? (json['total'] as double).toInt() : json['total'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {};
    map['id'] = id;
    map['check_in'] = checkIn;
    map['status'] = status;
    map['vendor_commission'] = vendorCommission;
    map['admin_commission'] = adminCommission;
    map['base_price'] = basePrice;
    map['doorstep_price'] = doorstepPrice;
    map['coupon_discount'] = couponDiscount;
    map['total'] = total;
    return map;
  }
}
