import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:unibooker_classify/data/repositories/user/wishlist_repository.dart';

import '../../../../core/extensions/workspace.dart';
import '../../../../domain/entities/items_model.dart';


abstract class WishListState extends Equatable {
  @override
  List<Object?> get props => [];
}

class WishListInitialState extends WishListState {}

class WishListLoadingState extends WishListState {}

class WishListSuccessState extends WishListState {
  final ItemModel itemModel;
  WishListSuccessState(this.itemModel);

  @override
  List<Object?> get props => [itemModel];
}

class WishListFailureState extends WishListState {
  final String error;

  WishListFailureState(this.error);

  @override
  List<Object?> get props => [error];
}

class WishlistCubit extends Cubit<WishListState> {
  final WishlistRepository wishlistRepository;
  WishlistCubit(this.wishlistRepository) : super(WishListInitialState());

  fetchWishList() async {
    try {
      emit(WishListLoadingState());
      final response = await wishlistRepository.fetchWishlist();
      if (response['status'] == 200) {
        emit(WishListSuccessState(ItemModel.fromJson(response)));
        return true;
      } else {
        showerrorWhenloginwithOtherDevice= "${response["error"]}";
        emit(WishListFailureState(response['error']));
        return false;
      }
    } catch (e) {
      emit(WishListFailureState("Something went wrong $e"));
    }
  }
}
