import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../data/repositories/seller/items_repositories.dart';
import '../../../../domain/entities/calendar_model.dart';
import '../../../../domain/entities/my_items_model.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';


abstract class CalendarState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CalendarInitial extends CalendarState {}

class CalendarLoading extends CalendarState {}

class CalendarItemSuccess extends CalendarState {
  final MyItemsModel myItemsModel;

  CalendarItemSuccess(this.myItemsModel);

  @override
  List<Object?> get props => [myItemsModel];
}

class CalendarDateSuccess extends CalendarState {
  final CalendarItemId calendarItemId;

  CalendarDateSuccess(this.calendarItemId);

  @override
  List<Object?> get props => [calendarItemId];
}

class CalendarFailed extends CalendarState {
  final String error;

  CalendarFailed(this.error);

  @override
  List<Object?> get props => [error];
}
class EditDateSuccess extends CalendarState {
  final String msg;

  EditDateSuccess(this.msg);

  @override
  List<Object?> get props => [msg];
}
class CalendarCubit extends Cubit<CalendarState> {
  final ItemsRepositories itemsRepositories;

  CalendarCubit(this.itemsRepositories) : super(CalendarInitial());

  MyItemsModel? myItemsModel;
  CalendarItemId? calendarItemId;

   Future<void> getItem({String? offset,String? itemId}) async {
    try {
      emit(CalendarLoading());

       final itemResponse = await itemsRepositories.getMyItems(offset: "$offset");

      if (itemResponse["status"] == 200) {
        myItemsModel = MyItemsModel.fromJson(itemResponse);
        emit(CalendarItemSuccess(myItemsModel!));
         final id = myItemsModel?.data?.items?.last.id;
        if (itemId.toString() == "null") {
          getDate(itemId: "$id");
        } else {
          
          getDate(itemId: "$itemId");
        }
      } else {
        emit(CalendarFailed(itemResponse["error"] ?? "An unknown error occurred."));
      }
    } catch (e) {
      emit(CalendarFailed("Something went wrong: $e"));
    }
  }

   Future<void> getDate({String? itemId}) async {
    try {
       if (itemId == null || itemId.isEmpty) {
        emit(CalendarFailed("Invalid item ID."));
        return;
      }

      final dateResponse = await itemsRepositories.getCalendarDate(itemId: "$itemId");

      if (dateResponse["status"] == 200) {

        calendarItemId = CalendarItemId.fromJson(dateResponse);
         emit(CalendarDateSuccess(calendarItemId!));
      } else {
        emit(CalendarFailed(dateResponse["error"] ?? "An unknown error occurred."));
      }
    } catch (e) {
      emit(CalendarFailed("Something went wrong: $e"));
    }
  }

  Future<void> getDateForThirdStep({String? itemId}) async {
    try {
      emit(CalendarLoading());
      final dateResponse = await itemsRepositories.getCalendarDate(itemId: "$itemId");

      if (dateResponse["status"] == 200) {

        calendarItemId = CalendarItemId.fromJson(dateResponse);
        emit(CalendarDateSuccess(calendarItemId!));
      } else {
        emit(CalendarFailed(dateResponse["error"] ?? "An unknown error occurred."));
      }
    } catch (e) {
      emit(CalendarFailed("Something went wrong: $e"));
    }
  }
   Future<void> editDate({required Map<String, dynamic> itemMap}) async {
    try {
     showLoading();
      final dateResponse = await itemsRepositories.editDate(map: itemMap);

      if (dateResponse["status"] == 200) {
        closeLoading();

          emit(EditDateSuccess(dateResponse["message"]));
      } else {
        closeLoading();
        emit(CalendarFailed(dateResponse["error"] ?? "An unknown error occurred."));
      }
    } catch (e) {
      closeLoading();
      emit(CalendarFailed("Something went wrong: $e"));
    }
  }


  void clearState(){
     emit(CalendarInitial());
  }
}



class DateMap extends Cubit<Map<String, dynamic>> {
  DateMap() : super({});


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
