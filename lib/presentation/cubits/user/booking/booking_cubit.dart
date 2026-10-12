import 'package:equatable/equatable.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/data/repositories/user/booking_repository.dart';
import '../../../../domain/entities/booking_model.dart';
import '../../../../domain/entities/cancellation_reason_model.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';

abstract class BookingState extends Equatable {
  @override
  List<Object?> get props => [];
}

class BookingInitialState extends BookingState {}

class BookingLoadingState extends BookingState {}

class BookingSuccessState extends BookingState {
  final BookingModel bookingModel;
  final String type;
  BookingSuccessState(this.bookingModel, this.type);

  @override
  List<Object?> get props => [bookingModel, type];
}

class CancellationSuccess extends BookingState {
  final CancellationReasonModel cancellationReasonModel;
  CancellationSuccess(this.cancellationReasonModel);

  @override
  List<Object?> get props => [cancellationReasonModel];
}

class IsReceivedLoadingState extends BookingState {}

class IsReturnLoadingState extends BookingState {}

class IsReceivedSuccess extends BookingState {
  final String msg, bookingId;

  IsReceivedSuccess(this.msg, this.bookingId);
  @override
  List<Object?> get props => [msg, bookingId];
}

class IsReturnSuccess extends BookingState {
  final String msg, bookingId;

  IsReturnSuccess(this.msg, this.bookingId);
  @override
  List<Object?> get props => [msg, bookingId];
}

class CancelBookingSuccess extends BookingState {
  final String? bookingId;
  CancelBookingSuccess({this.bookingId});
  @override
  List<Object?> get props => [bookingId];
}

class CancelReasonLoading extends BookingState {}

class CancelBookingLoading extends BookingState {}

class GiveReviewLoading extends BookingState {}

class GiveReviewSuccess extends BookingState {
  final String msg, ratingValue, bookingId;

  GiveReviewSuccess(this.msg, this.ratingValue, this.bookingId);
  @override
  List<Object?> get props => [msg, ratingValue, bookingId];
}

class BookingFailureState extends BookingState {
  final String error;

  BookingFailureState(this.error);
  @override
  List<Object?> get props => [error];
}

class IsReceivedFailureState extends BookingState {
  final String error;

  IsReceivedFailureState(this.error);
  @override
  List<Object?> get props => [error];
}

class BookingCubit extends Cubit<BookingState> {
  final BookingRepository bookingRepository;

  BookingCubit(this.bookingRepository) : super(BookingInitialState());
  Future<void> getBookingRecord({String? offset, String? bookingType}) async {
    try {
      emit(BookingLoadingState());
      final response = await bookingRepository.getBookingRecord(
          offset: offset, bookingType: bookingType);

      if (response['status'] == 200) {
        emit(BookingSuccessState(
            BookingModel.fromJson(response), bookingType ?? ""));
      } else {
        emit(BookingFailureState(response['error']));
      }
    } catch (e) {
      emit(BookingFailureState("Something went wrong $e"));
    }
  }

  Future<void> getCancellationReasons() async {
    try {
      emit(CancelReasonLoading());
      final response = await bookingRepository.getCancellationReasons();
      if (response['status'] == 200) {
        emit(CancellationSuccess(CancellationReasonModel.fromJson(response)));
      } else {
        emit(BookingFailureState(response['error']));
      }
    } catch (e) {
      emit(BookingFailureState("Something went wrong $e"));
    }
  }

  Future<void> cancelBooking(
      {String? bookingId, String? cancellationReason}) async {
    try {
      emit(CancelBookingLoading());
      final response = await bookingRepository.cancelBooking(
          bookingId: bookingId, cancellationReason: cancellationReason);
      if (response['status'] == 200) {
        emit(CancelBookingSuccess(bookingId: bookingId));
        showToastMessage(response['message']);
      } else {
        emit(BookingFailureState(response['error']));
        showErrorToastMessage(response['error']);
      }
    } catch (e) {
      emit(BookingFailureState("Something went wrong $e"));
    }
  }

  Future<void> updateItemReceivedStatus(
      {String? bookingId, required String otp}) async {
    var isItemReceived;

    try {
      emit(IsReceivedLoadingState());

      final response = await bookingRepository.updateItemReceivedStatus(
          bookingId: bookingId, otp: otp);
      if (response['status'] == 200) {
        isItemReceived =
            response["data"]["booking_extension"]["is_item_received"];
        emit(IsReceivedSuccess(isItemReceived.toString(), bookingId ?? ""));
        showToastMessage(response["message"]);
      } else {
        emit(IsReceivedFailureState(response['error']));
        showErrorToastMessage(response['error']);
      }
    } catch (e) {
      emit(IsReceivedFailureState("Something went wrong $e"));
    }
  }

  Future<void> updateItemReturnStatusByUser(
      {String? bookingId, required String otp}) async {
    var isItemReceived;
    try {
      emit(IsReceivedLoadingState());
      final response = await bookingRepository.updateItemReturnStatusByUser(
          bookingId: bookingId, otp: otp);
      if (response['status'] == 200) {
        isItemReceived =
            response["data"]["booking_extension"]["is_item_received"];
        emit(IsReturnSuccess(isItemReceived.toString(), bookingId ?? ""));
        showToastMessage(response["message"]);
      } else {
        emit(IsReceivedFailureState(response['error']));
        showErrorToastMessage(response['error']);
      }
    } catch (e) {
      emit(IsReceivedFailureState("Something went wrong $e"));
    }
  }

  Future<void> giveReviews(
      {String? ratingValue, String? msg, String? bookingId}) async {
    try {
      emit(GiveReviewLoading());
      final response = await bookingRepository.giveReview(
          ratingValue: "$ratingValue", msg: "$msg", bookingId: "$bookingId");
      if (response["status"] == 200) {
        emit(GiveReviewSuccess("$msg", "$ratingValue", bookingId ?? ""));
        showToastMessage(response["message"]);
      } else {
        emit(BookingFailureState(response['error']));
      }
    } catch (e) {
      emit(BookingFailureState("Something went wrong $e"));
    }
  }

  Future<void> updateBookingStatusIfExists({
    required String bookingId,
    required String hostId,
    required String userId,
    required String newStatus,
  }) async {
    try {
      final database = FirebaseDatabase.instance.ref().child("chatList");
      final currentUserChatRef =
          database.child(userId).child("${bookingId}_$hostId");
      final currentUserChatSnapshot = await currentUserChatRef.once();

      final hostUserChatRef =
          database.child(hostId).child("${bookingId}_$userId");
      final hostUserChatSnapshot = await hostUserChatRef.once();

      if (currentUserChatSnapshot.snapshot.exists) {
        await currentUserChatRef.update({'bookingStatus': newStatus});
        
      } else {
        
      }

      if (hostUserChatSnapshot.snapshot.exists) {
        await hostUserChatRef.update({'bookingStatus': newStatus});
        
      } else {
        
      }
    } catch (e) {
      
    }
  }

  void clear() {
    emit(BookingInitialState());
  }
}
