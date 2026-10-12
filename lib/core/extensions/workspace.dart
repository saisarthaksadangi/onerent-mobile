import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:location/location.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/localizations_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/home/bottom_bar_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/home/general_cubit.dart';
import '../../app/routes.dart';
import '../../domain/entities/login_model.dart';
import '../../domain/entities/my_items_model.dart';
import '../../domain/entities/wallet_model.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/widgets/user/user_miscellaneous_project_elements.dart';
import '../services/config.dart';
import '../services/data_store.dart';
import '../services/secure_storage_service.dart';
import '../utils/theme/project_colors.dart';
import 'helper/push_notifications.dart';

String token = "";
Future<void> persistAuthToken(String? newToken) async {
  token = newToken ?? "";
  await SecureStorageService.instance
      .write(key: SecureStorageKeys.token, value: token);
}

void cacheUserDataWithoutToken(Map<String, dynamic> response) {
  final sanitized = jsonDecode(jsonEncode(response)) as Map<String, dynamic>;
  final data = sanitized['data'];
  if (data is Map) {
    data.remove('token');
  }
  box.put('UserData', jsonEncode(sanitized));
}

Future<void> _migrateLegacyHiveToken() async {
  final existing =
      await SecureStorageService.instance.read(key: SecureStorageKeys.token);
  if (existing != null && existing.isNotEmpty) {
    return;
  }
  try {
    final legacyBox = await Hive.openBox('loginBox');
    final legacyToken = legacyBox.get('token');
    if (legacyToken is String && legacyToken.isNotEmpty) {
      await SecureStorageService.instance
          .write(key: SecureStorageKeys.token, value: legacyToken);
      await legacyBox.delete('token');
    }
  } catch (_) {
    // Legacy box may not exist; nothing to migrate.
  }
}

dynamic userId = "";
int activeModuleId = 2;
String selectedCountry = "+91";
String defaultCountry = "IN";
dynamic maxPriceRange;
dynamic minPricerange;
dynamic latitudeGlobal = "";
dynamic longitudeGlobal = "";
String? identityBase64;
LoginModel? loginModel;
dynamic selectedCategoryId = "";
dynamic selectedCategoryName = "";
dynamic showerrorWhenloginwithOtherDevice = "";
String socialEmail = "";
String socialFirstName = "";
String socialLastName = "";
var loginWithSocialMedia = false;

String myImage = "";
bool isChatOpen = false;

String? currency = "";

String myName = "";
String? paymentStatus = "";
dynamic oneSignalPlayerId = "";
dynamic oneSignalToken = "";
dynamic oneSignalOptedIn = "";
final database = FirebaseDatabase.instance.ref().child("users");
var isPaymentSuccess = false;
bool isDateChecking = false;

Locale appLocale = const Locale('en');

logout(BuildContext context) async {
  var boxs = await Hive.openBox('appBox');
  await boxs.clear();
  await SecureStorageService.instance.delete(key: SecureStorageKeys.token);
  await SecureStorageService.instance
      .delete(key: SecureStorageKeys.bearerToken);
  try {
    final legacyBox = await Hive.openBox('loginBox');
    await legacyBox.delete('token');
  } catch (_) {}
  context.read<BottomBarCubit>().changeTabIndex(0);
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
        builder: (context) => LoginScreen(
              fromInside: false,
            )),
    (Route<dynamic> route) => false, 
  );
  box.delete('HomeData');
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
}

bool isNumeric = false;
bool isClear = false;
bool isClear2 = false;
String nightCommon = " /day".translate(navigatorKey.currentState!.context);

bool isEndTimeBeforeStartTime(String startTime, String endTime) {
  DateFormat dateFormat = DateFormat('h:mm a');
  DateTime startTimeDateTime = dateFormat.parse(startTime);
  DateTime endTimeDateTime = dateFormat.parse(endTime);
  return endTimeDateTime.isBefore(startTimeDateTime) ||
      endTimeDateTime == startTimeDateTime;
}

String getMonthName(int month, {String locale = 'en'}) {
  const englishMonths = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December"
  ];
  const arabicMonths = [
    "يناير",
    "فبراير",
    "مارس",
    "أبريل",
    "مايو",
    "يونيو",
    "يوليو",
    "أغسطس",
    "سبتمبر",
    "أكتوبر",
    "نوفمبر",
    "ديسمبر"
  ];

  if (locale.startsWith("ar")) {
    return arabicMonths[month - 1];
  }
  return englishMonths[month - 1];
}

String convertToLocaleDigits(String input) {
  final locale = Localizations.localeOf(navigatorKey.currentState!.context)
          .languageCode
          .isNotEmpty
      ? Localizations.localeOf(navigatorKey.currentState!.context).languageCode
      : 'en';
  if (locale.startsWith('ar')) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

    for (int i = 0; i < english.length; i++) {
      input = input.replaceAll(english[i], arabic[i]);
    }
    return input;
  }
  return input;
}

