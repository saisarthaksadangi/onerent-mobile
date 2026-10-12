import 'dart:io';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:unibooker_classify/presentation/screens/common_use/my_account/static_page_screen.dart';
import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';
import '../../cubits/seller/auth/request_to_become_host_cubit.dart';
import '../../widgets/user/custom_text_form_field.dart';
import '../../widgets/user/form_validation.dart';
import '../../../core/utils/common_widgets.dart';
import '../../../core/extensions/workspace.dart';
import '../../../core/services/config.dart';
import '../../../core/extensions/helper/dynamic_builder.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../widgets/seller/custom_drop_down.dart';

class RequestTobecomeHopst extends StatefulWidget {
  const RequestTobecomeHopst({super.key});

  @override
  State<RequestTobecomeHopst> createState() => _RequestTobecomeHopstState();
}

class _RequestTobecomeHopstState extends State<RequestTobecomeHopst> {
  bool isChecked = false;
  final _formKey = GlobalKey<FormState>();
  FocusNode _focusNode = FocusNode();
  TextEditingController firstNameText = TextEditingController();
  TextEditingController lastNameText = TextEditingController();
  TextEditingController companyNameText = TextEditingController();
  TextEditingController commercialNumberText = TextEditingController();
  TextEditingController emailText = TextEditingController();
  TextEditingController phoneText = TextEditingController();
  TextEditingController fullAddressText = TextEditingController();
  String residencyType = '';
  String identityType = '';
  String selectedImagebase64 = '';
  String selectedImage = '';

