class HomeItemsModel {
  final dynamic id;
  final dynamic name;
  final dynamic description;
  final dynamic status;
  final dynamic image;
  final List<Category> categories;
  final List<NearbyItem> nearbyItems;
  final List<dynamic> featuredItems;
  final List<dynamic> mostViewedItems;
  final List<dynamic> newArrivalItems;
  final List<dynamic> locations;

  HomeItemsModel({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
    this.image,
    required this.categories,
    required this.nearbyItems,
    required this.featuredItems,
    required this.mostViewedItems,
    required this.newArrivalItems,
    required this.locations,
  });

  factory HomeItemsModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    return HomeItemsModel(
      id: json['id'] ?? 0, // Default value if null
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      image: json['image'],
      categories: ((data['categories'] as List?) ?? [])
          .map((category) => Category.fromJson(category))
          .toList(),
      nearbyItems: ((data['nearby_items'] as List?) ?? [])
          .map((item) => NearbyItem.fromJson(item))
          .toList(),
      featuredItems: ((data['featured_items'] as List?) ?? [])
          .map((item) => FeaturedItem.fromJson(item))
          .toList(),
      mostViewedItems: ((data['most_viewed_items'] as List?) ?? [])
          .map((item) => MostViewedItem.fromJson(item))
          .toList(),
      newArrivalItems: ((data['new_arrival_items'] as List?) ?? [])
          .map((item) => NewArrivalItem.fromJson(item))
          .toList(),
      locations: ((data['locations'] as List?) ?? [])
          .map((location) => LocationData.fromJson(location))
          .toList(),
    );
  }
}

class Category {
  final dynamic id;
  final dynamic name;
  final dynamic description;
  final dynamic status;
  final dynamic parentCategoryId;
  final dynamic image;
  final List<dynamic> subcategories;

  Category({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
    required this.parentCategoryId,
    this.image,
    required this.subcategories,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      parentCategoryId: json['parent_category_id'] ?? '',
      image: json['image'],
      subcategories: (json['subcategory'] as List<dynamic>?)
          ?.map((subcategory) => Subcategory.fromJson(subcategory))
          .toList() ??
          [],
    );
  }
}

class Subcategory {
  final dynamic id;
  final dynamic name;
  final dynamic description;
  final dynamic status;
  final dynamic parentCategoryId;
  final dynamic image;
  final List<Subcategory>
  subcategories; // Recursive structure for sub-subcategories

  Subcategory({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
    required this.parentCategoryId,
    this.image,
    required this.subcategories, // Updated to include a list of Subcategories
  });

  factory Subcategory.fromJson(Map<String, dynamic> json) {
    return Subcategory(
      id: json['id'] ?? 0, // Default value if null
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      parentCategoryId: json['parent_category_id'] ?? '',
      image: json['image'],
      subcategories: (json['subcategory'] as List?)
          ?.map((subcategory) => Subcategory.fromJson(subcategory))
          .toList() ??
          [], // Safe parsing for subcategories
    );
  }
}

class NearbyItem {
  final dynamic id;
  final dynamic itemToken;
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

  set wishlistSetter(bool? value) {
    _isInWishlist = value!;
  }

