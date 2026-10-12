
import 'package:flutter/material.dart';

import '../../../core/extensions/workspace.dart';
import '../../../core/services/config.dart';
import '../../../core/services/http_service.dart';


class PaymentRepository {


  Future<Map<String, dynamic>> getEarning(
      {required BuildContext context,
        required Map<String, dynamic> mapData}) async {
    try {
      var response =
      await httpPost(Config.getVendorEarings, mapData,);
      return response;
    } catch (error) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getHostWallet() async {
    try {
      var response = await httpPost(Config.getVendorWallet, {},
           );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getWalletTransactions({String? offset}) async {
    try {
      var response = await httpPost(
          Config.getVendorWalletTransactions, {"offset": "$offset"},
          );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getPayoutTransaction({String? offset}) async {
    try {
      var response = await await httpPost(
          Config.getPayoutTransactions, {"offset": "$offset"},
           );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getAmountWallet({String? amount,String? methodId}) async {
    try {
      var response = await httpPost(
          Config.insertPayout, {"amount": "$amount", "currency": currency,"active_payout_method_id":methodId},
          );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
