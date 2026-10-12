
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import 'package:unibooker_classify/data/repositories/user/booking_repository.dart';
import 'package:unibooker_classify/core/extensions/workspace.dart';




abstract class BookItemState extends Equatable {
  @override
  List<Object?> get props => [];
}

class BookItemInitialState extends BookItemState {}

class BookItemLoadingState extends BookItemState {}

class BookItemSuccessState extends BookItemState {
  final String url;
  final String bookingId;

  BookItemSuccessState(this.url, this.bookingId);
  @override
  List<Object?> get props => [url, bookingId];
}
class BookItemFailureState extends BookItemState {
  final String error;
  BookItemFailureState(this.error);
  @override
  List<Object?> get props => [error];
}

class BookItemCubit extends Cubit<BookItemState> {
  final BookingRepository bookingRepository;
  BookItemCubit(this.bookingRepository) : super(BookItemInitialState());
  Future<void> bookMethod({
    String? itemId,
    String? checkIn,
    String? checkOut,
    String? totalDayNight,
    String? perNight,
    String? bookFor,
    String? basePrice,
    String? serviceCharge,
    String? serviceMoney,
    String? ivaText,
    String? total,
    String? currencyCode,
    String? paymentMethod,
    String? wallAmount,
    String? hostId,
    String? totalGuest,
    String? couponCode,
    String? discountPrice,
    String? couponDiscount,
    String? discountType,
    String? cleaningCharges,
    String? selectedStartTime,
    String? selectedEndTime,
    BuildContext? context,
    // dynamic ?meta
  }) async {
    try {
      emit(BookItemLoadingState());
      final response = await bookingRepository.bookMethod(
          itemId: itemId,
          checkIn: checkIn,
          checkOut: checkOut,
          totalDayNight: totalDayNight,
          perNight: perNight,
          bookFor: bookFor,
          basePrice: basePrice,
          serviceCharge: serviceCharge,
          serviceMoney: serviceMoney,
          ivaText: ivaText,
          total: total,
          currencyCode: currencyCode,
          paymentMethod: paymentMethod,
          wallAmount: wallAmount,
          hostId: hostId,
          totalGuest: totalGuest,
          couponCode: couponCode,
          discountPrice: discountPrice,
          couponDiscount: couponDiscount,
          discountType: discountType,
          cleaningCharges: cleaningCharges,
          selectedStartTime: selectedStartTime,
          selectedEndTime: selectedEndTime,
          context: context);
      error = false;
      if (response['status'] == 200) {
        var paymentUrl = response['data']['payment_url'];
        var bookingId = response['data']['booking_id'];
        emit(BookItemSuccessState(paymentUrl, bookingId.toString()));


      } else {
        error = true;
        emit(BookItemFailureState(response['error']));



      }
    } catch (e) {
      emit(BookItemFailureState("Something went wrong $e"));
    }
  }
}
