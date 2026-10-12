import 'package:flutter/cupertino.dart';


import '../../../core/services/config.dart';
import '../../../core/services/http_service.dart';

class CheckAvailabilityRepository {
  Future<Map<String, dynamic>> getItemsAvailableDates({String? itemId}) async {
    try {
      var response = await httpGet(Config.getItemDates, {"item_id": itemId});
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> checkDateApi(
      {BuildContext ? context,String? itemId,
      String? startDate,
      String? endDate,
      String? selectedStartTime,
      String? selectedEndTime}) async {
    try {
       Map<String, dynamic> data = {
        "item_id": itemId,
        "check_in": startDate,
        "check_out": endDate,
        "start_time": selectedStartTime,
        "end_time": selectedEndTime,
      };
      var response = await httpPost(Config.checkBookingAvailability, data);
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
