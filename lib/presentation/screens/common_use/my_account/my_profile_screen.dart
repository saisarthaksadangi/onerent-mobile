import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/profile/profile_cubit.dart';
import '../../../../core/extensions/workspace.dart';
import '../../../../core/services/data_store.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../../domain/entities/login_model.dart';
import '../../../../domain/entities/login_model.dart' as logmod;
import '../../../cubits/auth/otp_cubits.dart';
import '../../../widgets/user/custom_text_form_field.dart';
import '../../../widgets/user/form_validation.dart';
import '../../../widgets/user/project_bar.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../auth/email_update_screen.dart';
import '../../auth/phone_update_screen.dart';

class MyProfile extends StatefulWidget {
  final bool fromSummary;
  const MyProfile({super.key, this.fromSummary = false});

  @override
  State<MyProfile> createState() => _MyProfileState();
}

class _MyProfileState extends State<MyProfile> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController firstNameText = TextEditingController();
  final TextEditingController lastNameText = TextEditingController();
  final TextEditingController phoneText = TextEditingController();
  final TextEditingController emailText = TextEditingController();
  final TextEditingController dobText = TextEditingController();
  final TextEditingController languageText = TextEditingController();
  final TextEditingController descriptionsText = TextEditingController();

  String? selectedCountryDrop;
  String selectedIdentityImage = "";
  String? imageUrl;
  List listCountry = [];

  @override
  void initState() {
    super.initState();
    notifires = ColorNotifires();
    getUserDataLocallyToHandleTheState(context);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final json = await DefaultAssetBundle.of(context)
          .loadString("assets/json/countries.json");
      listCountry = jsonDecode(json);

      _setUserData();
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    firstNameText.dispose();
    lastNameText.dispose();
    phoneText.dispose();
    emailText.dispose();
    dobText.dispose();
    languageText.dispose();
    descriptionsText.dispose();
    super.dispose();
  }

  void _setUserData() {
    if (loginModel == null || loginModel!.data == null) return;
    final data = loginModel!.data!;
    firstNameText.text = data.firstName ?? "";
    lastNameText.text = data.lastName ?? "";
    emailText.text = data.email ?? "";
    descriptionsText.text = data.intro ?? "";
    languageText.text = data.langauge ?? "";
    phoneText.text = data.phone ?? "";
    dobText.text = data.birthdate ?? "";
    selectedCountryDrop = data.country;
    selectedCountry = data.phoneCountry ?? "";
    defaultCountry = data.defaultCountry;
    context.read<SetCountryCubit>().setCountry(
        dialCode: data.phoneCountry ?? "+91", countryCode: data.defaultCountry);
    myImage = data.profileImage?['url'] ?? "";
    imageUrl = data.identityImage?['url'];
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: SizedBox(
        width: Dimensions.containerWidth,
        child: Scaffold(
          backgroundColor: notifires.getbgcolor,
          extendBodyBehindAppBar: true,
          appBar: CustomAppBars(
            titleColor: whiteColor,
            backgroundColor: getColorBasedOnActiveModuleId(),
            title: 'Profile'.translate(context),
            onBackButtonPressed: () => Navigator.pop(context),
          ),
          body: BlocBuilder<MyProfileCubit, MyProfileState>(
            builder: (context, state) {
              _handleBlocState(state);
              return _buildForm(context);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.zero,
      child: Form(
        key: _formKey,
        child: BlocListener<OtpCubits, OtpVerifyState>(
          listener: (context, state) {
            if (state is OtpSuccess) {
              emailText.text = loginModel?.data?.email ?? "";
              phoneText.text = loginModel?.data?.phone ?? "";

              context.read<SetCountryCubit>().setCountry(
                  dialCode: selectedCountry =
                      loginModel?.data?.phoneCountry ?? "+91",
                  countryCode:
                      loginModel?.data?.defaultCountry?.toString() ?? "IN");
              context.read<OtpCubits>().clear();
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 130),
              _buildProfileImage(context),
              Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFirstNameField(),
                    _spacer(),
                    _buildLastNameField(),
                    _spacer(),
                    _buildPhoneField(context),
                    _spacer(),
                    _buildEmailField(context),
                    const SizedBox(height: 48),
                    _buildUpdateButton(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileImage(BuildContext context) {
    return Stack(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              children: [
                Container(
                  height: 120,
                  width: 120,
                  decoration: BoxDecoration(
                    color: whiteColor,
                    borderRadius: BorderRadius.circular(70),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(70),
                      child: myImage.isEmpty
                          ? CircleAvatar(
                              radius: 96,
                              child: Icon(Icons.person,
                                  size: 65, color: blackColor),
                            )
                          : myNetworkImageFitWidth(
                              context.watch<UserCubit>().state.myImage,
                              BoxFit.cover),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: selectImagePopup(context),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFirstNameField() => TextFieldRefs(
        txt: 'First Name'.translate(context),
        icons: Icon(Icons.person, color: getColorBasedOnActiveModuleId()),
        textEditingControllerCommon: firstNameText,
        inputType: TextInputType.text,
        validator: (v) =>
            isValidName(v ?? '') ? null : 'Name is invalid'.translate(context),
        inputAlignment: TextAlign.start,
      );

  Widget _buildLastNameField() => TextFieldRefs(
        txt: 'Last Name'.translate(context),
        icons: Icon(Icons.person, color: getColorBasedOnActiveModuleId()),
        textEditingControllerCommon: lastNameText,
        inputType: TextInputType.text,
        validator: (v) =>
            isValidName(v ?? '') ? null : 'Name is invalid'.translate(context),
        inputAlignment: TextAlign.start,
      );

  Widget _buildPhoneField(BuildContext context) {
    return BlocBuilder<SetCountryCubit, SetCountryState>(
        builder: (context, state) {
      return Stack(
        children: [
          AbsorbPointer(
            child: IgnorePointer(
              ignoring: true,
              child: IntelPhoneFieldRefs(
                key: ValueKey(state.countryCode),
                defultcountry: state.countryCode,
                isenable: true,
                readOnly: true,
                textEditingControllerCommons: phoneText,
                selectedcountry: state.dialCode,
              ),
            ),
          ),
          Positioned(
            right: 10,
            top: 0,
            bottom: 0,
            child: InkWell(
              onTap: () {
                isNumeric == false;
                context.read<SetCountryCubit>().setCountry(
                    dialCode: loginModel?.data?.phoneCountry ?? "+91",
                    countryCode: loginModel?.data?.defaultCountry ?? "IN");
                goTo(PhoneUpdateScreen());
              },
              child: SvgPicture.asset(
                "assets/images/editIcon.svg",
                width: 20,
                height: 20,
              ),
            ),
          )
        ],
      );
    });
  }

  Widget _buildEmailField(BuildContext context) => Stack(
        children: [
          IgnorePointer(
            ignoring: true,
            child: TextFieldRefs(
              readOnly: true,
              txt: 'Email'.translate(context),
              icons: Icon(Icons.email, color: getColorBasedOnActiveModuleId()),
              textEditingControllerCommon: emailText,
              inputType: TextInputType.emailAddress,
              validator: (v) => validateEmail(v ?? '', context),
              inputAlignment: TextAlign.start,
            ),
          ),
          Positioned(
            right: 10,
            top: 0,
            bottom: 0,
            child: InkWell(
              onTap: () => goTo(const EmailUpdateScreen()),
              child: SvgPicture.asset(
                "assets/images/editIcon.svg",
                width: 20,
                height: 20,
              ),
            ),
          )
        ],
      );

  Widget _buildUpdateButton(BuildContext context) => CustomsButtons(
        onPressed: () =>
            context.read<MyProfileCubit>().updateProfile(map: _profileMap()),
        text: "Update".translate(context),
        backgroundColor: getColorBasedOnActiveModuleId(),
        icon: Icons.update,
      );

  SizedBox _spacer() => const SizedBox(height: 15);

  void _handleBlocState(MyProfileState state) {
    if (state is MyProfileLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Widgets.showLoader(context);
      });
    } else if (state is UploadImageSuccess) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Widgets.hideLoder(context);
        loginModel!.data!.profileImageSetter = state.image;
        myImage = state.image;
        context.read<UserCubit>().updateImage("$myImage");
        UserData().saveLoginData("UserData", jsonEncode(loginModel!.toJson()));
        context.read<MyProfileCubit>().clear();
      });
    } else if (state is MyProfileSuccess) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Widgets.hideLoder(context);
        loginModel = LoginModel(
            data:
                logmod.Data.fromJson(state.updateProfile.data!.user!.toJson()));
        UserData().saveLoginData("UserData", jsonEncode(loginModel!.toJson()));

        context.read<UserCubit>().updateName(
            "${loginModel?.data?.firstName} ${loginModel?.data?.lastName}");
        context.read<MyProfileCubit>().clear();
        if (widget.fromSummary) {
          goBack();
        }
      });
    } else if (state is MyProfileFailed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Widgets.hideLoder(context);
        showErrorToastMessage(state.error);
        context.read<MyProfileCubit>().clear();
      });
    }
  }

  Map<String, dynamic> _profileMap() => {
        "email": emailText.text,
        "first_name": firstNameText.text,
        "last_name": lastNameText.text,
        "phone_country": selectedCountry,
        "phone": phoneText.text,
        "birthdate": dobText.text,
        "intro": descriptionsText.text,
        "langauge": languageText.text,
        "country": selectedCountryDrop ?? "",
        "identity_image": identityBase64 ?? ""
      };

  Widget selectImagePopup(BuildContext context) => PopupMenuButton<int>(
        color: Colors.white,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        offset: const Offset(0, 45),
        itemBuilder: (_) => [
          PopupMenuItem(
            onTap: () async => await _pickImage(ImageSource.camera),
            child: Row(
              children: [
                const Icon(Icons.photo_camera, color: Colors.blueAccent),
                const SizedBox(width: 10),
                Text(
                  "Select with Camera".translate(context),
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          PopupMenuItem(
            onTap: () async => await _pickImage(ImageSource.gallery),
            child: Row(
              children: [
                const Icon(Icons.photo_library, color: Colors.deepPurple),
                const SizedBox(width: 10),
                Text(
                  "Select with Gallery".translate(context),
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
          ),
          child: SvgPicture.asset(
            "assets/images/edit_image-icon.svg",
            height: 28,
            width: 28,
          ),
        ),
      );

  Future<void> _pickImage(ImageSource source) async {
    try {
      final image = await ImagePicker().pickImage(source: source);
      if (image != null) await _compressAndUpload(image.path);
    } on PlatformException {
      if (Platform.isIOS) {
        showOpenAppSettingsDialog(context,
            "Permission denied. Please go to settings and allow access.");
      }
    }
  }

  Future<void> _compressAndUpload(String path) async {
    final file = File(path);
    final size = await file.length();
    final quality = size > 1024 * 1024 ? 50 : 85;

    final compressed = await FlutterImageCompress.compressWithFile(
      path,
      quality: quality,
      minWidth: 800,
      minHeight: 600,
    );

    if (compressed == null) return;
    final base64Image = base64Encode(compressed);
    final format = _detectFormat(compressed);

    context
        .read<MyProfileCubit>()
        .uploadProfileImage(image: "data:image/$format;base64,$base64Image");
  }

  String _detectFormat(List<int> data) {
    if (data.length > 8) {
      if (data[0] == 0xFF && data[1] == 0xD8) return 'jpeg';
      if (data[0] == 0x89 && data[1] == 0x50) return 'png';
    }
    return 'jpeg';
  }

  void identityMethod(BuildContext context, GlobalKey<FormState> formKey,
      {selectedCountryDrop, identityBase64}) async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file == null) return;

      selectedIdentityImage = file.path;
      if (mounted) setState(() {});

      final bytes = await File(file.path).readAsBytes();
      final quality = bytes.length > 1024 * 1024 ? 50 : 85;

      final compressed =
          await FlutterImageCompress.compressWithList(bytes, quality: quality);

      final base64Image = base64Encode(compressed);
      final format = _detectFormat(compressed);

      identityBase64 = "data:image/$format;base64,$base64Image";

      if (!mounted) return;
      context.read<MyProfileCubit>().updateProfile(map: _profileMap());
    } on PlatformException {
      if (Platform.isIOS) {
        showOpenAppSettingsDialog(context,
            "Photo permission denied. Please go to settings and allow the Photo.");
      }
    }
  }
}
