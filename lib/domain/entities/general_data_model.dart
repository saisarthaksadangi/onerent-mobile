class GeneralDataModel {
  GeneralDataModel({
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

  GeneralDataModel.fromJson(dynamic json) {
    _status = json['status'];
    _message = json['message']?.toString();
    _data = json['data'] != null ? Data.fromJson(json['data']) : null;
    _error = json['error']?.toString();
  }

  num? _status;
  String? _message;
  Data? _data;
  String? _error;

  GeneralDataModel copyWith({
    num? status,
    String? message,
    Data? data,
    String? error,
  }) =>
      GeneralDataModel(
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
    MetaData? metaData,
  }) {
    _metaData = metaData;
  }

  Data.fromJson(dynamic json) {
    _metaData =
        json['metaData'] != null ? MetaData.fromJson(json['metaData']) : null;
  }

  MetaData? _metaData;

  Data copyWith({
    MetaData? metaData,
  }) =>
      Data(
        metaData: metaData ?? _metaData,
      );

  MetaData? get metaData => _metaData;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_metaData != null) {
      map['metaData'] = _metaData?.toJson();
    }
    return map;
  }
}

class MetaData {
  MetaData({
    String? appBecomeLend,
    String? appBookedItemImages,
    String? appFreshRecommendations,
    String? appItemType,
    String? appMake,
    String? appMostSearched,
    String? appMostViewed,
    String? appNearYou,
    String? appPopularRegion,
    String? appShowDistance,
    String? appUserDigitalSignature,
    String? appUserKyc,
    String? feedbackIntro,
    String? generalDefaultCountryCode,
    String? generalDefaultCurrency,
    String? generalDefaultLanguage,
    String? generalDefaultPhoneCountry,
    String? generalDescription,
    String? generalEmail,
    String? generalFavicon,
    String? generalLogo,
    String? generalMaximumPrice,
    String? generalMinimumPrice,
    String? generalPhone,
    String? onlinepayment,
    String? personalizationMaxSearchPrice,
    String? personalizationMinSearchPrice,
    String? socialnetworkGoogleLogin,
    String? ticketIntro,
    String? timer,
    String? headTitle,
    String? generalTitle,
    List<ActiveModule>? activeModules,
    List<SliderModel>? sliders,
  }) {
    _appBecomeLend = appBecomeLend;
    _appBookedItemImages = appBookedItemImages;
    _appFreshRecommendations = appFreshRecommendations;
    _appItemType = appItemType;
    _appMake = appMake;
    _appMostSearched = appMostSearched;
    _appMostViewed = appMostViewed;
    _appNearYou = appNearYou;
    _appPopularRegion = appPopularRegion;
    _appShowDistance = appShowDistance;
    _appUserDigitalSignature = appUserDigitalSignature;
    _appUserKyc = appUserKyc;
    _feedbackIntro = feedbackIntro;
    _generalDefaultCountryCode = generalDefaultCountryCode;
    _generalDefaultCurrency = generalDefaultCurrency;
    _generalDefaultLanguage = generalDefaultLanguage;
    _generalDefaultPhoneCountry = generalDefaultPhoneCountry;
    _generalDescription = generalDescription;
    _generalEmail = generalEmail;
    _generalFavicon = generalFavicon;
    _generalLogo = generalLogo;
    _generalMaximumPrice = generalMaximumPrice;
    _generalMinimumPrice = generalMinimumPrice;
    _generalPhone = generalPhone;
    _onlinepayment = onlinepayment;
    _personalizationMaxSearchPrice = personalizationMaxSearchPrice;
    _personalizationMinSearchPrice = personalizationMinSearchPrice;
    _socialnetworkGoogleLogin = socialnetworkGoogleLogin;
    _ticketIntro = ticketIntro;
    _timer = timer;
    _headTitle = headTitle;
    _generalTitle = generalTitle;
    _activeModules = activeModules ?? [];
    _sliders = sliders ?? [];
  }

