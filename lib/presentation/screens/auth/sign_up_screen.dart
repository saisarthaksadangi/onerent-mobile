import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/core/extensions/workspace.dart';
import 'package:unibooker_classify/presentation/screens/auth/login_screen.dart';
import 'package:unibooker_classify/presentation/screens/common_use/my_account/static_page_screen.dart';
import '../../../app/routes.dart';
import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';
import '../../cubits/auth/apple_login_cubit.dart';
import '../../cubits/auth/google_login_cubit.dart';
import '../../cubits/auth/signup_cubits.dart';
import '../../widgets/user/custom_text_form_field.dart';
import '../../widgets/user/form_validation.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';
import '../user/bottom_bar/home_main.dart';
import 'google_update_screen.dart';
import 'otp_screen.dart';

class SignUp extends StatefulWidget {
  final bool fromInside;
  SignUp({super.key, required this.fromInside});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  TextEditingController textEditingSignUpControllerFirstName =
      TextEditingController();
  TextEditingController textEditingSignUpControllerEmail =
      TextEditingController();
  TextEditingController textEditingSingUpControllerLastName =
      TextEditingController();
  TextEditingController textEditingSingUpControllerPhoneNumber =
      TextEditingController();
  TextEditingController textEditingSignUpControllerPassword =
      TextEditingController();

  bool isChecked = false;

