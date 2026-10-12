

import '../../../core/services/config.dart';
import '../../../core/services/http_service.dart';

class WalletRepository{
  Future<Map<String, dynamic>> getWalletData()async{
    try{
      final response = await httpPost(Config.getUserWallet, {});
      return response;
    }catch(e){
      rethrow;
    }
  }


  Future<Map<String, dynamic>> getWalletTransaction({String ?offset})async{
    try{
      final response = await httpPost(Config.getUserWalletTransactions, {"offset": offset});
      return response;
    }catch(e){
      rethrow;
    }
  }
}