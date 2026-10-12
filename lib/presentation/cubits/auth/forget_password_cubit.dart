import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../domain/entities/forgot_pass_model.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';


abstract class ForgetPasswordState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ForgetPasswordInitial extends ForgetPasswordState {}

class ForgetPasswordLoading extends ForgetPasswordState {}

class ForgetPasswordSuccess extends ForgetPasswordState {
  final ForgotPassModel forgotPassModel;

  ForgetPasswordSuccess(this.forgotPassModel);

  @override
  List<Object?> get props => [forgotPassModel];
}

class ForgetPasswordFailure extends ForgetPasswordState {
  final String error;

  ForgetPasswordFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class ForgetPasswordCubits extends Cubit<ForgetPasswordState> {
  final AuthRepository repository;

  // AuthLoginCubit(this.repository) : super(LoginInitial());
  ForgetPasswordCubits(this.repository) : super(ForgetPasswordInitial());
  Future<void> forgetPassword(String email) async {
    try{
      emit(ForgetPasswordLoading());
      final response = await repository.forgetPassword(email: email);
      if(response['status']==200){
        emit(ForgetPasswordSuccess(ForgotPassModel.fromJson(response)));
        showToastMessage(response['message']);

      }else {
        emit(ForgetPasswordFailure(response['error']));
        showErrorToastMessage(response['error']);
      }
    }catch(e){
      emit(ForgetPasswordFailure("Something went wrong $e"));
    }
  }
}







