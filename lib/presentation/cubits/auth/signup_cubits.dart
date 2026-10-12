import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/extensions/helper/push_notifications.dart';
import '../../../core/services/data_store.dart';
import '../../../core/extensions/workspace.dart';
import '../../../data/repositories/auth/auth_repository.dart';
import '../../../domain/entities/login_model.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';


abstract class AuthSignUpState extends Equatable {
  @override
  List<Object?> get props => [];
}

class SignUpInitial extends AuthSignUpState {}

class SignUpLoading extends AuthSignUpState {}

class SignUpSuccess extends AuthSignUpState {
  final LoginModel  loginModel;
  SignUpSuccess(this.loginModel);

  @override
  List<Object?> get props => [loginModel];
}

class SignUpFailure extends AuthSignUpState {
  final String error;
  SignUpFailure(this.error);

  @override
  List<Object?> get props => [error];
}

//===== SignUp cubit ========//
class AuthSignUpCubit extends Cubit<AuthSignUpState> {
  final AuthRepository repositorySignUp;

  AuthSignUpCubit(this.repositorySignUp) : super(SignUpInitial());
  Future<void> signUp(BuildContext context,
      {String? phone,
      String? email,
      String? firstName,
      String? password,
      String? phoneCountry,
      String? defaultCountry,
      String? lastName,
      }) async {
    
    try {
      emit(SignUpLoading());
      final response = await repositorySignUp.signUp(context,
          email: email,
          firstName: firstName,
          lastName: lastName,
          phoneCountry: phoneCountry,
          defaultCountry: defaultCountry,
          phone: phone,
          password: password,
          );
      if (response['status'] == 200) {
        loginModel = LoginModel.fromJson(response);
     
     
        UserData userObj = UserData();
        userObj.saveLoginData("UserData", jsonEncode(response));
        await persistAuthToken(loginModel!.data!.token);
        userId = loginModel!.data!.id!;
        getFCMToken();
        database.child("$userId").set({
          "userId": userId.toString(),
          "playerId": "$oneSignalPlayerId"
        });

        emit(SignUpSuccess(LoginModel.fromJson(response)));
        showToastMessage(response['message']);

            } else {
        emit(SignUpFailure(response['error']));
        showErrorToastMessage(response['error']);
      }
    } catch (e) {
      emit(SignUpFailure("Something went wrong $e"));
    }
  }
}
