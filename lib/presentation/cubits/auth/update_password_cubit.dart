import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../data/repositories/auth/auth_repository.dart';

abstract class UpdatePasswordState extends Equatable {
  @override
  List<Object?> get props => [];
}

class UpdatePasswordInitial extends UpdatePasswordState {}

class UpdatePasswordLoading extends UpdatePasswordState {}

class UpdatePasswordSuccess extends UpdatePasswordState {
  final String msg;

  UpdatePasswordSuccess(this.msg);

  @override
  List<Object?> get props => [msg];
}

class UpdatePasswordFailure extends UpdatePasswordState {
  final String error;

  UpdatePasswordFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class UpdatePasswordCubits extends Cubit<UpdatePasswordState> {
  final AuthRepository repository;
  UpdatePasswordCubits(this.repository) : super(UpdatePasswordInitial());
  Future<void> changePassword({required Map<String,dynamic> map}) async {
    try{
      emit(UpdatePasswordLoading());
      final response = await repository.updatePassword(map: map);
      if(response['status']==200){
        emit(UpdatePasswordSuccess(response['message']));
      }else {
        emit(UpdatePasswordFailure(response['error']));
      }
    }catch(e){
      emit(UpdatePasswordFailure("Something went wrong"));
    }
  }
}


