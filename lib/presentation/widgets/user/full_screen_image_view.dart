import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:unibooker_classify/presentation/widgets/user/project_bar.dart';

import '../../../core/utils/common_widgets.dart';
import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';

class FullScreenGallery extends StatefulWidget {
  final List<dynamic> images;
  final int imagesIndex;

  FullScreenGallery({required this.images, required this.imagesIndex});

  @override
  _FullScreenGalleryState createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<FullScreenGallery> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.imagesIndex);
    currentIndex = widget.imagesIndex;
  }

  int currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: CustomAppBars(
          title: "Images",
          backgroundColor: getColorBasedOnActiveModuleId(),
          titleColor: whiteColor),
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          PhotoViewGallery.builder(
            itemCount: widget.images.length,
            builder: (context, index) {
              return PhotoViewGalleryPageOptions(
                imageProvider: NetworkImage("${widget.images[index]}"),
                minScale: PhotoViewComputedScale.contained * 0.8,
                maxScale: PhotoViewComputedScale.covered * 2,
              );
            },
            scrollPhysics: BouncingScrollPhysics(),
            backgroundDecoration: BoxDecoration(
              color: notifires.getbgcolor,
            ),
            pageController: _pageController,
            onPageChanged: (index) {
              // Handle page change if needed
              setState(() {
                currentIndex = index;
              });
            },
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text(
              '${currentIndex + 1} / ${widget.images.length}',
              style: boldstyle(context).copyWith(
                color: notifires.getGrey1whiteColor,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ignore: must_be_immutable
class CustomImagesForDetails extends StatefulWidget {
  List<dynamic> imagesList = [];
  CustomImagesForDetails({super.key, required this.imagesList});

  @override
  State<CustomImagesForDetails> createState() => _CustomImagesForDetailsState();
}

class _CustomImagesForDetailsState extends State<CustomImagesForDetails> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            showGeneralDialog(
              context: context,
              barrierDismissible: true,
              barrierLabel:
                  MaterialLocalizations.of(context).modalBarrierDismissLabel,
              barrierColor: Colors.black87,
              transitionDuration: Duration(milliseconds: 200),
              pageBuilder: (BuildContext buildContext, Animation animation,
                  Animation secondaryAnimation) {
                return Center(
                  child: FullScreenGallery(
                    images: widget.imagesList,
                    imagesIndex: 0,
                  ),
                );
              },
            );
          },
          child: Container(
            height: 282,
            width: double.maxFinite,
            decoration: BoxDecoration(
              color: whiteColor,
              borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24)),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24)),
              child: Container(
                height: 287,
                width: double.maxFinite,
                child: myNetworkImageFitWidth(
                    widget.imagesList.elementAt(0), BoxFit.contain),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

Future<Object?> showFullScreen(
    List<dynamic> imageList, BuildContext context, int index) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black87,
    transitionDuration: Duration(milliseconds: 200),
    pageBuilder: (BuildContext buildContext, Animation animation,
        Animation secondaryAnimation) {
      return Center(
        child: FullScreenGallery(
          images: imageList,
          imagesIndex: index,
        ),
      );
    },
  );
}