  MetaData.fromJson(dynamic json) {
    _appBecomeLend = json['app_become_lend']?.toString();
    _appBookedItemImages = json['app_booked_item_images']?.toString();
    _appFreshRecommendations = json['app_fresh_recommendations']?.toString();
    _appItemType = json['app_item_type']?.toString();
    _appMake = json['app_make']?.toString();
    _appMostSearched = json['app_most_searched']?.toString();
    _appMostViewed = json['app_most_viewed']?.toString();
    _appNearYou = json['app_near_you']?.toString();
    _appPopularRegion = json['app_popular_region']?.toString();
    _appShowDistance = json['app_show_distance']?.toString();
    _appUserDigitalSignature = json['app_user_digital_signature']?.toString();
    _appUserKyc = json['app_user_kyc']?.toString();
    _feedbackIntro = json['feedback_intro']?.toString();
    _generalDefaultCountryCode = json['general_default_country_code']?.toString();
    _generalDefaultCurrency = json['general_default_currency']?.toString();
    _generalDefaultLanguage = json['general_default_language']?.toString();
    _generalDefaultPhoneCountry = json['general_default_phone_country']?.toString();
    _generalDescription = json['general_description']?.toString();
    _generalEmail = json['general_email']?.toString();
    _generalFavicon = json['general_favicon']?.toString();
    _generalLogo = json['general_logo']?.toString();
    _generalMaximumPrice = json['general_maximum_price']?.toString();
    _generalMinimumPrice = json['general_minimum_price']?.toString();
    _generalPhone = json['general_phone']?.toString();
    _onlinepayment = json['onlinepayment']?.toString();
    _personalizationMaxSearchPrice = json['personalization_max_search_price']?.toString();
    _personalizationMinSearchPrice = json['personalization_min_search_price']?.toString();
    _socialnetworkGoogleLogin = json['socialnetwork_google_login']?.toString();
    _ticketIntro = json['ticket_intro']?.toString();
    _timer = json['timer']?.toString();
    _headTitle = json['head_title']?.toString();
    _generalTitle = json['general_title']?.toString();

    if (json['activeModules'] != null) {
      _activeModules = (json['activeModules'] as List)
          .map((e) => ActiveModule.fromJson(e))
          .toList();
    } else {
      _activeModules = [];
    }

    if (json['sliders'] != null) {
      _sliders = (json['sliders'] as List)
          .map((e) => SliderModel.fromJson(e))
          .toList();
    } else {
      _sliders = [];
    }
  }

  String? _appBecomeLend;
  String? _appBookedItemImages;
  String? _appFreshRecommendations;
  String? _appItemType;
  String? _appMake;
  String? _appMostSearched;
  String? _appMostViewed;
  String? _appNearYou;
  String? _appPopularRegion;
  String? _appShowDistance;
  String? _appUserDigitalSignature;
  String? _appUserKyc;
  String? _feedbackIntro;
  String? _generalDefaultCountryCode;
  String? _generalDefaultCurrency;
  String? _generalDefaultLanguage;
  String? _generalDefaultPhoneCountry;
  String? _generalDescription;
  String? _generalEmail;
  String? _generalFavicon;
  String? _generalLogo;
  String? _generalMaximumPrice;
  String? _generalMinimumPrice;
  String? _generalPhone;
  String? _onlinepayment;
  String? _personalizationMaxSearchPrice;
  String? _personalizationMinSearchPrice;
  String? _socialnetworkGoogleLogin;
  String? _ticketIntro;
  String? _timer;
  String? _headTitle;
  String? _generalTitle;
  List<ActiveModule> _activeModules = [];
  List<SliderModel> _sliders = [];

