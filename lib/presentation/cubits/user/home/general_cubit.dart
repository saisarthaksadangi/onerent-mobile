import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/core/extensions/workspace.dart'; 
import '../../../../core/services/data_store.dart';
import '../../../../data/repositories/user/home_repository.dart';
import '../../../../domain/entities/general_data_model.dart';


abstract class GeneralState extends Equatable{
  @override
  List<Object?> get props => [];
}

class GeneralInitial extends GeneralState{}
class GeneralLoading  extends GeneralState{
  final bool failed;
  final bool hasGeneralData;
  final bool hasGeneralDataForBanner;


  GeneralLoading(this.failed, this.hasGeneralData,this.hasGeneralDataForBanner);
  @override
   
  List<Object?> get props => [failed,hasGeneralData,hasGeneralDataForBanner];
}
class GeneralSuccess  extends GeneralState{
  final GeneralDataModel generalDataModel;
  final bool hasGeneralData;
  final bool hasGeneralDataForBanner;
  GeneralSuccess(this.generalDataModel,this.hasGeneralData,this.hasGeneralDataForBanner);
  @override
  List<Object?> get props => [generalDataModel,hasGeneralData,hasGeneralDataForBanner];
}
class GeneralFailed  extends GeneralState{
  final String error;
  final bool failed;
  final bool hasGeneralData;
  final bool hasGeneralDataForBanner;


  GeneralFailed(this.error,this.failed, this.hasGeneralData,this.hasGeneralDataForBanner);
  @override
  List<Object?> get props => [error,failed,hasGeneralData,hasGeneralDataForBanner];

}



class GeneralCubit extends Cubit<GeneralState>{
  final HomeRepository homeRepositories;
  GeneralCubit(this.homeRepositories):super(GeneralInitial());

  Future<void> fetchGeneralSetting(bool? runOnHomePage)async{

  
    emit(GeneralLoading(false, runOnHomePage!,false));
 
      try {
        final response =await homeRepositories.fetchGeneralSetting();
        if (response['status'] == 200) {
         
          box.put("generalSettings", response);

          GeneralDataModel generalDataModel = GeneralDataModel.fromJson(response);
          navigatorKey.currentContext!.read<MinSearchPriceCubit>().update(generalDataModel.data!.metaData!.generalMinimumPrice);
          navigatorKey.currentContext!.read<MaxSearchPriceCubit>().update(generalDataModel.data!.metaData!.generalMaximumPrice);

          navigatorKey.currentContext!.read<ItemTypeActive>().update(generalDataModel.data!.metaData!.appItemType.toString());
          navigatorKey.currentContext!.read<PopularLocationActive>().update(generalDataModel.data!.metaData!.appPopularRegion.toString());
          navigatorKey.currentContext!.read<AppFreshRecommedationActive>().update(generalDataModel.data!.metaData!.appFreshRecommendations.toString());
          navigatorKey.currentContext!.read<AppMostSearchedActive>().update(generalDataModel.data!.metaData!.appMostSearched.toString());

          navigatorKey.currentContext!.read<AppUserDigitalSignatureActive>().update(generalDataModel.data!.metaData!.appUserDigitalSignature.toString());
           navigatorKey.currentContext!.read<AppMostViewedActive>().update(generalDataModel.data!.metaData!.appMostViewed.toString());
           navigatorKey.currentContext!.read<BeacomeHostActive>().update(generalDataModel.data!.metaData!.appBecomeLend.toString());

         

          emit(GeneralSuccess(generalDataModel, runOnHomePage,true));
        }else{
          emit(GeneralFailed("error",true, runOnHomePage,true));
        }

      }   catch (e) {
        emit(GeneralFailed("Something went wrong",true, runOnHomePage,true));
      }


    
  }


 








}

abstract class SimpleState<T> extends Equatable {
  final T value;
  const SimpleState(this.value);

  @override
  List<Object?> get props => [value];
}

class SimpleInitial<T> extends SimpleState<T> {
  const SimpleInitial(super.value);
}

class MinSearchPriceCubit extends Cubit<SimpleState<String?>> {
  MinSearchPriceCubit() : super(const SimpleInitial("Active"));

  void update(String? val) => emit(SimpleInitial(val));
}
class MaxSearchPriceCubit extends Cubit<SimpleState<String?>> {
  MaxSearchPriceCubit() : super(const SimpleInitial("Active"));

  void update(String? val) => emit(SimpleInitial(val));
}


class BeacomeHostActive extends Cubit<SimpleState<String?>> {
  BeacomeHostActive() : super(const SimpleInitial("Active"));

  void update(String? val) => emit(SimpleInitial(val));
}
class ItemTypeActive extends Cubit<SimpleState<String?>> {
  ItemTypeActive() : super(const SimpleInitial("Active"));

  void update(String? val) => emit(SimpleInitial(val));
}
class PopularLocationActive extends Cubit<SimpleState<String?>> {
  PopularLocationActive() : super(const SimpleInitial("Active"));

  void update(String? val) => emit(SimpleInitial(val));
}
class AppUserDigitalSignatureActive extends Cubit<SimpleState<String?>> {
  AppUserDigitalSignatureActive() : super(const SimpleInitial("Active"));

  void update(String? val) => emit(SimpleInitial(val));
}
class AppUserKycActive extends Cubit<SimpleState<String?>> {
  AppUserKycActive () : super(const SimpleInitial(null));

  void update(String? val) => emit(SimpleInitial(val));
}
class AppMostViewedActive extends Cubit<SimpleState<String?>> {
  AppMostViewedActive() : super(const SimpleInitial("Active"));

  void update(String? val) => emit(SimpleInitial(val));
}
class AppMostSearchedActive extends Cubit<SimpleState<String?>> {
  AppMostSearchedActive() : super(const SimpleInitial("Active"));

  void update(String? val) => emit(SimpleInitial(val));
}
class AppFreshRecommedationActive extends Cubit<SimpleState<String?>> {
  AppFreshRecommedationActive() : super(const SimpleInitial("Active"));

  void update(String? val) => emit(SimpleInitial(val));
}
class UserTokenCubit extends Cubit<SimpleState<String?>> {
  UserTokenCubit() : super(const SimpleInitial(""));

  void update(String? val) => emit(SimpleInitial(val));
}

