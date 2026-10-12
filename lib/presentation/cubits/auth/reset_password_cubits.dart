import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
 import 'package:unibooker_classify/data/repositories/auth/auth_repository.dart';

import '../../../domain/entities/reset_pass_model.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';


abstract class ResetPasswordState extends Equatable {
  @override
  List<Object?> get props => [];
}


class ResetPasswordInitial extends ResetPasswordState {}

class ResetPasswordLoading extends ResetPasswordState {}

class ResetPasswordSuccess extends ResetPasswordState {
  final ResetPassModel resetPassModel;

  ResetPasswordSuccess(this.resetPassModel);

  @override
  List<Object?> get props => [resetPassModel];
}

class ResetPasswordFailure extends ResetPasswordState {
  final String error;

  ResetPasswordFailure(this.error);

  @override
  List<Object?> get props => [error];
}


class ResetPasswordCubits extends Cubit<ResetPasswordState>{
  final AuthRepository repository;

  ResetPasswordCubits(this.repository) : super(ResetPasswordInitial());

  Future<void> resetPassword({String ?email, String ?resetToken, String ?password, String ?confirmPassword})async{
    try{
      emit(ResetPasswordLoading());
      final response =  await repository.resetPassword(email: email, resetToken: resetToken, password: password, confirmPassword: confirmPassword);
      if(response["status"] == 200){
        emit(ResetPasswordSuccess(ResetPassModel.fromJson(response)));
        showToastMessage(response["message"]);
            }else{
        emit(ResetPasswordFailure(response["error"]));
        showToastMessage(response["error"]);
      }
    }catch(e){
      emit(ResetPasswordFailure('Something went wrong: $e'));
    }
  }

}

