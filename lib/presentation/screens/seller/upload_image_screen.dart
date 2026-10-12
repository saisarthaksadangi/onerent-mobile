import 'dart:convert';
import 'dart:io';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/common_widgets.dart';
import '../../../core/extensions/workspace.dart';
import '../../../core/extensions/helper/dynamic_builder.dart';
import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';
import '../../cubits/seller/add_items/add_items_cubit.dart';
import '../../cubits/seller/add_items/edit_items_cubit.dart';
import '../../cubits/seller/add_items/upload_image_cubit.dart';
import '../../cubits/seller/home/dash_board_cubit.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';
import 'package:image_picker/image_picker.dart';
import '../../widgets/seller/see_image_full_screen.dart';
import 'bottom_bar_host.dart';
import 'common_widget_host.dart';
import 'image_upload_helpers.dart';
import 'items_host/editItems/edit_first_screen.dart';

class UploadImageScreen extends StatefulWidget {
  final VoidCallback? onNextButtonPressed;
  final VoidCallback? onBackButtonPressed;
  final ScreenMode mode;
  const UploadImageScreen(
      {super.key,
      this.onNextButtonPressed,
      required this.mode,
      this.onBackButtonPressed});
  @override
  State<UploadImageScreen> createState() => _UploadImageScreenState();
}

class _UploadImageScreenState extends State<UploadImageScreen> {
  List listDeleteImages = [];
  XFile? frontImage;
  List<XFile> galleryImageList = [];
  String? frontImageBase64;
  List galleryImageBase64List = [];
  XFile? docementsImage;
  String? frontImageBase64fordoec;

  @override
  void initState() {
    super.initState();
    resetState();
  }

  bool _imagesChanged = false;
  stateSetter(fn) => setState(() {});
  void resetState() {
    setState(() {
      frontImage = null;
      docementsImage = null;
      galleryImageList.clear();
    });
    if (widget.mode == ScreenMode.add) {
      item = null;
    }
  }

