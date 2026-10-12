import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/data/repositories/auth/auth_repository.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';

abstract class DeleteAccountState extends Equatable{
  @override
  List<Object?> get props => [];
}

class DeleteAccountInitial extends DeleteAccountState{}
class DeleteAccountLoading extends DeleteAccountState{}

class DeleteAccountSuccess extends DeleteAccountState{
  final String msg;
  DeleteAccountSuccess(this.msg);
  @override
  List<Object?> get props => [msg];
}

class DeleteAccountFailure extends DeleteAccountState{
  final String error;
  DeleteAccountFailure(this.error);
  @override
  List<Object?> get props => [error];
}

class DeleteAccountCubit extends Cubit<DeleteAccountState>{
  final AuthRepository authRepository;
  DeleteAccountCubit(this.authRepository): super(DeleteAccountInitial());
  Future<void> deleteAccount(BuildContext context)async{
    try{
      emit(DeleteAccountLoading());

      var response = await authRepository.deleteAccount();
      if(response['status']==200){



        emit(DeleteAccountSuccess(response['message']));



      }else{

        emit(DeleteAccountFailure(response['error']));
        showErrorToastMessage(response['error']);
      }
    }catch(e){

      emit(DeleteAccountFailure("Something went wrong $e"));
    }
  }

}