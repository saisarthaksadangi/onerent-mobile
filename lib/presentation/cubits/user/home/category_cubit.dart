import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../data/repositories/user/category_repository.dart';
import '../../../../domain/entities/categories_by_items_model.dart';

abstract class CategoryDataState extends Equatable {
  @override
  List<Object?> get props => [];
}


class CategoryDataInitial extends CategoryDataState {}

class CategoryDataLoading extends CategoryDataState {}

class CategoryDataSuccess extends CategoryDataState {
  final CategoriesByItemsModel categoriesByItemsModel;
  CategoryDataSuccess(this.categoriesByItemsModel);
  @override
  List<Object?> get props => [categoriesByItemsModel];
}


class CategoryDataFailure extends CategoryDataState {
  final String error;

  CategoryDataFailure(this.error);

  @override
  List<Object?> get props => [error];
}


class CategoryCubit extends Cubit<CategoryDataState>{
  final CategoryRepository categoryRepository;
  CategoryCubit(this.categoryRepository) : super(CategoryDataInitial());

  Future<void> getItemsByCategory({String ?categoryId, String ?offset})async{
    try{
      emit(CategoryDataLoading());
      final response = await categoryRepository.getItemsByCategory(categoryId: categoryId, offset: offset);
      if(response['status']==200){
        emit(CategoryDataSuccess(CategoriesByItemsModel.fromJson(response)));
            }else{
        emit(CategoryDataFailure(response['error']));
      }
    }catch(e){
      emit(CategoryDataFailure("Something went wrong $e"));
    }
  }
}