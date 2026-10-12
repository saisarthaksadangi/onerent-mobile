import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';



abstract class ResendOtpState extends Equatable {
  @override
  List<Object?> get props => [];
}


class ResendOtpInitial extends ResendOtpState {}

class ResetOtpLoading extends ResendOtpState {}

class ResendOtpSuccess extends ResendOtpState{
  final String otpData;
  ResendOtpSuccess(this.otpData);
  @override
  List<Object?> get props => [otpData];
}

class ResendOtpFailure extends ResendOtpState {
  final String error;
  ResendOtpFailure(this.error);

  @override
  List<Object?> get props => [error];
}




class ResendOtpCubits extends Cubit<ResendOtpState> {
  final AuthRepository authRepository;
  ResendOtpCubits(this.authRepository) : super(ResendOtpInitial());

  Future<void> resendOtpVerify(
      {String? phone,
        String? countryCode,
        String? email,
      bool? changeEmail,
      bool ? changeMobile,
      bool ?loginWithSocialMedia}) async {
    try {
      emit(ResetOtpLoading());

      var response;
      response = await authRepository.resendOtp(
        phone: phone,
        phoneCountry: countryCode,
        email: email,
        changeEmail: changeEmail,
        changeMobile: changeMobile,
        loginWithSocialMedia: loginWithSocialMedia
      );


      if (response['status'] == 200) {
        if(/*email!.isEmpty*/(email ?? '').isEmpty){
          emit(ResendOtpSuccess(response['data']['otp_value']));
        }else if(changeEmail==true && email!.isNotEmpty){
          emit(ResendOtpSuccess(response['data']['reset_token']));
        }else if(changeMobile == true && /*email!.isEmpty*/(email ?? '').isEmpty && phone!.isNotEmpty){
          emit(ResendOtpSuccess(response['data']['otp']));
        }else if(changeMobile == true && /*email!.isEmpty*/ (email ?? '').isEmpty && loginWithSocialMedia == true){
          emit(ResendOtpSuccess(response['data']['otp']));
        }else{
          emit(ResendOtpSuccess(response['data']['reset_token']));
        }
        showToastMessage(response['message']);
      } else {
        emit(ResendOtpFailure(response['error']));
        showErrorToastMessage(response['error']);
      }
    } catch (e) {
      emit(ResendOtpFailure("Something went wrong $e"));
    }
  }
}