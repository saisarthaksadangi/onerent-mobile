import 'dart:async';
import 'dart:convert';
import 'dart:io';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/extensions/workspace.dart';
import 'package:unibooker_classify/presentation/cubits/auth/logout_cubit.dart';
import 'package:unibooker_classify/presentation/widgets/user/user_miscellaneous_project_elements.dart';
import '../../presentation/screens/Auth/login_screen.dart';
import 'config.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppInfo {
  AppInfo._();

  static String _deviceId = "";
  static String _appVersion = "";
  static String _buildNumber = "";
  static String _platform = "";

  static Future<void> init() async {
    final deviceInfo = DeviceInfoPlugin();
    final packageInfo = await PackageInfo.fromPlatform();

    _appVersion = packageInfo.version;
    _buildNumber = packageInfo.buildNumber;
    _platform = Platform.isAndroid ? "android" : "ios";

    if (Platform.isAndroid) {
      final info = await deviceInfo.androidInfo;
      _deviceId = info.id;
    } else if (Platform.isIOS) {
      final info = await deviceInfo.iosInfo;
      _deviceId = info.identifierForVendor ?? "";
    }
  }

  static String get deviceId => _deviceId;

  static String get appVersion => _appVersion;

  static String get buildNumber => _buildNumber;

  static String get fullVersion => "$_appVersion+$_buildNumber";

  static String get platform => _platform;
}

bool connectionLost = false;
String latitudeGlobal = '';
String longitudeGlobal = '';
bool shouldLogout = false;

Future<dynamic> httpPost(
  path,
  data,
) async {
  try {
    String apiBaseUrl = Config.baseUrl;
    var url = apiBaseUrl + path;
    if (bearerToken.isEmpty) {
      bearerToken = await generateToken() ?? "";
    }
    var headers = {
      'Content-Type': 'application/json',
      "Authorization": "Bearer $bearerToken",
      "x-auth-token": token,
      "X-Device-ID": AppInfo.deviceId,
      "X-Platform": AppInfo.platform,
      "X-App-Version": AppInfo.appVersion,
      "X-API-KEY": "",
    };

    data['module_id'] = "2";
    data['user_type'] = "user";
    data['latitude'] = latitudeGlobal;
    data['longitude'] = longitudeGlobal;

    data['token'] = token;
    var response = await http
        .post(
          Uri.parse(url),
          headers: headers,
          body: jsonEncode(data),
        )
        .timeout(const Duration(seconds: 15));

    var responseData =
        json.decode(const Utf8Codec().decode(response.bodyBytes));

    if (response.statusCode == 498) {
      final newToken = await generateToken();
      if (newToken != null) {
        bearerToken = newToken;

        headers["Authorization"] = "Bearer $newToken";
        response = await http
            .post(
              Uri.parse(url),
              headers: headers,
              body: jsonEncode(data),
            )
            .timeout(const Duration(seconds: 15));

        responseData =
            json.decode(const Utf8Codec().decode(response.bodyBytes));
      } else {
        return {"error": "Token regeneration failed"};
      }
    }

    if (response.statusCode == 419) {
      showErrorToastMessage("Session expired. Please log in again.");
      Future.delayed(const Duration(seconds: 1), () {
        clearData(navigatorKey.currentContext!);
        goToWithClear(LoginScreen(fromInside: false));
      });
    }

    return responseData;
  } on TimeoutException {
    return {"error": "Request timed out. Please try again."};
  } catch (err) {
    return {"error": "Something went wrong"};
  }
}

Future<dynamic> httpPostJSON(
  String path,
  Map<String, dynamic> data,
) async {
  try {
    String apiBaseUrl = Config.baseUrl;
    var url = apiBaseUrl + path;

    // Generate Bearer Token if empty
    if (bearerToken.isEmpty) {
      bearerToken = await generateToken() ?? "";
    }

    var headers = {
      "Content-Type": "application/json",
      "Authorization": "Bearer $bearerToken",
      "x-auth-token": token,
      "X-Device-ID": AppInfo.deviceId,
      "X-Platform": AppInfo.platform,
      "X-App-Version": AppInfo.appVersion,
      "X-API-KEY": "",
      // Agar backend use karta hai to rehne do
    };

    data['token'] = token;
    data['module_id'] = "2";
    data['global_place_id'] = selectRegionalId;
    data['default_currency_code'] = defaultCountry;
    data['selected_currency_code'] = "$currency";
    data['latitude'] = latitudeGlobal;
    data['longitude'] = longitudeGlobal;
    data['time_zone'] = timeZoneOffset;
    var response = await http
        .post(
          Uri.parse(url),
          headers: headers,
          body: jsonEncode(data),
        )
        .timeout(const Duration(seconds: 15));

    var responseData =
        json.decode(const Utf8Codec().decode(response.bodyBytes));

    /// Token Expired (498)
    if (response.statusCode == 498) {
      final newToken = await generateToken();

      if (newToken != null) {
        bearerToken = newToken;

        headers["Authorization"] = "Bearer $newToken";

        response = await http
            .post(
              Uri.parse(url),
              headers: headers,
              body: jsonEncode(data),
            )
            .timeout(const Duration(seconds: 15));

        responseData =
            json.decode(const Utf8Codec().decode(response.bodyBytes));
      } else {
        return {"error": "Token regeneration failed"};
      }
    }

    /// Session Expired (419)
    if (response.statusCode == 419) {
      showErrorToastMessage("Session expired. Please log in again.");
      Future.delayed(const Duration(seconds: 1), () {
        clearData(navigatorKey.currentContext!);
        goToWithClear(LoginScreen(fromInside: false));
      });

      return {
        "error": "Session expired",
      };
    }

    return responseData;
  } on TimeoutException {
    return {
      "success": false,
      "message": "Request timed out. Please try again.",
    };
  } catch (err) {
    return {
      "success": false,
      "message": "Something went wrong",
    };
  }
}