  // Getters
  String? get appBecomeLend => _appBecomeLend;
  String? get appBookedItemImages => _appBookedItemImages;
  String? get appFreshRecommendations => _appFreshRecommendations;
  String? get appItemType => _appItemType;
  String? get appMake => _appMake;
  String? get appMostSearched => _appMostSearched;
  String? get appMostViewed => _appMostViewed;
  String? get appNearYou => _appNearYou;
  String? get appPopularRegion => _appPopularRegion;
  String? get appShowDistance => _appShowDistance;
  String? get appUserDigitalSignature => _appUserDigitalSignature;
  String? get appUserKyc => _appUserKyc;
  String? get feedbackIntro => _feedbackIntro;
  String? get generalDefaultCountryCode => _generalDefaultCountryCode;
  String? get generalDefaultCurrency => _generalDefaultCurrency;
  String? get generalDefaultLanguage => _generalDefaultLanguage;
  String? get generalDefaultPhoneCountry => _generalDefaultPhoneCountry;
  String? get generalDescription => _generalDescription;
  String? get generalEmail => _generalEmail;
  String? get generalFavicon => _generalFavicon;
  String? get generalLogo => _generalLogo;
  String? get generalMaximumPrice => _generalMaximumPrice;
  String? get generalMinimumPrice => _generalMinimumPrice;
  String? get generalPhone => _generalPhone;
  String? get onlinepayment => _onlinepayment;
  String? get personalizationMaxSearchPrice => _personalizationMaxSearchPrice;
  String? get personalizationMinSearchPrice => _personalizationMinSearchPrice;
  String? get socialnetworkGoogleLogin => _socialnetworkGoogleLogin;
  String? get ticketIntro => _ticketIntro;
  String? get timer => _timer;
  String? get headTitle => _headTitle;
  String? get generalTitle => _generalTitle;
  List<ActiveModule> get activeModules => _activeModules;
  List<SliderModel> get sliders => _sliders;

