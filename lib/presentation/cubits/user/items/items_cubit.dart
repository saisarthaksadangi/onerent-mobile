import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/extensions/workspace.dart';
import '../../../../data/repositories/user/item_repository.dart';
import '../../../../domain/entities/items_model.dart';


abstract class ItemsState extends Equatable{
  @override
  List<Object?> get props => [];
}

class ItemsInitialState extends ItemsState{}

class ItemsLoadingState extends ItemsState{}

class ItemsSuccessState extends ItemsState{
  final ItemModel itemModel;
  ItemsSuccessState(this.itemModel);

  @override
  List<Object?> get props => [itemModel];
}


class UserItemsSuccessState extends ItemsState{
  final ItemModel itemModel;
  UserItemsSuccessState(this.itemModel);

  @override
  List<Object?> get props => [itemModel];
}
class UserProfileItemsSuccessState extends ItemsState{
  final ItemModel itemModel;
  UserProfileItemsSuccessState(this.itemModel);

  @override
  List<Object?> get props => [itemModel];
}





class ItemsFailureState extends ItemsState {
  final String error;

  ItemsFailureState(this.error);

  @override
  List<Object?> get props => [error];
}

class ItemsCubit extends Cubit<ItemsState>{
  final ItemRepository itemRepository;
  ItemsCubit(this.itemRepository) : super(ItemsInitialState());

  Future<void> fetchNearByItems({String ? offset}) async{
    try{
      emit(ItemsLoadingState());
      final response = await itemRepository.fetchNearByItems(offset: offset);
      if(response['status'] == 200){

        emit(ItemsSuccessState(ItemModel.fromJson(response)));
            }else{
        emit(ItemsFailureState(response['error']));
        showerrorWhenloginwithOtherDevice = "${response["error"]}";
      }
    }catch(e){
      emit(ItemsFailureState("something went wrong $e"));
    }
  }


  Future<void> fetchMostViewedItems({String ? offset}) async{
    try{
      emit(ItemsLoadingState());
      final response = await itemRepository.fetchMostViewedItems(offset: offset);
      if(response['status'] == 200){
        emit(ItemsSuccessState(ItemModel.fromJson(response)));
            }else{
        emit(ItemsFailureState(response['error']));
        showerrorWhenloginwithOtherDevice = "${response["error"]}";
      }
    }catch(e){
      emit(ItemsFailureState("something went wrong $e"));
    }
  }


  Future<void> fetchFeaturedItems({String ? offset}) async{
    try{
      emit(ItemsLoadingState());
      final response = await itemRepository.fetchFeaturedItems(offset: offset);
      if(response['status'] == 200){
        emit(ItemsSuccessState(ItemModel.fromJson(response)));
            }else{
        emit(ItemsFailureState(response['error']));
        showerrorWhenloginwithOtherDevice = "${response["error"]}";
      }
    }catch(e){
      emit(ItemsFailureState("something went wrong $e"));
    }
  }


  Future<void> fetchNewArrivalItems({String ? offset}) async{
    try{
      emit(ItemsLoadingState());
      final response = await itemRepository.fetchNewArrivalItems(offset: offset);
      if(response['status'] == 200){
        emit(ItemsSuccessState(ItemModel.fromJson(response)));
            }else{
        emit(ItemsFailureState(response['error']));
        showerrorWhenloginwithOtherDevice = "${response["error"]}";
      }
    }catch(e){
      emit(ItemsFailureState("something went wrong $e"));
    }
  }





  Future<void> getUserItems({String ? userId, String ? offset}) async{
    try{
      emit(ItemsLoadingState());
      final response = await itemRepository.getUserItems(userId: userId, offset: offset);
      if(response['status']==200){
       
        emit(UserItemsSuccessState(ItemModel.fromJson(response)));
            }else{
        emit(ItemsFailureState(response['error']));
      }
    }catch(e){
      emit(ItemsFailureState("Something went wrong $e"));
    }
  }
  Future<void> getUserProfileItems({String ? userId, String ? offset}) async{
    try{
      emit(ItemsLoadingState());
      final response = await itemRepository.getUserItems(userId: userId, offset: offset);
      if(response['status']==200){
       
        emit(UserProfileItemsSuccessState(ItemModel.fromJson(response)));
            }else{
        emit(ItemsFailureState(response['error']));
      }
    }catch(e){
      emit(ItemsFailureState("Something went wrong $e"));
    }
  }

  Future<void> getItemsByLocation({String ?locationId, String? offset}) async{
    try{
      emit(ItemsLoadingState());
      final response = await itemRepository.getItemsByLocation(locationId: locationId, offset: offset);
      if(response['status']==200){
        emit(ItemsSuccessState(ItemModel.fromJson(response)));
            }else{
        emit(ItemsFailureState(response['error']));
      }
    }catch(e){
      emit(ItemsFailureState("Something went wrong $e"));
    }
  }
  void clear(){
    emit(ItemsInitialState());
  }
}

class HitState extends Equatable {
  final bool isHitApi;

  const HitState({required this.isHitApi});

  @override
  List<Object?> get props => [isHitApi];
}



class HitCubit extends Cubit<HitState> {
  HitCubit() : super(HitState(isHitApi: false));

  void setApiHitStatus(bool status) {
    emit(HitState(isHitApi: status));
  }
}