Future<dynamic> httpGet(
  String path,
  Map<String, dynamic> data,
) async {
  dynamic responsegetData;
  try {
    String apiBaseUrl = Config.baseUrl;
    var url = apiBaseUrl + path;

    if (bearerToken.isEmpty) {
      bearerToken = await generateToken() ?? "";
    }
    var headers = {
      'Content-Type': 'application/json',
      'x-auth-token': token,
      'Authorization': "Bearer $bearerToken",
      "X-Device-ID": AppInfo.deviceId,
      "X-Platform": AppInfo.platform,
      "X-App-Version": AppInfo.appVersion,
      "X-API-KEY": "",
    };
    data['module_id'] = "2";
    data['user_type'] = "user";
    data['latitude'] = latitudeGlobal;
    data['longitude'] = longitudeGlobal;

    data['time_zone'] = "";

    String queryString = Uri(
        queryParameters:
            data.map((key, value) => MapEntry(key, value.toString()))).query;
    var fullUrl = "$url?$queryString";

    var response = await http
        .get(Uri.parse(fullUrl), headers: headers)
        .timeout(const Duration(seconds: 15)); // Timeout after 15 seconds

    if (response.statusCode == 200) {
      responsegetData =
          json.decode(const Utf8Codec().decode(response.bodyBytes));
    } else if (response.statusCode == 498) {
      final newToken = await generateToken();
      if (newToken != null) {
        bearerToken = newToken;
        headers['Authorization'] = "Bearer $bearerToken";
        response = await http.get(Uri.parse(fullUrl), headers: headers);
        responsegetData =
            json.decode(const Utf8Codec().decode(response.bodyBytes));
      } else {
        showErrorToastMessage("Token regeneration failed.");
        return {"error": "Token regeneration failed"};
      }
    } else {
      responsegetData =
          json.decode(const Utf8Codec().decode(response.bodyBytes));

      if (response.statusCode == 419) {
        showErrorToastMessage("Session expired. Please log in again.");
        Future.delayed(const Duration(seconds: 1), () {
          clearData(navigatorKey.currentContext!);
          goToWithClear(LoginScreen(fromInside: false));
        });
      }
    }
  } on TimeoutException {
    responsegetData = {'error': "Request timed out. Please try again."};
  }
  return responsegetData;
}

Future<String?>? _tokenFuture;
Future<String?> generateToken() async {
  if (_tokenFuture != null) {
    return _tokenFuture;
  }

  final completer = Completer<String?>();
  _tokenFuture = completer.future;

  try {
    const String url = '${Config.baseUrlForBearer}${Config.generateToken}';
    const Map<String, String> headers = {
      "Content-Type": "application/json",
    };

    Map<String, dynamic> body = {"publishable_Key": Config.publishableKey, "user_token": ""};

    final response = await http.post(
      Uri.parse(url),
      headers: headers,
      body: jsonEncode(body),
    );

    final data = json.decode(response.body);
    if (response.statusCode == 200) {
      final token = data['data']["token"].toString();
      await persistBearerToken(token);
      completer.complete(token);
    } else if (response.statusCode == 419) {
      showErrorToastMessage("Session expired. Please log in again.");
      Future.delayed(const Duration(seconds: 1), () {
        clearData(navigatorKey.currentContext!);
        goToWithClear(LoginScreen(fromInside: false));
      });
    } else {
      completer.complete(null);
    }
  } catch (e) {
    completer.complete(null);
  } finally {
    _tokenFuture = null;
  }

  return await completer.future;
}
