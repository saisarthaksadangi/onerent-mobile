import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/cupertino.dart';
import '../../../core/extensions/workspace.dart';
import '../../../core/services/config.dart';
import '../../../core/services/http_service.dart';

class MyAccountRepositories {
  Future<Map<String, dynamic>> getHostWallet() async {
    try {
      var response = await httpPost(Config.getVendorWallet, {});
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getWalletTransactions({String? offset}) async {
    try {
      var response = await httpPost(
          Config.getVendorWalletTransactions, {"offset": "$offset"});
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getPayoutTransaction({String? offset}) async {
    try {
      var response = await await httpPost(
          Config.getPayoutTransactions, {"offset": "$offset"});
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getAmountWallet({String? amount}) async {
    try {
      var response = await httpPost(
          Config.insertPayout, {"amount": "$amount", "currency": "$currency"});
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateImage({String? image}) async {
    try {
      var response =
          await httpPost(Config.uploadProfileImage, {"profile_image": image});
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateProfile(
      {required Map<String, dynamic> postData}) async {
    try {
      var response = await httpPost(Config.editProfile, postData);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> deleteAccount() async {
    try {
      var response = await httpPost(Config.deleteAccount, {});
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> addBankDataRepo(
      {required Map<String, dynamic> map}) async {
    try {
      var response = await httpPost(Config.insertBankAccount, map);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getBankDataRepo() async {
    try {
      var response = await httpPost(Config.getBankAccount, {});
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> fetchPaymentMethod() async {
    try {
      var response = await httpPost(Config.getPayoutMethod, {});
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> fetchPaymentType() async {
    try {
      var response = await httpGet(Config.getPayoutType, {});
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> addPaymentMethod(
      {required Map<String, dynamic> postData}) async {
    try {
      var response = await httpPostJSON(Config.addPaymentMethod, postData);

      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getStaticPage(
      BuildContext context, String data) async {
    try {
      dynamic response;
      if (data == "About Us".translate(context)) {
        response = await httpGet(Config.staticPage, {"id": "2"});
      } else if (data == "Get Help".translate(context)) {
        response = await httpGet(Config.staticPage, {"id": "4"});
      } else if (data == "Give Us Feedback".translate(context)) {
        response = await httpGet(Config.staticPage, {"id": "5"});
      } else if (data == "Terms of Service for Items Owner") {
        response = await httpGet(Config.staticPage, {"id": "11"});
      } else if (data ==
          "Условия обслуживания для владельцев транспортных средств") {
        response = await httpGet(Config.staticPage, {"id": "14"});
      } else if (data == "ข้อกำหนดในการให้บริการสำหรับเจ้าของรถ") {
        response = await httpGet(Config.staticPage, {"id": "15"});
      } else if (data == "Terms and Condition" ||
          data == "Terms of Service for Users & Privacy Policy") {
        response = await httpGet(Config.staticPage, {"id": "1"});
      } else if (data == "Условиями и положениями" ||
          data ==
              "Условия обслуживания для пользователей и политика конфиденциальности") {
        response = await httpGet(Config.staticPage, {"id": "19"});
      } else if (data == "เงื่อนไขและข้อตกลง" ||
          data ==
              "ข้อกำหนดในการให้บริการสำหรับผู้ใช้และนโยบายความเป็นส่วนตัว") {
        response = await httpGet(Config.staticPage, {"id": "13"});
      } else if (data == "شروط الخدمة للمستخدمين وسياسة الخصوصية") {
        response = await httpGet(Config.staticPage, {"id": "20"});
      } else if (data == "شروط الخدمة لمالك المركبة") {
        response = await httpGet(Config.staticPage, {"id": "21"});
      }
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
