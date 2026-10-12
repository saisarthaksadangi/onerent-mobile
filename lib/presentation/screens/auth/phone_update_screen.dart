import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/profile/change_phone_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/profile/profile_cubit.dart';
 import '../../../core/utils/common_widgets.dart';

import '../../../core/extensions/workspace.dart';

import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';
 import '../../widgets/user/custom_text_form_field.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';
import 'otp_screen.dart';

class PhoneUpdateScreen extends StatefulWidget {
  final bool? fromProfile;
  const PhoneUpdateScreen({super.key, this.fromProfile});
  @override
  State<PhoneUpdateScreen> createState() => _PhoneUpdateScreenState();
}

class _PhoneUpdateScreenState extends State<PhoneUpdateScreen> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController textEditingPhoneUpdateController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    if (loginModel != null) {
      if (loginModel!.data!.phoneCountry != null) {
        selectedCountry = loginModel!.data!.phoneCountry!;
      }
      if (loginModel!.data!.defaultCountry != null) {
        defaultCountry = loginModel!.data!.defaultCountry;
      }
      if (loginModel!.data!.phone != null) {
        textEditingPhoneUpdateController.text = loginModel!.data!.phone!;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return Align(
      alignment: Alignment.center,
      child: BlocListener<ChangePhoneCubit, ChangePhoneState>(
        listener: (context, state) {
          if (state is ChangePhoneLoadingState) {
            Widgets.showLoader(context);
          } else if (state is ChangePhoneSuccessState) {
            Widgets.hideLoder(context);
            goToWithReplacement(OtpScreen(
              otpValue: state.checkMobileModel.data!.otp,
              number: state.checkMobileModel.data!.phone,
              countryCode: state.checkMobileModel.data!.phoneCountry,
              changeMobile: true,
              changeMobiles: state.changeMobiles,
              defaultCountry: defaultCountry,
              email: "",
              loginWithSocialMedia: false,
            ));
          } else if (state is ChangePhoneFailureState) {
            Widgets.hideLoder(context);
            showErrorToastMessage(state.error);
          }
        },
        child: Form(
          key: _formKey,
          child: SizedBox(
              width: Dimensions.containerWidth,
              child: Scaffold(
                bottomSheet: isNumeric == true && Platform.isIOS
                    ? KeyboardDoneButton(
                        onTap: () {
                          setState(() {
                            isNumeric = false;
                          });
                        },
                      )
                    : null,
                // resizeToAvoidBottomInset: false,
                backgroundColor: notifires.getbgcolor,
                body: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingSizeLarge,
                        vertical: Dimensions.paddingSizeExtraLarge),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(
                          height: 120,
                        ),
                        SvgPicture.asset("assets/images/forgotpass.svg"),
                        const SizedBox(height: 30),
                        Text(
                          'Change Phone Number'.translate(context),
                          style:
                              plusJakartaBold(context).copyWith(fontSize: 22),
                        ),
                        const SizedBox(height: 30),
                        IntelPhoneFieldRefs(
                          onTap: () {
                            isNumeric = true;
                            setState(() {});
                          },
                          defultcountry: defaultCountry,
                          textEditingControllerCommons:
                              textEditingPhoneUpdateController,
                          selectedcountry: selectedCountry,
                          oncountryChanged: (value) {
                            textEditingPhoneUpdateController.clear();
                            selectedCountry = "+${value.dialCode}";
                            defaultCountry = value.code;
                            context.read<SetCountryCubit>().setCountry(
                                dialCode: selectedCountry,
                                countryCode: defaultCountry);

                            setState(() {});
                          },
                          onChanged: (value) {
                            int expectedLength =
                                phoneLengths[defaultCountry] ?? 10;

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
                          validator: (phoneNumber) {
                            if (phoneNumber == null ||
                                phoneNumber.number.isEmpty) {
                              return 'Please enter your phone number';
                            }

                            int expectedLength =
                                phoneLengths[phoneNumber.countryISOCode] ?? 10;
                            
                            

                            if (phoneNumber.number.length != expectedLength) {
                              return 'Phone number must be $expectedLength digits';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 35),
                        CustomsButtons(
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                final phone =
                                    textEditingPhoneUpdateController.text;
                                context
                                    .read<ChangePhoneCubit>()
                                    .checkMobileNumber(
                                        phone: phone,
                                        phoneCountry: selectedCountry);
                              }
                            },
                            text: 'Submit'.translate(context),
                            backgroundColor: getColorBasedOnActiveModuleId()),
                        const SizedBox(height: 100),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Try again".translate(context),
                              style: regular3(context).copyWith(
                                  color: notifires.getGrey2whiteColor),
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
                                  style: boldstyle(context).copyWith(
                                      color: getColorBasedOnActiveModuleId()),
                                )),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              )),
        ),
      ),
    );
  }
}
