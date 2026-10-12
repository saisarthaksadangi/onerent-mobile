import 'package:flutter/cupertino.dart';


import '../../../core/services/config.dart';
import '../../../core/services/http_service.dart';

class EditProfileRepository {
  Future<Map<String, dynamic>> editProfile(
      {String? firstName,
      String? lastName,
      String? email,
      String? phoneCountry,
      String? phone,
      String? birthDate,
      String? intro,
      String? language,
      String? country,
      String? identityImage}) async {
    try {
      Map<String, dynamic> data = {
        "email": email,
        "first_name": firstName,
        "last_name": lastName,
        "phone_country": phoneCountry,
        "phone": phone,
        "birthdate": birthDate,
        "intro": intro,
        "langauge": language,
        "country": country ?? "",
        "identity_image": identityImage ?? ""
      };
      var response = await httpPost(Config.editProfile, data);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> changeEmailUpdate({String? email}) async {
    try {
      var response = await httpPost(Config.checkEmail, {"email": email});
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> changeEmailOtpVerify(
      {String? email, String? otp}) async {
    try {
      var response =
          await httpPost(Config.changeEmail, {"email": email, "otp_value": otp});
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> checkMobileNumber(
      {String? phone, String? phoneCountry, String? defaultCountry}) async {
    try {
      var response = await httpPost(Config.checkMobileNumber, {
        "phone": phone,
        "phone_country": phoneCountry,
        // "default_country": defaultCountry
      });
      return response;
    } catch (e) {
      rethrow;
    }
  }


  Future<Map<String, dynamic>> uploadProfileImage({String ?image, BuildContext ?context}) async{
    try{
      var response = await httpPost(Config.uploadProfileImage, {"profile_image": image});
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


  Future<Map<String, dynamic>> getVendorReviews({String ? userId, String ?offset})async{
    try{
      var response = await httpGet(Config.getVendorItemReviews, {"userid": userId, "offset": offset});
      return response;
    }catch(e){
      rethrow;
    }
  }



  Future<Map<String, dynamic>> updateImage({String? image }) async {
    try {
      var response =
      await httpPost(Config.uploadProfileImage, {"profile_image": image});
      return response;
    } catch (e) {
      rethrow;
    }
  }



  Future<Map<String, dynamic>> updateProfile({required Map<String,dynamic> postData}) async {
    try {
      var response = await httpPost(Config.editProfile, postData);
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
