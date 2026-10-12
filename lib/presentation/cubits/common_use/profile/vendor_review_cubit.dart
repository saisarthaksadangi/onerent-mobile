import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:unibooker_classify/data/repositories/common_use/edit_profile_repository.dart';

import '../../../../domain/entities/get_vendor_items_reviews.dart';

abstract class VendorReviewState extends Equatable {
  @override
  List<Object?> get props => [];
}

class VendorReviewLoadingState extends VendorReviewState {}

class VendorReviewInitialState extends VendorReviewState {}

class VendorReviewSuccessState extends VendorReviewState {
  final GetVendorItemsReviews getVendorItemsReviews;
  VendorReviewSuccessState(this.getVendorItemsReviews);
  @override
  List<Object?> get props => [getVendorItemsReviews];
}

class VendorReviewFailureState extends VendorReviewState {
  final String error;
  VendorReviewFailureState(this.error);
  @override
  List<Object?> get props => [error];
}

class VendorReviewCubit extends Cubit<VendorReviewState> {
  final EditProfileRepository editProfileRepository;
  VendorReviewCubit(this.editProfileRepository)
      : super(VendorReviewInitialState());

  Future<void> getVendorReviews({String? userId, String? offset}) async {
    try {
      emit(VendorReviewLoadingState());
      var response = await editProfileRepository.getVendorReviews(
          userId: userId, offset: offset);
      if (response['status'] == 200) {
        
        emit(
            VendorReviewSuccessState(GetVendorItemsReviews.fromJson(response)));
      } else {
        emit(VendorReviewFailureState(response['error']));
      }
    } catch (e) {
      emit(VendorReviewFailureState("Something went wrong $e"));
    }
  }

  void clear() {
    emit(VendorReviewInitialState());
  }
}
