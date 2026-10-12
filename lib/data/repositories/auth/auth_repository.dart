import 'package:flutter/cupertino.dart';

import '../../../core/services/config.dart';
import '../../../core/services/http_service.dart';

class AuthRepository {
  Future<Map<String, dynamic>> login(
      BuildContext context, String email, String password) async {
    try {
      final data = {
        'email': email,
        'password': password,
      };
      var response = await httpPost(Config.userEmailLogin, data);
      return response;
    } catch (e) {
      rethrow; 
    }
  }

  Future<Map<String, dynamic>> signUp(BuildContext context,
      {String? phone,
      String? email,
      String? firstName,
      String? password,
      String? phoneCountry,
      String? defaultCountry,
      String? lastName,
      }) async {
    try {
      var data = {
        'phone': phone,
        'email': email,
        'first_name': firstName,
        'password': password,
        "phone_country": phoneCountry,
        "default_country": defaultCountry,
        "last_name": lastName,

      };
      var response = await httpPost(Config.registerUser, data);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> otpVerify(
      {String? phone,
      String? otpValue,
      String? countryCode,
      String? email,
      String? resetToken,
      bool? changeEmail,
      bool? changeMobile,
        String ? defaultCountry
     }) async {
    try {

      var response;

      if (email == null || email.isEmpty) {
        response = await httpPost(Config.otpVerification, {
          "phone": phone,
          "otp_value": otpValue,
          "phone_country": countryCode
        });
      } else if (changeEmail == true && email.isNotEmpty) {
        response = await httpPost(Config.changeEmail, {
          "email": email,
          "otp_value": otpValue,
        });
      }

      else {
        response = await httpPost(
            Config.verifyResetToken, {"email": email, "reset_token": resetToken});
      }
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> forgetPassword({String? email}) async {
    try {
      var data = {"email": email};
      var response = await httpPost(Config.forgotPassword, data);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> resetPassword(
      {String? email,
      String? resetToken,
      String? password,
      String? confirmPassword}) async {
    try {
      var data = {
        "email": email,
        "reset_token": resetToken,
        "password": password,
        "confirm_password": confirmPassword
      };
      var response = await httpPost(Config.resetPassword, data);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> resendOtp(
      {String? phone,
      String? phoneCountry,
      String? email,
      bool? changeEmail,
      bool? changeMobile,
      bool? loginWithSocialMedia}) async {
    try {
      var response;
      if (/*email!.isEmpty*/(email ?? '').isEmpty) {
        response = await httpPost(
            Config.resendOtp, {"phone": phone, "phone_country": phoneCountry});
      } else if (changeEmail == true && email!.isNotEmpty) {
        response = await httpPost(Config.resendTokenEmailChange, {"email": email});
      } else if (changeMobile == true && /*email!.isEmpty*/ (email ?? '').isEmpty) {
        response = await httpPost(Config.checkMobileNumber,
            {"phone": phone, "phone_country": phoneCountry});
      }

      else {
        response = await httpPost(Config.resendToken, {"email": email});
      }
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> changePassword(
      {String? oldPassword,
      String? newPassword,
      String? confirmPassword}) async {
    try {
      var response = await httpPost(Config.updatePassword, {
        "old_password": oldPassword,
        "new_password": newPassword,
        "conf_new_password": confirmPassword
      });
      return response;
    } catch (e) {
      rethrow;
    }
  }



  Future<Map<String, dynamic>> forChangePhoneNumber(
      {number, cuntryCode, otp, defaultCountry}) async {
    try {
       Map<String, dynamic> map = {
        "phone": number,
        "phone_country": cuntryCode,
        "otp_value": otp,
        "default_country": defaultCountry,
      };

      var response = await httpPost(Config.changeMobileNumber, map);
      return response;
    } catch (e) {
      rethrow;
    }
  }
  
  Future<Map<String, dynamic>> deleteAccount()async{
    try{
      final response = await httpPost(Config.deleteAccount, {});
      return response;
    }catch(e){
      rethrow;
    }
  }






  Future<Map<String, dynamic>> socialLogin(String displayName, String email, String id, String profileImage,
      String loginType, String identityToken, String authorizationCode) async {
    try {
      Map<String, String> postData = {
        "displayName": displayName,
        "email": email,
        "id": id,
        "profile_image": profileImage,
        "login_type": loginType,
        "identityToken": identityToken,
        "authorizationCode": authorizationCode
      };
      var response = await httpPost(Config.socialLogin, postData);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> changePhone({String? phone,String? countryCode,String? defaultCode,String? socialEmail,}) async {
    try {
      var data = { "phone": phone,
        "phone_country": countryCode,
        "email": socialEmail,
        "default_country": defaultCode,};
      var response = await httpPost(Config.checkMobileNumber, data);
      return response;
    } catch (e) {
      rethrow;
    }




  }


  Future<Map<String,dynamic>> requestToHost({
    String? fName,
    String? lName,
    String? companyName,
    String? commercialName,
    String? email,
    String? phone,
    String? countryCode,
    String? residencyType,
    String? identityType,
    String? identityImage,
    String? fullAddress,

  })async{

    try{
      Map<String, String> postData = {
        "host_status": "2",
        "first_name": fName??"",
        "last_name": lName??"",
        "company_name": companyName??"",
        "commercial_number": commercialName??"",
        "email": email??"",
        "phone": phone??"",
        "country_code": countryCode??"",
        "residency_type": residencyType??"",
        "full_address": fullAddress??"",
        "identity_type": identityType??"",
        "identity_image": identityImage??"",
      };
      var requestToBecomeHost =
      await httpPost(Config.putHostRequest, postData);
      return requestToBecomeHost;
    }catch(e){
      rethrow;
    }
  }


  Future<Map<String, dynamic>> checkHostStatus() async {
    try {
      var response = await httpPost(Config.getHostStatus, {});
      return response;
    } catch (e) {
      rethrow;
    }
  }


  Future<Map<String, dynamic>> updatePassword({required Map<String,dynamic> map}) async {
    try {

      var response = await await httpPost(Config.updatePassword, map);
      return response;
    } catch (e) {
      rethrow;
    }
  }


 
}