  final _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return Scaffold(
        bottomSheet: isNumeric == true && Platform.isIOS
            ? KeyboardDoneButton(
                onTap: () {
                  setState(() {
                    isNumeric = false;
                  });
                },
              )
            : null,
        backgroundColor: whiteColor,
        body: MultiBlocListener(
          listeners: [
            BlocListener<AuthSignUpCubit, AuthSignUpState>(
                listener: (context, state) {
              if (state is SignUpLoading) {
                Widgets.showLoader(context);
              } else if (state is SignUpSuccess) {
                Widgets.hideLoder(context);

                if (widget.fromInside == true) {
                  goToWithReplacement(OtpScreen(
                    number: state.loginModel.data!.phone,
                    countryCode: state.loginModel.data!.phoneCountry,
                    otpValue: state.loginModel.data!.otpValue,
                    email: "",
                    defaultCountry: state.loginModel.data!.defaultCountry,
                    changeMobile: false,
                    loginWithSocialMedia: false,
                    fromInside: widget.fromInside,
                  ));
                } else {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => OtpScreen(
                                number: state.loginModel.data!.phone,
                                countryCode:
                                    state.loginModel.data!.phoneCountry,
                                otpValue: state.loginModel.data!.otpValue,
                                email: "",
                                defaultCountry:
                                    state.loginModel.data!.defaultCountry,
                                changeMobile: false,
                                loginWithSocialMedia: false,
                                fromInside: widget.fromInside,
                              )));
                }
                token = state.loginModel.data!.token!;
              } else if (state is SignUpFailure) {
                Widgets.hideLoder(context);
              }
            }),
            BlocListener<GoogleLoginCubit, GoogleLoginState>(
                listener: (context, state) {
              if (state is GoogleLoginSuccess) {
                closeLoading();

                if (widget.fromInside == true) {
                  getUserDataLocallyToHandleTheState(context);
                  goBack();
                  return;
                }

                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const HomeMain(
                              initialIndex: 0,
                            )));
              } else if (state is AddPhoneNumberState) {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const GoogleUpdate()));
              } else if (state is GoogleLoginFailure) {
                closeLoading();
                showErrorToastMessage(state.error);
              }
            }),
            BlocListener<AppleLoginCubit, AppleLoginState>(
              listener: (context, state) {
                if (state is AppleLoginLoading) {
                  Widgets.showLoader(context);
                }
                if (state is AppleLoginSuccess) {
                  closeLoading();

                  if (widget.fromInside == true) {
                    getUserDataLocallyToHandleTheState(context);
                    goBack();
                    return;
                  }
                  Widgets.hideLoder(context);
                  goToWithClear(HomeMain(
                    initialIndex: 0,
                  ));
                } else if (state is AddPhoneNumberAppleState) {
                  Widgets.hideLoder(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const GoogleUpdate()));
                } else if (state is AppleLoginFailure) {
                  Widgets.hideLoder(context);
                  showErrorToastMessage(state.error);
                }
              },
            )
          ],
          child: Stack(
            children: [
              SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Align(
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: Dimensions.containerWidth,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingSizeLarge,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const SizedBox(height: 70),
                              Image.asset(
                                "$onlyAppIcon",
                                scale: 13,
                              ),
                              const SizedBox(
                                height: 10,
                              ),
                              Text("Get Started".translate(context),
                                  style: openSansSemiBold(context)
                                      .copyWith(fontSize: 24)),
                              Text(
                                  "Create an account to continue."
                                      .translate(context),
                                  style: openSansMedium(context).copyWith()),
                              const SizedBox(
                                height: 20,
                              ),
                              TextFieldRefs(
                                onTap: () {
                                  isNumeric = false;
                                  setState(() {});
                                },
                                inputAlignment: TextAlign.start,
                                txt: "Full Name".translate(context),
                                icons: Icon(
                                  Icons.person_2_outlined,
                                  color: getColorBasedOnActiveModuleId(),
                                ),
                                textEditingControllerCommon:
                                    textEditingSignUpControllerFirstName,
                                inputType: TextInputType.name,
                                validator: (value) {
                                  if (isValidName(value!)) {
                                    return null;
                                  } else {
                                    return 'Name is invalid'.translate(context);
                                  }
                                },
                              ),
                              const SizedBox(
                                height: 10,
                              ),
                              TextFieldRefs(
                                onTap: () {
                                  isNumeric = false;
                                  setState(() {});
                                },
                                inputAlignment: TextAlign.start,
                                txt: "Email Address".translate(context),
                                icons: Icon(
                                  Icons.mail,
                                  color: getColorBasedOnActiveModuleId(),
                                ),
                                textEditingControllerCommon:
                                    textEditingSignUpControllerEmail,
                                inputType: TextInputType.emailAddress,
                                validator: (value) {
                                  return validateEmail(value!, context);
                                },
                              ),
                              const SizedBox(height: 10),
                              IntelPhoneFieldRefs(
                                onTap: () {
                                  isNumeric = true;
                                  setState(() {});
                                },
                                defultcountry: defaultCountry,
                                textEditingControllerCommons:
                                    textEditingSingUpControllerPhoneNumber,
                                oncountryChanged: (number) {
                                  textEditingSingUpControllerPhoneNumber
                                      .clear();

                                  selectedCountry = number.dialCode;

                                  defaultCountry = number.code;
                                },
                                onChanged: (value) {
                                  int expectedLength =
                                      phoneLengths[defaultCountry] ?? 10;

                                  if (value!.number.length > expectedLength) {
                                    textEditingSingUpControllerPhoneNumber
                                            .text =
                                        value.number
                                            .substring(0, expectedLength);
                                    textEditingSingUpControllerPhoneNumber
                                        .selection = TextSelection.fromPosition(
                                      TextPosition(
                                          offset:
                                              textEditingSingUpControllerPhoneNumber
                                                  .text.length),
                                    );
                                  }
                                  return null;
                                },
                                validator: (phoneNumber) {
                                  if (phoneNumber == null ||
                                      phoneNumber.number.isEmpty) {
                                    return 'Please enter your phone number';
                                  }
                                  int expectedLength = phoneLengths[
                                          phoneNumber.countryISOCode] ??
                                      10;
                                  if (phoneNumber.number.length !=
                                      expectedLength) {
                                    return 'Phone number must be $expectedLength digits';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 10),
                              CustomTextFields(
                                  onTap: () {
                                    isNumeric = false;
                                    setState(() {});
                                  },
                                  txt: 'Password'.translate(context),
                                  textEditingControllerCommon:
                                      textEditingSignUpControllerPassword,
                                  validator: (value) {
                                    return validatesPassword(value!, context);
                                  }),
                              const SizedBox(height: 10),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      constraints: const BoxConstraints.expand(
                                          width: 33, height: 40),
                                      color: Colors.transparent,
                                      padding: const EdgeInsets.only(right: 5),
                                      child: Transform.scale(
                                        scale: 1.2,
                                        child: Checkbox(
                                          activeColor:
                                              getColorBasedOnActiveModuleId(),
                                          focusColor:
                                              getColorBasedOnActiveModuleId(),
                                          value: isChecked,
                                          onChanged: (bool? newValue) {
                                            setState(() {
                                              isChecked = newValue!;
                                            });
                                          },
                                          checkColor: whiteColor,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                                Dimensions.radiusSmall),
                                          ),
                                          side: BorderSide(
                                              color:
                                                  notifires.getGrey3whiteColor,
                                              width: 2.0),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 5,
                                    ),
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () {
                                          showModalBottomSheet(
                                            useRootNavigator: true,
                                            backgroundColor:
                                                notifires.getbgcolor,
                                            isScrollControlled: true,
                                            useSafeArea: true,
                                            context: context,
                                            builder: (BuildContext context) {
                                              return StaticPageScreen(
                                                  data: "Terms and Condition"
                                                      .translate(context));
                                            },
                                          );
                                        },
                                        child: Text.rich(TextSpan(
                                            text:
                                                "By creating an account, you agree to our"
                                                    .translate(context),
                                            style: regular3(context)
                                                .copyWith(fontSize: 14),
                                            children: [
                                              TextSpan(
                                                  text: 'Terms and Condition'
                                                      .translate(context),
                                                  style: regular(context).copyWith(
                                                      color:
                                                          getColorBasedOnActiveModuleId(),
                                                      fontSize: 14))
                                            ])),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              CustomsButtons(
                                  onPressed: () {
                                    if (_formKey.currentState!.validate()) {
                                      final nameParts = _splitFullName(
                                          textEditingSignUpControllerFirstName
                                              .text);
                                      final email =
                                          textEditingSignUpControllerEmail.text;
                                      final phone =
                                          textEditingSingUpControllerPhoneNumber
                                              .text;
                                      final password =
                                          textEditingSignUpControllerPassword
                                              .text;
                                      final phoneCountry = selectedCountry;

                                      if (isChecked == false) {
                                        showErrorToastMessage(
                                            "Please select Terms and Condition"
                                                .translate(context));
                                      } else if (textEditingSingUpControllerPhoneNumber
                                          .text.isEmpty) {
                                        showErrorToastMessage(
                                            "Fill valid mobile number"
                                                .translate(context));
                                      } else {
                                        context.read<AuthSignUpCubit>().signUp(
                                              context,
                                              email: email,
                                              firstName:
                                                  nameParts['firstName']!,
                                              lastName: nameParts['lastName']!,
                                              defaultCountry: defaultCountry,
                                              phoneCountry: phoneCountry,
                                              phone: phone,
                                              password:
                                                  password, /*  birthdate: birthdate*/
                                            );
                                      }
                                    }
                                  },
                                  text: 'Sign up'.translate(context),
                                  backgroundColor:
                                      getColorBasedOnActiveModuleId()),
                              const SizedBox(
                                height: 20,
                              ),
                              Center(
                                child: Text(
                                  "Or Sign up with",
                                  style: poppinsRegular(context).copyWith(
                                      fontSize: 16,
                                      color: notifires.getAshGreyWhiteColor),
                                ),
                              ),
                              const SizedBox(
                                height: 20,
                              ),
                              Align(
                                alignment: Alignment.center,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                        Dimensions.radiusExtraLarge),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      InkWell(
                                          onTap: () {
                                            context
                                                .read<GoogleLoginCubit>()
                                                .googleLogin(context);
                                          },
                                          child: Container(
                                            height: 65,
                                            width: 65,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                                color: whiteColor,
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black
                                                        .withValues(alpha: 0.1),
                                                    spreadRadius: 2,
                                                    blurRadius: 6,
                                                    offset: Offset(0,
                                                        3), // Shadow position
                                                  ),
                                                ],
                                                borderRadius:
                                                    BorderRadius.circular(20)),
                                            child: SvgPicture.asset(
                                                "assets/images/google.svg",
                                                height: 35),
                                          )),
                                      const SizedBox(width: 15),
                                      kIsWeb || Platform.isAndroid
                                          ? const SizedBox()
                                          : Container(
                                              height: 65,
                                              width: 65,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                  color: whiteColor,
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black
                                                          .withValues(
                                                              alpha: 0.1),
                                                      spreadRadius: 2,
                                                      blurRadius: 6,
                                                      offset: Offset(0,
                                                          3), // Shadow position
                                                    ),
                                                  ],
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          20)),
                                              child: InkWell(
                                                  onTap: () async {
                                                    context
                                                        .read<AppleLoginCubit>()
                                                        .appleLogin(context);
                                                  },
                                                  child: Icon(
                                                    Icons.apple_outlined,
                                                    size: 45,
                                                    color: notifires
                                                        .getwhiteblackColor,
                                                  )),
                                            ),
                                      const SizedBox(width: 10),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(
                                height: 20,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                      "Already have an account?"
                                          .translate(context),
                                      style: regular3(context)),
                                  const SizedBox(
                                    width: 5,
                                  ),
                                  InkWell(
                                    onTap: () {
                                      if (widget.fromInside) {
                                        goToWithReplacement(LoginScreen(
                                            fromInside: widget.fromInside));
                                      } else {
                                        Navigator.pop(context);
                                      }
                                    },
                                    child: Text('Sign in'.translate(context),
                                        style: regular2(context).copyWith(
                                            color:
                                                getColorBasedOnActiveModuleId(),
                                            fontSize: 16)),
                                  )
                                ],
                              ),
                              const SizedBox(height: 80)
                            ]),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ));
  }
}

// Split full name into first and last name
Map<String, String> _splitFullName(String fullName) {
  final trimmed = fullName.trim();
  if (trimmed.isEmpty) {
    return {'firstName': '', 'lastName': ''};
  }

  final parts = trimmed.split(RegExp(r'\s+'));
  final firstName = parts.first;
  final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';

  return {'firstName': firstName, 'lastName': lastName};
}
