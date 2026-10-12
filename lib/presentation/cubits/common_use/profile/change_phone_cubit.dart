import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:unibooker_classify/data/repositories/common_use/edit_profile_repository.dart';
import '../../../../domain/entities/check_mobile_model.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';


abstract class ChangePhoneState extends Equatable{
  @override
  List<Object?> get props => [];
}

class ChangePhoneInitialState extends ChangePhoneState{}

class ChangePhoneLoadingState extends ChangePhoneState{}

class ChangePhoneSuccessState extends ChangePhoneState{
  final CheckMobileModel checkMobileModel;
  final Map? changeMobiles;
  ChangePhoneSuccessState(this.checkMobileModel, this.changeMobiles);

  @override
  List<Object?> get props => [checkMobileModel, changeMobiles];
}

class ChangePhoneFailureState extends ChangePhoneState{
  final String error;
  ChangePhoneFailureState(this.error);
  @override
  List<Object?> get props => [error];
}

class ChangePhoneCubit extends Cubit<ChangePhoneState>{
  final EditProfileRepository editProfileRepository;
  ChangePhoneCubit(this.editProfileRepository): super(ChangePhoneInitialState());
  Future<void> checkMobileNumber({String? phone, String? phoneCountry, String ?defaultCountry})async{
    try{
      emit(ChangePhoneLoadingState());

      var response = await editProfileRepository.checkMobileNumber(phone: phone, phoneCountry: phoneCountry, defaultCountry: defaultCountry);
      if(response['status']==200){

        Map map = {
          "phone": phone,
          "phone_country": phoneCountry,
          "first_name": "",
          "last_name": "",
          "email": "",
          // "default_country": defaultCountry,
        };
        emit(ChangePhoneSuccessState(CheckMobileModel.fromJson(response), map));
       }else{

        emit(ChangePhoneFailureState(response['error']));
        showErrorToastMessage(response['error']);
      }
    }catch(e){
       emit(ChangePhoneFailureState("Something went wrong $e"));
    }
  }
}