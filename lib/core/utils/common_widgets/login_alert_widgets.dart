import 'package:flutter/material.dart';
import '../theme/project_colors.dart';
import '../theme/theme_style.dart';
import '../translate.dart';
import '../../extensions/workspace.dart';
import '../../../presentation/cubits/auth/logout_cubit.dart';
import '../../../presentation/screens/auth/login_screen.dart';
import 'common_helpers.dart';

loginAlert(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        content: SingleChildScrollView(
          child: ListBody(
            children: <Widget>[
              Center(
                child: ClipOval(
                  child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(color: themeColor),
                      child: Image.asset('assets/images/pedli.jpg',
                          fit: BoxFit.fill)),
                ),
              ),
              const SizedBox(
                height: 5,
              ),
              Text(
                'You are not Login yet'.translate(context),
                textAlign: TextAlign.center,
                style: smallHeadigAirBd.copyWith(
                    color: notifires.getwhiteblackColor),
              )
            ],
          ),
        ),
        actions: <Widget>[
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                      child: InkWell(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Container(
                              margin: const EdgeInsets.only(left: 8, right: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                  border: Border.all(),
                                  borderRadius: BorderRadius.circular(10)),
                              child: Center(
                                  child: Text(
                                "Cancel".translate(context),
                                style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold),
                              ))))),
                  Expanded(
                      child: InkWell(
                          onTap: () {
                            Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => LoginScreen(
                                          fromInside: true,
                                        )));
                          },
                          child: Container(
                              margin: const EdgeInsets.only(left: 8, right: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                  border: Border.all(color: themeColor),
                                  color: themeColor,
                                  borderRadius: BorderRadius.circular(10)),
                              child: Center(
                                  child: Text(
                                "Login".translate(context),
                                style: const TextStyle(
                                    color: Colors.white,
                                    // fontFamily: FontStyles.gilroyMedium,
                                    fontWeight: FontWeight.bold),
                              ))))),
                ],
              ),
              const SizedBox(
                height: 8,
              )
            ],
          )
        ],
      );
    },
  );
}

notLoginWidget(BuildContext context) {
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Image.asset("assets/images/forLogin.png"),
      const SizedBox(
        height: 20,
      ),
      Text(
        "You Are not Logged in".translate(context),
        style: heading_02.copyWith(color: notifires.getwhiteblackColor),
      ),
      const SizedBox(
        height: 9,
      ),
      Text(
        "Login to access all functionality".translate(context),
        style: regular_2.copyWith(color: getColorBasedOnActiveModuleId()),
      ),
      const SizedBox(
        height: 48,
      ),
      InkWell(
          onTap: () {
            // Get.to(() => LoginScreen());
            Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => LoginScreen(
                          fromInside: false,
                        )));
          },
          child: Text(
            "Login",
            style: heading_03.copyWith(
                color: getColorBasedOnActiveModuleId(),
                decorationColor: getColorBasedOnActiveModuleId(),
                decoration: TextDecoration.underline),
          )),
    ],
  );
}

showTokenExpirePlease(context) {
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Image.asset("assets/images/forLogin.png"),
      const SizedBox(
        height: 20,
      ),
      Padding(
        padding: const EdgeInsets.only(left: 35, right: 35),
        child: Text(
          textAlign: TextAlign.center,
          "Please log in again to access all functionality.".translate(context),
          style: heading_02.copyWith(color: notifires.getwhiteblackColor),
        ),
      ),
      const SizedBox(
        height: 9,
      ),
      Padding(
        padding: const EdgeInsets.only(left: 35, right: 35, top: 8, bottom: 8),
        child: Text(
          textAlign: TextAlign.center,
          "You are logged in with another device, so the token has expired."
              .translate(context),
          style: regular_2.copyWith(color: getColorBasedOnActiveModuleId()),
        ),
      ),
      const SizedBox(
        height: 9,
      ),
      const SizedBox(
        height: 25,
      ),
      InkWell(
          onTap: () async {
            context.read<LogoutCubit>().logout(context);
            showerrorWhenloginwithOtherDevice = "";
          },
          child: Text(
            "Login".translate(context),
            style: heading_03.copyWith(
                color: getColorBasedOnActiveModuleId(),
                decorationColor: getColorBasedOnActiveModuleId(),
                decoration: TextDecoration.underline),
          )),
    ],
  );
}
