import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../data/repositories/seller/home_repositories.dart';
import '../../../../domain/entities/dashboard_host.dart';
import '../../../../domain/entities/my_items_model.dart';




abstract class DashBoardState extends Equatable{
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class DashBoardInitial extends DashBoardState {}

class DashBoardLoading extends DashBoardState {}

class DashBoardSuccess extends DashBoardState {
 final DashboardStatsResponse dashboardStatsResponse;
  DashBoardSuccess(this.dashboardStatsResponse);
  @override
   List<Object?> get props => [dashboardStatsResponse];
}
class DashBoardMyItemsSuccess extends DashBoardState {
  final MyItemsModel myItemsModel;

  DashBoardMyItemsSuccess(this.myItemsModel);
  @override
   List<Object?> get props => [myItemsModel];
}

class DashBoardFailed extends DashBoardState {
  final String error;

  DashBoardFailed(this.error);
  @override
   List<Object?> get props => [error];
  
}

class DashBoardMyItemsLoading extends DashBoardState {}
class DeleteFailed extends DashBoardState {
  final String error;

  DeleteFailed(this.error);
  @override
  List<Object?> get props => [error];

}

class DeleteMyItemsLoading extends DashBoardState {}

class DeleteMyItemsSuccess extends DashBoardState {
  final String massege;
  final String id;


  DeleteMyItemsSuccess(this.massege,this.id);
  @override
   List<Object?> get props => [massege,id];
}






class DashBoardCubit extends Cubit<DashBoardState>{
  final HomeRepositories homeRepositories;
  MyItemsModel? myItemsModels;

  DashBoardCubit(this.homeRepositories):super(DashBoardInitial());
   
  Future<void> getDashBordData()async{
    try{
      emit(DashBoardLoading());
      final response =await homeRepositories.getDashBoardData();
      if(response["status"]==200){
        emit(DashBoardSuccess(DashboardStatsResponse.fromJson(response)));
      }else{
        emit(DashBoardFailed(response["error"]));
      }
      
      
    }catch(e){
      emit(DashBoardFailed("Something went wrong"));
    }
    
    
  }

  Future<void> getMyItems({String ? offset})async{
    try{
      emit(DashBoardMyItemsLoading());
      if(offset=="-1"){
        return;
      }
      final response=await homeRepositories.getMyItems(offset: '$offset');
      if(response["status"]==200){
        myItemsModels=MyItemsModel.fromJson(response);
        emit(DashBoardMyItemsSuccess(myItemsModels!));
      }else{
        emit(DashBoardFailed(response["error"]));

      }


    }catch(e){
      emit(DashBoardFailed("Something went wrong"));
    }


  }
  Future<void> deleteItem({String? id})async{
    try{
      emit(DeleteMyItemsLoading());


      final response=await homeRepositories.deleteItem(id: '$id');
      if(response["status"]==200){
        emit(DeleteMyItemsSuccess(response["message"],id.toString()));

      }else{
        emit(DeleteFailed(response["error"]));
      }

    }catch(e){
      emit(DeleteFailed("Something went wrong"));
    }


  }


  void clearState() {
    emit(DashBoardInitial()); // Emit the initial state
  }
  
  
 }