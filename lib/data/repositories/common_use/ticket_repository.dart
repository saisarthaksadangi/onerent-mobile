

import '../../../core/services/config.dart';
import '../../../core/services/http_service.dart';

class TicketRepository {
  Future<Map<String, dynamic>> getUserOpenTicket() async {
    try {
      var response = await httpGet(Config.getUserThreads, {});
      return response;
    } catch (e) {
      rethrow;
    }
  }
  
  Future<Map<String, dynamic>> getUserCloseTicket() async{
    try{
      Map<String, String> postData = {"thread_status": "0"};
      var response = await httpGet(Config.getUserThreads, postData);
      return response;
    }catch(e){
      rethrow;
    }
  }


  Future<Map<String, dynamic>> createSupportTicket({String ? title, String ? description}) async{
    try{
      var response = await httpPost(Config.createSupportTicket, {"title": title, "description": description});
      return response;
    }catch(e){
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getTicketReply({String ?threadId})async{
    try{
      var response = await httpGet(Config.getReplyThreads, {"thread_id": threadId});
      return response;
    }catch(e){
      rethrow;
    }
  }

  Future<Map<String, dynamic>> closeSupportTicket({String ?threadId}) async{
    try{
      var response = await httpPost(Config.closeSupportTicket, {"thread_id": threadId});
      return response;
    }catch(e){
      rethrow;
    }
  }

  Future<Map<String, dynamic>> replyToTicket({String ?threadId, String ?message}) async{
    try{
      var response = await httpPost(Config.replyToSupportTicket, {"thread_id": threadId, "message": message});
      return response;
    }catch(e){
      rethrow;
    }
  }
}
