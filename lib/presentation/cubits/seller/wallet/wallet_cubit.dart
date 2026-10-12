import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../data/repositories/seller/payment_repositories.dart';
import '../../../../domain/entities/get_vendor_wallet_transactions.dart';
import '../../../../domain/entities/vendor_wallet.dart';




abstract class WalletDataState extends Equatable {
  @override
  List<Object?> get props => [];
}

class WalletDataInitial extends WalletDataState {}

class WalletDataLoading extends WalletDataState {}

class WalletDataSuccess extends WalletDataState {
  final VendorWallet? vendorWallet;

  WalletDataSuccess({this.vendorWallet});
  @override
  List<Object?> get props => [vendorWallet];
}

class WalletDataFailed extends WalletDataState {
  final String error;
  WalletDataFailed(this.error);
  @override
  List<Object?> get props => [error];
}

class WalletDataCubit extends Cubit<WalletDataState> {
  final PaymentRepository repository;
  WalletDataCubit(this.repository) : super(WalletDataInitial());

  Future<void> getWallet() async {
    try {
      emit(WalletDataLoading());
      final response = await repository.getHostWallet();

      if (response["status"] == 200) {
        emit(WalletDataSuccess(vendorWallet: VendorWallet.fromJson(response)));
      } else {
        emit(WalletDataFailed(response["error"]));
      }
    } catch (e) {
      emit(WalletDataFailed(e.toString()));
    }
  }
}


/// for transactions

abstract class WalletTransactionsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class WalletTransactionsInitial extends WalletTransactionsState {}

class WalletTransactionsLoading extends WalletTransactionsState {}

class WalletTransactionsSuccess extends WalletTransactionsState {
  final GetVendorWalletTransactions? transactions;

  WalletTransactionsSuccess(this.transactions);
  @override
  List<Object?> get props => [transactions];
}

class WalletTransactionsFailed extends WalletTransactionsState {
  final String error;

  WalletTransactionsFailed(this.error);
  @override
  List<Object?> get props => [error];
}

class WalletTransactionsCubit extends Cubit<WalletTransactionsState> {
  final PaymentRepository repository;
  WalletTransactionsCubit(this.repository) : super(WalletTransactionsInitial());

  Future<void> getTransactions({String? offset}) async {
    try {
      emit(WalletTransactionsLoading());
      final response = await repository.getWalletTransactions(offset: "$offset");

      if (response["status"] == 200) {
        emit(WalletTransactionsSuccess(GetVendorWalletTransactions.fromJson(response)));
      } else {
        emit(WalletTransactionsFailed(response["error"]));
      }
    } catch (e) {
      emit(WalletTransactionsFailed(e.toString()));
    }
  }

  void clear(){
    emit(WalletTransactionsInitial());
  }
}