  NearbyItem({
    required this.id,
    required this.itemToken,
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

  factory NearbyItem.fromJson(Map<String, dynamic> json) {
    return NearbyItem(
      id: json['id'] ?? 0,
      itemToken: json['item_token'] ?? 0,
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

  void toggleWishlistStatus() {
    _isInWishlist = !_isInWishlist;
  }
}

class FeaturedItem {
  final dynamic id;
  final dynamic itemToken;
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
  bool _isInWishlist;
  final dynamic distance;

  bool get isInWishlist => _isInWishlist;

  set wishlistSetter(bool? value) {
    _isInWishlist = value!;
  }

  FeaturedItem({
    required this.id,
    required this.itemToken,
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

  factory FeaturedItem.fromJson(Map<String, dynamic> json) {
    return FeaturedItem(
      id: json['id'] ?? 0,
      itemToken: json['item_token'] ?? 0,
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

  void toggleWishlistStatus() {
    _isInWishlist = !_isInWishlist;
  }
}

class MostViewedItem {
  final dynamic id;
  final dynamic itemToken;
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
  bool _isInWishlist;
  final dynamic distance;

  bool get isInWishlist => _isInWishlist;

  set wishlistSetter(bool? value) {
    _isInWishlist = value!;
  }

  MostViewedItem({
    required this.id,
    required this.itemToken,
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

  factory MostViewedItem.fromJson(Map<String, dynamic> json) {
    return MostViewedItem(
      id: json['id'] ?? 0,
      itemToken: json['item_token'] ?? 0,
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

  void toggleWishlistStatus() {
    _isInWishlist = !_isInWishlist;
  }
}

class NewArrivalItem {
  final dynamic id;
  final dynamic itemToken;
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
  bool _isInWishlist;
  final dynamic distance;

  bool get isInWishlist => _isInWishlist;

  set wishlistSetter(bool? value) {
    _isInWishlist = value!;
  }

  NewArrivalItem({
    required this.id,
    required this.itemToken,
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

  factory NewArrivalItem.fromJson(Map<String, dynamic> json) {
    return NewArrivalItem(
      id: json['id'] ?? 0,
      itemToken: json['item_token'] ?? 0,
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

  void toggleWishlistStatus() {
    _isInWishlist = !_isInWishlist;
  }
}

class LocationData {
  final dynamic id;
  final dynamic cityName;
  final dynamic description;
  final dynamic image;
  final dynamic latitude;
  final dynamic longitude;
  final dynamic countryCode;

  LocationData({
    required this.id,
    required this.cityName,
    this.description,
    required this.image,
    required this.latitude,
    required this.longitude,
    required this.countryCode,
  });

  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      id: json['id'],
      cityName: json['city_name'],
      description: json['description'],
      image: json['image'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      countryCode: json['country_code'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'city_name': cityName,
      'description': description,
      'image': image,
      'latitude': latitude,
      'longitude': longitude,
      'country_code': countryCode,
    };
  }
}


class ItemInfo {
  String? serviceType;
  List<dynamic>? rules; // Assuming rules is an array
  String? description;
  String? isVerified;
  String? isFeatured;
  int? bookingPoliciesId;
  String? weeklyDiscount;
  String? weeklyDiscountType;
  String? monthlyDiscount;
  String? monthlyDiscountType;
  String? cancellationReasonTitle;
  List<String>? cancellationReasonDescription;
  List<Feature>? featuresData;
  String? hostId;
  String? hostFirstName;
  String? hostLastName;
  String? hostEmail;
  String? hostPhone;
  String? hostPlayerId;
  String? hostProfileImage;
  List<String>? galleryImageUrls; // Assuming this is a list of strings
  List<dynamic>? reviewData; // Assuming review data is an array
  int? totalReviews;

  ItemInfo({
    this.serviceType,
    this.rules,
    this.description,
    this.isVerified,
    this.isFeatured,
    this.bookingPoliciesId,
    this.weeklyDiscount,
    this.weeklyDiscountType,
    this.monthlyDiscount,
    this.monthlyDiscountType,
    this.cancellationReasonTitle,
    this.cancellationReasonDescription,
    this.featuresData,
    this.hostId,
    this.hostFirstName,
    this.hostLastName,
    this.hostEmail,
    this.hostPhone,
    this.hostPlayerId,
    this.hostProfileImage,
    this.galleryImageUrls,
    this.reviewData,
    this.totalReviews,
  });

  // Factory method to create an ItemInfo instance from JSON
  factory ItemInfo.fromJson(Map<String, dynamic> json) {
    var featuresFromJson = (json['features_data'] as List?) ?? [];
    List<Feature> featuresList = featuresFromJson.map((i) => Feature.fromJson(i)).toList();

    return ItemInfo(
      serviceType: json['service_type'],
      rules: json['rules'],
      description: json['description'],
      isVerified: json['is_verified'],
      isFeatured: json['is_featured'],
      bookingPoliciesId: json['booking_policies_id'],
      weeklyDiscount: json['weekly_discount'],
      weeklyDiscountType: json['weekly_discount_type'],
      monthlyDiscount: json['monthly_discount'],
      monthlyDiscountType: json['monthly_discount_type'],
      cancellationReasonTitle: json['cancellation_reason_title'],
      cancellationReasonDescription: List<String>.from(json['cancellation_reason_description'] ?? []),
      featuresData: featuresList,
      hostId: json['host_id'],
      hostFirstName: json['host_first_name'],
      hostLastName: json['host_last_name'],
      hostEmail: json['host_email'],
      hostPhone: json['host_phone'],
      hostPlayerId: json['host_player_id'],
      hostProfileImage: json['host_profile_image'],
      galleryImageUrls: List<String>.from(json['gallery_image_urls'] ?? []),
      reviewData: json['review_data'],
      totalReviews: json['total_reviews'],
    );
  }
}

// Feature class for features_data
class Feature {
  int? id;
  String? name;
  String? imageUrl; // Image URL can be null

  Feature({
    this.id,
    this.name,
    this.imageUrl,
  });

  // Factory method to create a Feature instance from JSON
  factory Feature.fromJson(Map<String, dynamic> json) {
    return Feature(
      id: json['id'],
      name: json['name'],
      imageUrl: json['image_url'],
    );
  }
}

class RelatedProductModel {
  int? status;
  String? message;
  RelatedProductData? data;
  String? error;

  RelatedProductModel({
    this.status,
    this.message,
    this.data,
    this.error,
  });

  RelatedProductModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    error = json['error'];
    data = json['data'] != null
        ? RelatedProductData.fromJson(json['data'])
        : null;
  }

   
}

class RelatedProductData {
  List<NearbyItem>? products;
  int? total;
  int? offset;

  RelatedProductData({
    this.products,
    this.total,
    this.offset,
  });

  RelatedProductData.fromJson(Map<String, dynamic> json) {
    if (json['products'] != null) {
      products = [];
      json['products'].forEach((v) {
        products!.add(NearbyItem.fromJson(v));
      });
    }
    total = json['total'];
    offset = json['offset'];
  }

   
}



