 import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/data_store.dart';
import '../../../../data/repositories/seller/items_repositories.dart';
import '../../../../domain/entities/add_rules_model.dart';
import '../../../../domain/entities/cancellation_policies_model.dart';
import '../../../../domain/entities/fetch_item_id.dart';
import '../../../../domain/entities/home_items_model.dart';
import '../../../../domain/entities/location_host_model.dart';


abstract class AddItemsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ItemsInitial extends AddItemsState {}

class ItemsLoading extends AddItemsState {}

class AddItemsLoading extends AddItemsState {}

class ItemsFailed extends AddItemsState {
  final String error;

  ItemsFailed(this.error);
  @override
  List<Object?> get props => [error];
}

class ItemsLocationSuccess extends AddItemsState {
  final LocationsHostModel locationsHostModel;

  ItemsLocationSuccess(this.locationsHostModel);
  @override
  // TODO: implement props
  List<Object?> get props => [locationsHostModel];
}

class ItemsRulesSuccess extends AddItemsState {
  final AddRulesModel addRulesModel;

  ItemsRulesSuccess(this.addRulesModel);
  @override
  // TODO: implement props
  List<Object?> get props => [addRulesModel];
}

class CancellationPoliciesSuccess extends AddItemsState {
  final CancellationPoliciesModel cancellationPoliciesModel;

  CancellationPoliciesSuccess(this.cancellationPoliciesModel);
  @override
  // TODO: implement props
  List<Object?> get props => [cancellationPoliciesModel];
}

class HostHomeDataSuccess extends AddItemsState {
  final HomeItemsModel homeItemsModel;

  HostHomeDataSuccess(this.homeItemsModel);
  @override
   List<Object?> get props => [homeItemsModel];
}

class AddItemSuccess extends AddItemsState {
  final FetchItemId fetchItemId;

  AddItemSuccess(this.fetchItemId);
  @override
  List<Object?> get props => [fetchItemId];
}

class AddItemCubit extends Cubit<AddItemsState> {
  final ItemsRepositories itemsRepositories;

  AddItemCubit(this.itemsRepositories) : super(ItemsInitial());

  void clearState() {
    emit(ItemsInitial());
   }

  Future<void> getLocation() async {
    try {
      emit(ItemsLoading());

      final response = await itemsRepositories.getLocation();

      if (response["status"] == 200) {
        emit(ItemsLocationSuccess(LocationsHostModel.fromJson(response)));
        box.put("yourLocation", response);
      } else {
        emit(ItemsFailed(response["error"]));
      }
    } catch (e) {
      emit(ItemsFailed(""));
    }
  }

  Future<void> getRules() async {
    try {
      emit(ItemsLoading());

      final response = await itemsRepositories.getRules();

      if (response["status"] == 200) {
        emit(ItemsRulesSuccess(AddRulesModel.fromJson(response)));
      } else {
        emit(ItemsFailed(response["error"]));
      }
    } catch (e) {
      emit(ItemsFailed(""));
    }
  }

  Future<void> getCancellationPolicy() async {
    try {
      emit(ItemsLoading());

      final response = await itemsRepositories.getCancellationPolicies();

      if (response["status"] == 200) {
        emit(CancellationPoliciesSuccess(
            CancellationPoliciesModel.fromJson(response)));
      } else {
        emit(ItemsFailed(response["error"]));
      }
    } catch (e) {
      emit(ItemsFailed(""));
    }
  }

  Future<void> addItemData(
      {required Map<String, dynamic> itemMap, BuildContext? context}) async {
    try {
      emit(AddItemsLoading());
      // buildShowDialog(context!);

      final response = await itemsRepositories.addItem(itemMap: itemMap);

      if (response["status"] == 200) {


        emit(AddItemSuccess(FetchItemId.fromJson(response)));
      } else {


        emit(ItemsFailed(response["error"]));
      }
    } catch (e) {
      emit(ItemsFailed("Something went wrong"));
    }
  }

  Future<void> updateItem(
      {required Map<String, dynamic> itemMap, BuildContext? context}) async {
    try {
      // buildShowDialog(context!);
      emit(AddItemsLoading());
      final response = await itemsRepositories.updateItem(itemMap: itemMap);

      if (response["status"] == 200) {
        // navigatorKey.currentState!.pop();

        emit(AddItemSuccess(FetchItemId.fromJson(response)));
      } else {
        // navigatorKey.currentState!.pop();

        emit(ItemsFailed(response["error"]));
      }
    } catch (e) {
      emit(ItemsFailed("Something went wrong"));
    }
  }

  Future<void> getVendorHomeData(BuildContext context) async {
    try {
      final response = await itemsRepositories.getHomeData();

      if (response["status"] == 200) {
        emit(HostHomeDataSuccess(HomeItemsModel.fromJson(response)));
      } else {
        emit(ItemsFailed(response["error"]));
      }
    } catch (e) {
      emit(ItemsFailed("Error occurred"));
    }
  }
}

class CancellationPoliciesCubit extends Cubit<List<CancellationPolicies>> {
  CancellationPoliciesCubit() : super([]);

  void updateCancellationPoliciesCubit(List<CancellationPolicies> value) {
    emit(value);
  }
}

class AddRulesCubit extends Cubit<List<AddRules>> {
  AddRulesCubit() : super([]);

  void updateAddRulesCubitC(List<AddRules> value) {
    emit(value);
  }
}

class LocationListCubit extends Cubit<List<LocationsHost>> {
  LocationListCubit() : super([]);

  void updateAddRulesCubitC(List<LocationsHost> value) {
    emit(value);
  }
}

class CategoryIdCubit extends Cubit<dynamic> {
  CategoryIdCubit() : super("");

  void updateCategoryId(dynamic categoryId) {
    emit(categoryId);
  }
}

class HostIdCubit extends Cubit<dynamic> {
  HostIdCubit() : super("");

  void updateHostIdCubit(dynamic categoryId) {
    emit(categoryId);
  }
}

class SubcategoryIdCubit extends Cubit<dynamic> {
  SubcategoryIdCubit() : super("");

  void updateSubcategoryId(dynamic subcategoryId) {
    emit(subcategoryId);
  }
}

class AddItemMap extends Cubit<Map<String, dynamic>> {
  AddItemMap() : super({});

  void insertToMap(String key, dynamic value) {
    final updatedMap = Map<String, dynamic>.from(state);
    updatedMap[key] = value;
    emit(updatedMap);
  }

  dynamic getFromMap(String key) {
    return state[key];
  }

  void clearMap() {
    emit({});
  }
}

class MetaDataMap extends Cubit<Map<String, dynamic>> {
  MetaDataMap() : super({});

  void insertToMap(String key, dynamic value) {
    final updatedMap = Map<String, dynamic>.from(state);
    updatedMap[key] = value;
    emit(updatedMap);
  }

  dynamic getFromMap(String key) {
    return state[key];
  }

  void clearMap() {
    emit({});
  }
}
