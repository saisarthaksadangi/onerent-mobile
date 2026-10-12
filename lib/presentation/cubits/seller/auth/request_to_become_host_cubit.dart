import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../data/repositories/auth/auth_repository.dart';

abstract class RequestHostState extends Equatable {
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class RequestHostInitial extends RequestHostState {}

class RequestHostLoading extends RequestHostState {}

class RequestHostSuccess extends RequestHostState {
  final String massege;
  RequestHostSuccess(this.massege);
  @override
  List<Object?> get props => [massege];
}

class RequestHostFailed extends RequestHostState {
  final String error;
  RequestHostFailed(this.error);
  @override
  List<Object?> get props => [error];
}

class RequestToBecomeHostCubit extends Cubit<RequestHostState> {
  final AuthRepository authRepository;
  RequestToBecomeHostCubit(this.authRepository) : super(RequestHostInitial());

  Future<void> requestToHost({
    String? fName,
    String? lName,
    String? companyName,
    String? commercialName,
    String? email,
    String? phone,
    String? countryCode,
    String? residencyType,
    String? identityType,
    String? identityImage,
    String? fullAddress,
  }) async {
    try {
      emit(RequestHostLoading());
      final response = await authRepository.requestToHost(
        fName: fName,
        lName: lName,
        companyName: companyName,
        commercialName: commercialName,
        email: email,
        phone: phone,
        countryCode: countryCode,
        residencyType: residencyType,
        identityType: identityType,
        identityImage: identityImage,
        fullAddress: fullAddress,
      );

      if(response["status"]==200){
        emit(RequestHostSuccess(response["message"]));
      }else{
        emit(RequestHostFailed(response["error"]));
      }

    } catch (e) {
      emit(RequestHostFailed("Something went wrong"));
    }
  }
}
