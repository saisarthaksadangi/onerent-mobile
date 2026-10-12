import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
 import 'package:unibooker_classify/data/repositories/auth/auth_repository.dart';

import '../../widgets/user/user_miscellaneous_project_elements.dart';

abstract class ChangePasswordState extends Equatable{
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class ChangePasswordInitial extends ChangePasswordState{}

class ChangePasswordLoading extends ChangePasswordState{}

class ChangePasswordSuccess extends ChangePasswordState{}

class ChangePasswordFailure extends ChangePasswordState{
  final String error;
  ChangePasswordFailure(this.error);
  @override
  // TODO: implement props
  List<Object?> get props => [error];
}

class ChangePasswordCubit extends Cubit<ChangePasswordState>{
  final AuthRepository authRepository;

  ChangePasswordCubit(this.authRepository): super(ChangePasswordInitial());
  Future<void> changePassword({String ?oldPassword, String ?newPassword, String ?confirmPassword})async{
    try{
      emit(ChangePasswordLoading());
      var response = await authRepository.changePassword(oldPassword: oldPassword, newPassword: newPassword, confirmPassword: confirmPassword);
      if(response['status']==200){
        emit(ChangePasswordSuccess());
        showToastMessage(response['message']);
      }else{
        emit(ChangePasswordFailure(response['error']));
        showToastMessage(response['error']);
      }

    }catch(e){
      emit(ChangePasswordFailure("Something went wrong $e"));
    }
  }
}