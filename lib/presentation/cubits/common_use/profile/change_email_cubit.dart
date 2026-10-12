import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:unibooker_classify/data/repositories/common_use/edit_profile_repository.dart';
import '../../../../core/services/data_store.dart';
import '../../../../domain/entities/check_email.dart';
import '../../../../domain/entities/login_model.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';


abstract class ChangeEmailState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ChangeEmailLoadingState extends ChangeEmailState {}

class ChangeEmailInitialState extends ChangeEmailState {}

class ChangeEmailSuccessState extends ChangeEmailState {
  final CheckEmail checkEmail;
  ChangeEmailSuccessState(this.checkEmail);

  @override
  List<Object?> get props => [checkEmail];
}

class ChangeEmailFailureState extends ChangeEmailState {
  final String error;
  ChangeEmailFailureState(this.error);
  @override
  List<Object?> get props => [error];
}

class ChangeEmailCubit extends Cubit<ChangeEmailState> {
  final EditProfileRepository editProfileRepository;
  ChangeEmailCubit(this.editProfileRepository)
      : super(ChangeEmailInitialState());
  Future<void> changeEmailUpdate({String? email}) async {
    try {
      emit(ChangeEmailLoadingState());

      final response =
          await editProfileRepository.changeEmailUpdate(email: email);
      if (response['status'] == 200) {

        LoginModel loginModel = LoginModel.fromJson(response);
        if (loginModel.status == 200) {
           UserData userObj = UserData();
          userObj.saveLoginData("UserData", jsonEncode(loginModel.toJson()));
        } else {
          showErrorToastMessage(loginModel.error);
        }
        emit(ChangeEmailSuccessState(CheckEmail.fromJson(response)));
        showToastMessage(response['message']);
      } else {

        emit(ChangeEmailFailureState(response['error']));
        showErrorToastMessage(response['error']);
      }
    } catch (e) {

      emit(ChangeEmailFailureState("Something went wrong $e"));
    }
  }
}
