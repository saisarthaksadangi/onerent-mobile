import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'package:unibooker_classify/core/utils/translate.dart';

import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../cubits/auth/change_password_cubit.dart';
 import '../../../widgets/user/custom_text_form_field.dart';
import '../../../widgets/user/form_validation.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../../widgets/user/project_bar.dart';
 

class ChangePasswordScreen extends StatefulWidget {
  final String? email;
  final String? resetToken;
  const ChangePasswordScreen({super.key, this.email, this.resetToken});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {

  final _formKey = GlobalKey<FormState>();
  String newPassword = "";
  TextEditingController textEditingControllerOldPassword =
      TextEditingController();
  TextEditingController textEditingControllerNewPassword =
      TextEditingController();
  TextEditingController textEditingControllerConfirmPassword =
      TextEditingController();

  @override
  void dispose() {
    textEditingControllerOldPassword.dispose();
    textEditingControllerNewPassword.dispose();
    textEditingControllerConfirmPassword.dispose();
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
          
          appBar: CustomAppBars(title: "Change Password", backgroundColor: getColorBasedOnActiveModuleId(), titleColor: whiteColor),
          body: BlocListener<ChangePasswordCubit, ChangePasswordState>(
            listener: (context, state) {
              if (state is ChangePasswordLoading) {
                Widgets.showLoader(context);
              } else if (state is ChangePasswordSuccess) {
                Widgets.hideLoder(context);
                Navigator.pop(context);
              } else if (state is ChangePasswordFailure) {
                Widgets.hideLoder(context);
              }
            },
            child: Stack(
              children: [
                SafeArea(
                    child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingSizeLarge),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),
                          LabelNames(labelName: 'Old Password'.translate(context)),
                          const SizedBox(height: 8),
                          CustomTextFields(

                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your old Password'.translate(context);
                                }
                                return null;
                              },
                              txt: 'Old Password'.translate(context),
                              textEditingControllerCommon:
                                  textEditingControllerOldPassword,
                              validateMsg: "Enter your new password".translate(context)),
                          const SizedBox(height: 16),
                          LabelNames(labelName: 'New Password'.translate(context)),
                          const SizedBox(height: 8),
                          CustomTextFields(
                              onChnage: (value) {
                                newPassword = value!;
                                return;
                              },
                              validator: (value){
                                return validatesPassword(value!, context);
                              },

                              txt: 'New Password'.translate(context),
                              textEditingControllerCommon:
                                  textEditingControllerNewPassword,
                              validateMsg: "Enter your new password".translate(context)),
                          const SizedBox(height: 16),
                          LabelNames(labelName: 'Confirm Password'.translate(context)),
                          const SizedBox(height: 8),
                          CustomTextFields(
                              validator: (value) {
                                if (textEditingControllerNewPassword.text !=
                                    textEditingControllerConfirmPassword.text) {
                                  return "Password did not match".translate(context);
                                }
                                return null;
                              },
                              txt: 'Confirm Password'.translate(context),
                              textEditingControllerCommon:
                                  textEditingControllerConfirmPassword,
                              validateMsg: "Enter your confirm password".translate(context)),
                          const SizedBox(height: 40),
                          CustomsButtons(
                              onPressed: () {


                                if (_formKey.currentState!.validate()) {
                                  context
                                      .read<ChangePasswordCubit>()
                                      .changePassword(
                                        oldPassword:
                                            textEditingControllerOldPassword
                                                .text,
                                    newPassword: textEditingControllerNewPassword.text,
                                    confirmPassword: textEditingControllerConfirmPassword.text
                                      );

                                } else {}
                              },
                              text: 'Continue'.translate(context),
                              backgroundColor: getColorBasedOnActiveModuleId())
                        ],
                      ),
                    ),
                  ),
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }

}
