import '../../../core/services/config.dart';
import '../../../core/services/http_service.dart';

class OrderRepositories{

  Future<Map<String,dynamic>> getMyItems({String ? offset,String? type})async{
    try {
      Map<String, String> postData = {"type": "$type", "offset": '$offset'};
      var response = await httpPost(Config.vendorbookingRecord, postData);
      return response;
    } catch (e) {
      rethrow;
    }

  }

  Future<Map<String,dynamic>> acceptOrder({String ? id})async{
    try {
       var response =
      await httpPost(
        Config
            .confirmBookingByHost,
        {
          "booking_id":
          "$id"
        },
      );      return response;
    } catch (e) {
      rethrow;
    }

  }

  Future<Map<String, dynamic>> updateIsDeliverStatus({String? bookingId}) async {
    try {
      var response = await httpPost(Config.updateItemDeliveredStatus,
          {"booking_id": "$bookingId", "is_item_delivered": "1"});
      return response;
    } catch (e) {
      rethrow;
    }
  }
  Future<Map<String, dynamic>> updateItemReturnedStatus({String? bookingId}) async {
    try {
      var response = await httpPost(Config.updateItemReturnedStatus,
          {"booking_id": bookingId, "is_item_returned": "1"});
      return response;
    } catch (e) {
      rethrow;
    }
  }
  Future<Map<String, dynamic>> giveReview({String? ratingValue,String? msg,String? bookingId}) async {
    try {
      var response = await httpPost(Config.giveReviewByHost, {
        "rating":
        "$ratingValue",
        "message": "$msg",
        "booking_id": '$bookingId'
      });
      return response;
    } catch (e) {
      rethrow;
    }
  }
 Future<Map<String, dynamic>> getCancelReasons( ) async {
    try {
      var response =
      await httpGet(Config.getCancelReasons, {"userType": "host"});
      return response;
    } catch (e) {
      rethrow;
    }
  }


  Future<Map<String, dynamic>> cancelOrder({String ? bookingId, String ?cancellationReason})async{
    try{
      var response = await httpPost(
          Config.cancelBookingByHost, {
        "booking_id": "$bookingId",
        "cancellation_reasion": "$cancellationReason"
      });
      return response;
    }catch(e){
      rethrow;
    }
  }


  Future<Map<String, dynamic>> getYourReviews({String ? itemId, String ?offset})async{
    try{
      var response = await httpPost(Config.getItemReviews, {"item_id": itemId, "offset": offset});
      return response;
    }catch(e){
      rethrow;
    }
  }
  Future<Map<String, dynamic>> getSignature({String ? bookingId})async{
    try{
      var response = await httpGet(Config.getDigitalSingnature, {"booking_id": bookingId,});
      return response;
    }catch(e){
      rethrow;
    }
  }
  Future<Map<String, dynamic>> uploadSignature({required Map<String ,dynamic> postData})async{
    try{
      var response = await httpPost(Config.uploadSignature, postData);
      return response;
    }catch(e){
      rethrow;
    }
  }

}