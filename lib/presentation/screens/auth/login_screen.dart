import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/extensions/workspace.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'dart:io';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/auth/apple_login_cubit.dart';
import 'package:unibooker_classify/presentation/screens/auth/otp_screen.dart';
import 'package:unibooker_classify/presentation/screens/auth/sign_up_screen.dart';
import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';
import '../../cubits/auth/google_login_cubit.dart';
import '../../cubits/auth/login_cubits.dart';
import '../../cubits/user/home/bottom_bar_cubit.dart';
import '../../widgets/user/custom_text_form_field.dart';
import '../../widgets/user/form_validation.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';
import '../user/bottom_bar/home_main.dart';
import 'forget_password_screen.dart';
import 'google_update_screen.dart';

class LoginScreen extends StatefulWidget implements PreferredSizeWidget {
  final bool fromInside;
  LoginScreen({super.key, required this.fromInside});
  @override
  State<LoginScreen> createState() => _LoginScreenState();

  @override
  Size get preferredSize => throw UnimplementedError();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  TextEditingController textEditingControllerEmail = TextEditingController();
  TextEditingController textEditingControllerPass = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return Scaffold(
      backgroundColor: whiteColor,
      body: MultiBlocListener(
        listeners: [
          BlocListener<AuthLoginCubit, AuthLoginState>(
              listener: (context, state) {
            if (state is LoginLoading) {
              Widgets.showLoader(context);
            } else if (state is LoginSuccess) {
              Widgets.hideLoder(context);
              if (widget.fromInside == true) {
                getUserDataLocallyToHandleTheState(context);
                goBack();
                return;
              }

              goToWithClear(HomeMain(
                initialIndex: 0,
              ));
              context.read<BottomBarCubit>().changeTabIndex(0);
              context.read<AuthLoginCubit>().resetState();
            } else if (state is AccountInactive) {
              Widgets.hideLoder(context);
              context.read<AuthLoginCubit>().resetState();

              goTo(OtpScreen(
                number: state.loginModel.data!.phone,
                countryCode: state.loginModel.data!.phoneCountry,
                otpValue: state.loginModel.data!.resetToken,
                email: "",
                defaultCountry: state.loginModel.data!.defaultCountry,
                changeMobile: false,
                loginWithSocialMedia: false,
              ));
              context.read<AuthLoginCubit>().resetState();
            } else if (state is LoginFailure) {
              Widgets.hideLoder(context);
              showModalBottomSheet(
                backgroundColor: whiteColor,
                context: context,
                builder: (context) {
                  return bottomSheet(context);
                },
              );
              context.read<AuthLoginCubit>().resetState();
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
                goToWithClear(HomeMain(
                  initialIndex: 0,
                ));
              } else if (state is AddPhoneNumberState) {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const GoogleUpdate()));
              } else if (state is GoogleLoginFailure) {
                closeLoading();
                showErrorToastMessage(state.error);
              }
            },
          ),
          BlocListener<AppleLoginCubit, AppleLoginState>(
            listener: (context, state) {
              if (state is AppleLoginLoading) {
                Widgets.showLoader(context);
              }
              if (state is AppleLoginSuccess) {
                Widgets.hideLoder(context);
                if (widget.fromInside == true) {
                  getUserDataLocallyToHandleTheState(context);
                  goBack();
                  return;
                }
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
            Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  right: 0,
                  child: SafeArea(
                    child: SingleChildScrollView(
                      child: Align(
                        alignment: Alignment.center,
                        child: SizedBox(
                          width: Dimensions.containerWidth,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Dimensions.paddingSizeLarge,
                              vertical: Dimensions.paddingSizeExtraLarge,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        top: Dimensions.paddingSizeExtraSmall,
                                      ),
                                      child: Container(
                                        height: 28,
                                        width: 69,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: pureBlack.withValues(
                                                  alpha: 0.1),
                                              width: 1.5),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: GestureDetector(
                                          onTap: () {
                                            goToWithClear(
                                                HomeMain(initialIndex: 0));
                                            context
                                                .read<BottomBarCubit>()
                                                .changeTabIndex(0);
                                          },
                                          child: Center(
                                            child: Text(
                                              'Skip'.translate(context),
                                              style: openSansSemiBold(context)
                                                  .copyWith(
                                                color:
                                                    notifires.getPureBlackColor,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 50),
                                Image.asset(
                                  "$onlyAppIcon",
                                  scale: 13,
                                ),
                                const SizedBox(height: 15),
                                Text("Let's sign you in.".translate(context),
                                    style: heading1(context)),
                                const SizedBox(height: 5),
                                Text(
                                  "Welcome back. You've been missed!"
                                      .translate(context),
                                  style: regular2(context).copyWith(
                                      color: notifires.getGrey3whiteColor),
                                ),
                                const SizedBox(
                                    height: Dimensions.paddingSizeDefault),
                                Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 8),
                                      TextFieldRefs(
                                        inputAlignment: TextAlign.start,
                                        txt: 'Email'.translate(context),
                                        icons: Icon(Icons.mail,
                                            color:
                                                notifires.getGrey3whiteColor),
                                        textEditingControllerCommon:
                                            textEditingControllerEmail,
                                        inputType: TextInputType.emailAddress,
                                        validator: (value) {
                                          return validateEmail(value!, context);
                                        },
                                      ),
                                      const SizedBox(height: 10),
                                      CustomTextFields(
                                        txt: 'Password'.translate(context),
                                        textEditingControllerCommon:
                                            textEditingControllerPass,
                                        validator: (value) {
                                          return validatePassword(
                                              value!, context);
                                        },
                                      ),
                                      const SizedBox(height: 20),
                                      CustomsButtons(
                                        onPressed: () {
                                          if (_formKey.currentState!
                                              .validate()) {
                                            final email =
                                                textEditingControllerEmail.text;
                                            final password =
                                                textEditingControllerPass.text;
                                            context
                                                .read<AuthLoginCubit>()
                                                .login(
                                                    context, email, password);
                                          }
                                        },
                                        text: 'Login'.translate(context),
                                        backgroundColor:
                                            getColorBasedOnActiveModuleId(),
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.only(left: 5),
                                        child: InkWell(
                                          onTap: () {
                                            goTo(ForgetPassword());
                                          },
                                          child: Text(
                                            'Forget Password?'
                                                .translate(context),
                                            style: poppinsSemiBold(context)
                                                .copyWith(
                                              fontSize: 14,
                                              color: notifires
                                                  .getCharcoalBlackWhiteColor,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 30),
                                    ],
                                  ),
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Center(
                                      child: Text(
                                        "Or Sign in with",
                                        style: poppinsRegular(context).copyWith(
                                            fontSize: 16,
                                            color:
                                                notifires.getAshGreyWhiteColor),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                Align(
                                    alignment: Alignment.center,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                            Dimensions.radiusExtraLarge),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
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
                                              child: SvgPicture.asset(
                                                  "assets/images/google.svg",
                                                  height: 35),
                                            ),
                                          ),
                                          const SizedBox(width: 15),
                                          if (kIsWeb || Platform.isAndroid)
                                            const SizedBox(),
                                          if (!(kIsWeb || Platform.isAndroid))
                                            Container(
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
                                                ),
                                              ),
                                            ),
                                          const SizedBox(width: 10),
                                        ],
                                      ),
                                    )),
                                const SizedBox(height: 20),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Don't have an account?"
                                          .translate(context),
                                      style: regular3(context).copyWith(
                                          color: notifires.getGrey2whiteColor),
                                    ),
                                    const SizedBox(width: 5),
                                    InkWell(
                                      onTap: () {
                                        if (widget.fromInside == true) {
                                          goToWithReplacement(SignUp(
                                            fromInside: widget.fromInside,
                                          ));
                                        } else {
                                          Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (Context) => SignUp(
                                                        fromInside:
                                                            widget.fromInside,
                                                      )));
                                        }
                                      },
                                      child: Text(
                                        'Sign Up'.translate(context),
                                        style: regular2(context).copyWith(
                                          color:
                                              getColorBasedOnActiveModuleId(),
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(),
          ],
        ),
      ),
    );
  }
}