  @override
  void initState() {
    super.initState();
    getUserDataLocallyToHandleTheState(context);
    _focusNode = FocusNode();

    if (loginModel!.data!.firstName != null) {
      firstNameText.text = loginModel!.data!.firstName!;
    }
    if (loginModel!.data!.lastName != null) {
      lastNameText.text = loginModel!.data!.lastName!;
    }
    if (loginModel!.data!.email != null) {
      emailText.text = loginModel!.data!.email!;
    }
    if (loginModel!.data!.defaultCountry != null) {
      defaultCountry = loginModel!.data!.defaultCountry!;
    }
    if (loginModel!.data!.phoneCountry != null) {
      selectedCountry = loginModel!.data!.phoneCountry!;
    }
    if (loginModel!.data!.phone != null) {
      phoneText.text = loginModel!.data!.phone!;
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    firstNameText.dispose();
    lastNameText.dispose();
    companyNameText.dispose();
    commercialNumberText.dispose();
    emailText.dispose();
    phoneText.dispose();
    fullAddressText.dispose();
    super.dispose();
  }

  void _submit() {
    if (firstNameText.text.isEmpty) {
      showErrorToastMessage("Please Enter First Name".translate(context));
      return;
    }
    if (lastNameText.text.isEmpty) {
      showErrorToastMessage("Please Enter Last Name".translate(context));
      return;
    }
    if (emailText.text.isEmpty) {
      showErrorToastMessage("Please Enter the Email".translate(context));
      return;
    }
    if (phoneText.text.isEmpty) {
      showErrorToastMessage("Please Enter the PhoneNo".translate(context));
      return;
    }
    if (residencyType.isEmpty) {
      showErrorToastMessage(
          "Please select Nationality/Residency".translate(context));
      return;
    }
    if (fullAddressText.text.isEmpty) {
      showErrorToastMessage("Please Enter the full address".translate(context));
      return;
    }
    if (identityType.isEmpty) {
      showErrorToastMessage("Please select Identity Type".translate(context));
      return;
    }
    if (selectedImage.isEmpty) {
      showErrorToastMessage("Please Add the Images");
      return;
    }
    if (!isChecked) {
      showErrorToastMessage("Please accept Terms and Condition ");
      return;
    }

    context.read<RequestToBecomeHostCubit>().requestToHost(
        email: emailText.text,
        fName: firstNameText.text,
        lName: lastNameText.text,
        companyName: companyNameText.text,
        commercialName: commercialNumberText.text,
        countryCode: selectedCountry,
        residencyType: residencyType,
        identityType: identityType,
        identityImage: selectedImagebase64,
        fullAddress: fullAddressText.text);
  }

  Widget _inputField({
    required String label,
    required TextEditingController controller,
    required TextInputType keyboardType,
    String? hint,
    IconData? prefixIcon,
    bool isRequired = true,
    String? Function(String?)? validator,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    final accent = getColorBasedOnActiveModuleId();
    final fieldFill = notifires.getBoxColor;
    final borderNormal = notifires.getgreycolor2.withValues(alpha: 0.45);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Text(label,
              style: regular3(context).copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: notifires.getGrey3whiteColor)),
          if (isRequired)
            Text(' *',
                style: regular3(context)
                    .copyWith(fontSize: 12.5, color: redColor)),
        ]),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          readOnly: readOnly,
          onTap: onTap,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: validator,
          textCapitalization: keyboardType == TextInputType.emailAddress
              ? TextCapitalization.none
              : TextCapitalization.words,
          style: regular2(context),
          cursorWidth: 1.0,
          cursorColor: accent,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                regular3(context).copyWith(color: notifires.getGrey3whiteColor),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon,
                    color: notifires.getGrey3whiteColor, size: 20)
                : null,
            filled: true,
            fillColor: fieldFill,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: borderNormal, width: 1.4),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: accent, width: 2.0),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: redColor, width: 1.4),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: redColor, width: 2.0),
            ),
            errorStyle:
                regular3(context).copyWith(color: redColor, fontSize: 11),
          ),
        ),
      ],
    );
  }

  Widget _labelWrap({
    required String label,
    required Widget child,
    bool isRequired = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Text(label,
              style: regular3(context).copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: notifires.getGrey3whiteColor)),
          if (isRequired)
            Text(' *',
                style: regular3(context)
                    .copyWith(fontSize: 12.5, color: redColor)),
        ]),
        const SizedBox(height: 7),
        child,
      ],
    );
  }

  Widget _stepBadge(int number) {
    return Container(
      height: 26,
      width: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: getColorBasedOnActiveModuleId(),
      ),
      alignment: Alignment.center,
      child: Text(
        '$number',
        style: plusJakartaSemiBold(context)
            .copyWith(color: whiteColor, fontSize: 12),
      ),
    );
  }

  Widget _sectionHeader(
      {required int step,
      required IconData icon,
      required String title,
      required String subtitle}) {
    return Row(
      children: [
        Container(
          height: 44,
          width: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: getColorBasedOnActiveModuleId().withValues(alpha: 0.10),
          ),
          child: Icon(icon, color: getColorBasedOnActiveModuleId(), size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: plusJakartaSemiBold(context).copyWith(fontSize: 15)),
              Text(subtitle,
                  style: regular2(context).copyWith(
                      color: notifires.getGrey3whiteColor, fontSize: 12)),
            ],
          ),
        ),
        _stepBadge(step),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: notifires.getBoxColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: child,
    );
  }

  Widget _dividerRow() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Divider(
          color: notifires.getgreycolor2.withValues(alpha: 0.20),
          thickness: 1,
        ),
      );

  Widget _personalSection() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            step: 1,
            icon: Icons.person_outline_rounded,
            title: "Personal Information".translate(context),
            subtitle: "Tell us who you are".translate(context),
          ),
          _dividerRow(),
          Row(
            children: [
              Expanded(
                child: _inputField(
                  label: "First Name".translate(context),
                  hint: "John",
                  controller: firstNameText,
                  keyboardType: TextInputType.name,
                  prefixIcon: Icons.badge_outlined,
                  validator: (value) =>
                      isValidName(value!) ? null : 'Invalid'.translate(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _inputField(
                  label: "Last Name".translate(context),
                  hint: "Doe",
                  controller: lastNameText,
                  keyboardType: TextInputType.name,
                  prefixIcon: Icons.badge_outlined,
                  validator: (value) =>
                      isValidName(value!) ? null : 'Invalid'.translate(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _inputField(
            label: "Email Address".translate(context),
            hint: "you@example.com",
            controller: emailText,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.mail_outline_rounded,
            validator: (value) => validateEmail(value!, context),
          ),
          const SizedBox(height: 16),
          _labelWrap(
            label: "Phone Number".translate(context),
            child: IntelPhoneFieldRefs(
              defultcountry: defaultCountry,
              selectedcountry: selectedCountry,
              textEditingControllerCommons: phoneText,
              oncountryChanged: (number) {
                phoneText.clear();
                selectedCountry = number.dialCode;
                defaultCountry = number.code;
                setState(() {});
              },
              onChanged: (value) {
                int expectedLength = phoneLengths[defaultCountry] ?? 10;
                if (value!.number.length > expectedLength) {
                  phoneText.text = value.number.substring(0, expectedLength);
                  phoneText.selection = TextSelection.fromPosition(
                      TextPosition(offset: phoneText.text.length));
                }
                return null;
              },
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _businessSection() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            step: 2,
            icon: Icons.business_center_outlined,
            title: "Business Details".translate(context),
            subtitle: "Optional — skip if individual".translate(context),
          ),
          _dividerRow(),
          _inputField(
            label: "Company Name".translate(context),
            hint: "Company Name".translate(context),
            controller: companyNameText,
            keyboardType: TextInputType.name,
            prefixIcon: Icons.domain_outlined,
            isRequired: false,
          ),
          const SizedBox(height: 16),
          _inputField(
            label: "Commercial Number".translate(context),
            hint: "Commercial Number".translate(context),
            controller: commercialNumberText,
            keyboardType: TextInputType.name,
            prefixIcon: Icons.store_mall_directory_outlined,
            isRequired: false,
          ),
        ],
      ),
    );
  }

  Widget _verificationSection() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            step: 3,
            icon: Icons.verified_user_outlined,
            title: "Verification".translate(context),
            subtitle: "Address & identity proof".translate(context),
          ),
          _dividerRow(),
          _labelWrap(
            label: "Nationality / Residency".translate(context),
            child: CustomDropdown(
              options: const ["Citizenship", "Residence"],
              onSelected: (value) {
                residencyType = value.toString();
                setState(() {});
              },
              checkmarkColor: acentColor,
            ),
          ),
          const SizedBox(height: 16),

          _labelWrap(
            label: "Full Address".translate(context),
            child: FormField(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) {
                if (fullAddressText.text.isEmpty) {
                  return 'Please enter the address'.translate(context);
                }
                return null;
              },
              builder: (state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: notifires.getBoxColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: state.hasError
                              ? redColor
                              : notifires.getgreycolor2.withValues(alpha: 0.45),
                          width: 1.2,
                        ),
                      ),
                      child: GooglePlaceAutoCompleteTextField(
                        focusNode: _focusNode,
                        textStyle: regular3(context),
                        boxDecoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textEditingController: fullAddressText,
                        googleAPIKey: Config.googleKey,
                        countries: null,
                        inputDecoration: InputDecoration(
                          fillColor: notifires.getBoxColor,
                          prefixIcon: Icon(Icons.location_on_outlined,
                              color: notifires.getGrey3whiteColor),
                          hintText: "Search your address...".translate(context),
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 16, horizontal: 14),
                          hintStyle: regular3(context),
                          border: InputBorder.none,
                        ),
                        isLatLngRequired: true,
                        getPlaceDetailWithLatLng: (Prediction prediction) {
                          _focusNode.unfocus();
                          state.didChange(fullAddressText);
                          setState(() {});
                        },
                        itemClick: (Prediction prediction) {
                          fullAddressText.text = prediction.description!;
                          fullAddressText.selection =
                              TextSelection.fromPosition(TextPosition(
                                  offset: prediction.description!.length));
                          _focusNode.unfocus();
                          setState(() {});
                        },
                        itemBuilder: (context, index, Prediction prediction) {
                          return Container(
                            color: notifires.getboxcolor,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            child: Row(
                              children: [
                                Icon(Icons.location_on_outlined,
                                    color: notifires.getgreycolor2, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(prediction.description ?? "",
                                      style: regular3(context)),
                                ),
                              ],
                            ),
                          );
                        },
                        seperatedBuilder: Divider(
                          color:
                              notifires.getgreycolor2.withValues(alpha: 0.20),
                          height: 1,
                        ),
                      ),
                    ),
                    if (state.hasError)
                      Padding(
                        padding: const EdgeInsets.only(top: 6, left: 12),
                        child: Text(state.errorText!,
                            style: regular3(context)
                                .copyWith(color: redColor, fontSize: 11)),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          // Identity type
          _labelWrap(
            label: "Identity Type".translate(context),
            child: CustomDropdown(
              options: [
                "Passport".translate(context),
                "Driver License".translate(context)
              ],
              onSelected: (value) {
                identityType = value.toString();
                setState(() {});
              },
              checkmarkColor: acentColor,
              identityTyoe: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _identityImageSection() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            step: 4,
            icon: Icons.insert_photo_outlined,
            title: "Identity Document".translate(context),
            subtitle: "Upload a clear photo of your ID".translate(context),
          ),
          _dividerRow(),
          // Upload buttons
          Row(
            children: [
              Expanded(
                child: _uploadButton(
                  icon: Icons.photo_library_outlined,
                  label: "Gallery".translate(context),
                  onTap: () async {
                    try {
                      var image = await ImagePicker()
                          .pickImage(source: ImageSource.gallery);
                      if (image == null) return;
                      selectedImagebase64 =
                          await compressAndUploadImage(image.path, "Gallery");
                      selectedImage = image.path;
                      setState(() {});
                    } on PlatformException {
                      if (Platform.isIOS) {
                        showOpenAppSettingsDialog(
                            context,
                            "Gallery permission denied. Please go to settings and allow the Gallery."
                                .translate(context));
                      }
                    }
                  },
                ),
              ),
              if (!isWeb()) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: _uploadButton(
                    icon: Icons.camera_alt_outlined,
                    label: "Camera".translate(context),
                    onTap: () async {
                      try {
                        var image = await ImagePicker()
                            .pickImage(source: ImageSource.camera);
                        if (image == null) return;
                        selectedImagebase64 =
                            await compressAndUploadImage(image.path, "Camera");
                        selectedImage = image.path;
                        setState(() {});
                      } on PlatformException {
                        if (Platform.isIOS) {
                          showOpenAppSettingsDialog(context,
                              "Camera permission denied. Please go to settings and allow the Camera.");
                        }
                      }
                    },
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          // Preview
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: selectedImage.isEmpty
                ? _imagePlaceholder()
                : _imagePreviewWidget(),
          ),
        ],
      ),
    );
  }

  Widget _uploadButton(
      {required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: getColorBasedOnActiveModuleId().withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: getColorBasedOnActiveModuleId().withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: getColorBasedOnActiveModuleId(), size: 20),
            const SizedBox(width: 8),
            Text(label,
                style: regular3(context).copyWith(
                    color: getColorBasedOnActiveModuleId(),
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      key: const ValueKey('placeholder'),
      height: 160,
      width: double.infinity,
      decoration: BoxDecoration(
        color: notifires.getbgcolor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: notifires.getgreycolor2.withValues(alpha: 0.25),
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.credit_card_outlined,
              size: 48, color: notifires.getGrey3whiteColor),
          const SizedBox(height: 8),
          Text(
            "No image selected".translate(context),
            style:
                regular3(context).copyWith(color: notifires.getGrey3whiteColor),
          ),
        ],
      ),
    );
  }

  Widget _imagePreviewWidget() {
    return Stack(
      key: const ValueKey('preview'),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.file(
            File(selectedImage),
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _imagePlaceholder(),
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: GestureDetector(
            onTap: () {
              selectedImage = '';
              selectedImagebase64 = '';
              setState(() {});
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _termsRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          height: 24,
          width: 24,
          child: Checkbox(
            activeColor: getColorBasedOnActiveModuleId(),
            value: isChecked,
            onChanged: (bool? newValue) {
              setState(() => isChecked = newValue!);
            },
            checkColor: whiteColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
            side: BorderSide(color: notifires.getGrey3whiteColor, width: 1.5),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: () {
              showModalBottomSheet(
                useRootNavigator: true,
                backgroundColor: notifires.getbgcolor,
                isScrollControlled: true,
                useSafeArea: true,
                context: context,
                builder: (BuildContext context) {
                  return StaticPageScreen(
                    data:
                        "Terms of Service for Vehicle Owner".translate(context),
                  );
                },
              );
            },
            child: Text.rich(
              TextSpan(
                text: "By submitting, you agree to the".translate(context),
                style: regular3(context).copyWith(fontSize: 13),
                children: [
                  TextSpan(text: '  '),
                  TextSpan(
                    text: 'Terms & Conditions'.translate(context),
                    style: regular3(context).copyWith(
                      color: getColorBasedOnActiveModuleId(),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                      decorationColor: getColorBasedOnActiveModuleId(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    final themeAccent = getColorBasedOnActiveModuleId();

    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: AppBar(
        backgroundColor: notifires.getbgcolor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: GestureDetector(
          onTap: goBack,
          child: Container(
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: notifires.getBoxColor,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(Icons.arrow_back_ios_new_rounded,
                size: 16, color: notifires.getGrey3whiteColor),
          ),
        ),
        centerTitle: true,
        title: Text(
          "Become a Host".translate(context),
          style: plusJakartaSemiBold(context).copyWith(fontSize: 17),
        ),
      ),
      body: BlocListener<RequestToBecomeHostCubit, RequestHostState>(
        listener: (context, state) {
          if (state is RequestHostLoading) {
            Widgets.showLoader(context);
          } else if (state is RequestHostSuccess) {
            Widgets.hideLoder(context);
            showToastMessage(state.massege);
            goBack();
          } else if (state is RequestHostFailed) {
            Widgets.hideLoder(context);
            showErrorToastMessage(state.error);
          }
        },
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: Dimensions.containerWidth,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  themeAccent,
                                  themeAccent.withValues(alpha: 0.78),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: themeAccent.withValues(alpha: 0.30),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  height: 54,
                                  width: 54,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: whiteColor.withValues(alpha: 0.15),
                                    border: Border.all(
                                        color:
                                            whiteColor.withValues(alpha: 0.35)),
                                  ),
                                  child: Icon(Icons.workspace_premium_outlined,
                                      color: whiteColor, size: 26),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Request to Become a Host"
                                            .translate(context),
                                        style: plusJakartaSemiBold(context)
                                            .copyWith(
                                                color: whiteColor,
                                                fontSize: 16),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "Complete the form to get verified and start earning."
                                            .translate(context),
                                        style: regular2(context).copyWith(
                                            color: whiteColor.withValues(
                                                alpha: 0.85),
                                            fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          _personalSection(),
                          const SizedBox(height: 14),
                          _businessSection(),
                          const SizedBox(height: 14),
                          _verificationSection(),
                          const SizedBox(height: 14),
                          _identityImageSection(),
                          const SizedBox(height: 20),
                          _termsRow(),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // ── sticky submit ─────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              decoration: BoxDecoration(
                color: notifires.getbgcolor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: Text(
                    "Submit Request".translate(context),
                    style: plusJakartaSemiBold(context)
                        .copyWith(color: whiteColor, fontSize: 15),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeAccent,
                    foregroundColor: whiteColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String detectImageFormat(Uint8List bytes) {
    if (bytes.length > 4) {
      if (bytes[0] == 0xFF && bytes[1] == 0xD8) {
        return 'jpeg';
      } else if (bytes[0] == 0x89 && bytes[1] == 0x50) {
        return 'png';
      }
    }
    return 'jpeg';
  }
}
