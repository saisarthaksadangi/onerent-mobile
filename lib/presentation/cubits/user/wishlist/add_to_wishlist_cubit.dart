import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
 import 'package:unibooker_classify/data/repositories/user/wishlist_repository.dart';

import '../../../../domain/entities/items_model.dart';
import '../../../../domain/entities/wishlist_model.dart';



abstract class AddToWishlistState extends Equatable{
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class AddToWishlistInitialState extends AddToWishlistState{}

class AddToWishlistLoadingState extends AddToWishlistState{}
class  WishlistLoadingState extends AddToWishlistState{}

class AddToWishlistSuccessState extends AddToWishlistState{
  final WishlistModel wishlistModel;
  AddToWishlistSuccessState(this.wishlistModel);
  @override
  // TODO: implement props
  List<Object?> get props => [wishlistModel];
}

class AddToWishlistFailureState extends AddToWishlistState{
  final String error;
  AddToWishlistFailureState(this.error);
  @override
  // TODO: implement props
  List<Object?> get props => [error];
}

class AddWishListSuccess extends AddToWishlistState{
  final String itemId;

  AddWishListSuccess(this.itemId);
  @override
  List<Object?> get props => [itemId];
}
class RemoveToListSuccess extends AddToWishlistState{
  final String itemId;

  RemoveToListSuccess(this.itemId);
  @override
  List<Object?> get props => [itemId];
}

class WishListSuccess extends AddToWishlistState{
  final ItemModel itemModel;

  WishListSuccess(this.itemModel);
  @override
  List<Object?> get props => [itemModel];
}

class AddToWishlistCubit extends Cubit<AddToWishlistState>{
  final WishlistRepository wishlistRepository;
  AddToWishlistCubit(this.wishlistRepository): super(AddToWishlistInitialState());





  Future<void> addToWishList({required String itemId,})async{
    try{
      emit(AddToWishlistLoadingState());

      final response=await wishlistRepository.addToWishlist(itemId: itemId);

      if(response["status"]==200){
        emit(AddWishListSuccess(itemId));
      }else{
        emit(AddToWishlistFailureState(response["error"]));
      }
    }catch(e){
      emit(AddToWishlistFailureState("Something went wrong"));

    }
  }

  Future<void> removeToWishList({required String itemId,})async{
    try{
      emit(AddToWishlistLoadingState());

      final response=await wishlistRepository.removeToWishlist(itemId: itemId);

      if(response["status"]==200){
        emit(RemoveToListSuccess(itemId));
      }else{
        emit(AddToWishlistFailureState(response["error"]));
      }
    }catch(e){
      emit(AddToWishlistFailureState("Something went wrong"));

    }
  }

  Future<void> getWishlistItems()async{
    try{
      emit(WishlistLoadingState());

      final response=await wishlistRepository.fetchWishlist();

      if(response["status"]==200){
        emit(WishListSuccess(ItemModel.fromJson(response)));
      }else{
        emit(AddToWishlistFailureState(response["error"]));
      }
    }catch(e){
      emit(AddToWishlistFailureState("Something went wrong"));

    }
  }

  void clear(){
    emit(AddToWishlistInitialState());
  }
}




