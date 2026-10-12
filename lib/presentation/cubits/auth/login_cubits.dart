import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:flutter/material.dart';

import 'package:unibooker_classify/core/utils/translate.dart';

import 'package:unibooker_classify/core/extensions/workspace.dart';

import '../../../core/extensions/helper/push_notifications.dart';
import '../../../core/services/data_store.dart';
import '../../../data/repositories/auth/auth_repository.dart';
import '../../../domain/entities/login_model.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';

abstract class AuthLoginState extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoginInitial extends AuthLoginState {}

class LoginLoading extends AuthLoginState {}

class LoginSuccess extends AuthLoginState {
  final loginModel;

  LoginSuccess(this.loginModel);

  @override
  List<Object?> get props => [loginModel];
}

class AccountInactive extends AuthLoginState {
  final LoginModel loginModel;

  AccountInactive(this.loginModel);

  @override
  List<Object?> get props => [loginModel];
}

class LoginFailure extends AuthLoginState {
  final String error;

  LoginFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class AuthLoginCubit extends Cubit<AuthLoginState> {
  final AuthRepository repository;

  AuthLoginCubit(this.repository) : super(LoginInitial());

  Future<void> login(
      BuildContext context, String email, String password) async {
    emit(LoginLoading());
    try {
      emit(LoginLoading());

      final response = await repository.login(context, email, password);

      if (response["message"] == "Account is inactive.") {
        LoginModel loginModel = LoginModel.fromJson(response);

        showErrorToastMessage(
            "Please Complete the Verification process".translate(context));
        emit(AccountInactive(loginModel));
        return;
      }
      if (response['status'] == 200) {
        loginModel = LoginModel.fromJson(response);

        box.put('Remember', true);
        box.put('Firstuser', true);
        cacheUserDataWithoutToken(response);
        await persistAuthToken(loginModel!.data!.token);
        userId = loginModel!.data!.id ?? "";
        getFCMToken();
        database.child("$userId").set(
            {"userId": userId.toString(), "playerId": "$oneSignalPlayerId"});
        emit(LoginSuccess(LoginModel.fromJson(
            response))); // Adjust keys based on API response
        showToastMessage(response['message']);
      } else {
        

        emit(LoginFailure(response['error'] ?? 'Login failed'));
        showErrorToastMessage(response['error']);
      }
    } catch (e) {
      emit(LoginFailure('Something went wrong: $e'));
    }
  }

  void resetState() {
    emit(LoginInitial());
  }
}
