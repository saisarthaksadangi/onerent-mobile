import 'package:bloc/bloc.dart';
import 'package:unibooker_classify/core/services/secure_storage_service.dart';

class AuthCubit extends Cubit<String> {
  AuthCubit() : super("");

  void initializeToken() async {
    final token = await SecureStorageService.instance
        .read(key: SecureStorageKeys.token);
    emit(token ?? "");
  }

  void logout() async {
    await SecureStorageService.instance.delete(key: SecureStorageKeys.token);
    emit(""); // Clear the token state
  }

  void updateToken(String token) async {
    await SecureStorageService.instance
        .write(key: SecureStorageKeys.token, value: token);
    emit(token); // Update the token state
  }
}
