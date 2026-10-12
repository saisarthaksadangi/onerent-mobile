class GetItemPrices {
  GetItemPrices({
    num? status,
    String? message,
    Data? data,
    String? error,
  }) {
    _status = status;
    _message = message;
    _data = data;
    _error = error;
  }

  GetItemPrices.fromJson(dynamic json) {
    _status = json['status'];
    _message = json['message'];
    _data = json['data'] != null ? Data.fromJson(json['data']) : null;
    _error = json['error'];
  }
  num? _status;
  String? _message;
  Data? _data;
  String? _error;
  GetItemPrices copyWith({
    num? status,
    String? message,
    Data? data,
    String? error,
  }) =>
      GetItemPrices(
        status: status ?? _status,
        message: message ?? _message,
        data: data ?? _data,
        error: error ?? _error,
      );
  num? get status => _status;
  String? get message => _message;
  Data? get data => _data;
  String? get error => _error;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['status'] = _status;
    map['message'] = _message;
    if (_data != null) {
      map['data'] = _data?.toJson();
    }
    map['error'] = _error;
    return map;
  }
}

class Data {
  Data({
    dynamic discountType,
    List<Prices>? prices,
    dynamic priceBeforeDiscount,
    dynamic pricePerNight,
    dynamic totalNights,
    dynamic discountPrice,
    dynamic couponDiscount,
    dynamic priceAfterDiscount,
    dynamic serviceCharge,
    dynamic cleaningCharge,
    dynamic couponCode,
    dynamic tax,
    dynamic walletAmount,
    dynamic remainingWalletBalance,
    dynamic grossPrice,
    dynamic distance,
    dynamic payableAmount,
    int? duration,
    String? level,
  }) {
    _discountType = discountType;
    _prices = prices;
    _priceBeforeDiscount = priceBeforeDiscount;
    _pricePerNight = pricePerNight;
    _totalNights = totalNights;
    _discountPrice = discountPrice;
    _couponDiscount = couponDiscount;
    _priceAfterDiscount = priceAfterDiscount;
    _serviceCharge = serviceCharge;
    _cleaningCharge = cleaningCharge;
    _couponCode = couponCode;
    _tax = tax;
    _walletAmount = walletAmount;
    _remainingWalletBalance = remainingWalletBalance;
    _grossPrice = grossPrice;
    _duration = duration;
    _level = level;
    _distance = distance;
    _payableAmount = payableAmount;
  }

