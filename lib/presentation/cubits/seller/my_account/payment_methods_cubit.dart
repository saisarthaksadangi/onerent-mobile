
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:unibooker_classify/domain/entities/payment_method_model.dart';
import '../../../../data/repositories/seller/my_account_repositories.dart';
import '../../../../domain/entities/payout_type_model.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';



abstract class PaymentMethodState extends Equatable {
  @override
  List<Object?> get props => [];
}

class PaymentMethodInitial extends PaymentMethodState {}

class PaymentMethodLoading extends PaymentMethodState {}
class PayoutTypeLoading extends PaymentMethodState {}
class AddPaymentMethodLoading extends PaymentMethodState {}
class UpdatedPaymentMethodLoading extends PaymentMethodState {}

class PaymentMethodSuccess extends PaymentMethodState {
  final GetPaymentTypeModel model;

  PaymentMethodSuccess(this.model);

  @override
  List<Object?> get props => [model];
}
class UpdatePaymentMethodSuccess extends PaymentMethodState {
  final GetPaymentTypeModel model;

  UpdatePaymentMethodSuccess(this.model);

  @override
  List<Object?> get props => [model];
}
class PayoutTypeSuccess extends PaymentMethodState {
  final PaymentMethodModel model;

  PayoutTypeSuccess(this.model);

  @override
  List<Object?> get props => [model];
}
class AddPaymentMethodSuccess extends PaymentMethodState {


  AddPaymentMethodSuccess();

  @override
  List<Object?> get props => [];
}

class PaymentMethodFailure extends PaymentMethodState {
  final String error;

  PaymentMethodFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class PaymentMethodCubits extends Cubit<PaymentMethodState> {
  final MyAccountRepositories repository;
  PaymentMethodCubits(this.repository) : super(PaymentMethodInitial());
  Future<void> addPaymentMethod(BuildContext context,{required Map<String,dynamic> map}) async {
    try{
      emit(AddPaymentMethodLoading());

      final response = await repository.addPaymentMethod(postData: map);


      if(response['status']==200){


        if (response["data"] is Map<String, dynamic> &&
            (response["data"]["payout_methods"] == null ||
                response["data"]["payout_methods"] is List)) {

          emit(AddPaymentMethodSuccess());
          showToastMessage("Payment method updated successfully");
        }






      }else {

        emit(PaymentMethodFailure(response['error']));
      }
    }catch(e){

      emit(PaymentMethodFailure("Something went wrong"));
    }
  }
  Future<void> updateStatusPaymentMethod(BuildContext context,{required Map<String,dynamic> map}) async {
    try{
      emit(UpdatedPaymentMethodLoading());

      final response = await repository.addPaymentMethod(postData: map);


      if(response['status']==200){


        if (response["data"] is Map<String, dynamic> &&
            (response["data"]["payout_methods"] == null ||
                response["data"]["payout_methods"] is List)) {

          emit(UpdatePaymentMethodSuccess(GetPaymentTypeModel.fromJson(response)));
          // showToastMessage("Payment method updated successfully");
        }






      }else {

        emit(PaymentMethodFailure(response['error']));
      }
    }catch(e){

      emit(PaymentMethodFailure("Something went wrong"));
    }
  }
  Future<void> getPaymentMethod(BuildContext context) async {
    try{
      emit(PaymentMethodLoading());
      final response = await repository.fetchPaymentMethod();
      if(response['status']==200){
        emit(PaymentMethodSuccess(GetPaymentTypeModel.fromJson(response)));
      }else {
        emit(PaymentMethodFailure(response['error']));
      }
    }catch(e){
      closeLoading();
      emit(PaymentMethodFailure("Something went wrong"));
    }
  }
  Future<void> getPayoutType(BuildContext context) async {
    try{
      emit(PayoutTypeLoading());
      final response = await repository.fetchPaymentType();
      if(response['status']==200){


        getPaymentMethod(context);
        emit(PayoutTypeSuccess(PaymentMethodModel.fromJson(response)));
      }else {
        emit(PaymentMethodFailure(response['error']));
      }
    }catch(e){
      closeLoading();
      emit(PaymentMethodFailure("Something went wrong"));
    }
  }
  void clear(){
    emit(PaymentMethodInitial());
  }
}


