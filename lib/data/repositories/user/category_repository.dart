
import '../../../core/services/config.dart';
import '../../../core/services/http_service.dart';

class CategoryRepository {
  Future<Map<String, dynamic>> getItemsByCategory({String ? categoryId, String ?offset}) async{
    try{
      final response = await httpGet(Config.getItemsByCategory, {"category_id": categoryId, "offset": offset});
      return response;
    }catch(e){
      rethrow;
    }
  }
}