import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../data/repositories/seller/order_repositories.dart';
import '../../../../domain/entities/digital_singnature_model.dart';



abstract class AddSignatureState extends Equatable{
  @override
  List<Object?> get props => [];
}

class SignatureLoadingState extends AddSignatureState{}
class UploadSignatureLoadingState extends AddSignatureState{}

class SignatureInitialState extends AddSignatureState{}

class SignatureSuccessState extends AddSignatureState{
  final SignatureDataResponse signatureDataResponse;
  final String bookingId;
  SignatureSuccessState(this.signatureDataResponse,this.bookingId);
  @override
  List<Object?> get props => [signatureDataResponse,bookingId];
}
class UploadSignatureSuccessState extends AddSignatureState{
  final String bookingId;
  final SignatureDataResponse signatureDataResponse;
  UploadSignatureSuccessState(this.signatureDataResponse,this.bookingId);
  @override
  List<Object?> get props => [signatureDataResponse,bookingId];
}

class SignatureFailureState extends AddSignatureState{
  final String error;
  SignatureFailureState(this.error);
  @override
  List<Object?> get props => [error];
}

class SignatureCubit extends Cubit<AddSignatureState>{
  final OrderRepositories orderRepositories;
  SignatureCubit(this.orderRepositories): super(SignatureInitialState());

  Future<void> getYourSignature({String ? bookingId})async{
    try{
      emit(SignatureLoadingState());
      var response = await orderRepositories.getSignature(bookingId: bookingId,);
      if(response['status']==200){
        emit(SignatureSuccessState(SignatureDataResponse.fromJson(response),bookingId??""));
      }else{
        emit(SignatureFailureState(response['error']??""));
      }
    }catch(e){
      emit(SignatureFailureState("Something went wrong $e"));
    }
  }
  Future<void> uploadSignature({required Map<String ,dynamic> postData})async{
    try{
      emit(UploadSignatureLoadingState());
      var response = await orderRepositories.uploadSignature(postData: postData);
      if(response['status']==200){
        emit(UploadSignatureSuccessState(SignatureDataResponse.fromJson(response),postData["booking_id"]));
      }else{
        emit(SignatureFailureState(response['error']));
      }
    }catch(e){
      emit(SignatureFailureState("Something went wrong $e"));
    }
  }

  void clear(){
    emit(SignatureInitialState());
  }
}



