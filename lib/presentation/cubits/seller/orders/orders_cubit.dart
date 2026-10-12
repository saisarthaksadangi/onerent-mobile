import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../../../core/services/data_store.dart';

import '../../../../data/repositories/seller/order_repositories.dart';
import '../../../../domain/entities/booking_model.dart';
import '../../../../domain/entities/cancellation_reason_model.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';



abstract class MyOrdersState extends Equatable {
  @override
  List<Object?> get props => [];
}

class OrderInitial extends MyOrdersState {}

class OrderLoading extends MyOrdersState {}
class OrderDeliverdLoading extends MyOrdersState {}
class ActionLoading extends MyOrdersState {}
class ReasonLoading extends MyOrdersState {}


class OrderSuccess extends MyOrdersState {
   final BookingModel bookingModel;
   final String type;

   OrderSuccess(this.bookingModel,this.type);
   @override
  // TODO: implement props
  List<Object?> get props => [bookingModel,type];
}


class OrderFailed extends MyOrdersState {
  final String error;

  OrderFailed(this.error);
  @override

  List<Object?> get props => [error];
}


class IsDeliverSuccess extends MyOrdersState {
  final String msg,bookingId;

  IsDeliverSuccess(this.msg,this.bookingId);
  @override

  List<Object?> get props => [msg,bookingId];
}
class IsReturnSuccess extends MyOrdersState {
  final String msg,bookingId;

  IsReturnSuccess(this.msg,this.bookingId);
  @override

  List<Object?> get props => [msg,bookingId];
}

class CancelReasonSuccess extends MyOrdersState {
  final CancellationReasonModel cancellationReasonModel;

  CancelReasonSuccess(this.cancellationReasonModel);
  @override

  List<Object?> get props => [cancellationReasonModel];
}


class GiveReviewSuccess extends MyOrdersState {
  final String msg,ratingValue,bookingId;

  GiveReviewSuccess(this.msg,this.ratingValue,this.bookingId);
  @override

  List<Object?> get props => [msg,ratingValue,bookingId];
}



class MyOrderCubit extends Cubit<MyOrdersState>{

  final OrderRepositories orderRepositories;

  MyOrderCubit(this.orderRepositories):super(OrderInitial());

  Future<void> getOrders({String ? offset,String? type})async{

    try{
      emit(OrderLoading());

      final response=await orderRepositories.getMyItems(offset: "$offset",type: "$type");

      if(response["status"]==200){
        emit(OrderSuccess(BookingModel.fromJson(response),type??""));
      }else{
        emit(OrderFailed(response["error"]));
      }
    }catch(e){
      emit(OrderFailed("Something went wrong: $e"));
     }



  }
  Future<void> acceptOrder({String ? id})async{

    try{
      emit(AcceptOrderLoading());


      final response=await orderRepositories.acceptOrder(id: "$id");

      if(response["status"]==200){
        emit(AcceptSuccess(response["message"],id??""));
      }else{
        emit(OrderFailed(response["error"]));
      }
    }catch(e){
      emit(OrderFailed("Something went wrong: $e"));
    }



  }
  Future<void> updateIsDeliverStatus({String ? bookingId})async{

    try{

      emit(OrderDeliverdLoading());
      final response=await orderRepositories.updateIsDeliverStatus(bookingId: bookingId);

      if(response["status"]==200){

        dynamic status=response["data"]["booking_extension"]["is_item_delivered"];
        emit(IsDeliverSuccess(status.toString(),bookingId??""));
        showToastMessage(response["message"]);

      }else{

        emit(OrderFailed(response["error"]));
      }
    }catch(e){
      emit(OrderFailed("Something went wrong"));
    }



  }


  Future<void> updateIsReturn({String ? bookingId})async{

    try{
      showLoading();
      final response=await orderRepositories.updateItemReturnedStatus(bookingId: bookingId);

      if(response["status"]==200){
        closeLoading();
        dynamic status=response["data"]["booking_extension"]["is_item_returned"];
        emit(IsReturnSuccess(status.toString(),bookingId??""));
        showToastMessage(response["message"]);
      }else{
        closeLoading();
        emit(OrderFailed(response["error"]));
      }
    }catch(e){
      closeLoading();
    }



  }




  Future<void> getCancelReason()async{

    try {
      emit(ReasonLoading());



      final response = await orderRepositories.getCancelReasons();

      if (response["status"] == 200) {

        box.put("cancelReason", response);
        emit(CancelReasonSuccess(CancellationReasonModel.fromJson(response)));
      } else {
        closeLoading();
        emit(OrderFailed(response["error"]));
      }
    } catch (e) {
      closeLoading();
      emit(OrderFailed("Something went wrong: $e"));
    }


  }

  Future<void> cancelOrder({String ? bookingId, String ?cancellationReason}) async{
    try{
      emit(CancelOrderLoading());

      final response = await orderRepositories.cancelOrder(bookingId: bookingId, cancellationReason: cancellationReason);
      if(response['status']==200){

        showToastMessage(response['message']);
        emit(OrderCancelSuccess(bookingId??""));
      }else{

        emit(OrderFailed(response['error']));
        showErrorToastMessage(response['error']);
      }
    }catch(e){

      emit(OrderFailed("Something went wrong $e"));
    }
  }


  Future<void> giveReviews({String? ratingValue,String? msg,String? bookingId})async{

    try{
      emit(ReviewSubmitLoading());

      final response=await orderRepositories.giveReview(ratingValue: "$ratingValue",msg: "$msg",bookingId: "$bookingId");

      if(response["status"]==200){

        emit(GiveReviewSuccess("$msg","$ratingValue",bookingId??""));
        showToastMessage(response["message"]);

      }else{

        emit(OrderFailed(response["error"]));
      }
    }catch(e){
      emit(OrderFailed("Something went wrong"));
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

      // Check if the chat node exists for the current user
      final currentUserChatRef = database.child(userId).child("${bookingId}_$hostId");
      final currentUserChatSnapshot = await currentUserChatRef.once();

      // Check if the chat node exists for the host user
      final hostUserChatRef = database.child(hostId).child("${bookingId}_$userId");
      final hostUserChatSnapshot = await hostUserChatRef.once();

      // Only update if the nodes exist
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


  void clearState() {
    emit(OrderInitial());
  }

}

class AcceptOrderLoading extends MyOrdersState {}
class CancelOrderLoading extends MyOrdersState {}
class ReviewSubmitLoading extends MyOrdersState {}
class OrderCancelSuccess extends MyOrdersState {
  final String bookingId;
  OrderCancelSuccess(this.bookingId);
  @override
  List<Object?> get props => [bookingId];
}


class AcceptSuccess extends MyOrdersState{
  final String status,bookingId;
  AcceptSuccess(this.status,this.bookingId);
  @override
   List<Object?> get props => [status,bookingId];
}



