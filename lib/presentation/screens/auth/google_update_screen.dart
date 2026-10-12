import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import '../../../core/utils/common_widgets.dart';

import '../../../core/extensions/workspace.dart';

import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';
import '../../cubits/auth/google_login_cubit.dart';
import '../../widgets/user/custom_text_form_field.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../widgets/user/project_bar.dart';
import 'otp_screen.dart';


class GoogleUpdate extends StatefulWidget {
  const GoogleUpdate({super.key});

  @override
  State<GoogleUpdate> createState() => _GoogleUpdateState();
}

class _GoogleUpdateState extends State<GoogleUpdate> {
  final _formKey = GlobalKey<FormState>();
  DateTime birthday = DateTime(1997, 3, 5);

  TextEditingController textEditingPhoneUpdateController =
  TextEditingController();

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: CustomAppBars(
        // onBackButtonPressed: () {
        //   Navigator.push(
        //     context,
        //     MaterialPageRoute(builder: (context) => const LoginScreen()),
        //   );
        // },
        title: 'Update Personal Info'.translate(context),
        backgroundColor: getColorBasedOnActiveModuleId(),
        iconColor: notifires.getblackblue,
        titleColor: whiteColor,
      ),
      body: BlocListener<GoogleLoginCubit, GoogleLoginState>(
        listener: (context, state) {
          if(state is GoogleCheckLoadingState){
            Widgets.showLoader(context);
          }
          if (state is GoogleUpdatePhoneSuccess) {
            Widgets.hideLoder(context);
            goTo(OtpScreen(
              number: textEditingPhoneUpdateController.text,
              countryCode: selectedCountry,
              otpValue: "${state.checkMobileModel.data!.otp}",
              defaultCountry: defaultCountry,

              changeMobile: true,
              changeMobiles: state.changeMobiles,
              loginWithSocialMedia: true,
            ));


          } else if (state is GoogleCheckFailureState) {
            Widgets.hideLoder(context);
            showErrorToastMessage(state.error);
          }
        },
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Padding(
              padding:   EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeLarge),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 16,
                  ),
                  LabelNames(labelName: 'Mobile Number'.translate(context)),
                  const SizedBox(
                    height: 8,
                  ),
                  IntelPhoneFieldRefs(
                    validator: (phoneNumber) {
                      if (phoneNumber == null || phoneNumber.number.isEmpty) {
                        return 'Please enter your phone number';
                      }

                      int expectedLength =
                          phoneLengths[phoneNumber.countryISOCode] ?? 10;
                      if (phoneNumber.number.length != expectedLength) {
                        return 'Phone number must be $expectedLength digits';
                      }
                      return null;
                    },
                    defultcountry: defaultCountry,
                    textEditingControllerCommons:
                    textEditingPhoneUpdateController,
                    selectedcountry: selectedCountry,
                    oncountryChanged: (value) {
                      textEditingPhoneUpdateController.clear();
                      selectedCountry = "+${value.dialCode}";
                      defaultCountry = value.code;
                    },
                    onChanged: (value) {
                      int expectedLength = phoneLengths[defaultCountry] ?? 10;

                      if (value!.number.length > expectedLength) {
                        textEditingPhoneUpdateController.text =
                            value.number.substring(0, expectedLength);
                        textEditingPhoneUpdateController.selection =
                            TextSelection.fromPosition(
                              TextPosition(
                                  offset: textEditingPhoneUpdateController
                                      .text.length),
                            );
                      }
                      return null;
                    },
                  ),
                  const SizedBox(
                    height: 40,
                  ),
                  CustomsButtons(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          loginWithSocialMedia = true;
                          context.read<GoogleLoginCubit>().updatePhonePhone(
                              context,
                              socialEmail: socialEmail,
                              phone: textEditingPhoneUpdateController.text,
                              countryCode: selectedCountry,
                              defaultCode: defaultCountry);
                        }
                      },
                      text: 'Update'.translate(context),
                      backgroundColor: getColorBasedOnActiveModuleId()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

