import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
 import 'package:unibooker_classify/data/repositories/common_use/edit_profile_repository.dart';

import '../../../widgets/user/user_miscellaneous_project_elements.dart';

abstract class ChangeEmailOtpState extends Equatable{
  @override
  List<Object?> get props => [];
}

class ChangeEmailOtpInitialState extends ChangeEmailOtpState{}

class ChangeEmailOtpLoadingState extends ChangeEmailOtpState{}

class ChangeEmailOtpSuccessState extends ChangeEmailOtpState{}

class ChangeEmailOtpFailureState extends ChangeEmailOtpState{
  final String error;
  ChangeEmailOtpFailureState(this.error);
  @override
  List<Object?> get props => [error];
}


class ChangeEmailOtpCubit extends Cubit<ChangeEmailOtpState>{
  final EditProfileRepository editProfileRepository;
  ChangeEmailOtpCubit(this.editProfileRepository): super(ChangeEmailOtpInitialState());
  Future<void> changeEmailOtpVerify({String ?email, String ?otp})async{
    try{
      emit(ChangeEmailOtpLoadingState());
      final response = await editProfileRepository.changeEmailOtpVerify(email: email, otp: otp);
      if(response['status'] == 200){
          emit(ChangeEmailOtpSuccessState());
          showToastMessage(response['message']);
      }else{
        emit(ChangeEmailOtpFailureState(response['error']));
        showErrorToastMessage(response['error']);
      }

    }catch(e){
      emit(ChangeEmailOtpFailureState("Something went wrong $e"));
    }
  }
}