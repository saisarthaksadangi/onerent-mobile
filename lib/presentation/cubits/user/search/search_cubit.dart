import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';

import '../../../../data/repositories/user/search_repository.dart';
import '../../../../domain/entities/items_model.dart';


abstract class SearchState extends Equatable{
  @override
  List<Object?> get props => [];
}

class SearchInitialState extends SearchState{}

class SearchLoadingState extends SearchState{}

class SearchSuccessState extends SearchState{
  // final Map<String, dynamic> userData;
  final ItemModel itemModel;
  SearchSuccessState(this.itemModel);

  @override
  List<Object> get props => [itemModel];
}


class SearchFailureState extends SearchState{
  final String error;
  SearchFailureState(this.error);
  @override
  List<Object> get props => [error];
}


class SearchCubit extends Cubit<SearchState>{
  final SearchRepository searchRepository;

  SearchCubit(this.searchRepository) : super(SearchInitialState());

  Future<void> searchItems({String? title,
    dynamic  offset,
    String? price,
    String? selectedCategoryId,
    String? limit,
    String? checkIn,
    String? checkout,
    String? centralLat,
    String? city,
    String? zipCode,
    String? country,
    String? state,
    String? centralLng,
    String? radius,
    String? controllervalue,
    String? selectredeShortByvalue,
    String? startTime,
    String? endTime,
   List<String>? selectedFeatures,
    BuildContext ?context,}) async{
    try{
      emit(SearchLoadingState());
      final response = await searchRepository.searchItems(
        title: title,
          offset: offset,
          price: price,
      selectedCategoryId: selectedCategoryId,
      limit: limit,
      checkIn: checkIn,
      checkout: checkout,
      centralLat: centralLat,
      centralLng: centralLng,
      city: city,
      zipCode: zipCode,
      country: country,
      state: state,
      radius: radius,
      controllerValue: controllervalue,
      selectredeShortByvalue: selectredeShortByvalue,
          startTime: startTime,
          endTime: endTime,
          selectedFeatures: selectedFeatures,
      context: context);
      if(response['status']==200){
        
        
        emit(SearchSuccessState(ItemModel.fromJson(response)));
            }else{
        
        emit(SearchFailureState(response['error']));
      }
    }catch(e){
      emit(SearchFailureState("Something went wrong: $e"));
    }
  }
  void clear(){
    emit(SearchInitialState());
  }
}

