import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/user/booking/add_booking_image_cubit.dart';
 
import '../../../../core/utils/theme/project_colors.dart';
import '../../../widgets/user/project_bar.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';

class ItemImageBooking extends StatefulWidget {
  final String id;

  ItemImageBooking({super.key, required this.id});

  @override
  State<ItemImageBooking> createState() => _ItemImageBookingState();
}

class _ItemImageBookingState extends State<ItemImageBooking> {
  List<File> _vehicleImages = [];

  List<String> imageListbase64 = [];

  final ImagePicker _picker = ImagePicker();

  final int fileSizeThreshold = 500 * 1024; // 500KB
  final int goodQuality = 90;
  final int badQuality = 70;
  final int maxWidth = 800;
  final int maxHeight = 800;
  final int maxImages = 5;

  Future<void> _showImageSourceDialog({
    required bool isMultiple,
    required Function(List<File>) onImagesSelected,
  }) async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      backgroundColor: notifires.getbgcolor,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt,
                  color: getColorBasedOnActiveModuleId()),
              title: Text('Camera'.translate(context),
                  style: TextStyle(color: notifires.getwhiteblackColor)),
              onTap: () async {
                Navigator.pop(context);
                await _selectImages(ImageSource.camera, onImagesSelected);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library,
                  color: getColorBasedOnActiveModuleId()),
              title: Text('Gallery'.translate(context),
                  style: TextStyle(color: notifires.getwhiteblackColor)),
              onTap: () async {
                Navigator.pop(context);
                await _selectImages(ImageSource.gallery, onImagesSelected);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectImages(
      ImageSource source, Function(List<File>) onImagesSelected) async {
    String sourceName = source == ImageSource.camera ? 'Camera' : 'Gallery';
    try {
      List<File> selectedImages = [];
      List<XFile> xFiles = [];

      if (source == ImageSource.gallery) {
        xFiles = await _picker.pickMultiImage();
      } else {
        final XFile? image = await _picker.pickImage(source: source);
        if (image != null) xFiles = [image];
      }

      // Enforce maximum images limit considering already selected images
      final int remaining = maxImages - _vehicleImages.length;
      if (remaining <= 0) {
        showToastMessage(
            "Maximum $maxImages images allowed".translate(context));
        return;
      }

      if (xFiles.isEmpty) {
        return;
      }

      if (xFiles.length > remaining) {
        showToastMessage(
            "Only $remaining images can be added".translate(context));
        xFiles = xFiles.sublist(0, remaining);
      }

      for (final XFile xFile in xFiles) {
        final imageFile = File(xFile.path);
        final imageSize = await imageFile.length();
        final quality =
            imageSize > fileSizeThreshold ? badQuality : goodQuality;

        final compressedImage = await FlutterImageCompress.compressWithFile(
          xFile.path,
          quality: quality,
          minWidth: maxWidth,
          minHeight: maxHeight,
        );

        if (compressedImage != null) {
          final base64Image = base64Encode(compressedImage);
          String format = '';
          if (compressedImage.length > 8) {
            if (compressedImage[0] == 0xFF && compressedImage[1] == 0xD8) {
              format = 'jpeg';
            } else if (compressedImage[0] == 0x89 &&
                compressedImage[1] == 0x50) {
              format = 'png';
            }
          }
          imageListbase64.add("data:image/$format;base64,$base64Image");
          selectedImages.add(imageFile);
        }
      }

      if (selectedImages.isNotEmpty) {
        onImagesSelected(selectedImages);
      }
    } on PlatformException {
      if (Platform.isIOS) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Permission Denied'.translate(context)),
            content: Text(
                '$sourceName permission denied. Please go to settings and allow the $sourceName.'
                    .translate(context)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('OK'.translate(context)),
              ),
            ],
          ),
        );
      }
    }
  }

  Future<void> updateUploadImage() async {
    try {
      final List<String> imageListbase64 = this.imageListbase64;
      final String galleryImage =
          imageListbase64.isEmpty ? "" : imageListbase64.join("##");
      Map<String, dynamic> map = {
        "booking_id": "${widget.id}",
        "per_booking_images": galleryImage,
      };

      context.read<BookingImageCubit>().addBookingImage(postData: map);
    } catch (e) {
      showErrorToastMessage('Failed to upload images: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = getColorBasedOnActiveModuleId();
    return Scaffold(
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CustomsButtons(
            text: "Submit".translate(context),
            backgroundColor: getColorBasedOnActiveModuleId(),
            onPressed: () {
              if (imageListbase64.length < 2) {
                showErrorToastMessage(
                    "Please add at least 2 images".translate(context));
                return;
              }

              if (imageListbase64.length > maxImages) {
                showErrorToastMessage(
                    "Maximum $maxImages images allowed".translate(context));
                return;
              }

              updateUploadImage();
            }),
      ),
      backgroundColor: notifires.getbgcolor,
      appBar: CustomAppBars(
        onBackButtonPressed: () => Navigator.pop(context),
        title: 'Add Photos'.translate(context),
        backgroundColor: getColorBasedOnActiveModuleId(),
        iconColor: whiteColor,
        titleColor: whiteColor,
      ),
      body: BlocListener<BookingImageCubit, BookingImageState>(
        listener: (context, state) {
          if (state is BookingImageLoadingState) {
            Widgets.showLoader(context);
          } else if (state is BookingImageSuccessState) {
            Widgets.hideLoder(context);
            showToastMessage('Images uploaded successfully');
            goBack();
          } else if (state is BookingImageFailureState) {
            Widgets.hideLoder(context);
            showErrorToastMessage(state.error);
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              _buildSectionHeader(
                  'Item image'.translate(context), primaryColor),
              const SizedBox(height: 16),
              // Grid for vehicle images with integrated add tiles
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1,
                ),
                itemCount: maxImages,
                itemBuilder: (context, index) {
                  if (index < _vehicleImages.length) {
                    return TweenAnimationBuilder(
                      tween: Tween<double>(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 300),
                      builder: (context, opacity, child) {
                        return Opacity(
                          opacity: opacity,
                          child: child,
                        );
                      },
                      child: _buildVehicleImageCard(
                        imageFile: _vehicleImages[index],
                        onRemove: () {
                          setState(() {
                            _vehicleImages.removeAt(index);
                            imageListbase64.removeAt(index);
                          });
                        },
                        primaryColor: primaryColor,
                      ),
                    );
                  } else {
                    return GestureDetector(
                      onTap: () {
                        if (_vehicleImages.length >= maxImages) return;
                        _showImageSourceDialog(
                          isMultiple: true,
                          onImagesSelected: (List<File> files) {
                            final remaining = maxImages - _vehicleImages.length;
                            if (files.length > remaining) {
                              showToastMessage(
                                  "${"Only added".translate(context)} $remaining ${"images to reach the maximum of".translate(context)} $maxImages"
                                      .translate(context));
                              files = files.sublist(0, remaining);
                            }
                            setState(() {
                              _vehicleImages.addAll(files);
                            });
                          },
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: notifires.getbgcolor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: notifires.getwhiteblackColor
                                .withValues(alpha: 0.2),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: .05),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            Icons.add_a_photo,
                            size: 40,
                            color: primaryColor.withValues(alpha: .6),
                          ),
                        ),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method for section headers
  Widget _buildSectionHeader(String title, Color accentColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelNames(
          labelName: title,
        ),
        Container(
          width: 60,
          height: 3,
          margin: const EdgeInsets.only(top: 4),
          color: accentColor,
        ),
      ],
    );
  }

  Widget _buildVehicleImageCard({
    required File? imageFile,
    required VoidCallback onRemove,
    required Color primaryColor,
  }) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: notifires.getbgcolor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: notifires.getwhiteblackColor.withValues(alpha: 0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .05),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: imageFile != null
                ? Image.file(
                    imageFile,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  )
                : Center(
                    child: Icon(
                      Icons.directions_car,
                      size: 40,
                      color: primaryColor.withValues(alpha: 0.6),
                    ),
                  ),
          ),
        ),
        if (imageFile != null)
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: .9),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .2),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.close,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
