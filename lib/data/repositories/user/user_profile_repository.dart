

import '../../../core/services/config.dart';
import '../../../core/services/http_service.dart';

class UserProfileRepository{
  Future<Map<String, dynamic>> getUserProfileData({String ? userId})async{
    try{
      final response = await httpGet(Config.getUserProfile, {"userid": userId});
      return response;
    }catch(e){
      rethrow;
    }
  }


}