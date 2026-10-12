import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';

import '../../../../data/repositories/seller/my_account_repositories.dart';
import '../../../../domain/entities/insert_data_account.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';



abstract class AddBankState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AddBankInitial extends AddBankState {}

class AddBankLoading extends AddBankState {}

class AddBankSuccess extends AddBankState {
  final InsertDataAccount insertDataAccount;

  AddBankSuccess(this.insertDataAccount);

  @override
  List<Object?> get props => [insertDataAccount];
}

class AddBankFailure extends AddBankState {
  final String error;

  AddBankFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class AddBankCubits extends Cubit<AddBankState> {
  final MyAccountRepositories repository;
  AddBankCubits(this.repository) : super(AddBankInitial());
  Future<void> addBankData(BuildContext context,{required Map<String,dynamic> map}) async {
    try{
      showLoading();
      final response = await repository.addBankDataRepo(map: map);
      if(response['status']==200){
        closeLoading();
        showToastMessage(response["message"]);
      }else {
        closeLoading();
        emit(AddBankFailure(response['error']));
      }
    }catch(e){
      closeLoading();
      emit(AddBankFailure("Something went wrong"));
    }
  }
  Future<void> getBankData(BuildContext context) async {
    try{
      emit(AddBankLoading());
      final response = await repository.getBankDataRepo();
      if(response['status']==200){
        emit(AddBankSuccess(InsertDataAccount.fromJson(response)));
        // showToastMessage(InsertDataAccount.fromJson(response).message);
      }else {
        emit(AddBankFailure(response['error']));
      }
    }catch(e){
      closeLoading();
      emit(AddBankFailure("Something went wrong"));
    }
  }
}


