import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import 'package:unibooker_classify/core/utils/common_widgets.dart';

import 'package:unibooker_classify/core/utils/translate.dart';

import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';
import '../../cubits/auth/forget_password_cubit.dart';
import '../../widgets/user/custom_text_form_field.dart';
import '../../widgets/user/form_validation.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';
import 'otp_screen.dart';

class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  TextEditingController textEditingForgetPasswordControllerEmail =
      TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void someMethodWhereYouCallForgetPassword() {}

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return Scaffold(
        backgroundColor: notifires.getbgcolor,
        body: BlocListener<ForgetPasswordCubits, ForgetPasswordState>(
          listener: (context, state) {
            if (state is ForgetPasswordLoading) {
              Widgets.showLoader(context);
            } else if (state is ForgetPasswordSuccess) {
              Widgets.hideLoder(context);
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => OtpScreen(
                            otpValue: state.forgotPassModel.data!.resetToken,
                            countryCode: "",
                            number: "",
                            email:
                                textEditingForgetPasswordControllerEmail.text,
                            loginWithSocialMedia: false,
                          )));
            } else if (state is ForgetPasswordFailure) {
              Widgets.hideLoder(context);
            }
          },
          child: Stack(
            children: [
              Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    top: 0,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Align(
                        alignment: Alignment.center,
                        child: SizedBox(
                          width: Dimensions.containerWidth,
                          child: Form(
                              key: _formKey,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: Dimensions.paddingSizeLarge),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    const SizedBox(
                                      height: 120,
                                    ),
                                    SvgPicture.asset(
                                        "assets/images/change_password.svg"),
                                    const SizedBox(height: 30),
                                    Text('Reset Password'.translate(context),
                                        style: poppinsSemiBold(context).copyWith(
                                            fontSize: 24,
                                            color: notifires
                                                .getCharcoalBlackWhiteColor)),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    Text(
                                      "To reset your password, please enter the email address associated with your account. We will then send you a secure link to create a new password."
                                          .translate(context),
                                      style: poppinsMedium(context).copyWith(
                                          fontSize: 14,
                                          color: notifires
                                              .getFooterGrayWhiteColor),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(
                                      height: 50,
                                    ),
                                    TextFieldRefs(
                                      inputAlignment: TextAlign.start,
                                      txt: 'Email'.translate(context),
                                      icons: Icon(
                                        Icons.mail,
                                        color: notifires.getwhiteblackColor
                                            .withValues(alpha: 0.4),
                                      ),
                                      textEditingControllerCommon:
                                          textEditingForgetPasswordControllerEmail,
                                      inputType: TextInputType.emailAddress,
                                      validator: (value) {
                                        return validateEmail(value!, context);
                                      },
                                    ),
                                    const SizedBox(height: 50),
                                    CustomsButtons(
                                        onPressed: () {
                                          if (_formKey.currentState!
                                              .validate()) {
                                            context
                                                .read<ForgetPasswordCubits>()
                                                .forgetPassword(
                                                    textEditingForgetPasswordControllerEmail
                                                        .text);
                                          }
                                        },
                                        text: 'Send Otp'.translate(context),
                                        backgroundColor:
                                            getColorBasedOnActiveModuleId()),
                                    const SizedBox(height: 140),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "Try again".translate(context),
                                          style: poppinsRegular(context)
                                              .copyWith(
                                                  fontSize: 16,
                                                  color: notifires
                                                      .getFooterGrayWhiteColor),
                                        ),
                                        const SizedBox(
                                          width: 8,
                                        ),
                                        InkWell(
                                            onTap: () {
                                              Navigator.pop(context);
                                            },
                                            child: Text(
                                                "Go Back".translate(context),
                                                style: poppinsBold(context)
                                                    .copyWith(
                                                        fontSize: 16,
                                                        color: notifires
                                                            .getCharcoalBlackWhiteColor))),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 70,
                                    )
                                  ],
                                ),
                              )),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ));
  }
}
