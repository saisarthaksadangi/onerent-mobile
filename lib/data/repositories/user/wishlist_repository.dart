

import '../../../core/services/config.dart';
import '../../../core/services/http_service.dart';

class WishlistRepository{
  Future<Map<String, dynamic>> fetchWishlist() async{
    try{
      final response = await httpPost(Config.getWishlist, {});
      return response;
    }catch(e){
      rethrow;
    }
  }

  Future<Map<String, dynamic>> addToWishlist({String ?itemId}) async{
    try{
      final response = await httpPost(Config.addtowishlist, {"item_id": itemId});
      return response;
    }catch(e){
      rethrow;
    }
  }

  Future<Map<String, dynamic>> removeFromWishlist({String ?itemId}) async{
    try{
      final response = await httpPost(Config.removeToWishlist, {"item_id": itemId});
      return response;
    }catch(e){
      rethrow;
    }
  }


  Future<Map<String,dynamic>> removeToWishlist({required String itemId,})async{
    try {
      var response = await httpPost(Config.removeToWishlist, {"item_id": itemId});;

      return response;
    } catch (e) {
      rethrow;
    }

  }




}