import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:unibooker_classify/data/repositories/common_use/static_pages_repository.dart';

import '../../../../domain/entities/static_model.dart';


abstract class StaticPagesState extends Equatable{
  @override
  List<Object?> get props => [];
}

class StaticPageInitialState extends StaticPagesState{}

class StaticPageLoadingState extends StaticPagesState{}

class StaticPageSuccessState extends StaticPagesState{
  final StaticModel staticModel;
  StaticPageSuccessState(this.staticModel);
  @override
  List<Object?> get props => [staticModel];
}

class StaticPageFailureState extends StaticPagesState{
  final String error;

  StaticPageFailureState(this.error);

  @override
  List<Object?> get props => [error];
}

class StaticPagesCubit extends Cubit<StaticPagesState>{
  final StaticPagesRepository staticPagesRepository;
  StaticPagesCubit(this.staticPagesRepository): super(StaticPageInitialState());

  Future<void> getStaticPages({String ?data, BuildContext ?context}) async{
    try{
      emit(StaticPageLoadingState());
      var response = await staticPagesRepository.getStaticPages(data: data,);
      emit(StaticPageSuccessState(StaticModel.fromJson(response)));

    }catch(e){
      emit(StaticPageFailureState("Something went wrong $e"));
    }
  }
}


