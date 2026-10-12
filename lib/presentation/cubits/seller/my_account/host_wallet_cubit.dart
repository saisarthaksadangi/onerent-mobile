import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../data/repositories/seller/my_account_repositories.dart';
import '../../../../domain/entities/get_vendor_wallet_transactions.dart';
import '../../../../domain/entities/payout_transaction.dart';
import '../../../../domain/entities/vendor_wallet.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';



abstract class HostWalletState extends Equatable {
  @override
  List<Object?> get props => [];
}

class WalletInitial extends HostWalletState {}

class WalletLoading extends HostWalletState {}

class WalletTransactionsSuccess extends HostWalletState {
  final GetVendorWalletTransactions? getVendorWalletTransactions;

  WalletTransactionsSuccess(this.getVendorWalletTransactions,);
  @override
  List<Object?> get props => [getVendorWalletTransactions,];
}



class WalletDataSuccess extends HostWalletState {
  final VendorWallet? vendorWallet;


  WalletDataSuccess({this.vendorWallet});
  @override
  List<Object?> get props => [vendorWallet,];
}

class WalletFailed extends HostWalletState {
  final String error;

  WalletFailed(this.error);
  @override

  List<Object?> get props => [error];
}

class PayoutSuccess extends HostWalletState {
  final PayoutTransaction? payoutTransaction;
  PayoutSuccess(this.payoutTransaction);
  @override
  List<Object?> get props => [payoutTransaction];
}class AmountPayoutSuccess extends HostWalletState {

  AmountPayoutSuccess( );
  @override
  List<Object?> get props => [];
}




class HostWalletCubit extends Cubit<HostWalletState> {
  final MyAccountRepositories myAccountRepositories;
  HostWalletCubit(this.myAccountRepositories):super(WalletInitial());

  Future<void> getWallet() async {
    try {
      final response=await myAccountRepositories.getHostWallet();

      if(response["status"]==200){
        emit(WalletDataSuccess(vendorWallet:VendorWallet.fromJson(response)));
        // 
      }else{
        emit(WalletFailed(response["error"]));
      }

    } catch (e) {
      emit(WalletFailed("Something went wrong: $e"));
    }
  }

  Future<void> getTransaction({String? offset}) async {
    try {
      emit(WalletLoading());
      final response=await myAccountRepositories.getWalletTransactions(offset: "$offset");

      if(response["status"]==200){
        emit(WalletTransactionsSuccess(GetVendorWalletTransactions.fromJson(response)));
      }else{
        emit(WalletFailed(response["error"]));
      }

    } catch (e) {
      emit(WalletFailed("Something went wrong: $e"));
    }
  }

  Future<void> getPayoutTransaction({String? offset}) async {
    try {
      emit(WalletLoading());
      final response=await myAccountRepositories.getPayoutTransaction(offset: "$offset");

      if(response["status"]==200){
        emit(PayoutSuccess(PayoutTransaction.fromJson(response)));
      }else{
        emit(WalletFailed(response["error"]));
      }

    } catch (e) {
      emit(WalletFailed("Something went wrong: $e"));
    }
  }
  Future<void> getAmount({String? amount}) async {
    try {
      showLoading();
      final response=await myAccountRepositories.getAmountWallet(amount: "$amount");

      if(response["status"]==200){
        closeLoading();
        emit(AmountPayoutSuccess());
      }else{
        closeLoading();
        emit(WalletFailed(response["error"]));
      }

    } catch (e) {
      closeLoading();
      emit(WalletFailed("Something went wrong: $e"));
    }
  }



  void clearState() {
    emit(WalletInitial());
  }
}


