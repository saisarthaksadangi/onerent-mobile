import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/services/secure_storage_service.dart';
import 'package:unibooker_classify/presentation/cubits/auth/login_cubits.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/localizations_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/home/bottom_bar_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/home/general_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/home/home_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/seller/home/dash_board_cubit.dart';
import 'package:unibooker_classify/presentation/screens/auth/login_screen.dart';
import '../../../core/extensions/workspace.dart';
import '../../../core/utils/theme/project_colors.dart';

abstract class LogoutState extends Equatable {
  @override
  List<Object?> get props => [];
}

class LogoutInitial extends LogoutState {}

class LogoutLoading extends LogoutState {}

class LogoutSuccess extends LogoutState {}

class LogoutFailure extends LogoutState {
  final String error;
  LogoutFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class LogoutCubit extends Cubit<LogoutState> {
  LogoutCubit() : super(LogoutInitial());

  Future<void> logout(BuildContext context) async {
    try {
      emit(LogoutLoading());
      final box = await Hive.openBox('appBox');
      await box.clear();
      await SecureStorageService.instance.delete(key: SecureStorageKeys.token);
      await SecureStorageService.instance
          .delete(key: SecureStorageKeys.bearerToken);
      try {
        final legacyBox = await Hive.openBox('loginBox');
        await legacyBox.delete('token');
      } catch (_) {}
      box.delete('HomeData');
      context.read<UserTokenCubit>().update("");
      appLocale = const Locale('en');
      context.read<LanguageCubit>().loadCurrentLanguage();
      bool defaultDarkMode = false;
      box.put("getDarkValue", defaultDarkMode);
      notifires.setIsDark = defaultDarkMode;
      token = "";
      await FirebaseAuth.instance.signOut();
      activeModuleId = 2;
      selectedCountry = "+91";
      defaultCountry = "IN";
      currency = "";
      myName = "";
      myImage = "";
      box.delete("documentData");
      token = "";
      loginModel = null;
      latitudeGlobal = "";
      longitudeGlobal = "";
      appLocale = const Locale('en');
      clearData(context);
      defaultDarkMode = false;
      box.put("getDarkValue", defaultDarkMode);
      notifires.setIsDark = defaultDarkMode;
      emit(LogoutSuccess());
    } catch (e) {
      emit(LogoutFailure(e.toString()));
    }
  }
}

Future<void> clearData(BuildContext context) async {
  context.read<AuthLoginCubit>().resetState();
  context.read<HomeDataCubit>().clear();
  context.read<DashBoardCubit>().clearState();
  context.read<BottomBarCubit>().changeTabIndex(0);
  context.read<IsHostModeCubit>().updateHostMode(false);
  goToWithClear(LoginScreen(
    fromInside: false,
  ));
}
