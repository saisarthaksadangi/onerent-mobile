import '../../../core/services/config.dart';
import '../../../core/services/http_service.dart';

class SearchRepositories {
  Future<Map<String, dynamic>> hostSearch(
      {String? offset, String? search}) async {
    try {
      var response = await httpPost(
          Config.myItems, {"offset": "$offset", "search": "$search"});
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

}