  Data.fromJson(dynamic json) {
    _discountType = json['discount_type'];
    if (json['prices'] != null) {
      _prices = [];
      json['prices'].forEach((v) {
        _prices?.add(Prices.fromJson(v));
      });
    }
    _priceBeforeDiscount = json['price_before_discount'];
    _pricePerNight = json['price_per_day'];
    _totalNights = json['total_days'];
    _discountPrice = json['discount_price'];
    _couponDiscount = json['coupon_discount'];
    _priceAfterDiscount = json['price_after_discount'];
    _serviceCharge = json['service_charge'];
    _cleaningCharge = json['cleaning_charge'];
    _couponCode = json['coupon_code'];
    _tax = json['tax'];
    _walletAmount = json['wallet_amount'];
    _remainingWalletBalance = json['remaining_wallet_balance'];
    _grossPrice = json['gross_price'];
    _duration = json['duration'];
    _level = json['label'];
    _distance = json['distance'];
    _payableAmount = json['payable_amount'];
  }
  dynamic _discountType;
  List<Prices>? _prices;
  dynamic _priceBeforeDiscount;
  dynamic _pricePerNight;
  dynamic _totalNights;
  dynamic _discountPrice;
  dynamic _couponDiscount;
  dynamic _priceAfterDiscount;
  dynamic _serviceCharge;
  dynamic _cleaningCharge;
  dynamic _couponCode;
  dynamic _tax;
  dynamic _walletAmount;
  dynamic _remainingWalletBalance;
  dynamic _grossPrice;
  dynamic _distance;
  dynamic _payableAmount;
  int? _duration;
  String? _level;
  Data copyWith({
    dynamic discountType,
    List<Prices>? prices,
    dynamic priceBeforeDiscount,
    dynamic pricePerNight,
    dynamic totalNights,
    dynamic discountPrice,
    dynamic couponDiscount,
    dynamic priceAfterDiscount,
    dynamic serviceCharge,
    dynamic cleaningCharge,
    dynamic couponCode,
    dynamic tax,
    dynamic walletAmount,
    dynamic remainingWalletBalance,
    dynamic grossPrice,
    dynamic distance,
    dynamic payableAmount,
    int? duration,
    String? level,
  }) =>
      Data(
        discountType: discountType ?? _discountType,
        prices: prices ?? _prices,
        priceBeforeDiscount: priceBeforeDiscount ?? _priceBeforeDiscount,
        pricePerNight: pricePerNight ?? _pricePerNight,
        totalNights: totalNights ?? _totalNights,
        discountPrice: discountPrice ?? _discountPrice,
        couponDiscount: couponDiscount ?? _couponDiscount,
        priceAfterDiscount: priceAfterDiscount ?? _priceAfterDiscount,
        serviceCharge: serviceCharge ?? _serviceCharge,
        cleaningCharge: cleaningCharge ?? _cleaningCharge,
        couponCode: couponCode ?? _couponCode,
        tax: tax ?? _tax,
        walletAmount: walletAmount ?? _walletAmount,
        remainingWalletBalance:
            remainingWalletBalance ?? _remainingWalletBalance,
        grossPrice: grossPrice ?? _grossPrice,
        duration: duration ?? _duration,
        level: level ?? _level,
        distance: distance ?? _distance,
        payableAmount: payableAmount ?? _payableAmount,
      );
  dynamic get discountType => _discountType;
  List<Prices>? get prices => _prices;
  dynamic get priceBeforeDiscount => _priceBeforeDiscount;
  dynamic get pricePerNight => _pricePerNight;
  dynamic get totalNights => _totalNights;
  dynamic get discountPrice => _discountPrice;
  dynamic get couponDiscount => _couponDiscount;
  dynamic get priceAfterDiscount => _priceAfterDiscount;
  dynamic get serviceCharge => _serviceCharge;
  dynamic get cleaningCharge => _cleaningCharge;
  dynamic get couponCode => _couponCode;
  dynamic get tax => _tax;
  dynamic get walletAmount => _walletAmount;
  dynamic get remainingWalletBalance => _remainingWalletBalance;
  dynamic get grossPrice => _grossPrice;
  dynamic get distance => _distance;
  dynamic get payableAmount => _payableAmount;
  int? get duration => _duration;
  String? get level => _level;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['discount_type'] = _discountType;
    if (_prices != null) {
      map['prices'] = _prices?.map((v) => v.toJson()).toList();
    }
    map['price_before_discount'] = _priceBeforeDiscount;
    map['price_per_day'] = _pricePerNight;
    map['total_days'] = _totalNights;
    map['discount_price'] = _discountPrice;
    map['coupon_discount'] = _couponDiscount;
    map['price_after_discount'] = _priceAfterDiscount;
    map['service_charge'] = _serviceCharge;
    map['cleaning_charge'] = _cleaningCharge;
    map['coupon_code'] = _couponCode;
    map['tax'] = _tax;
    map['wallet_amount'] = _walletAmount;
    map['remaining_wallet_balance'] = _remainingWalletBalance;
    map['gross_price'] = _grossPrice;
    map['duration'] = _duration;
    map['distance'] = _distance;
    map['payable_amount'] = _payableAmount;
    map['label'] = _level;
    return map;
  }
}

class Prices {
  Prices({
    dynamic date,
    dynamic price,
    dynamic status,
  }) {
    _date = date;
    _price = price;
    _status = status;
  }

  Prices.fromJson(dynamic json) {
    _date = json['date'];
    _price = json['price'];
    _status = json['status'];
  }
  dynamic _date;
  dynamic _price;
  dynamic _status;
  Prices copyWith({
    dynamic date,
    dynamic price,
    dynamic status,
  }) =>
      Prices(
        date: date ?? _date,
        price: price ?? _price,
        status: status ?? _status,
      );
  dynamic get date => _date;
  dynamic get price => _price;
  dynamic get status => _status;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['date'] = _date;
    map['price'] = _price;
    map['status'] = _status;
    return map;
  }
}
