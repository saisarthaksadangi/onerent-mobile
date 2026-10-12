import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/profile/change_email_cubit.dart';

import '../../../core/utils/common_widgets.dart';

import '../../../core/extensions/workspace.dart';
import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';
import '../../widgets/user/custom_text_form_field.dart';
import '../../widgets/user/form_validation.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';
import 'otp_screen.dart';

class EmailUpdateScreen extends StatefulWidget {
  const EmailUpdateScreen({super.key});

  @override
  State<EmailUpdateScreen> createState() => _EmailUpdateScreenState();
}

class _EmailUpdateScreenState extends State<EmailUpdateScreen> {
  @override
  void initState() {
    super.initState();
    if (loginModel != null) {
      if (loginModel!.data!.email != null) {
        textEditingProfileControllerCheckEmail.text = loginModel!.data!.email!;
      }
    }
  }

  TextEditingController textEditingProfileControllerCheckEmail =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();

    notifires = Provider.of<ColorNotifires>(context, listen: true);

    return Scaffold(
        backgroundColor: notifires.getbgcolor,
        body: BlocListener<ChangeEmailCubit, ChangeEmailState>(
          listener: (context, state) {
            if (state is ChangeEmailLoadingState) {
              Widgets.showLoader(context);
            }
            if (state is ChangeEmailSuccessState) {
              Widgets.hideLoder(context);
              goToWithReplacement(OtpScreen(
                otpValue: state.checkEmail.data!.otp,
                email: textEditingProfileControllerCheckEmail.text,
                number: "",
                countryCode: "",
                changeEmail: true,
              ));
            } else if (state is ChangeEmailFailureState) {
              Widgets.hideLoder(context);
              showErrorToastMessage(state.error);
            }
          },
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                bottom: 0,
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingSizeLarge,
                        vertical: Dimensions.paddingSizeExtraLarge),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            height: 120,
                          ),
                          SvgPicture.asset("assets/images/forgotpass.svg"),
                          const SizedBox(height: 30),
                          Text(
                            'Change Email ID'.translate(context),
                            style:
                                plusJakartaBold(context).copyWith(fontSize: 22),
                          ),
                          const SizedBox(height: 30),
                          TextFieldRefs(
                            inputAlignment: TextAlign.start,
                            txt: 'Enter Your Email'.translate(context),
                            textEditingControllerCommon:
                                textEditingProfileControllerCheckEmail,
                            inputType: TextInputType.emailAddress,
                            validator: (value) {
                              return validateEmail(value!, context);
                            },
                            icons: Icon(Icons.mail,
                                color: getColorBasedOnActiveModuleId()),
                          ),
                          const SizedBox(height: 35),
                          CustomsButtons(
                              onPressed: () {
                                // controller.checkEmailUpdate(context, formKey);
                                if (formKey.currentState!.validate()) {
                                  final email =
                                      textEditingProfileControllerCheckEmail
                                          .text;
                                  context
                                      .read<ChangeEmailCubit>()
                                      .changeEmailUpdate(email: email);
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
                ),
              ),
            ],
          ),
        ));
  }
}
