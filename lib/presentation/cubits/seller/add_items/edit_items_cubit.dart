
import 'package:flutter_bloc/flutter_bloc.dart';

class ItemDataMap extends Cubit<Map<String, dynamic>> {
  ItemDataMap() : super({});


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




class EditItemMap extends Cubit<Map<String, dynamic>> {
  EditItemMap() : super({});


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
class EditMetaDataMap extends Cubit<Map<String, dynamic>> {
  EditMetaDataMap() : super({});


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

///=> for updated check steps
class UpdateCheckState {
  final bool checkUpdateStep1;
  final bool checkUpdateStep2;

  UpdateCheckState({
    required this.checkUpdateStep1,
    required this.checkUpdateStep2,
  });

  // copyWith banate hain taaki easily update kar saken
  UpdateCheckState copyWith({
    bool? checkUpdateStep1,
    bool? checkUpdateStep2,
  }) {
    return UpdateCheckState(
      checkUpdateStep1: checkUpdateStep1 ?? this.checkUpdateStep1,
      checkUpdateStep2: checkUpdateStep2 ?? this.checkUpdateStep2,
    );
  }
}
class UpdateCheckCubit extends Cubit<UpdateCheckState> {
  UpdateCheckCubit()
      : super(UpdateCheckState(
    checkUpdateStep1: false,
    checkUpdateStep2: false,
  ));

  void updateStep1(bool value) {
    emit(state.copyWith(checkUpdateStep1: value));
  }

  void updateStep2(bool value) {
    emit(state.copyWith(checkUpdateStep2: value));
  }
}