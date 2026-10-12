import 'package:flutter/cupertino.dart';
 import 'package:unibooker_classify/core/extensions/workspace.dart';

import '../../../core/services/config.dart';
import '../../../core/services/http_service.dart';

class BookingRepository {
  Future<Map<String, dynamic>> getBookingRecord(
      {String? offset, String? bookingType}) async {
    try {
    
      var response = await httpPost(
          Config.upcommingRecord, {"type": bookingType, "offset": offset});

      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getDataBookingSummery(
      {String? itemId,
      String? startDate,
      String? endDate,
      String? couponCode,
      String? walletAmount,
      String? startTime,
      String? endTime}) async {
    try {
      var response = await httpPost(Config.getItemPrices, {
        "item_id": itemId,
        "check_in": startDate,
        "check_out": endDate,
        "coupon_code": couponCode,
        "wallet_amount": walletAmount,
        "start_time": startTime,
        "end_time": endTime
      });
      return response;
    } catch (e) {
      rethrow;
    }
  }


  Future<Map<String, dynamic>> bookMethod({String ?itemId,
    String ? checkIn,
    String ? checkOut,
    String ? totalDayNight,
    String ? perNight,
    String ? bookFor,
    String ? basePrice,
    String ? serviceCharge,
    String ? serviceMoney,
    String ? ivaText,
    String ? total,
    String ? currencyCode,
    String ? paymentMethod,
    String ? wallAmount,
    String ? hostId,
    String ? totalGuest,
    String ? couponCode,
    String ? discountPrice,
    String ? couponDiscount,
    String ? discountType,
    String ? cleaningCharges,
    String ? selectedStartTime,
    String ? selectedEndTime,
    BuildContext ? context,
    dynamic meta
  })async{
    try{
      var response = await httpPost(Config.bookItem, {
        "item_id": itemId,
        "check_in": checkIn,
        "check_out": checkOut,
        "total_night": totalDayNight,
        "per_night": perNight,
        "book_for": bookFor,
        "base_price": basePrice,
        "service_charge": serviceCharge,
        "security_money": serviceMoney,
        "iva_tax": ivaText,
        "total": total,
        "currency_code": currencyCode,
        "payment_method": paymentMethod,
        "wall_amt": wallAmount,
        "host_id": hostId,
        "total_guest": totalGuest,
        "coupon_code": couponCode,
        "discount_price": discountPrice,
        "coupon_discount": couponDiscount,
        "discount_type": discountType,
        "cleaning_charges": cleaningCharges,
        "start_time": selectedStartTime,
        "end_time": selectedEndTime,
        "onlinepayment":
        paymentStatus ?? "Active",
        // "meta": meta,
      });
      return response;
    }catch(e){
      rethrow;
    }
  }

  Future<Map<String, dynamic>> bookingPaymentSuccess({String ?bookingId})async{
    try{
      var response = await httpPost(Config.bookingpaymentsuccess, {"booking_id": bookingId});
      return response;
    }catch(e){
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getCancellationReasons()async{
    try{
      var response = await httpGet(Config.getCancelReasons, {"userType": "user"});
      return response;
    }catch(e){
      rethrow;
    }
  }


  Future<Map<String, dynamic>> cancelBooking({String ? bookingId, String ?cancellationReason})async{
    try{
      var response = await httpPost(Config.cancelBookingByUser, {"booking_id": bookingId, "cancellation_reasion": cancellationReason});
      return response;
    }catch(e){
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateItemReceivedStatus({String ? bookingId,String? otp})async{
    try{
      var response = await httpPost(Config.updateItemReceivedStatus, {"booking_id": bookingId, "is_item_received": "1","pick_otp": otp});
      return response;
    }catch(e){
      rethrow;
    }
  }
  Future<Map<String, dynamic>> updateItemReturnStatusByUser({String? bookingId,String? otp}) async {
    try {
      var response = await httpPost(Config.updateItemReturnedStatus,
          {"booking_id": bookingId, "is_item_returned": "1", "drop_otp": otp??"",});
      return response;
    } catch (e) {
      rethrow;
    }
  }


  Future<Map<String, dynamic>> giveReview({String? ratingValue,String? msg,String? bookingId}) async {
    try {
      var response = await httpPost(Config.giveReviewByUser, {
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
  Future<Map<String, dynamic>> uploadBookingImage({required Map<String ,dynamic> postData})async{
    try{
      var response = await httpPost(Config.addInteriorImage, postData);
      return response;
    }catch(e){
      rethrow;
    }
  }


}