  MetaData copyWith({
    String? appBecomeLend,
    String? appBookedItemImages,
    String? appFreshRecommendations,
    String? appItemType,
    String? appMake,
    String? appMostSearched,
    String? appMostViewed,
    String? appNearYou,
    String? appPopularRegion,
    String? appShowDistance,
    String? appUserDigitalSignature,
    String? appUserKyc,
    String? feedbackIntro,
    String? generalDefaultCountryCode,
    String? generalDefaultCurrency,
    String? generalDefaultLanguage,
    String? generalDefaultPhoneCountry,
    String? generalDescription,
    String? generalEmail,
    String? generalFavicon,
    String? generalLogo,
    String? generalMaximumPrice,
    String? generalMinimumPrice,
    String? generalPhone,
    String? onlinepayment,
    String? personalizationMaxSearchPrice,
    String? personalizationMinSearchPrice,
    String? socialnetworkGoogleLogin,
    String? ticketIntro,
    String? timer,
    String? headTitle,
    String? generalTitle,
    List<ActiveModule>? activeModules,
    List<SliderModel>? sliders,
  }) =>
      MetaData(
        appBecomeLend: appBecomeLend ?? _appBecomeLend,
        appBookedItemImages: appBookedItemImages ?? _appBookedItemImages,
        appFreshRecommendations:
            appFreshRecommendations ?? _appFreshRecommendations,
        appItemType: appItemType ?? _appItemType,
        appMake: appMake ?? _appMake,
        appMostSearched: appMostSearched ?? _appMostSearched,
        appMostViewed: appMostViewed ?? _appMostViewed,
        appNearYou: appNearYou ?? _appNearYou,
        appPopularRegion: appPopularRegion ?? _appPopularRegion,
        appShowDistance: appShowDistance ?? _appShowDistance,
        appUserDigitalSignature:
            appUserDigitalSignature ?? _appUserDigitalSignature,
        appUserKyc: appUserKyc ?? _appUserKyc,
        feedbackIntro: feedbackIntro ?? _feedbackIntro,
        generalDefaultCountryCode:
            generalDefaultCountryCode ?? _generalDefaultCountryCode,
        generalDefaultCurrency:
            generalDefaultCurrency ?? _generalDefaultCurrency,
        generalDefaultLanguage:
            generalDefaultLanguage ?? _generalDefaultLanguage,
        generalDefaultPhoneCountry:
            generalDefaultPhoneCountry ?? _generalDefaultPhoneCountry,
        generalDescription: generalDescription ?? _generalDescription,
        generalEmail: generalEmail ?? _generalEmail,
        generalFavicon: generalFavicon ?? _generalFavicon,
        generalLogo: generalLogo ?? _generalLogo,
        generalMaximumPrice: generalMaximumPrice ?? _generalMaximumPrice,
        generalMinimumPrice: generalMinimumPrice ?? _generalMinimumPrice,
        generalPhone: generalPhone ?? _generalPhone,
        onlinepayment: onlinepayment ?? _onlinepayment,
        personalizationMaxSearchPrice:
            personalizationMaxSearchPrice ?? _personalizationMaxSearchPrice,
        personalizationMinSearchPrice:
            personalizationMinSearchPrice ?? _personalizationMinSearchPrice,
        socialnetworkGoogleLogin:
            socialnetworkGoogleLogin ?? _socialnetworkGoogleLogin,
        ticketIntro: ticketIntro ?? _ticketIntro,
        timer: timer ?? _timer,
        headTitle: headTitle ?? _headTitle,
        generalTitle: generalTitle ?? _generalTitle,
        activeModules: activeModules ?? _activeModules,
        sliders: sliders ?? _sliders,
      );

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['app_become_lend'] = _appBecomeLend;
    map['app_booked_item_images'] = _appBookedItemImages;
    map['app_fresh_recommendations'] = _appFreshRecommendations;
    map['app_item_type'] = _appItemType;
    map['app_make'] = _appMake;
    map['app_most_searched'] = _appMostSearched;
    map['app_most_viewed'] = _appMostViewed;
    map['app_near_you'] = _appNearYou;
    map['app_popular_region'] = _appPopularRegion;
    map['app_show_distance'] = _appShowDistance;
    map['app_user_digital_signature'] = _appUserDigitalSignature;
    map['app_user_kyc'] = _appUserKyc;
    map['feedback_intro'] = _feedbackIntro;
    map['general_default_country_code'] = _generalDefaultCountryCode;
    map['general_default_currency'] = _generalDefaultCurrency;
    map['general_default_language'] = _generalDefaultLanguage;
    map['general_default_phone_country'] = _generalDefaultPhoneCountry;
    map['general_description'] = _generalDescription;
    map['general_email'] = _generalEmail;
    map['general_favicon'] = _generalFavicon;
    map['general_logo'] = _generalLogo;
    map['general_maximum_price'] = _generalMaximumPrice;
    map['general_minimum_price'] = _generalMinimumPrice;
    map['general_phone'] = _generalPhone;
    map['onlinepayment'] = _onlinepayment;
    map['personalization_max_search_price'] = _personalizationMaxSearchPrice;
    map['personalization_min_search_price'] = _personalizationMinSearchPrice;
    map['socialnetwork_google_login'] = _socialnetworkGoogleLogin;
    map['ticket_intro'] = _ticketIntro;
    map['timer'] = _timer;
    map['head_title'] = _headTitle;
    map['general_title'] = _generalTitle;
    map['activeModules'] = _activeModules.map((e) => e.toJson()).toList();
    map['sliders'] = _sliders.map((e) => e.toJson()).toList();
    return map;
  }
}

class ActiveModule {
  final int id;
  final String name;
  final String? image;

  ActiveModule({
    required this.id,
    required this.name,
    this.image,
  });

  factory ActiveModule.fromJson(Map<String, dynamic> json) {
    return ActiveModule(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      image: json['image'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
    };
  }
}

class SliderModel {
  final int id;
  final String heading;
  final String url;
  final String image;

  SliderModel({
    required this.id,
    required this.heading,
    required this.url,
    required this.image,
  });

  factory SliderModel.fromJson(Map<String, dynamic> json) {
    return SliderModel(
      id: json['id'] ?? 0,
      heading: json['heading'] ?? '',
      url: json['URL'] ?? '',
      image: json['image'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'heading': heading,
      'URL': url,
      'image': image,
    };
  }
}