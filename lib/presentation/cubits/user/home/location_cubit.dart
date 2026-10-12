
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
 import 'package:unibooker_classify/data/repositories/user/item_repository.dart';

import '../../../../domain/entities/locations_model.dart';

abstract class LocationState extends Equatable {
  @override
  List<Object?> get props => [];
}


class LocationInitialState extends LocationState{}


class LocationLoadingState extends LocationState {}

class LocationSuccessState extends LocationState {
  final LocationsModel locationsModel;
  LocationSuccessState(this.locationsModel);
  @override
  List<Object?> get props => [locationsModel];
}

class LocationMatchSuccess extends LocationState {
  final String cityName;
  final String cityId;

  LocationMatchSuccess(this.cityName, this.cityId);

  @override
  List<Object?> get props => [cityName, cityId];
}

class LocationMatchFailed extends LocationState {
  final String cityName;

  LocationMatchFailed(this.cityName);

  @override
  List<Object?> get props => [cityName];
}
class LocationFailureState extends LocationState {
  final String error;

  LocationFailureState(this.error);

  @override
  List<Object?> get props => [error];
}


class LocationCubit extends Cubit<LocationState>{
  final ItemRepository itemRepository;
  LocationCubit(this.itemRepository) : super(LocationInitialState());

  Future<void> getLocations()async{
    if(state is LocationSuccessState){
      return;
    }
    try{
      emit(LocationLoadingState());
      final response = await itemRepository.getLocations();
      if(response['status'] == 200){
        emit(LocationSuccessState(LocationsModel.fromJson(response)));
            }else{
        emit(LocationFailureState(response['error']));
      }

    }catch(e){
      emit(LocationFailureState("Something went wrong $e"));
    }
  }
  Future<void> detectCity(List<Locations> cityList) async {
    emit(LocationLoadingState());

    try {
      // 1. Check permission
      bool hasPermission = await handleLocationPermission();
      if (!hasPermission) {
        emit(LocationFailureState(""));
        return;
      }

      // 2. Get current GPS location
      Position position = await Geolocator.getCurrentPosition(
        // ignore: deprecated_member_use
        desiredAccuracy: LocationAccuracy.high,
      );

      // 3. Get place details from coordinates
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      

      if (placemarks.isNotEmpty) {
        String currentCity = placemarks.first.locality?.toLowerCase() ?? "";
        

        // 4. Match with list and get matched city with ID
        Locations? matchedCity;

        for (final city in cityList) {
          if (city.cityName?.toLowerCase() == currentCity) {
            matchedCity = city;
            break;
          }
        }

        if (matchedCity != null) {
          
          emit(LocationMatchSuccess(matchedCity.cityName!, matchedCity.id!.toString())); // ✅ ID + name
        } else {
          emit(LocationMatchFailed(placemarks.first.locality??"")); // ❌ Not matched
        }
      } else {
        emit(LocationMatchFailed(""));
      }
    } catch (e) {
      
      emit(LocationMatchFailed(""));
    }
  }


  Future<bool> handleLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  void clear(){
    emit(LocationInitialState());
  }
}


