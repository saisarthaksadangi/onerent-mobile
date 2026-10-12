

import '../../../core/services/config.dart';
import '../../../core/services/http_service.dart';

class HomeRepository {
  Future<Map<String, dynamic>> getHomeData() async {
    try {
      var response = await httpGet(Config.getHomeData, {});
      return response;
    } catch (e) {
      rethrow;
    }
  }
  Future<Map<String, dynamic>> getRelatedProducts(String itemId) async {
    try {
      var response = await httpPost(Config.relatedProducts, {
        "item_id":itemId,
        "offset":0,
        "limit":"20"
      });
      return response;
    } catch (e) {
      rethrow;
    }
  }
  Future<Map<String, dynamic>> getCurrencyDetails()async{
    try{
      var response = await httpGet(Config.getCurrencyDetails, {});
      return response;
    }catch(e){
      rethrow;
    }
  }


  Future<Map<String,dynamic>> fetchGeneralSetting()async{
    try {
      var response = await httpGet(Config.getgeneralSettings, {});
      return response;
    } catch (e) {
      rethrow;
    }

  }


}


