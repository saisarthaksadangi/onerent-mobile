import '../../../core/services/config.dart';
import '../../../core/services/http_service.dart';

class HomeRepositories{



  Future<Map<String,dynamic>> getMyItems({String ? offset})async{
    try {
      var response = await httpPost(Config.myItems, {"offset": "$offset"});
      return response;
    } catch (e) {
      rethrow;
    }

  }


  Future<Map<String,dynamic>> deleteItem({String ? id})async{
    try {
      var response =
      await httpPost(Config.deleteItem, {"id": "$id"});
      return response;
    } catch (e) {
      rethrow;
    }

  }
  Future<Map<String,dynamic>> getDashBoardData()async{
    try {
      var response = await httpPost(Config.hostDashBoard, {});
      return response;
    } catch (e) {
      rethrow;
    }

  }



}