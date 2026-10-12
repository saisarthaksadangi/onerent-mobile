

import '../../../core/services/config.dart';
import '../../../core/services/http_service.dart';

class ItemRepository{
  Future<Map<String, dynamic>> fetchNearByItems({String ? offset}) async{
    try{
      final response = await httpGet(Config.nearbyItems, {"offset": offset});
      return response;
    }catch(e){
      rethrow;
    }
  }

  Future<Map<String, dynamic>> fetchMostViewedItems({String ? offset}) async{
    try{
      final response = await httpGet(Config.mostViewedItems, {"offset": offset});
      return response;
    }catch(e){
      rethrow;
    }
  }

  Future<Map<String, dynamic>> fetchFeaturedItems({String ?offset}) async{
    try{
      final response = await httpGet(Config.featuredItems, {"offset": offset});
      return response;
    }catch(e){
      rethrow;
    }
  }

  Future<Map<String, dynamic>> fetchNewArrivalItems({String ?offset}) async{
    try{
      final response = await httpGet(Config.featuredItems, {"offset": offset});
      return response;
    }catch(e){
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getUserItems({String ? userId, String ? offset}) async{
    try{
      final response = await httpGet(Config.getUseritems, {"userid": userId, "offset": offset});
      return response;
    }catch(e){
      rethrow;
    }
  }


  Future<Map<String, dynamic>> getItemsByLocation({String ? locationId, String ? offset}) async{
    try{
      final response = await httpGet(Config.getItemsByLocation, {"location_id": locationId, "offset": offset});
      return response;
    }catch(e){
      rethrow;
    }
  }


  Future<Map<String, dynamic>> getLocations() async{
    try{
      final response = await httpGet(Config.yourLocation, {});
      return response;
    }catch(e){
      rethrow;
    }
  }


}