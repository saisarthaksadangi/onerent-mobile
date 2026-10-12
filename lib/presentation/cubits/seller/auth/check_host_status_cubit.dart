import 'package:unibooker_classify/data/repositories/auth/auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/extensions/workspace.dart';


abstract class CheckHostStatusState extends Equatable{
  @override
  List<Object?> get props => [];
}

class CheckHostStatusInitial extends CheckHostStatusState{}

class CheckHostStatusLoading extends CheckHostStatusState{}

class CheckHostStatusSuccess extends CheckHostStatusState{
  final String code;
  CheckHostStatusSuccess(this.code);
  @override
  List<Object?> get props => [code];
}

class CheckHostStatusFailure extends CheckHostStatusState{
  final String error;
  CheckHostStatusFailure(this.error);
  @override
  List<Object?> get props => [error];
}

class CheckHostStatusCubit extends Cubit<CheckHostStatusState>{
  final AuthRepository authRepository;
  CheckHostStatusCubit(this.authRepository): super(CheckHostStatusInitial());
  Future<void> checkHostStatus(BuildContext context) async {
    try {
      emit(CheckHostStatusLoading());

      final response = await authRepository.checkHostStatus();
      if (response["status"] == 200) {

        emit(CheckHostStatusSuccess(response["data"]["host_status"].toString()));


      }else{

        emit(CheckHostStatusFailure(response['error']));
      }
    } catch (e) {

      navigatorKey.currentState!.pop();
      emit(CheckHostStatusFailure("Failed to check host status."));
    }
  }

  void clear(){
    emit(CheckHostStatusInitial());
  }
}