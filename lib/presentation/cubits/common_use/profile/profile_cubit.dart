import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:unibooker_classify/data/repositories/common_use/edit_profile_repository.dart';

import '../../../../domain/entities/update_profile.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';



abstract class MyProfileState extends Equatable {
  @override
  List<Object?> get props => [];
}

class MyProfileInitial extends MyProfileState {}

class MyProfileLoading extends MyProfileState {}

class MyProfileSuccess extends MyProfileState {
  final UpdateProfile updateProfile;

  MyProfileSuccess(
      this.updateProfile,
      );
  @override
  List<Object?> get props => [
    updateProfile,
  ];
}

class UploadImageSuccess extends MyProfileState {
  final String image;
  final String msg;

  UploadImageSuccess(this.image, this.msg);
  @override
  List<Object?> get props => [image, msg];
}

class MyProfileFailed extends MyProfileState {
  final String error;

  MyProfileFailed(this.error);
  @override
  List<Object?> get props => [error];
}

class MyProfileCubit extends Cubit<MyProfileState> {
  MyProfileCubit(this.myAccountRepositories) : super(MyProfileInitial());
  final EditProfileRepository myAccountRepositories;

  Future<void> uploadProfileImage({String? image}) async {
    try {
      emit(MyProfileLoading());

      final response = await myAccountRepositories.updateImage(image: image);
      if (response["status"] == 200) {
         emit(UploadImageSuccess(
            response['data']['profile_image_url'], response['message']));
        showToastMessage(response['message']);
      } else {
        emit(MyProfileFailed(response["error"]));
      }
    } catch (e) {
      emit(MyProfileFailed("Something went wrong $e"));
    }
  }


  Future<void> updateProfile({required Map<String,dynamic> map}) async {
    try {
      emit(MyProfileLoading());

      final response = await myAccountRepositories.updateProfile(postData: map);
      if (response["status"] == 200) {

        emit(MyProfileSuccess(UpdateProfile.fromJson(response)));
        showToastMessage(response["message"]);
      } else {

        emit(MyProfileFailed(response["error"]));
      }
    } catch (e) {
      emit(MyProfileFailed("Something went wrong $e"));
    }
  }

  void clear(){
    emit(MyProfileInitial());
  }
}
class UserState {
  final String name;
  final String myImage;
  

  UserState({this.name = "", this.myImage = ""});

  // copyWith method for updating only one property
  UserState copyWith({String? name, String? myImage}) {
    return UserState(
      name: name ?? this.name,
      myImage: myImage ?? this.myImage,
    );
  }
}
class UserCubit extends Cubit<UserState> {
  UserCubit() : super(UserState());

  // Update name
  void updateName(String newName) {
    emit(state.copyWith(name: newName));
  }

  // Update image
  void updateImage(String newImagePath) {
    emit(state.copyWith(myImage: newImagePath));
  }
}


class SetCountryState extends Equatable {
  final String dialCode; // e.g., +91
  final String countryCode; // e.g., IN

  const SetCountryState({
    required this.dialCode,
    required this.countryCode,
  });

  SetCountryState copyWith({
    String? dialCode,
    String? countryCode,
  }) {
    return SetCountryState(
      dialCode: dialCode ?? this.dialCode,
      countryCode: countryCode ?? this.countryCode,
    );
  }

  @override
  List<Object?> get props => [dialCode, countryCode];
}

class SetCountryCubit extends Cubit<SetCountryState> {
  SetCountryCubit()
      : super(const SetCountryState(
    dialCode: "+91",
    countryCode: "IN",
  ));

  void setCountry({required String dialCode, required String countryCode}) {
    emit(SetCountryState(dialCode: dialCode, countryCode: countryCode));
  }

  void reset() {
  }
  void clear() {
    emit(const SetCountryState(dialCode: "+91", countryCode: "IN"));
  }
}
