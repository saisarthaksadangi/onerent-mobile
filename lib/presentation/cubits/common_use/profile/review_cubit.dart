import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:unibooker_classify/data/repositories/common_use/edit_profile_repository.dart';

import '../../../../domain/entities/item_reviews_model.dart';


abstract class ReviewState extends Equatable{
  @override
  List<Object?> get props => [];
}

class ReviewLoadingState extends ReviewState{}

class ReviewInitialState extends ReviewState{}

class ReviewSuccessState extends ReviewState{
  final ItemReviewsModel itemReviewsModel;
  ReviewSuccessState(this.itemReviewsModel);
  @override
  List<Object?> get props => [itemReviewsModel];
}

class ReviewFailureState extends ReviewState{
  final String error;
  ReviewFailureState(this.error);
  @override
  List<Object?> get props => [error];
}

class ReviewCubit extends Cubit<ReviewState>{
  final EditProfileRepository editProfileRepository;
  ReviewCubit(this.editProfileRepository): super(ReviewInitialState());

  Future<void> getYourReviews({String ? itemId, String ?offset})async{
    try{
      emit(ReviewLoadingState());
      var response = await editProfileRepository.getYourReviews(itemId: itemId, offset: offset);
      if(response['status']==200){
        emit(ReviewSuccessState(ItemReviewsModel.fromJson(response)));
      }else{
        emit(ReviewFailureState(response['error']));
      }
    }catch(e){
      emit(ReviewFailureState("Something went wrong $e"));
    }
  }
  void clear(){
    emit(ReviewInitialState());
  }
}



