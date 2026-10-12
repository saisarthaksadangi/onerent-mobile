import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:unibooker_classify/data/repositories/user/booking_repository.dart';
import 'package:unibooker_classify/core/extensions/workspace.dart';

import '../../../../domain/entities/get_item_prices.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';

abstract class GetBookingDataState extends Equatable {
  @override
  List<Object?> get props => [];
}

class GetBookingInitialState extends GetBookingDataState {}

class GetBookingLoadingState extends GetBookingDataState {}
class GetBookingLoadingForCouponState extends GetBookingDataState {}

class GetBookingSuccessState extends GetBookingDataState {
  final GetItemPrices getItemPrices;

  GetBookingSuccessState(this.getItemPrices);
  @override
  List<Object?> get props => [getItemPrices];
}



class GetBookingFailureState extends GetBookingDataState {
  final String error;
  final bool errorMessage;

  GetBookingFailureState(this.error, this.errorMessage);
  @override
  List<Object?> get props => [error, errorMessage];
}

class GetBookingDataCubit extends Cubit<GetBookingDataState> {
  final BookingRepository bookingRepository;

  GetBookingDataCubit(this.bookingRepository) : super(GetBookingInitialState());

  Future<void> getBookingSummery(
      {String? itemId,
      String? startDate,
      String? endDate,
      String? couponCode,
      String? walletAmount,
      String? startTime,
      String? endTime}) async {
    try{
      emit(GetBookingLoadingState());
      error = false;
      final response = await bookingRepository.getDataBookingSummery(
          itemId: itemId,
          startDate: startDate,
          endDate: endDate,
          couponCode: couponCode,
          walletAmount: walletAmount,
          startTime: startTime,
          endTime: endTime);
      if(response['status']==200){

        GetItemPrices getItemPrices = GetItemPrices.fromJson(response);
        emit(GetBookingSuccessState(getItemPrices));
            }
      else{
        error = true;

        emit(GetBookingFailureState(response['error'], true));
        showErrorToastMessage(response['error']);
        
      }
    }catch(e){
      emit(GetBookingFailureState("Something went wrong $e", true));
    }

  }

  Future<void> getBookingSummeryAfterApplyCoupon(
      {String? itemId,
        String? startDate,
        String? endDate,
        String? couponCode,
        String? walletAmount,
        String? startTime,
        String? endTime}) async {
    try{
      emit(GetBookingLoadingForCouponState());
      error = false;
      final response = await bookingRepository.getDataBookingSummery(
          itemId: itemId,
          startDate: startDate,
          endDate: endDate,
          couponCode: couponCode,
          walletAmount: walletAmount,
          startTime: startTime,
          endTime: endTime);
      if(response['status']==200){

        GetItemPrices getItemPrices = GetItemPrices.fromJson(response);
        emit(GetBookingSuccessState(getItemPrices));
      }
      else{
        error = true;

        emit(GetBookingFailureState(response['error'], true));
        showErrorToastMessage(response['error']);
        
      }
    }catch(e){
      emit(GetBookingFailureState("Something went wrong $e", true));
    }

  }
}