  bool checkUpdate = false;

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: plusJakartaSemiBold(context).copyWith(
            fontSize: 14,
            color: notifires.getwhiteblackColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: regular2(context).copyWith(
            fontSize: 11,
            color: notifires.getGrey1whiteColor,
            height: 1.35,
          ),
        ),
      ],
    );
  }

  Widget _buildPickerHeader(String label, Widget action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            label,
            style: plusJakartaSemiBold(context).copyWith(
              fontSize: 12,
              color: notifires.getwhiteblackColor,
            ),
          ),
        ),
        action,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
        backgroundColor: notifires.getbgcolor,
        appBar: PreferredSize(
            preferredSize: const Size.fromHeight(85),
            child: AppText(
              txt: "Upload your place photos".translate(context),
              backTap: () {
                if (widget.mode == ScreenMode.add) {
                  goToWithClear(HomeMainScreen(
                    initialIndex: 0,
                  ));
                } else if (widget.mode == ScreenMode.edit) {
                  goBack();
                }
              },
            )),
        body: BlocConsumer<AddImageCubit, AddImageState>(
            listener: (context, state) {
          if (state is AddImageLoading) {
            Widgets.showLoader(context);
          }
          if (state is AddImageSuccess) {
            Widgets.hideLoder(context);
            showToastMessage(state.msg);
            if (widget.mode == ScreenMode.add) {
              goToWithClear(HomeMainScreen(
                initialIndex: 0,
              ));

              context.read<DashBoardCubit>().clearState();
            } else if (widget.mode == ScreenMode.edit) {
              goBack();

              context.read<UpdateCheckCubit>().updateStep2(true);
            }
          } else if (state is AddImageFailed) {
            Widgets.hideLoder(context);

            showErrorToastMessage(state.error);
          }
        }, builder: (context, state) {
          return HostFlowBackground(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HostFlowHeroCard(
                  badge: widget.mode == ScreenMode.edit
                      ? 'Refresh visuals'.translate(context)
                      : 'Step 2 · Images'.translate(context),
                  title: 'Upload polished item photos'.translate(context),
                  subtitle:
                      'Keep the gallery clean, balanced, and easy to scan across small and large screens.'
                          .translate(context),
                  icon: Icons.photo_library_rounded,
                ),
                const SizedBox(height: 14),
                HostFlowSectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader(
                        'Primary media'.translate(context),
                        'Choose strong cover and document images with a crisp presentation.'
                            .translate(context),
                      ),
                      const SizedBox(height: 12),
                      _buildPickerHeader(
                        "Front Image".translate(context),
                        frontImagePopup("Change".translate(context)),
                      ),
                      const SizedBox(height: 10),
                      frontImagePopup(""),
                      const SizedBox(height: 14),
                      _buildPickerHeader(
                        "Document Image".translate(context),
                        docFrontImagePopup("Change".translate(context)),
                      ),
                      const SizedBox(height: 10),
                      docFrontImagePopup(""),
                    ],
                  ),
                ),
                if (item != null && item!.gallery!.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  HostFlowSectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader(
                          "Previous Gallery Images".translate(context),
                          'Manage your existing gallery before adding new photos.'
                              .translate(context),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          height: screenWidth < 380 ? 116 : 128,
                          decoration: BoxDecoration(
                            color: notifires.getbgcolor.withValues(alpha: .55),
                            borderRadius: BorderRadius.circular(18),
                            border:
                                Border.all(color: grey2.withValues(alpha: .5)),
                          ),
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            scrollDirection: Axis.horizontal,
                            itemCount: item!.gallery!.length,
                            itemBuilder: (itemBuilder, index) {
                              return Stack(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        top: 12, bottom: 12, left: 8),
                                    child: InkWell(
                                      onTap: () {
                                        goTo(SeeImageFullScreen(
                                            image: item!.gallery![index].url!));
                                      },
                                      child: SizedBox(
                                        width: screenWidth < 380 ? 92 : 104,
                                        child: Container(
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              border: Border.all(
                                                  color: grey2.withValues(
                                                      alpha: .5))),
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            child: Image.network(
                                              item!.gallery![index].url!,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                      right: 0,
                                      top: 8,
                                      child: InkWell(
                                          onTap: () {
                                            dialogExit(BuildContext context) {
                                              return showDialog<void>(
                                                context: context,
                                                builder:
                                                    (BuildContext context) {
                                                  return AlertDialog(
                                                    backgroundColor:
                                                        notifires.getbgcolor,
                                                    surfaceTintColor:
                                                        notifires.getbgcolor,
                                                    content:
                                                        SingleChildScrollView(
                                                      child: ListBody(
                                                        children: <Widget>[
                                                          const Icon(
                                                            Icons.error,
                                                            size: 60,
                                                            color: Colors.red,
                                                          ),
                                                          const SizedBox(
                                                              height: 8),
                                                          Text(
                                                              'Do you want to Delete Image?'
                                                                  .translate(
                                                                      context),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: smallHeadigAirBd
                                                                  .copyWith(
                                                                      color: notifires
                                                                          .getwhiteblackColor)),
                                                        ],
                                                      ),
                                                    ),
                                                    actions: <Widget>[
                                                      Column(
                                                        children: [
                                                          Row(
                                                            children: [
                                                              Expanded(
                                                                  child:
                                                                      InkWell(
                                                                          onTap:
                                                                              () {
                                                                            navigatorKey.currentState!.pop();
                                                                          },
                                                                          child: Container(
                                                                              margin: const EdgeInsets.only(left: 8, right: 8),
                                                                              padding: const EdgeInsets.all(10),
                                                                              decoration: BoxDecoration(color: getColorBasedOnActiveModuleId(), border: Border.all(color: getColorBasedOnActiveModuleId()), borderRadius: BorderRadius.circular(10)),
                                                                              child: Center(child: Text("Cancel".translate(context), style: normalAirBk.copyWith(color: Colors.white)))))),
                                                              Expanded(
                                                                  child:
                                                                      InkWell(
                                                                          onTap:
                                                                              () {
                                                                            navigatorKey.currentState!.pop();

                                                                            listDeleteImages.add(item!.gallery![index].url);
                                                                            item!.gallery!.removeAt(index);
                                                                            setState(() {
                                                                              checkUpdate = true;
                                                                            });
                                                                          },
                                                                          child: Container(
                                                                              margin: const EdgeInsets.only(left: 8, right: 8),
                                                                              padding: const EdgeInsets.all(10),
                                                                              decoration: BoxDecoration(border: Border.all(color: getColorBasedOnActiveModuleId()), color: getColorBasedOnActiveModuleId(), borderRadius: BorderRadius.circular(10)),
                                                                              child: Center(child: Text("Yes".translate(context), style: normalAirBk.copyWith(color: Colors.white)))))),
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
                                            }

                                            dialogExit(context);
                                          },
                                          child: Container(
                                              padding: const EdgeInsets.all(3),
                                              decoration: BoxDecoration(
                                                  color:
                                                      Colors.redAccent.shade200,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          20)),
                                              child: const Icon(
                                                Icons.delete_forever_rounded,
                                                size: 16,
                                                color: Colors.white,
                                              ))))
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                HostFlowSectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader(
                        "Gallery Images (Max 2 MB)".translate(context),
                        'Keep the gallery compact and balanced for a cleaner listing view.'
                            .translate(context),
                      ),
                      const SizedBox(height: 12),
                      if (!(item != null &&
                          item!.gallery!.isNotEmpty &&
                          item!.gallery!.length == 3))
                        _buildPickerHeader(
                          "Gallery Images (Max 2 MB)".translate(context),
                          galleryImagePopup("Add".translate(context), context),
                        ),
                      if (!(item != null &&
                          item!.gallery!.isNotEmpty &&
                          item!.gallery!.length == 3)) ...[
                        const SizedBox(height: 10),
                        galleryImagePopup("", context),
                        const SizedBox(height: 8),
                      ],
                      Text(
                        "${"Select Upto".translate(context)} ${item != null ? item!.gallery!.length + galleryImageList.length : ''}${item != null ? '' : galleryImageList.length}/3 ${"images".translate(context)}"
                            .translate(context)
                            .translate(context),
                        style: poppinsRegular(context).copyWith(
                            color: notifires.getPureBlackColor, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
        bottomNavigationBar: BottomHost(
            onTap: () {
              if (_imagesChanged || checkUpdate) {
                context.read<AddImageCubit>().addImage(itemMap: {
                  "id": (item?.id ?? context.read<HostIdCubit>().state)
                      .toString(),
                  "front_image": frontImageBase64 ?? "",
                  "front_image_doc": frontImageBase64fordoec ?? "",
                  "gallery_image": galleryImageBase64List.isEmpty
                      ? ""
                      : galleryImageBase64List.join("##"),
                  "gallery_image_delete": listDeleteImages.isEmpty
                      ? ""
                      : listDeleteImages.toString(),
                }, context: context);
              } else {
                showErrorToastMessage(
                    "update or add the image first ".translate(context));
              }
            },
            txt: widget.mode == ScreenMode.edit
                ? 'Update'.translate(context)
                : "Submit".translate(context),
            backButtontxt: "back".translate(context),
            backOnPressed: () {
              if (widget.mode == ScreenMode.add) {
                goToWithClear(HomeMainScreen(
                  initialIndex: 0,
                ));

                context.read<DashBoardCubit>().clearState();
              } else if (widget.mode == ScreenMode.edit) {
                goTo(EditFirstScreen());
              }
            }));
  }

  Widget frontImagePopup(text) {
    final boxHeight = MediaQuery.of(context).size.width < 380 ? 150.0 : 170.0;
    return PopupMenuButton<int>(
      itemBuilder: (context) => [
        if (!isWeb()) // Hide camera option on web
          PopupMenuItem(
            onTap: () async {
              selectImageWithSource(
                ImageSource.camera,
              );
            },
            child: Text(
              "Select with camera".translate(context),
              style: regular_2.copyWith(color: grey1),
            ),
          ),
        PopupMenuItem(
          onTap: () async {
            if (isWeb()) {
              selectfrontImageForweb();
            } else {
              selectImageWithSource(
                ImageSource.gallery,
              );
            }
          },
          child: Text(
            "Select with Gallery".translate(context),
            style: regular_2.copyWith(color: grey1),
          ),
        ),
      ],
      offset: const Offset(1, 50),
      child: text == "Change".translate(context)
          ? Padding(
              padding: const EdgeInsets.only(bottom: 4.0),
              child: frontImage != null ||
                      (item != null && item!.frontImage != null)
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: getColorBasedOnActiveModuleId()
                            .withValues(alpha: .08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "Change".translate(context),
                        style: normalAirBk.copyWith(
                            fontSize: 12,
                            color: getColorBasedOnActiveModuleId()),
                      ),
                    )
                  : const SizedBox(),
            )
          : Container(
              height: boxHeight,
              decoration: BoxDecoration(
                color: notifires.getGrey6whiteColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: grey5.withValues(alpha: .7)),
              ),
              child: Center(
                  child: frontImage != null ||
                          (item != null && item!.frontImage != null)
                      ? SizedBox(
                          width: double.maxFinite,
                          child: InkWell(
                            onTap: () {},
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  if (item != null &&
                                      item!.frontImage != null &&
                                      frontImage == null)
                                    const CircularProgressIndicator(),
                                  if (item != null &&
                                      item!.frontImage != null &&
                                      frontImage == null)
                                    Image.network(
                                      item!.frontImage!.url!,
                                      fit: BoxFit.contain,
                                    ),
                                  if (frontImage != null)
                                    isWeb()
                                        ? Image.network(
                                            frontImage!.path,
                                            fit: BoxFit.contain,
                                          )
                                        : Image.file(
                                            File(frontImage!.path),
                                            fit: BoxFit.contain,
                                          ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : Image.asset("assets/images/upload_doc_image.png")),
            ),
    );
  }

  Widget docFrontImagePopup(
    text,
  ) {
    final boxHeight = MediaQuery.of(context).size.width < 380 ? 150.0 : 170.0;
    return PopupMenuButton<int>(
      itemBuilder: (context) => [
        if (!isWeb())
          PopupMenuItem(
            onTap: () async {
              selectImageWithSourceDoc(
                ImageSource.camera,
              );
            },
            child: Text(
              "Select with camera".translate(context),
              style: regular_2.copyWith(color: grey1),
            ),
          ),
        PopupMenuItem(
          onTap: () async {
            if (isWeb()) {
              selectDoecImageForweb();
            } else {
              selectImageWithSourceDoc(
                ImageSource.gallery,
              );
            }
          },
          child: Text(
            "Select with Gallery".translate(context),
            style: regular_2.copyWith(color: grey1),
          ),
        ),
      ],
      offset: const Offset(1, 50),
      child: text == "Change".translate(context)
          ? Padding(
              padding: const EdgeInsets.only(bottom: 4.0),
              child: docementsImage != null ||
                      (item != null && item!.frontImageDoc != null)
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: getColorBasedOnActiveModuleId()
                            .withValues(alpha: .08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "Change".translate(context),
                        style: normalAirBk.copyWith(
                            fontSize: 12,
                            color: getColorBasedOnActiveModuleId()),
                      ),
                    )
                  : const SizedBox(),
            )
          : Container(
              height: boxHeight,
              decoration: BoxDecoration(
                color: notifires.getGrey6whiteColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: grey5.withValues(alpha: .7)),
              ),
              child: Center(
                  child: docementsImage != null ||
                          (item != null && item!.frontImageDoc != null)
                      ? SizedBox(
                          width: double.maxFinite,
                          child: InkWell(
                            onTap: () {},
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  if (item != null &&
                                      item!.frontImageDoc != null &&
                                      docementsImage == null)
                                    const CircularProgressIndicator(),
                                  if (item != null &&
                                      item!.frontImageDoc != null &&
                                      docementsImage == null)
                                    Image.network(
                                      item!.frontImageDoc!.url!,
                                      fit: BoxFit.contain,
                                    ),
                                  if (docementsImage != null)
                                    isWeb()
                                        ? Image.network(
                                            docementsImage!.path,
                                            fit: BoxFit.contain,
                                          )
                                        : Image.file(
                                            File(docementsImage!.path),
                                            fit: BoxFit.contain,
                                          ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : Image.asset("assets/images/upload_doc_image.png")),
            ),
    );
  }

  Widget galleryImagePopup(text, BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final previewHeight = screenWidth < 380 ? 122.0 : 132.0;
    return PopupMenuButton<int>(
      itemBuilder: (context) => galleryImageList.length > 4
          ? []
          : [
              if (!isWeb()) // For non-web platforms
                PopupMenuItem(
                  onTap: () async {
                    selectMultipleImageWithSource(
                      ImageSource.camera,
                    );
                  },
                  child: Text(
                    "Select with camera".translate(context),
                    style: regular_2.copyWith(color: grey1),
                  ),
                ),
              PopupMenuItem(
                onTap: () async {
                  if (isWeb()) {
                    selectMultipleImagesForWeb();
                  } else {
                    selectMultipleImageWithSource(
                      ImageSource.gallery,
                    );
                  }
                },
                child: Text(
                  "Select with Gallery".translate(context),
                  style: regular_2.copyWith(color: grey1),
                ),
              ),
            ],
      offset: const Offset(1, 50),
      child: text == "Add".translate(context)
          ? Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: galleryImageList.length +
                              (item != null ? item!.gallery!.length : 0) ==
                          5
                      ? const SizedBox()
                      : Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: getColorBasedOnActiveModuleId()
                                .withValues(alpha: .08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            galleryImageList.isNotEmpty &&
                                    galleryImageList.length < 3
                                ? "Add".translate(context)
                                : galleryImageList.length == 3
                                    ? ""
                                    : "",
                            style: smallHeadigAirBd.copyWith(
                                color: getColorBasedOnActiveModuleId(),
                                fontSize: 12),
                          ),
                        ),
                ),
              ],
            )
          : Container(
              height: previewHeight,
              decoration: BoxDecoration(
                color: notifires.getGrey6whiteColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: grey5.withValues(alpha: .7)),
              ),
              child: Center(
                  child: galleryImageList.isNotEmpty
                      ? ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          scrollDirection: Axis.horizontal,
                          itemCount: galleryImageList.length,
                          itemBuilder: (itemBuilder, index) {
                            return Stack(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(
                                      top: 12, bottom: 12, left: 8),
                                  child: InkWell(
                                    onTap: () {},
                                    child: SizedBox(
                                      width: screenWidth < 380 ? 92 : 104,
                                      child: Container(
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            border: Border.all(
                                                color: grey2.withValues(
                                                    alpha: .5))),
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          child: isWeb()
                                              ? Image.network(
                                                  galleryImageList[index].path,
                                                  fit: BoxFit.cover,
                                                )
                                              : Image.file(
                                                  File(galleryImageList[index]
                                                      .path),
                                                  fit: BoxFit.cover,
                                                ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                    right: 0,
                                    top: 10,
                                    child: ClipRRect(
                                        borderRadius: BorderRadius.circular(20),
                                        child: InkWell(
                                            onTap: () {
                                              galleryImageList.removeAt(index);
                                              galleryImageBase64List
                                                  .removeAt(index);
                                              setState(() {});
                                            },
                                            child: Container(
                                                padding:
                                                    const EdgeInsets.all(3),
                                                color:
                                                    Colors.redAccent.shade200,
                                                child: const Icon(
                                                  Icons.delete_forever_rounded,
                                                  size: 16,
                                                  color: Colors.white,
                                                )))))
                              ],
                            );
                          },
                        )
                      : Image.asset("assets/images/upload_doc_image.png")),
            ),
    );
  }

  void selectfrontImageForweb() async {
    showLoading();
    FilePickerResult? result = await FilePicker.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );

    if (result != null && result.files.isNotEmpty) {
      for (var file in result.files) {
        Uint8List fileBytes = file.bytes!;
        String base64Image = base64Encode(fileBytes);
        String format = detectImageFormat(fileBytes);
        XFile xfile = XFile.fromData(fileBytes, name: file.name);
        _imagesChanged = true;
        setState(() {});
        frontImage = xfile;
        frontImageBase64 = "data:image/$format;base64,$base64Image";
      }
      closeLoading();
      setState(() {});
    }
  }

  void selectDoecImageForweb() async {
    showLoading();
    FilePickerResult? result = await FilePicker.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );

    if (result != null && result.files.isNotEmpty) {
      for (var file in result.files) {
        Uint8List fileBytes = file.bytes!;

        String base64Image = base64Encode(fileBytes);
        String format = detectImageFormat(fileBytes);
        XFile xfile = XFile.fromData(fileBytes, name: file.name);
        _imagesChanged = true;
        setState(() {});
        docementsImage = xfile;
        frontImageBase64fordoec = "data:image/$format;base64,$base64Image";
      }
      closeLoading();
      setState(() {});
    }
  }

  void selectMultipleImagesForWeb() async {
    if (galleryImageList.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("You can only select up to 3 images."),
        ),
      );
      return;
    }
    showLoading();
    FilePickerResult? result = await FilePicker.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );

    if (result != null && result.files.isNotEmpty) {
      if (result.files.length + galleryImageList.length > 3) {
        showErrorToastMessage("You can't add more than 3 images.");
        closeLoading();
        return;
      }

      for (var file in result.files) {
        if (galleryImageList.length >= 3) break;
        Uint8List fileBytes = file.bytes!;
        String base64Image = base64Encode(fileBytes);
        String format = detectImageFormat(fileBytes);
        XFile xfile = XFile.fromData(fileBytes, name: file.name);
        galleryImageList.add(xfile);
        galleryImageBase64List.add("data:image/$format;base64,$base64Image");
      }
      closeLoading();
      setState(() {});
    }
  }

  int fileSizeThreshold = 500 * 1024;
  int goodQuality = 90;
  int badQuality = 70;
  int maxWidth = 800;
  int maxHeight = 800;

  String sourec = "";

  Future<void> selectImageWithSource(ImageSource source) async {
    if (source == ImageSource.camera) {
      sourec = "Camera";
    } else {
      sourec = "Gallery";
    }
    try {
      var image = await ImagePicker().pickImage(source: source);

      if (image == null) {
        return;
      }
      frontImage = image;
      _imagesChanged = true;
      setState(() {});
      final compressed = await compressImageFileToDataUri(
        image.path,
        fileSizeThreshold: fileSizeThreshold,
        goodQuality: goodQuality,
        badQuality: badQuality,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
      );
      frontImageBase64 = compressed.base64DataUri;
    } on PlatformException {
      if (Platform.isIOS) {
        showOpenAppSettingsDialog(context,
            "$sourec permission denied. Please go to settings and allow the $sourec.");
      }
    }
  }

  Future<void> selectImageWithSourceDoc(ImageSource source) async {
    if (source == ImageSource.camera) {
      sourec = "Camera";
    } else {
      sourec = "Gallery";
    }
    try {
      var image = await ImagePicker().pickImage(source: source);

      if (image == null) {
        return;
      }
      docementsImage = image;
      _imagesChanged = true;
      setState(() {});
      final compressed = await compressImageFileToDataUri(
        image.path,
        fileSizeThreshold: fileSizeThreshold,
        goodQuality: goodQuality,
        badQuality: badQuality,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
      );
      frontImageBase64fordoec = compressed.base64DataUri;
    } on PlatformException {
      if (Platform.isIOS) {
        showOpenAppSettingsDialog(context,
            "$sourec permission denied. Please go to settings and allow the $sourec.");
      }
    }
  }

  Future<void> selectMultipleImageWithSource(ImageSource source) async {
    if (source == ImageSource.camera) {
      try {
        var image = await ImagePicker().pickImage(source: source);
        if (image == null) {
          return;
        }
        galleryImageList.clear();
        final compressed = await compressImageFileToDataUri(
          image.path,
          fileSizeThreshold: fileSizeThreshold,
          goodQuality: goodQuality,
          badQuality: badQuality,
          maxWidth: maxWidth,
          maxHeight: maxHeight,
        );
        galleryImageList.add(image);
        galleryImageBase64List.clear();
        galleryImageBase64List.add(compressed.base64DataUri);
        _imagesChanged = true;
        setState(() {});
      } on PlatformException {
        if (Platform.isIOS) {
          showOpenAppSettingsDialog(context,
              "Camera permission denied. Please go to settings and allow the Camera.");
        }
      }
    } else {
      try {
        List<XFile> images = await ImagePicker().pickMultiImage();
        if (images.isEmpty) {
          return;
        }
        for (int i = 0; i < images.length; i++) {
          if (i < 5) {
            final compressed = await compressImageFileToDataUri(
              images[i].path,
              fileSizeThreshold: fileSizeThreshold,
              goodQuality: goodQuality,
              badQuality: badQuality,
              maxWidth: maxWidth,
              maxHeight: maxHeight,
            );
            int totalLength = galleryImageList.length;
            if (item != null) {
              totalLength += item!.gallery!.length;
            }
            if (totalLength < 3) {
              galleryImageList.add(images[i]);
              galleryImageBase64List.add(compressed.base64DataUri);
            }
            _imagesChanged = true;
            setState(() {});
          }
        }
      } on PlatformException {
        if (Platform.isIOS) {
          showOpenAppSettingsDialog(context,
              "Photo permission denied. Please go to settings and allow the Photo.");
        }
      }
    }
  }
}
