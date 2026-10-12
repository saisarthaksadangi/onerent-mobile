import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:unibooker_classify/data/repositories/user/booking_repository.dart';
import 'package:unibooker_classify/domain/entities/booking_model.dart';





abstract class BookingImageState extends Equatable{
  @override
  List<Object?> get props => [];
}

class BookingImageLoadingState extends BookingImageState{}

class BookingImageInitialState extends BookingImageState{}

class BookingImageSuccessState extends BookingImageState{
  final String bookingId;
  final BookingItemImageModel imageModel;
  BookingImageSuccessState(this.bookingId,this.imageModel);
  @override
  List<Object?> get props => [bookingId,this.imageModel];
}

class BookingImageFailureState extends BookingImageState{
  final String error;
  BookingImageFailureState(this.error);
  @override
  List<Object?> get props => [error];
}

class BookingImageCubit extends Cubit<BookingImageState>{
  final BookingRepository bookingRepositories;
  BookingImageCubit(this.bookingRepositories): super(BookingImageInitialState());

  Future<void> addBookingImage({required Map<String,dynamic> postData})async{
    try{
      emit(BookingImageLoadingState());
      var response = await bookingRepositories.uploadBookingImage(postData: postData);
      if(response['status']==200){
        emit(BookingImageSuccessState(postData["booking_id"],BookingItemImageModel.fromJson(response)));
        
      }else{
        emit(BookingImageFailureState(response['error']));
      }
    }catch(e){
      emit(BookingImageFailureState("Something went wrong $e"));
    }
  }
}



