import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../data/repositories/user/home_repository.dart';
import '../../../../domain/entities/get_currency_details_model.dart';


abstract class CurrencyDetailState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CurrencyDetailInitialState extends CurrencyDetailState {}

class CurrencyDetailLoadingState extends CurrencyDetailState {}

class CurrencyDetailSuccessState extends CurrencyDetailState {
  final CurrencyModel currencyModel;

  CurrencyDetailSuccessState(this.currencyModel,);

  @override
  List<Object?> get props => [currencyModel];
}

class CurrencyDetailFailureState extends CurrencyDetailState {
  final String error;

  CurrencyDetailFailureState(this.error);
  @override
  List<Object?> get props => [error];
}

class CurrencyDetailCubit extends Cubit<CurrencyDetailState> {
  final HomeRepository homeRepository;
  CurrencyDetailCubit(this.homeRepository)
      : super(CurrencyDetailInitialState());

  Future<void> getCurrencyDetails() async {
    try {
      emit(CurrencyDetailLoadingState());
      final response = await homeRepository.getCurrencyDetails();
      emit(CurrencyDetailSuccessState(CurrencyModel.fromJson(response),
      ));
        } catch (e) {
      emit(CurrencyDetailFailureState("Something went wrong $e"));
    }
  }
}
