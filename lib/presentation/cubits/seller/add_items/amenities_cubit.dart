import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../data/repositories/seller/items_repositories.dart';
import '../../../../domain/entities/amenities_model.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';


abstract class AmenitiesState extends Equatable{
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class AmenitiesDataInitial extends AmenitiesState{}
class AmenitiesDataLoading extends AmenitiesState{}
 class AmenitiesDataSuccess extends AmenitiesState {
  final AmenitiesModel amenitiesModel;

  AmenitiesDataSuccess(this.amenitiesModel);
  @override
  // TODO: implement props
  List<Object?> get props => [amenitiesModel];
}


class AmenitiesDataFailed extends AmenitiesState{
  final String error;

  AmenitiesDataFailed(this.error);
  @override
  List<Object?> get props => [error];
}


class AmenitiesDataCubit extends Cubit<AmenitiesState>{
  final ItemsRepositories itemsRepositories;
  AmenitiesDataCubit(this.itemsRepositories):super(AmenitiesDataInitial());
  void clearState() {
    emit(AmenitiesDataInitial());
   }
  Future<void> getAmenities({String? categoryId,  }) async {


    try {
    emit(AmenitiesDataLoading()) ;


      final response = await itemsRepositories.getAmenities(categoryId: "$categoryId");
      if (response["status"] == 200) {

        var model=AmenitiesModel.fromJson(response);
         AmenitiesListCubit().updateAmenitiesCubit(model.data?.amenities??[]);
        emit(AmenitiesDataSuccess(AmenitiesModel.fromJson(response)));

      } else {

        emit(AmenitiesDataFailed(response["error"]));
      }
    } catch (e) {

      emit(AmenitiesDataFailed("Something went wrong"));
    }
  }

  Future<void> getAmenitiesForEdit({String? categoryId}) async {


    try {


      final response = await itemsRepositories.getAmenities(categoryId: "$categoryId");
      if (response["status"] == 200) {
        closeLoading();
        var model=AmenitiesModel.fromJson(response);
        AmenitiesListCubit().updateAmenitiesCubit(model.data?.amenities??[]);

      } else {
        closeLoading();
        emit(AmenitiesDataFailed(response["error"]));
      }
    } catch (e) {
      closeLoading();
      emit(AmenitiesDataFailed("Something went wrong"));
    }
  }

}



class AmenitiesListCubit extends Cubit<List<Amenities>> {
  AmenitiesListCubit() : super([]);

  void updateAmenitiesCubit(List<Amenities> value) {
    emit(value);
  }




}