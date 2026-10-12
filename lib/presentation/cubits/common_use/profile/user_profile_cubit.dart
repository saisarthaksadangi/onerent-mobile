import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../data/repositories/user/user_profile_repository.dart';
import '../../../../domain/entities/get_user_profile.dart';


abstract class UserProfileState extends Equatable{
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class UserProfileInitialState extends UserProfileState {}


class UserProfileLoadingState extends UserProfileState {}

class UserProfileSuccessState extends UserProfileState {
  final GetUserProfile getUserProfile;

  UserProfileSuccessState(this.getUserProfile,);

  @override
  List<Object?> get props => [getUserProfile];
}



class UserProfileFailureState extends UserProfileState {
  final String error;

  UserProfileFailureState(this.error);

  @override
  List<Object?> get props => [error];
}


class UserProfileCubit extends Cubit<UserProfileState>{
  final UserProfileRepository userProfileRepository;
  UserProfileCubit(this.userProfileRepository): super(UserProfileInitialState());

  Future<void> getUserProfileData({String ? userId}) async{
    try{
      emit(UserProfileLoadingState());
      final response = await userProfileRepository.getUserProfileData(userId: userId);
      if(response['status']==200){
        
        emit(UserProfileSuccessState(GetUserProfile.fromJson(response)));
      }else{
        emit(UserProfileFailureState(response['error']));
      }
    }catch(e){
      emit(UserProfileFailureState("Something went wrong $e"));
    }
  }



  // Future<void> getItemsReviews({String ?userId}) async{
  //   try{
  //     // emit(UserProfileLoadingState());
  //     final response = await userProfileRepository.getVendorItemReviews(userId: userId);
  //     if(response['status']==200){
  //       
  //       GetVendorItemsReviews ? getVendorItemsReviews;
  //       getVendorItemsReviews = GetVendorItemsReviews.fromJson(response);
  //       emit(VendorReviewsSuccessState(GetVendorItemsReviews.fromJson(response)));
  //       
  //     }else{
  //       // emit(UserProfileFailureState(response['error']));
  //     }
  //
  //   }catch(e){
  //     // emit(UserProfileFailureState("Something went wrong $e"));
  //   }
  // }

  // Future<void> getItemsReviews({String? userId}) async {
  //   try {
  //     // emit(UserProfileLoadingState()); // Emit loading state
  //     final response = await userProfileRepository.getVendorItemReviews(userId: userId);
  //     if (response['status'] == 200) {
  //
  //       final getVendorItemsReviews = GetVendorItemsReviews.fromJson(response);
  //       
  //       emit(ProfileReviewsSuccessState(getVendorItemsReviews)); // Emit success state
  //       
  //     } else {
  //       emit(UserProfileFailureState(response['error'] ?? "Unknown error")); // Emit failure state
  //     }
  //   } catch (e) {
  //     emit(UserProfileFailureState("Something went wrong: $e")); // Emit failure state
  //   }
  // }
}


