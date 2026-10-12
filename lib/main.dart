import 'package:unibooker_classify/core/services/http_service.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:connection_notifier/connection_notifier.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/core/extensions/hive_keys.dart';
import 'package:unibooker_classify/core/extensions/workspace.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/localizations_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/home/general_cubit.dart';
import 'package:unibooker_classify/presentation/screens/common_use/splash/initial_screen.dart';
import 'app/app_localizations.dart';
import 'app/register_cubits.dart';
import 'app/routes.dart';
import 'core/extensions/helper/push_notifications.dart';
import 'core/utils/theme/project_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppInfo.init();
  await Hive.initFlutter();
  await Hive.openBox('appBox');
  await Firebase.initializeApp();
  await Hive.openBox(HiveKeys.userLoginBox);
  await loadBearerTokenFromSecureStorage();
  await initializeNotifications();
  await ConnectionNotifierTools.initialize();
  await setupOneSignal();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  FlutterError.onError = (FlutterErrorDetails details) {};

  runApp(
    MultiBlocProvider(
      providers: [
        ...RegisterCubits().providers,
        ChangeNotifierProvider(
          create: (_) => ColorNotifires(),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          context.read<GeneralCubit>().fetchGeneralSetting(false);
          context.read<LanguageCubit>().loadCurrentLanguage();
          return BlocBuilder<LanguageCubit, LanguageState>(
              builder: (context, state) {
            if (state is LanguageLoader) {
              appLocale = Locale(state.language ?? "en");
            }
            return MaterialApp(
              theme: ThemeData(
                fontFamily: 'Gilroy Regular',
              ),
              builder: BotToastInit(),
              navigatorKey: navigatorKey,
              debugShowCheckedModeBanner: false,
              onGenerateRoute: Routes.onGenerateRouted,
              supportedLocales: const [
                Locale('en', 'US'),
                Locale('ar', 'AR'),
                Locale('fr', 'FR'),
                Locale('th', 'TH'),
                Locale('ru', 'RU')
              ],
              locale: appLocale,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              initialRoute: Routes.initial,
              home: const InitialScreen(),
            );
          });
        },
      ),
    ),
  );
}
