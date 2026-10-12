import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:unibooker_classify/core/services/data_store.dart';

import '../../../../data/repositories/user/home_repository.dart';
import '../../../../domain/entities/home_items_model.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';

abstract class RelatedItemState extends Equatable {
  @override
  List<Object?> get props => [];
}

class RelatedItemInitial extends RelatedItemState {}

class RelatedItemLoading extends RelatedItemState {}

class RelatedItemSuccess extends RelatedItemState {
  final List<NearbyItem> relatedItems;
  RelatedItemSuccess(this.relatedItems);
  @override
  List<Object?> get props => [relatedItems];
}

class RelatedItemFailure extends RelatedItemState {
  final String error;

  RelatedItemFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class RelatedItemCubit extends Cubit<RelatedItemState> {
  final HomeRepository homeRepository;
  RelatedItemCubit(this.homeRepository) : super(RelatedItemInitial());

  Future<void> getRelatedItem(String itemId) async {
    if (state is RelatedItemSuccess) {
      return;
    }

    try {
      emit(RelatedItemLoading());

      final response = await homeRepository.getRelatedProducts(itemId);
      if (response['status'] == 200) {
        box.put("RelatedItem", response);
        RelatedProductModel relatedProductModel = RelatedProductModel.fromJson(response);
        emit(RelatedItemSuccess(relatedProductModel.data?.products??[]));
      } else {
        emit(RelatedItemFailure(response['error']));
        showErrorToastMessage(response['error']);
      }
    } catch (e) {
      emit(RelatedItemFailure("Something went wrong $e"));
    }
  }

  void clear() {
    emit(RelatedItemInitial());
  }
}
