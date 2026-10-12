import 'package:unibooker_classify/data/repositories/auth/auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:unibooker_classify/presentation/cubits/user/home/home_cubit.dart';

import '../../../core/extensions/helper/push_notifications.dart';
import '../../../core/services/data_store.dart';
import '../../../core/extensions/workspace.dart';
import '../../../core/services/http_service.dart';
import '../../../domain/entities/check_mobile_model.dart';
import '../../../domain/entities/login_model.dart';
import '../../../domain/entities/static_model.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';
 
abstract class GoogleLoginState extends Equatable {
  @override
  List<Object?> get props => [];
}

class GoogleLoginInitial extends GoogleLoginState {}

class GoogleLoginLoading extends GoogleLoginState {}

class GoogleLoginSuccess extends GoogleLoginState {
  final StaticModel staticModel;

  GoogleLoginSuccess(this.staticModel);

  @override
  List<Object?> get props => [staticModel];
}

class GoogleLoginFailure extends GoogleLoginState {
  final String error;

  GoogleLoginFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class GoogleLoginCubit extends Cubit<GoogleLoginState> {
  final AuthRepository authRepository;
  GoogleLoginCubit(this.authRepository) : super(GoogleLoginInitial());

  Future<void> googleLogin(BuildContext context) async {
    final GoogleSignIn googleSignIn = GoogleSignIn();
    showLoading();
    await googleSignIn.signOut();
    try {
      var result = await googleSignIn.signIn();
      if (result != null) {
        GoogleSignInAuthentication? googleAuth = await result.authentication;
        OAuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        UserCredential userCredential =
            await FirebaseAuth.instance.signInWithCredential(credential);
        User? firebaseUser = userCredential.user;
        if (firebaseUser != null) {
          final response = await authRepository.socialLogin(
            "${result.displayName}",
            result.email,
            result.id,
            "${result.photoUrl}",
            "google",
            "",
            "",
          );
          if (response["status"] == 200) {
            LoginModel socialLoginModel = LoginModel.fromJson(response);
            loginModel = LoginModel.fromJson(socialLoginModel.toJson());
            box.put('Remember', true);
            box.put('Firstuser', true);
            cacheUserDataWithoutToken(response);
            getFCMToken();
            await persistAuthToken(socialLoginModel.data?.token);

            userId = socialLoginModel.data?.id ?? "";
            socialEmail = socialLoginModel.data?.email ?? "";
            socialFirstName = socialLoginModel.data?.firstName ?? "";
            socialLastName = socialLoginModel.data?.lastName ?? "";
            database.child("$userId").set({
              "userId": userId.toString(),
              "playerId": "$oneSignalPlayerId"
            });
            shouldLogout = false;

            closeLoading();
            context.read<HomeDataCubit>().clear();
            emit(GoogleLoginSuccess(StaticModel.fromJson(response)));
          }else {
            closeLoading();
           }
        }
      } else {
        closeLoading();
      }
    } catch (e) {
      closeLoading();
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
      emit(GoogleCheckLoadingState());
      final response = await authRepository.changePhone(
          phone: phone,
          countryCode: countryCode,
          defaultCode: defaultCode,
          socialEmail: socialEmail);
      if (response["status"] == 200) {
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
        emit(GoogleCheckFailureState(response["error"]));
      }
    } catch (e) {
      emit(GoogleCheckFailureState("Failed to check host status."));
    }
  }
}

class AddPhoneNumberState extends GoogleLoginState {
  final LoginModel loginModel;

  AddPhoneNumberState(this.loginModel);

  @override
  List<Object?> get props => [loginModel];
}

class GoogleUpdatePhoneSuccess extends GoogleLoginState {
  final CheckMobileModel checkMobileModel;
  final Map? changeMobiles;

  GoogleUpdatePhoneSuccess(this.checkMobileModel, this.changeMobiles);

  @override
  List<Object?> get props => [checkMobileModel, changeMobiles];
}

class GoogleCheckLoadingState extends GoogleLoginState {}

class GoogleCheckFailureState extends GoogleLoginState {
  final String error;

  GoogleCheckFailureState(this.error);

  @override
  List<Object?> get props => [error];
}
