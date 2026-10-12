



import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:unibooker_classify/data/repositories/auth/auth_repository.dart';

import '../../../core/services/data_store.dart';
import '../../../core/extensions/workspace.dart';
import '../../../domain/entities/login_model.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';


abstract class OtpVerifyState extends Equatable {
  @override
  List<Object?> get props => [];
}

class OtpInitial extends OtpVerifyState {}

class OtpLoading extends OtpVerifyState {}

class OtpSuccess extends OtpVerifyState {
  final Map<String, dynamic> userData;
  OtpSuccess(this.userData);

  @override
  List<Object?> get props => [userData];
}

class OtpFailure extends OtpVerifyState {
  final String error;

  OtpFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class OtpCubits extends Cubit<OtpVerifyState> {
  final AuthRepository authRepository;
  OtpCubits(this.authRepository) : super(OtpInitial());

  Future<void> otpVerification(
      {String? phone,
        String? otpValue,
        String? countryCode,
        String? email,
        String? resetToken,
        String? defaultCountry,
        bool ? changeEmail,
        bool ?changeMobile, bool ? loginWithGoogle}) async {
    try {
      emit(OtpLoading());

      if(changeMobile==true && (email ?? '').isEmpty && loginWithGoogle == false){
        final response = await authRepository.forChangePhoneNumber(
          number: phone,
          cuntryCode: countryCode,
          otp: otpValue,
          defaultCountry: defaultCountry
        );
        if (response['status'] == 200) {

          loginModel = LoginModel.fromJson(response);
          UserData userObj = UserData();
          userObj.saveLoginData("UserData", jsonEncode(response));
          emit(OtpSuccess(response['data']));

        } else {

          emit(OtpFailure(response['error']));
          showErrorToastMessage(response['error']);
        }
      }else if(changeMobile==true && (email ?? '').isEmpty && loginWithGoogle == true){
        final response = await authRepository.forChangePhoneNumber(
            number: phone,
            cuntryCode: countryCode,
            otp: otpValue,
            defaultCountry: defaultCountry
        );
        if (response['status'] == 200) {

          loginModel = LoginModel.fromJson(response);
          UserData userObj = UserData();
          userObj.saveLoginData("UserData", jsonEncode(response));
          emit(OtpSuccess(response['data']));
         } else {

          emit(OtpFailure(response['error']));
          showErrorToastMessage(response['error']);
        }
      }else{
        final  response = await authRepository.otpVerify(
            phone: phone,
            otpValue: otpValue,
            countryCode: countryCode,
            email: email,
            resetToken: otpValue,
            changeEmail: changeEmail,
            changeMobile: changeMobile,
            defaultCountry: defaultCountry

        );


        if (response['status'] == 200) {

          loginModel = LoginModel.fromJson(response);
          UserData userObj = UserData();
          userObj.saveLoginData("UserData", jsonEncode(response));
          emit(OtpSuccess(response['data']));
         } else {

          emit(OtpFailure(response['error']));
          showErrorToastMessage(response['error']);
        }
      }

    }
    catch (e) {

      
      emit(OtpFailure("Something went wrong $e"));
    }
  }


  void clear(){
    emit(OtpInitial());
  }
}