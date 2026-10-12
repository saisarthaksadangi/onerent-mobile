import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:unibooker_classify/core/services/data_store.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import '../../../core/utils/common_widgets.dart';
import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';
import '../user/bottom_bar/home_main.dart';
import 'login_screen.dart';

class SuccessChangePassword extends StatefulWidget {
  const SuccessChangePassword({super.key});
  @override
  State<SuccessChangePassword> createState() => _SuccessChangePasswordState();
}

class _SuccessChangePasswordState extends State<SuccessChangePassword> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      body: Stack(
        children: [
          mobileView(),
        ],
      ),
    );
  }

  Widget mobileView() {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Center(
                  child:
                      SvgPicture.asset("assets/images/password_success.svg")),
              const SizedBox(
                height: 20,
              ),
              Text("Great! Password Changed".translate(context),
                  style: poppinsSemiBold(context).copyWith(
                      fontSize: 24,
                      color: notifires.getCharcoalBlackWhiteColor)),
              const SizedBox(
                height: 15,
              ),
              Material(
                child: Text(
                  'Don\'t worry! we\'ll let you know if there is any\nproblem with your account'
                      .translate(context),
                  textAlign: TextAlign.center,
                  style: poppinsMedium(context).copyWith(
                      fontSize: 14, color: notifires.getFooterGrayWhiteColor),
                ),
              ),
              const SizedBox(
                height: 50,
              ),
              CustomsButtons(
                text: 'Login'.translate(context),
                onPressed: () async {
                  bool remmeber = box.get("Remember") ?? false;
                  bool firstuser = box.get("Firstuser") ?? false;
                  if (remmeber && firstuser) {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const HomeMain(
                                  initialIndex: 0,
                                )));
                  } else {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (context) => LoginScreen(
                                fromInside: false,
                              )),
                      (Route<dynamic> route) =>
                          false, 
                    );
                  }
                },
                backgroundColor: getColorBasedOnActiveModuleId(),
              ),
              const SizedBox(
                height: 80,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Try again".translate(context),
                    style: poppinsRegular(context).copyWith(
                        fontSize: 16, color: notifires.getFooterGrayWhiteColor),
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Text("Go Back".translate(context),
                          style: poppinsBold(context).copyWith(
                              fontSize: 16,
                              color: notifires.getCharcoalBlackWhiteColor))),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
