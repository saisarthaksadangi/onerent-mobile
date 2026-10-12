import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/screens/auth/success_change_password.dart';
import '../../../core/utils/common_widgets.dart';
import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';
import '../../cubits/auth/reset_password_cubits.dart';
import '../../widgets/user/custom_text_form_field.dart';
import '../../widgets/user/form_validation.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String? email;
  final String? resetToken;
  const ResetPasswordScreen({super.key, this.email, this.resetToken});
  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  TextEditingController textEditingResetControllerNewPassword =
      TextEditingController();
  TextEditingController textEditingResetControllerConfirmPassword =
      TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String newPassword = "";
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    textEditingResetControllerNewPassword.dispose();
    textEditingResetControllerConfirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return Align(
      alignment: Alignment.center,
      child: SizedBox(
        width: Dimensions.containerWidth,
        child: Scaffold(
            backgroundColor: notifires.getbgcolor,
            body: BlocListener<ResetPasswordCubits, ResetPasswordState>(
              listener: (context, state) {
                if (!mounted) return;
                if (state is ResetPasswordLoading) {
                  Widgets.showLoader(context);
                } else if (state is ResetPasswordSuccess) {
                  Widgets.hideLoder(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => SuccessChangePassword()));
                } else if (state is ResetPasswordFailure) {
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
                        top: 0,
                        bottom: 0,
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: Dimensions.paddingSizeLarge),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const SizedBox(
                                    height: 120,
                                  ),
                                  const SizedBox(height: 30),
                                  Text('Create New Password'.translate(context),
                                      style: poppinsSemiBold(context).copyWith(
                                          fontSize: 24,
                                          color: notifires
                                              .getCharcoalBlackWhiteColor)),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Text(
                                    "Create your new password to login to Unibooker Classify"
                                        .translate(context),
                                    style: poppinsMedium(context).copyWith(
                                        fontSize: 14,
                                        color:
                                            notifires.getFooterGrayWhiteColor),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(
                                    height: 50,
                                  ),
                                  CustomTextFields(
                                      onChnage: (value) {
                                        setState(() {
                                          newPassword = value ?? "";
                                        });
                                        return null;
                                      },
                                      validator: (value) {
                                        if (value!.isEmpty) {
                                          return 'Please enter your password';
                                        }
                                        var result =
                                            calculatePasswordStrength(value);
                                        if (!result.isStrong) {
                                          return 'Password is not strong enough';
                                        }
                                        return null;
                                      },
                                      txt: 'New Password'.translate(context),
                                      textEditingControllerCommon:
                                          textEditingResetControllerNewPassword,
                                      validateMsg: "Enter your new password"
                                          .translate(context)),
                                  const SizedBox(height: 16),
                                  CustomTextFields(
                                      validator: (value) {
                                        if (textEditingResetControllerNewPassword
                                                .text !=
                                            textEditingResetControllerConfirmPassword
                                                .text) {
                                          return "Password did not match"
                                              .translate(context);
                                        }
                                        return null;
                                      },
                                      txt:
                                          'Confirm Password'.translate(context),
                                      textEditingControllerCommon:
                                          textEditingResetControllerConfirmPassword,
                                      validateMsg: "Enter your confirm password"
                                          .translate(context)),
                                  const SizedBox(
                                    height: 20,
                                  ),
                                  newPassword.isEmpty
                                      ? const SizedBox()
                                      : Builder(
                                          builder: (BuildContext context) {
                                            final result =
                                                calculatePasswordStrength(
                                                    newPassword);
                                            return PasswordStrengthIndicator(
                                                result.strengthPercentage);
                                          },
                                        ),
                                  const SizedBox(
                                    height: 15,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 5),
                                    child: Row(
                                      children: [
                                        SvgPicture.asset(
                                          "assets/images/alert.svg",
                                          colorFilter: ColorFilter.mode(
                                              notifires.getGrey2whiteColor,
                                              BlendMode.srcIn),
                                        ),
                                        const SizedBox(
                                          width: 10,
                                        ),
                                        Expanded(
                                          child: Text(
                                            'For enhanced security, ensure your password includes at least one uppercase letter, one lowercase letter, a symbol, and incorporate numbers.'
                                                .translate(context),
                                            style: poppinsRegular(context).copyWith(
                                                fontSize: 12,
                                                color: notifires
                                                    .getCharcoalSlateBlackWhiteColor),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 40),
                                  CustomsButtons(
                                      onPressed: () {
                                        if (_formKey.currentState!.validate()) {
                                          context
                                              .read<ResetPasswordCubits>()
                                              .resetPassword(
                                                  email: widget.email,
                                                  resetToken: widget.resetToken,
                                                  password:
                                                      textEditingResetControllerNewPassword
                                                          .text,
                                                  confirmPassword:
                                                      textEditingResetControllerConfirmPassword
                                                          .text);
                                        }
                                      },
                                      text: 'Continue'.translate(context),
                                      backgroundColor:
                                          getColorBasedOnActiveModuleId()),
                                  const SizedBox(
                                    height: 40,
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
                                            Navigator.pop(context);
                                          },
                                          child: Text(
                                              "Go Back".translate(context),
                                              style: poppinsBold(context).copyWith(
                                                  fontSize: 16,
                                                  color: notifires
                                                      .getCharcoalBlackWhiteColor))),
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
