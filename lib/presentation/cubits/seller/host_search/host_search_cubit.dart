import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../data/repositories/seller/search_repositories.dart';
import '../../../../domain/entities/my_items_model.dart';



abstract class HostSearchState extends Equatable {
  @override
  List<Object?> get props => [];
}

class SearchInitial extends HostSearchState {}

class SearchLoading extends HostSearchState {}

class SearchSuccess extends HostSearchState {
  final MyItemsModel myItemsModel;

  SearchSuccess(this.myItemsModel);
  @override
  List<Object?> get props => [myItemsModel];
}

class SearchFailed extends HostSearchState {
  final String error;

  SearchFailed(this.error);
  @override
  // TODO: implement props
  List<Object?> get props => [error];
}


class SearchDeleteLoading extends HostSearchState {}

class SearchDeleteSuccess extends HostSearchState {
  final String massege;
  final String id;

  SearchDeleteSuccess(this.massege,this.id);
  @override
  List<Object?> get props => [massege,id];
}




class HostSearchCubit extends Cubit<HostSearchState> {
  final SearchRepositories searchRepositories;

  HostSearchCubit(this.searchRepositories) : super(SearchInitial());
  Future<void> hostSearch({String? offset, String? search}) async {
    try {
      emit(SearchLoading());
      final response=await searchRepositories.hostSearch(offset: "$offset",search: "$search");

      if(response["status"]==200){
        MyItemsModel myItemsModel=MyItemsModel.fromJson(response);
        emit(SearchSuccess(myItemsModel));
      }else{
        emit(SearchFailed(response["error"]));
      }

    } catch (e) {
      emit(SearchFailed("Something went wrong: $e"));
    }
  }
  Future<void> deleteItem({String? id})async{
    try{
      emit(SearchDeleteLoading());

      final response=await searchRepositories.deleteItem(id: '$id');
      if(response["status"]==200){
        emit(SearchDeleteSuccess(response["message"],"$id"));
      }else{
        emit(SearchFailed(response["error"]));

      }


    }catch(e){
      emit(SearchFailed("Something went wrong: $e"));
     }


  }


  void clearState() {
    emit(SearchInitial()); // Emit the initial state
  }
}
