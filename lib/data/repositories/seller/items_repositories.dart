import '../../../core/services/config.dart';
import '../../../core/services/http_service.dart';

class ItemsRepositories{

  Future<Map<String, dynamic>> getLocation() async {
    try {
      var response = await httpGet(Config.yourLocation, {});
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getRules() async {
    try {
      var response = await httpGet(Config.getItemRules, {});
      return response;
    } catch (e) {
      rethrow;
    }
  }
  Future<Map<String, dynamic>> getCancellationPolicies() async {
    try {
      var response = await httpGet(Config.getCancellationPolicies, {});
      return response;
    } catch (e) {
      rethrow;
    }
  }
    Future<Map<String, dynamic>> getHomeData() async {
    try {
      var response = await httpGet(Config.getHomeData, {});
      return response;
    } catch (e) {
      rethrow;
    }
  }
   Future<Map<String, dynamic>> getAmenities({String? categoryId}) async {
    try {
      var response = await httpGet(Config.features, {
        "category_id": "$categoryId"
      });
      return response;
    } catch (e) {
      rethrow;
    }
  }


  Future<Map<String, dynamic>> addItem({required Map<String, dynamic> itemMap}) async {
    try {
      var response = await httpPost(Config.insertItem, itemMap);
      return response;
    } catch (e) {
      rethrow;
    }
  }
  Future<Map<String, dynamic>> updateItem({required Map<String, dynamic> itemMap}) async {
    try {
      var response = await httpPost(Config.editItem, itemMap);
      return response;
    } catch (e) {
      rethrow;
    }
  }

Future<Map<String, dynamic>> addUpdateImage({required Map<String, dynamic> itemMap}) async {
    try {
      var response = await httpPost(Config.addEditItemImage, itemMap);
      return response;
    } catch (e) {
      rethrow;
    }
  }

Future<Map<String, dynamic>> editDate({required Map<String, dynamic> map}) async {
    try {
      var response = await httpPost(Config.addEditCalender, map);
      return response;
    } catch (e) {
      rethrow;
    }
  }



  Future<Map<String, dynamic>> getCalendarDate({String? itemId}) async {
    try {
      var response = await httpGet(Config.getItemDates,
          {"item_id": itemId.toString()});
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String,dynamic>> getMyItems({String ? offset})async{
    try {
      var response = await httpPost(Config.myItems, {"offset": "$offset"});
      return response;
    } catch (e) {
      rethrow;
    }

  }






}