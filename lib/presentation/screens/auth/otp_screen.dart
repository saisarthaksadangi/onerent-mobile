import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/extensions/workspace.dart';
import 'package:unibooker_classify/core/services/data_store.dart';

import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/profile/profile_cubit.dart';
import 'package:unibooker_classify/presentation/screens/auth/reset_password_screen.dart';

import '../../../core/utils/common_widgets.dart';
import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';
import '../../cubits/auth/otp_cubits.dart';
import '../../cubits/auth/resend_otp_cubits.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';
import '../user/bottom_bar/home_main.dart';

// ignore: must_be_immutable
class OtpScreen extends StatefulWidget {
  final String? number;
  final String? countryCode;
  String? otpValue;
  final String? email;
  final Map? changeMobiles;
  final bool? changeMobile;
  final bool? changeEmail;
  final String? defaultCountry;
  bool? loginWithSocialMedia;
  bool fromInside;

  OtpScreen({
    super.key,
    this.number,
    this.countryCode,
    this.otpValue,
    this.email,
    this.changeMobile,
    this.changeEmail,
    this.changeMobiles,
    this.defaultCountry,
    this.loginWithSocialMedia,
    this.fromInside = false,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    Future.delayed(
      const Duration(seconds: 1),
      () {
        textEditingOtpController.text = widget.otpValue!;
      },
    );
    startResendTimer();
  }

  int _remainingTime = 15;
  bool _isResendEnabled = true;
  late Timer _timer;

  void startResendTimer() {
    setState(() {
      _isResendEnabled = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingTime > 0) {
          _remainingTime--;
        } else {
          _timer.cancel();
          _isResendEnabled = true;
          _remainingTime = 0;
        }
      });
    });
  }

  TextEditingController textEditingOtpController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: SizedBox(
        width: Dimensions.containerWidth,
        child: Scaffold(
            backgroundColor: notifires.getbgcolor,
            body: MultiBlocListener(
              listeners: [
                BlocListener<OtpCubits, OtpVerifyState>(
                    listener: (context, state) {
                  if (state is OtpLoading) {
                    Widgets.showLoader(context);
                  } else if (state is OtpSuccess) {
                    Widgets.hideLoder(context);

                    if ((widget.email == null || widget.email!.isEmpty) &&
                        widget.changeMobile == false) {
                      box.put('Remember', true);
                      box.put('Firstuser', true);

                      if (widget.fromInside == true) {
                        getUserDataLocallyToHandleTheState(context);
                        goBack();
                        return;
                      }
                      goToWithClear(HomeMain(
                        initialIndex: 0,
                      ));
                    } else if (widget.changeEmail == true &&
                        widget.email!.isNotEmpty) {
                      goBack();
                    } else if (widget.changeMobile == true &&
                        (widget.email ?? '').isEmpty &&
                        widget.changeMobiles != null &&
                        widget.loginWithSocialMedia == false) {
                      context.read<SetCountryCubit>().setCountry(
                          dialCode: widget.countryCode ?? "",
                          countryCode: widget.defaultCountry ?? "");

                      goBack();
                    } else if (widget.changeMobile == true &&
                        (widget.email ?? '').isEmpty &&
                        widget.changeMobiles != null &&
                        widget.loginWithSocialMedia == true) {
                      goToWithClear(HomeMain(
                        initialIndex: 0,
                      ));
                    } else {
                      goTo(ResetPasswordScreen(
                        email: widget.email,
                        resetToken: widget.otpValue,
                      ));
                    }
                  } else if (state is OtpFailure) {
                    Widgets.hideLoder(context);
                  }
                }),
                BlocListener<ResendOtpCubits, ResendOtpState>(
                    listener: (context, state) {
                  if (state is ResetOtpLoading) {
                    showLoading();
                  } else if (state is ResendOtpSuccess) {
                    closeLoading();
                    textEditingOtpController.text = state.otpData;
                    widget.otpValue = state.otpData;
                  } else if (state is ResendOtpFailure) {
                    closeLoading();
                  }
                }),
              ],
              child: Stack(
                children: [
                  Stack(
                    children: [
                      Positioned(
                        left: 0,
                        bottom: 0,
                        top: 0,
                        right: 0,
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: Dimensions.paddingSizeLarge,
                                vertical: Dimensions.paddingSizeExtraLarge),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const SizedBox(
                                    height: 100,
                                  ),
                                  SvgPicture.asset(
                                      "assets/images/otp_image.svg"),
                                  const SizedBox(
                                    height: 20,
                                  ),
                                  Text("Verification".translate(context),
                                      style: poppinsSemiBold(context).copyWith(
                                          fontSize: 24,
                                          color: notifires
                                              .getCharcoalBlackWhiteColor)),
                                  const SizedBox(
                                    height: 15,
                                  ),
                                  Text(
                                      "Verification code was sent to"
                                          .translate(context),
                                      style: poppinsMedium(context).copyWith(
                                          fontSize: 14,
                                          color: notifires
                                              .getFooterGrayWhiteColor)),
                                  const SizedBox(height: 5),
                                  Text(
                                      widget.number!.isNotEmpty
                                          ? "${widget.countryCode} ${widget.number}"
                                          : "${widget.email}"
                                              .translate(context),
                                      style: poppinsMedium(context).copyWith(
                                          fontSize: 16,
                                          color: notifires.getPureBlackColor)),
                                  const SizedBox(
                                    height: 20,
                                  ),
                                  const SizedBox(height: 20),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: whiteColor,
                                      borderRadius: BorderRadius.circular(
                                          Dimensions.radiusDefault),
                                      boxShadow: [
                                        BoxShadow(
                                          color:
                                              pureBlack.withValues(alpha: 0.1),
                                          blurRadius: 6,
                                          offset: Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: TextFormField(
                                      style: regular3(context).copyWith(
                                          fontSize: 20,
                                          color: notifires.getGrey2whiteColor),
                                      controller: textEditingOtpController,
                                      textAlign: TextAlign.center,
                                      keyboardType: TextInputType.number,
                                      onChanged: ((value) {}),
                                      decoration: InputDecoration(
                                        filled: true,
                                        fillColor: notifires.getBoxColor,
                                        errorBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                              Dimensions.radiusDefault),
                                          borderSide: BorderSide(
                                              color:
                                                  notifires.getGrey6whiteColor),
                                        ),
                                        focusedErrorBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                              Dimensions.radiusDefault),
                                          borderSide: BorderSide(
                                              color:
                                                  notifires.getGrey6whiteColor),
                                        ),
                                        hintText:
                                            'Enter OTP'.translate(context),
                                        hintStyle: regular(context),
                                        enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(13),
                                            borderSide: BorderSide(
                                                color: notifires
                                                    .getGrey6whiteColor)),
                                        focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(13),
                                            borderSide: BorderSide(
                                                color: notifires
                                                    .getGrey6whiteColor)),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: 20,
                                  ),
                                  _isResendEnabled
                                      ? SizedBox(
                                          height: 22,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                "Didn't receive code?"
                                                    .translate(context),
                                                style: poppinsRegular(context)
                                                    .copyWith(
                                                        fontSize: 14,
                                                        color: notifires
                                                            .getFooterGrayWhiteColor),
                                              ),
                                              const SizedBox(width: 5),
                                              InkWell(
                                                onTap: () async {
                                                  startResendTimer();
                                                  setState(() {
                                                    _remainingTime = 15;
                                                    _isResendEnabled = false;
                                                  });
                                                  context
                                                      .read<ResendOtpCubits>()
                                                      .resendOtpVerify(
                                                          phone: widget.number,
                                                          countryCode: widget
                                                              .countryCode,
                                                          email: widget.email,
                                                          changeEmail: widget
                                                              .changeEmail,
                                                          changeMobile: widget
                                                              .changeMobile,
                                                          loginWithSocialMedia:
                                                              widget
                                                                  .loginWithSocialMedia);
                                                },
                                                child: Text(
                                                  "Resend New Code"
                                                      .translate(context),
                                                  style: poppinsRegular(context)
                                                      .copyWith(
                                                          fontSize: 14,
                                                          color: notifires
                                                              .getCharcoalBlackWhiteColor),
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      : SizedBox(
                                          height: 22,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                'Resend code in '
                                                    .translate(context),
                                                style: poppinsRegular(context)
                                                    .copyWith(
                                                        fontSize: 14,
                                                        color: notifires
                                                            .getFooterGrayWhiteColor),
                                              ),
                                              SizedBox(width: 5),
                                              Text(
                                                '00:$_remainingTime',
                                                style: poppinsRegular(context)
                                                    .copyWith(
                                                        fontSize: 14,
                                                        color: notifires
                                                            .getCharcoalBlackWhiteColor),
                                              )
                                            ],
                                          ),
                                        ),
                                  const SizedBox(
                                    height: 40,
                                  ),
                                  CustomsButtons(
                                      onPressed: () {
                                        if (_formKey.currentState!.validate()) {
                                          context
                                              .read<OtpCubits>()
                                              .otpVerification(
                                                  phone: widget.number,
                                                  otpValue:
                                                      textEditingOtpController
                                                          .text,
                                                  countryCode:
                                                      widget.countryCode,
                                                  email: widget.email,
                                                  changeEmail:
                                                      widget.changeEmail,
                                                  changeMobile:
                                                      widget.changeMobile,
                                                  defaultCountry:
                                                      widget.defaultCountry,
                                                  loginWithGoogle: widget
                                                      .loginWithSocialMedia);
                                        }
                                      },
                                      text: 'Continue'.translate(context),
                                      backgroundColor:
                                          getColorBasedOnActiveModuleId()),
                                  const SizedBox(
                                    height: 60,
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Try again".translate(context),
                                        style: poppinsRegular(context).copyWith(
                                            fontSize: 16,
                                            color: notifires
                                                .getFooterGrayWhiteColor),
                                      ),
                                      const SizedBox(
                                        width: 8,
                                      ),
                                      InkWell(
                                          onTap: () {
                                            // Navigator.pop(context);
                                            Navigator.pop(context);
                                          },
                                          child: Text(
                                            "Go Back".translate(context),
                                            style: poppinsBold(context).copyWith(
                                                fontSize: 16,
                                                color: notifires
                                                    .getCharcoalBlackWhiteColor),
                                          )),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            )),
      ),
    );
  }
}
