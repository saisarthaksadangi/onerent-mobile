import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:unibooker_classify/core/services/data_store.dart';

import '../../../../data/repositories/user/home_repository.dart';
import '../../../../domain/entities/home_items_model.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';


class HomeCubit extends Cubit<int> {
  HomeCubit() : super(0); // Initial state is 0

  void updateIndex(int index) {
    emit(index);
  }
}

abstract class HomeDataState extends Equatable {
  @override
  List<Object?> get props => [];
}

class HomeDataInitial extends HomeDataState {}

class HomeDataLoading extends HomeDataState {}

class HomeDataSuccess extends HomeDataState {
  final HomeItemsModel homeItemsModel;
  HomeDataSuccess(this.homeItemsModel);
  @override
  List<Object?> get props => [homeItemsModel];
}

class HomeDataFailure extends HomeDataState {
  final String error;

  HomeDataFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class HomeDataCubit extends Cubit<HomeDataState> {
  final HomeRepository homeRepository;
  HomeDataCubit(this.homeRepository) : super(HomeDataInitial());

  Future<void> getHomeData() async {
    if(state is HomeDataSuccess){
      return;
    }

    try {
      emit(HomeDataLoading());

      final response = await homeRepository.getHomeData();
      if (response['status'] == 200) {

        box.put("HomeData", response);
        emit(HomeDataSuccess(HomeItemsModel.fromJson(response)));
      } else {
        emit(HomeDataFailure(response['error']));
        showErrorToastMessage(response['error']);
      }
    } catch (e) {
      emit(HomeDataFailure("Something went wrong $e"));
    }
  }

  void clear(){
    emit(HomeDataInitial());
  }
}



