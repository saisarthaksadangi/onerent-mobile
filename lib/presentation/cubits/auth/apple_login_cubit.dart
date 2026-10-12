import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../core/extensions/helper/push_notifications.dart';
import '../../../core/extensions/workspace.dart';
import '../../../core/services/data_store.dart';
import '../../../data/repositories/auth/auth_repository.dart';
import '../../../domain/entities/check_mobile_model.dart';
import '../../../domain/entities/login_model.dart';
import '../../../domain/entities/static_model.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';

abstract class AppleLoginState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AppleLoginInitial extends AppleLoginState {}

class AppleLoginLoading extends AppleLoginState {}

class AppleLoginSuccess extends AppleLoginState {
  final StaticModel staticModel;

  AppleLoginSuccess(this.staticModel);

  @override
  List<Object?> get props => [staticModel];
}

class AppleLoginFailure extends AppleLoginState {
  final String error;

  AppleLoginFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class AppleLoginCubit extends Cubit<AppleLoginState> {
  final AuthRepository authRepository;
  AppleLoginCubit(this.authRepository) : super(AppleLoginInitial());

  Future<void> appleLogin(BuildContext context) async {
    try {
      emit(AppleLoginLoading());

      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      var name = credential.givenName ?? '';
      var email = credential.email ?? '';

      final response = await authRepository.socialLogin(
          name,
          email,
          credential.userIdentifier!,
          "",
          "apple",
          credential.identityToken!,
          credential.authorizationCode);

      if (response["status"] == 200) {
        LoginModel socialLoginModel = LoginModel.fromJson(response);
        loginModel = LoginModel.fromJson(socialLoginModel.toJson());
        box.put('Remember', true);
        box.put('Firstuser', true);
        cacheUserDataWithoutToken(response);

        await persistAuthToken(socialLoginModel.data?.token);
        socialEmail = socialLoginModel.data?.email ?? "";
        socialFirstName = socialLoginModel.data?.firstName ?? "";
        socialLastName = socialLoginModel.data?.lastName ?? "";
        getFCMToken();

        emit(AppleLoginSuccess(StaticModel.fromJson(response)));
      } else {
        
        emit(AppleLoginFailure(response["error"]));
      }
    } catch (e) {
      emit(AppleLoginFailure("error is: $e"));
    }
  }

  Future<void> updatePhonePhone(
    BuildContext context, {
    String? phone,
    String? countryCode,
    String? defaultCode,
    String? socialEmail,
  }) async {
    try {
      showLoading();
      final response = await authRepository.changePhone(
        phone: phone,
      );
      if (response["status"] == 200) {
        closeLoading();
        Map map = {
          "phone": phone,
          "phone_country": countryCode,
          "first_name": socialLastName,
          "last_name": socialLastName,
          "email": socialEmail,
          "default_country": defaultCode,
        };
        emit(
            GoogleUpdatePhoneSuccess(CheckMobileModel.fromJson(response), map));
      } else {
        closeLoading();
        emit(GoogleCheckFailureState(response["error"]));
      }
    } catch (e) {
      closeLoading();
      emit(GoogleCheckFailureState("Failed to check host status."));
    }
  }
}

class AddPhoneNumberAppleState extends AppleLoginState {
  final LoginModel loginModel;

  AddPhoneNumberAppleState(this.loginModel);

  @override
  List<Object?> get props => [loginModel];
}

class GoogleUpdatePhoneSuccess extends AppleLoginState {
  final CheckMobileModel checkMobileModel;
  final Map? changeMobiles;

  GoogleUpdatePhoneSuccess(this.checkMobileModel, this.changeMobiles);

  @override
  List<Object?> get props => [checkMobileModel, changeMobiles];
}

class GoogleCheckLoadingState extends AppleLoginState {}

class GoogleCheckFailureState extends AppleLoginState {
  final String error;

  GoogleCheckFailureState(this.error);

  @override
  List<Object?> get props => [error];
}
