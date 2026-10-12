class CategoriesByItemsModel {
  int? status;
  String? message;
  Data? data;
  String? error;

  CategoriesByItemsModel({
    this.status,
    this.message,
    this.data,
    this.error,
  });

  factory CategoriesByItemsModel.fromJson(Map<String, dynamic> json) {
    return CategoriesByItemsModel(
      status: json['status'],
      message: json['message'],
      data: json['data'] != null ? Data.fromJson(json['data']) : null,
      error: json['error'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'data': data?.toJson(),
      'error': error,
    };
  }
}

class Data {
  List<Item>? items;
  int? offset;
  int? limit;

  Data({this.items, this.offset, this.limit});

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      items: (json['items'] as List?)?.map((item) => Item.fromJson(item)).toList(),
      offset: json['offset'],
      limit: json['limit'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'items': items?.map((item) => item.toJson()).toList(),
      'offset': offset,
      'limit': limit,
    };
  }
}

class Item {
  final dynamic id;
  final dynamic name;
  final dynamic itemRating;
  final dynamic mobile;
  final dynamic address;
  final dynamic stateRegion;
  final dynamic city;
  final dynamic zipPostalCode;
  final dynamic price;
  final dynamic latitude;
  final dynamic longitude;
  final dynamic status;
  final dynamic image;
  final dynamic itemInfo;
  final dynamic distance;

  bool _isInWishlist;

  bool get isInWishlist => _isInWishlist;

  set wishlistSetter(bool value) {
    _isInWishlist = value;
  }

  Item({
    required this.id,
    required this.name,
    required this.itemRating,
    this.mobile,
    required this.address,
    required this.stateRegion,
    required this.city,
    required this.zipPostalCode,
    required this.price,
    required this.latitude,
    required this.longitude,
    required this.distance,
    required this.status,
    this.image,
    required this.itemInfo,
    bool isInWishlist = false,
  }) : _isInWishlist = isInWishlist;

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      itemRating: json['item_rating'] ?? '0',
      mobile: json['mobile'],
      address: json['address'] ?? '',
      stateRegion: json['state_region'] ?? '',
      city: json['city'] ?? '',
      zipPostalCode: json['zip_postal_code'] ?? '',
      price: json['price'] ?? '',
      latitude: json['latitude'] ?? '',
      longitude: json['longitude'] ?? '',
      status: json['status'] ?? '',
      image: json['image'],
      itemInfo: json['item_info'] ?? '',
      distance: json['distance'] ?? '',
      isInWishlist: json['is_in_wishlist'] ?? false,
    );
  }

  // Added the missing toJson method
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'item_rating': itemRating,
      'mobile': mobile,
      'address': address,
      'state_region': stateRegion,
      'city': city,
      'zip_postal_code': zipPostalCode,
      'price': price,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'image': image,
      'item_info': itemInfo,
      'distance': distance,
      'is_in_wishlist': _isInWishlist,
    };
  }

  // Method to toggle wishlist status
  void toggleWishlistStatus() {
    _isInWishlist = !_isInWishlist;
  }
}
