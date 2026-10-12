import 'package:flutter/cupertino.dart';

import '../../../core/services/config.dart';
import '../../../core/services/http_service.dart';


class SearchRepository {
  Future<Map<String, dynamic>> searchItems(
      {String? title,
        dynamic  offset,
      String? price,
      String? selectedCategoryId,
      String? limit,
      String? checkIn,
      String? checkout,
      String? centralLat,
      String? city,
      String? zipCode,
      String? country,
      String? state,
      String? centralLng,
      String? radius,
      String? controllerValue,
      String? selectredeShortByvalue,
      String? startTime,
      String? endTime,
      List<String>? selectedFeatures,
      BuildContext ?context,}) async {
    try{
      Map<String, dynamic> data = {"title": title,
        "price": price,
        "limit": limit,
        "offset": offset,
        "category": selectedCategoryId,
        "check_in": checkIn,
        "check_out": checkout,
        "start_time":"$startTime",
        "end_time":"$endTime",
        "city": city,
        "Slatitude": centralLat,
        "Slongitude": centralLng,
        "radius": radius,
        "facility":"${selectedFeatures??[]}",
        "sort": selectredeShortByvalue
      };
      final response = await httpPost(Config.itemSearch, data);
      return response;
    }catch(e){
      rethrow;
    }
  }
}