String formatNumber(dynamic number) {
  if (number != null) {
    if (number is int) {
      return "$number.00";
    } else if (number is double || number.toString().contains('.')) {
      return double.parse(number.toString()).toStringAsFixed(2);
    }
  }
  return "0.00";
}

String decimalValueZero = "0";

getUserDataLocallyToHandleTheState(context) async {
  getUserLocation();
  await _migrateLegacyHiveToken();
  if (box.get("UserData") != null) {
    String data = box.get("UserData");

    if (data.isNotEmpty) {
      try {
        var json = jsonDecode(data);
        loginModel = LoginModel.fromJson(json);

        if (loginModel?.data != null) {
          final userData = loginModel!.data!;

          final secureToken = await SecureStorageService.instance
              .read(key: SecureStorageKeys.token);
          if (secureToken != null && secureToken.isNotEmpty) {
            token = secureToken;
          } else {
            await persistAuthToken(userData.token);
          }
          myName = userData.firstName ?? "";
          defaultCountry = userData.defaultCountry ?? "";
          selectedCountry = userData.phoneCountry ?? "";
          userId = userData.id ?? "";

          navigatorKey.currentContext!.read<UserTokenCubit>().update(token);

          if (userData.profileImage?['url'] != null) {
            myImage = userData.profileImage!['url'];
          }
        } else {
          showErrorToastMessage(
              "Invalid user data! Please login again.".translate(context));
        }
      } catch (e) {
        showErrorToastMessage("Error processing user data! Please login again."
            .translate(context));
      }
    } else {
      showErrorToastMessage(
          "No user data found! Please login again.".translate(context));
    }
  }
  getFCMToken();
}

Location location = Location();
getUserLocation() async {
  try {
    await Future.delayed(Duration(seconds: 3));
    bool serviceEnabled;
    PermissionStatus permissionGranted;
    LocationData locationData;
    serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) {
        return;
      }
    }
    permissionGranted = await location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        return;
      }
    }

    locationData = await location.getLocation();
    if (locationData.latitude != null && locationData.longitude != null) {
      latitudeGlobal = locationData.latitude.toString();
      longitudeGlobal = locationData.longitude.toString();
    } else {
      return;
    }
  } catch (e) {
   
  }
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

final List locale = [
  {'name': 'Russia', 'locale': 'ru'},
  {'name': 'English', 'locale': "en"},
  {'name': 'Thailand', 'locale': 'th'},
  {'name': 'Arabic', 'locale': 'ar'}
];

BuildContext? contextMain;

var error = false;
String selectRegional = box.get("regional") ?? "";
String selectRegionalId = box.get("regional_id") ?? "";
WalletModel? walletModelData;
DateTime now = DateTime.now();
String timeZoneOffset = now.timeZoneOffset.toString();
Items? item;
String fullAppLogo = "assets/images/app_logo.png";
String onlyAppIcon = "assets/images/appLogo.png";
String bearerToken = box.get("bearerToken") ?? "";

Future<void> loadBearerTokenFromSecureStorage() async {
  final secureValue = await SecureStorageService.instance
      .read(key: SecureStorageKeys.bearerToken);
  if (secureValue != null && secureValue.isNotEmpty) {
    bearerToken = secureValue;
  } else if (bearerToken.isNotEmpty) {
    await SecureStorageService.instance
        .write(key: SecureStorageKeys.bearerToken, value: bearerToken);
  }
  box.delete("bearerToken");
}

Future<void> persistBearerToken(String? newToken) async {
  bearerToken = newToken ?? "";
  await SecureStorageService.instance
      .write(key: SecureStorageKeys.bearerToken, value: bearerToken);
}

enum ScreenMode { add, edit }

var lanvalue = box.get("lType") ?? "en_US";

enum EditOptions { op1, op2, op3 }

bool checkUpdateStep2 = false;
Map<String, dynamic> bookingMetaList = {};
bool isInboxOpen = false;
Items? initialItems;
dynamic checkItemPiblicationLimit = "";
dynamic digitalSignature = "";
bool bookingAgrinmentVendor = false;
bool bookingAgrinmentVendor2 = false;
bool bookingAgrinmentuser = false;
bool bookingAgrinmentUser2 = false;

void navigateToUrl({
  required String endpoint,
  required Map<String, String> queryParams,
  required Widget Function(String url) pageBuilder,
  bool showToastOnError = true,
}) {
  String dynamicBaseUrl = Config.baseUrl.replaceAll("/api/v1/", "");

  String queryString = queryParams.entries
      .map((entry) =>
          "${Uri.encodeComponent(entry.key)}=${Uri.encodeComponent(entry.value)}")
      .join("&");

  String url = "$dynamicBaseUrl$endpoint?$queryString";

  if (queryParams.values.any((value) => value.isEmpty)) {
    if (showToastOnError) {
      showErrorToastMessage("Please provide all required parameters.");
    }
  } else {
    goTo(pageBuilder(url));
  }
}
