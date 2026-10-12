import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../data/repositories/seller/items_repositories.dart';


abstract class AddImageState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AddImageInitial extends AddImageState {}

class AddImageLoading extends AddImageState {}

class AddImageSuccess extends AddImageState {
  final String msg;

  AddImageSuccess(this.msg);
  @override
  List<Object?> get props => [msg];
}

class AddImageFailed extends AddImageState {
  final String error;

  AddImageFailed(this.error);
  @override
  List<Object?> get props => [error];
}

class AddImageCubit extends Cubit<AddImageState> {
  final ItemsRepositories itemsRepositories;
  AddImageCubit(this.itemsRepositories) : super(AddImageInitial());

  Future<void> addImage(
      {required Map<String, dynamic> itemMap, BuildContext? context}) async {
    try {
      emit(AddImageLoading());

      final response = await itemsRepositories.addUpdateImage(itemMap: itemMap);

      if (response["status"] == 200) {

        emit(AddImageSuccess(response["message"]));
      } else {
        emit(AddImageFailed(response["error"]));
      }
    } catch (e) {
      emit(AddImageFailed("Something went wrong"));

    }
  }
}
