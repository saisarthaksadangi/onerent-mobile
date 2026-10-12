import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:signature/signature.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/staticPage/static_pages_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/booking/booking_cubit.dart';
 import 'package:unibooker_classify/presentation/cubits/user/home/bottom_bar_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/seller/orders/orders_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/seller/orders/signature_cubit.dart';
import 'package:unibooker_classify/presentation/screens/common_use/my_account/static_page_screen.dart';
import 'package:unibooker_classify/presentation/screens/user/bookings/e_reciept.dart';
import 'package:unibooker_classify/presentation/screens/seller/host_ereciept.dart';
import '../../../../core/extensions/workspace.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../domain/entities/booking_model.dart';
import '../../../../domain/entities/digital_singnature_model.dart';
import '../../../widgets/user/project_bar.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../user/bookings/booking_list_wiget.dart';
import 'booking_agreement_pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class DigitalSignatureScreen extends StatefulWidget {
  final Bookings bookings;
  final VoidCallback onGoBack;

  const DigitalSignatureScreen(
      {super.key, required this.bookings, required this.onGoBack});

  @override
  State<DigitalSignatureScreen> createState() => _DigitalSignatureScreenState();
}

class _DigitalSignatureScreenState extends State<DigitalSignatureScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _pageController.dispose();
    userSignController.dispose();
    vendorSignController.dispose();
    super.dispose();
  }

  final SignatureController userSignController = SignatureController(
    penStrokeWidth: 5.0,
    penColor: blackColor,
    exportBackgroundColor: whiteColor,
    exportPenColor: blackColor,
  );
  final SignatureController vendorSignController = SignatureController(
    penStrokeWidth: 5.0,
    penColor: blackColor,
    exportBackgroundColor: whiteColor,
    exportPenColor: blackColor,
  );
  String? _userSignatureUrl;
  String? _vendorSignatureUrl;
  bool _userSigned = false;
  bool _vendorSigned = false;
  List<String> imageUrls = [];
  SignatureData? signatureData;
  String termsContent = "";

  Future<void> saveSignature({
    required SignatureController controller,
    required String type, // 'user' or 'vendor'
  }) async {
    if (controller.isEmpty) {
      showErrorToastMessage("$type signature is empty!");
      return;
    }

    try {
      final bytes = await controller.toPngBytes();

      if (bytes == null) {
        showErrorToastMessage("Failed to convert $type signature to image.");
        return;
      }

      final base64Image = 'data:image/jpeg;base64,${base64Encode(bytes)}';

      final payload = {
        'booking_id': "${widget.bookings.id}",
        'signature_type': type,
        'signature_image': base64Image,
      };

      context.read<SignatureCubit>().uploadSignature(postData: payload);
    } catch (e) {
      showErrorToastMessage("Error saving $type signature: $e");
    }
  }

  Future<void> generatePDF() async {
    if (!_userSigned || !_vendorSigned) {
      showErrorToastMessage("Both signatures are required");
      return;
    }
    Widgets.showLoader(context);

    // Fetch signature images
    final userSignatureResponse = await http.get(Uri.parse(_userSignatureUrl!));
    final vendorSignatureResponse =
        await http.get(Uri.parse(_vendorSignatureUrl!));

    if (userSignatureResponse.statusCode != 200 ||
        vendorSignatureResponse.statusCode != 200) {
      showErrorToastMessage("Failed to load signature images.");
      Widgets.hideLoder(context);

      return;
    }

    final userSignature = pw.MemoryImage(userSignatureResponse.bodyBytes);
    final vendorSignature = pw.MemoryImage(vendorSignatureResponse.bodyBytes);

    // Fetch logo
    final logoBytes = await rootBundle.load(onlyAppIcon);
    final logoImage = pw.MemoryImage(logoBytes.buffer.asUint8List());

    // Fetch vehicle interior images
    List<pw.MemoryImage> vehicleImages = [];
    for (String imageUrl in imageUrls) {
      final response = await http.get(Uri.parse(imageUrl));
      if (response.statusCode == 200) {
        vehicleImages.add(pw.MemoryImage(response.bodyBytes));
      } else {
        showErrorToastMessage("Failed to load vehicle image: $imageUrl");
        Widgets.hideLoder(context);
        return;
      }
    }

    final pdf = BookingAgreementPdfBuilder(
      bookings: widget.bookings,
      termsContent: termsContent,
      logoImage: logoImage,
      userSignature: userSignature,
      vendorSignature: vendorSignature,
      vehicleImages: vehicleImages,
    ).build();

    Directory? directory;
    if (Platform.isAndroid) {
      directory = await getExternalStorageDirectory();
    } else if (Platform.isIOS) {
      directory = await getApplicationDocumentsDirectory();
    }

    if (directory != null) {
      final file = File(
          "${directory.path}/booking_${widget.bookings.token ?? 'unknown'}.pdf");
      await file.writeAsBytes(await pdf.save());
      Widgets.hideLoder(context);

      // FIX: open_filex instead of open_file
      await OpenFilex.open(file.path);
    } else {
      Widgets.hideLoder(context);
      showErrorToastMessage("Failed to save PDF: Unable to access storage.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: CustomAppBars(
        title: 'Booking Agreement'.translate(context),
        backgroundColor: getColorBasedOnActiveModuleId(),
        iconColor: whiteColor,
        titleColor: whiteColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (index) {
            setState(() {
              _currentPage = index;
            });
          },
          children: [
            BlocBuilder<StaticPagesCubit, StaticPagesState>(
                builder: (context, state) {
              if (state is StaticPageSuccessState) {
                termsContent = state.staticModel.data!.staticPage!.content ??
                    'Content not available';
              }
              return StaticPageScreen(
                data: "Terms & Conditions for Item Delivery",
                hideAppbar: true,
              );
            }),
            context.read<IsHostModeCubit>().state == true
                ? HostEreciept(
                    bookings: widget.bookings,
                    fromPropBooking: false,
                    hideAppbar: true,
                  )
                : EReceiptScreen(
                    bookings: widget.bookings,
                    fromPropBooking: false,
                    hideAppbar: true,
                  ),
            BlocBuilder<SignatureCubit, AddSignatureState>(
                builder: (context, state) {
              if (state is UploadSignatureLoadingState) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  Widgets.showLoader(context);
                });
              }
              if (state is SignatureSuccessState) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  Widgets.hideLoder(context);
                });
                signatureData = state.signatureDataResponse.data;
                _userSigned = signatureData!.userSigned == 1;
                _vendorSigned = signatureData!.vendorSigned == 1;
                _userSignatureUrl = signatureData!.userSignatureUrl?.url ?? '';
                _vendorSignatureUrl =
                    signatureData!.vendorSignatureUrl?.url ?? '';

                context.read<SignatureCubit>().clear();
              }
              if (state is UploadSignatureSuccessState) {
                final signatureData = state.signatureDataResponse.data;
                _userSigned = signatureData?.userSigned == 1;
                _vendorSigned = signatureData?.vendorSigned == 1;
                _userSignatureUrl = signatureData?.userSignatureUrl?.url ?? '';
                _vendorSignatureUrl =
                    signatureData?.vendorSignatureUrl?.url ?? '';

                if (context.read<IsHostModeCubit>().state) {
                  context.read<MyOrderCubit>().updateIsDeliverStatus(
                      bookingId: widget.bookings.id.toString());
                } else {
                  bookingAgrinmentuser = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    Widgets.hideLoder(context);
                    goBack();
                    showInteriorImageRequiredSheet(
                        context: context,
                        id: widget.bookings.id.toString(),
                        onGoBack: widget.onGoBack);
                  });
                }
              } else if (state is SignatureFailureState) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  Widgets.hideLoder(context);
                });
                showErrorToastMessage(state.error);
              }

              return BlocListener<MyOrderCubit, MyOrdersState>(
                listener: (context, state) {
                  if (state is IsDeliverSuccess &&
                      context.read<IsHostModeCubit>().state) {
                    Widgets.hideLoder(context);
                    Navigator.pop(context);
                  }
                },
                child: BlocListener<BookingCubit, BookingState>(
                  listener: (context, state) {
                    if (state is IsReceivedSuccess &&
                        !context.read<IsHostModeCubit>().state) {
                      Widgets.hideLoder(context);

                      goBack();
                    }
                  },
                  child: ListView(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${widget.bookings.userName} ${"(Renter) Signature".translate(context)}:"
                                .translate(context),
                            style: heading2Grey1(context),
                          ),
                          const SizedBox(height: 10),
                          AbsorbPointer(
                            absorbing: context.read<IsHostModeCubit>().state,
                            child: Container(
                              padding: EdgeInsets.all(30),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: grey3),
                                  color: whiteColor),
                              child: context.read<IsHostModeCubit>().state ||
                                      _userSigned
                                  ? _userSignatureUrl != null ||
                                          (_userSignatureUrl ?? "").isNotEmpty
                                      ? SizedBox(
                                          height: 300,
                                          width: double.infinity,
                                          child: myNetworkImageWithFit(
                                              _userSignatureUrl,
                                              BoxFit.contain))
                                      : Text(
                                          "Signature not provided"
                                              .translate(context),
                                          style: regular(context)
                                              .copyWith(color: grey2),
                                        )
                                  : Signature(
                                      controller: userSignController,
                                      height: 300,
                                      backgroundColor: Colors.white,
                                    ),
                            ),
                          ),
                          if (!context.read<IsHostModeCubit>().state &&
                              !_userSigned) ...[
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Expanded(
                                  child: CustomsButtons(
                                    text: "Clear",
                                    backgroundColor: notifires.getBaseColor,
                                    textColor: notifires.getGrey1whiteColor,
                                    onPressed: () {
                                      userSignController.clear();
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: CustomsButtons(
                                    backgroundColor:
                                        getColorBasedOnActiveModuleId(),
                                    text: "Accept",
                                    onPressed: () {
                                      if (userSignController.isEmpty) {
                                        showErrorToastMessage(
                                            "Please Sign the terms and Conditions");
                                        return;
                                      }

                                      showDialog<void>(
                                        context: context,
                                        builder: (BuildContext context) {
                                          return AlertDialog(
                                            backgroundColor:
                                                notifires.getbgcolor,
                                            content: SingleChildScrollView(
                                              child: ListBody(
                                                children: <Widget>[
                                                  SizedBox(
                                                      height: 100,
                                                      child: Image.asset(
                                                          "assets/images/alert.png")),
                                                  const SizedBox(
                                                    height: 20,
                                                  ),
                                                  Icon(
                                                    Icons.error,
                                                    size: 32,
                                                    color:
                                                        getColorBasedOnActiveModuleId(),
                                                  ),
                                                  const SizedBox(
                                                    height: 10,
                                                  ),
                                                  Text(
                                                    "Are you sure you want to accept the terms and conditions?"
                                                        .translate(context),
                                                    textAlign: TextAlign.center,
                                                    style: regular2(context),
                                                  ),
                                                  // Text('Would you like to approve of this message?'),
                                                ],
                                              ),
                                            ),
                                            actions: <Widget>[
                                              Column(
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                          child: InkWell(
                                                              onTap: () {
                                                                Navigator.pop(
                                                                    context);
                                                              },
                                                              child: Container(
                                                                  margin:
                                                                      const EdgeInsets
                                                                          .only(
                                                                          left:
                                                                              8,
                                                                          right:
                                                                              8),
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          10),
                                                                  decoration: BoxDecoration(
                                                                      border:
                                                                          Border.all(
                                                                              color: notifires
                                                                                  .getBaseColor),
                                                                      color: notifires
                                                                          .getBaseColor,
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              10)),
                                                                  child: Center(
                                                                      child:
                                                                          Text(
                                                                    "No".translate(
                                                                        context),
                                                                    style: plusJakartaBold(
                                                                        context),
                                                                  ))))),
                                                      Expanded(
                                                          child: InkWell(
                                                              onTap: () async {
                                                                Navigator.pop(
                                                                    context);
                                                                if (userSignController
                                                                    .isNotEmpty) {
                                                                  saveSignature(
                                                                    controller:
                                                                        userSignController,
                                                                    type:
                                                                        'user',
                                                                  );
                                                                }
                                                              },
                                                              child: Container(
                                                                  margin: const EdgeInsets
                                                                      .only(
                                                                      left: 8,
                                                                      right: 8),
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          10),
                                                                  decoration: BoxDecoration(
                                                                      border: Border.all(
                                                                          color:
                                                                              getColorBasedOnActiveModuleId()),
                                                                      color:
                                                                          getColorBasedOnActiveModuleId(),
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              10)),
                                                                  child: Center(
                                                                      child:
                                                                          Text(
                                                                    "Yes".translate(
                                                                        context),
                                                                    style: plusJakartaBold(
                                                                            context)
                                                                        .copyWith(
                                                                      color: Colors
                                                                          .white,
                                                                    ),
                                                                  ))))),
                                                    ],
                                                  ),
                                                  const SizedBox(
                                                    height: 8,
                                                  )
                                                ],
                                              )
                                            ],
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${widget.bookings.hostName} ${"(Owner) Signature".translate(context)}:"
                                .translate(context),
                            style: heading2Grey1(context),
                          ),
                          const SizedBox(height: 10),
                          AbsorbPointer(
                            absorbing: !context.read<IsHostModeCubit>().state,
                            child: Container(
                              padding: EdgeInsets.all(30),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: grey3),
                                  color: whiteColor),
                              child: !context.read<IsHostModeCubit>().state ||
                                      _vendorSigned
                                  ? _vendorSignatureUrl != null
                                      ? SizedBox(
                                          height: 300,
                                          width: double.infinity,
                                          child: myNetworkImageWithFit(
                                              _vendorSignatureUrl,
                                              BoxFit.contain))
                                      : Text(
                                          "Signature not provided"
                                              .translate(context),
                                          style: regular(context)
                                              .copyWith(color: grey2),
                                        )
                                  : Signature(
                                      controller: vendorSignController,
                                      height: 300,
                                      backgroundColor: whiteColor,
                                    ),
                            ),
                          ),
                          if (context.read<IsHostModeCubit>().state &&
                              !_vendorSigned) ...[
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Expanded(
                                  child: CustomsButtons(
                                    text: "Clear",
                                    textColor: notifires.getGrey1whiteColor,
                                    backgroundColor: notifires.getBaseColor,
                                    onPressed: () {
                                      vendorSignController.clear();
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: CustomsButtons(
                                    text: "Accept",
                                    backgroundColor:
                                        getColorBasedOnActiveModuleId(),
                                    onPressed: () {
                                      if (vendorSignController.isEmpty) {
                                        showErrorToastMessage(
                                            "Please Sign the terms and Conditions"
                                                .translate(context));
                                        return;
                                      }

                                      showDialog<void>(
                                        context: context,
                                        builder: (BuildContext context) {
                                          return AlertDialog(
                                            backgroundColor:
                                                notifires.getbgcolor,
                                            // title: Text('Are you sure?'.tr,style: TextStyle(color: CustomTheme.theamColor,fontSize: 16, fontFamily: FontStyles.gilroyMedium, fontWeight: FontWeight.w700),),
                                            content: SingleChildScrollView(
                                              child: ListBody(
                                                children: <Widget>[
                                                  SizedBox(
                                                      height: 100,
                                                      child: Image.asset(
                                                          "assets/images/alert.png")),
                                                  const SizedBox(
                                                    height: 20,
                                                  ),
                                                  Icon(
                                                    Icons.error,
                                                    size: 32,
                                                    color:
                                                        getColorBasedOnActiveModuleId(),
                                                  ),
                                                  const SizedBox(
                                                    height: 10,
                                                  ),
                                                  Text(
                                                    "Are you sure you want to deliver this vehicle and accept the terms and conditions?"
                                                        .translate(context),
                                                    textAlign: TextAlign.center,
                                                    style: plusJakartaRegular(
                                                        context),
                                                  ),
                                                  // Text('Would you like to approve of this message?'),
                                                ],
                                              ),
                                            ),
                                            actions: <Widget>[
                                              Column(
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                          child: InkWell(
                                                              onTap: () {
                                                                Navigator.pop(
                                                                    context);
                                                              },
                                                              child: Container(
                                                                  margin:
                                                                      const EdgeInsets
                                                                          .only(
                                                                          left:
                                                                              8,
                                                                          right:
                                                                              8),
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          10),
                                                                  decoration: BoxDecoration(
                                                                      border: Border.all(
                                                                          color: notifires
                                                                              .getBoxColor),
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              10)),
                                                                  child: Center(
                                                                      child:
                                                                          Text(
                                                                    "No".translate(
                                                                        context),
                                                                    style: heading3Grey1(
                                                                        context),
                                                                  ))))),
                                                      Expanded(
                                                          child: InkWell(
                                                              onTap: () async {
                                                                Navigator.pop(
                                                                    context);
                                                                if (vendorSignController
                                                                    .isNotEmpty) {
                                                                  saveSignature(
                                                                    controller:
                                                                        vendorSignController,
                                                                    type:
                                                                        'vendor',
                                                                  );
                                                                }
                                                              },
                                                              child: Container(
                                                                  margin: const EdgeInsets
                                                                      .only(
                                                                      left: 8,
                                                                      right: 8),
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          10),
                                                                  decoration: BoxDecoration(
                                                                      border: Border.all(
                                                                          color:
                                                                              getColorBasedOnActiveModuleId()),
                                                                      color:
                                                                          getColorBasedOnActiveModuleId(),
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              10)),
                                                                  child: Center(
                                                                      child:
                                                                          Text(
                                                                    "Yes".translate(
                                                                        context),
                                                                    style: heading3(
                                                                            context)
                                                                        .copyWith(
                                                                      color: Colors
                                                                          .white,
                                                                    ),
                                                                  ))))),
                                                    ],
                                                  ),
                                                  const SizedBox(
                                                    height: 8,
                                                  )
                                                ],
                                              )
                                            ],
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                      if (_userSigned && _vendorSigned) ...[
                        const SizedBox(height: 20),
                        CustomsButtons(
                          text: "Generate PDF".translate(context),
                          backgroundColor: getColorBasedOnActiveModuleId(),
                          onPressed: generatePDF,
                        ),
                      ],
                    ],
                  ),
                ),
              );
            })
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            if (_currentPage > 0)
              Expanded(
                child: CustomsButtons(
                  text: "Previous".translate(context),
                  backgroundColor: Colors.grey,
                  onPressed: () {
                    _pageController.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                ),
              ),
            if (_currentPage > 0) const SizedBox(width: 10),
            if (_currentPage < 2)
              Expanded(
                child: CustomsButtons(
                  text: "Next".translate(context),
                  backgroundColor: getColorBasedOnActiveModuleId(),
                  onPressed: () {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
