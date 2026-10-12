import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:unibooker_classify/data/repositories/user/booking_repository.dart';

import '../../../../core/extensions/workspace.dart';


abstract class BookingPaymentState extends Equatable{
  @override
  List<Object?> get props => [];
}

class BookingPaymentInitialState extends BookingPaymentState{}
class BookingPaymentLoadingState extends BookingPaymentState{}

class BookingPaymentSuccessState extends BookingPaymentState{
  final String status;
  BookingPaymentSuccessState(this.status);
  @override
  List<Object?> get props => [status];
}

class BookingPaymentFailureState extends BookingPaymentState{
  final String error;
  BookingPaymentFailureState(this.error);
  @override
  List<Object?> get props => [error];
}

class BookingPaymentSuccessCubit extends Cubit<BookingPaymentState>{
  final BookingRepository repository;

  BookingPaymentSuccessCubit(this.repository): super(BookingPaymentInitialState());
  Future<void> bookingPaymentSuccess({String ? bookingId}) async{
    try{
      emit(BookingPaymentLoadingState());
      final response = await repository.bookingPaymentSuccess(bookingId: bookingId);
      if(response['status']==200){
        emit(BookingPaymentSuccessState(response['data']['bookingpayment']));
        if(response['data']['bookingpayment'] == "Paid"){
          isPaymentSuccess = true;
        }else{
          isPaymentSuccess = false;
        }
      }
    }catch(e){
      emit(BookingPaymentFailureState("Something went wrong $e"));
    }
  }
}