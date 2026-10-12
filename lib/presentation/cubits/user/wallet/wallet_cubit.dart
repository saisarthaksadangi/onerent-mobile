import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:unibooker_classify/data/repositories/common_use/wallet_repository.dart';

import '../../../../domain/entities/get_user_wallet_transactions.dart';
import '../../../../domain/entities/wallet_model.dart';







abstract class UserWalletDataState extends Equatable {
  @override
  List<Object?> get props => [];
}

class UserWalletDataInitial extends UserWalletDataState {}

class UserWalletDataLoading extends UserWalletDataState {}

class UserWalletDataSuccess extends UserWalletDataState {
  final WalletModel? userWallet;

  UserWalletDataSuccess({this.userWallet});
  @override
  List<Object?> get props => [userWallet];
}

class UserWalletDataFailed extends UserWalletDataState {
  final String error;
  UserWalletDataFailed(this.error);
  @override
  List<Object?> get props => [error];
}

class UserWalletDataCubit extends Cubit<UserWalletDataState> {
  final WalletRepository repository;
  UserWalletDataCubit(this.repository) : super(UserWalletDataInitial());

  Future<void> getWallet() async {
    try {
      emit(UserWalletDataLoading());
      final response = await repository.getWalletData();

      if (response["status"] == 200) {
        emit(UserWalletDataSuccess(userWallet: WalletModel.fromJson(response)));
      } else {
        emit(UserWalletDataFailed(response["error"]));
      }
    } catch (e) {
      emit(UserWalletDataFailed(e.toString()));
    }
  }
}
/// for transaction
abstract class UserWalletTransactionsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class UserWalletTransactionsInitial extends UserWalletTransactionsState {}

class UserWalletTransactionsLoading extends UserWalletTransactionsState {}

class UserWalletTransactionsSuccess extends UserWalletTransactionsState {
  final GetUserWalletTransactions? transactions;

  UserWalletTransactionsSuccess(this.transactions);
  @override
  List<Object?> get props => [transactions];
}

class UserWalletTransactionsFailed extends UserWalletTransactionsState {
  final String error;

  UserWalletTransactionsFailed(this.error);
  @override
  List<Object?> get props => [error];
}

class UserWalletTransactionsCubit extends Cubit<UserWalletTransactionsState> {
  final WalletRepository repository;
  UserWalletTransactionsCubit(this.repository) : super(UserWalletTransactionsInitial());

  Future<void> getTransactions({String? offset}) async {
    try {
      emit(UserWalletTransactionsLoading());
      final response = await repository.getWalletTransaction(offset: "$offset");

      if (response["status"] == 200) {
        emit(UserWalletTransactionsSuccess(GetUserWalletTransactions.fromJson(response)));
      } else {
        emit(UserWalletTransactionsFailed(response["error"]));
      }
    } catch (e) {
      emit(UserWalletTransactionsFailed(e.toString()));
    }
  }

  void clear(){
    emit(UserWalletTransactionsInitial());
  }
}