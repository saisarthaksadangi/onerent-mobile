import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/widgets/user/user_miscellaneous_project_elements.dart';
import '../../../core/utils/common_widgets.dart';
import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';

class CustomAppBars extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Color backgroundColor;
  final Color? iconColor;
  final Color titleColor;
  final VoidCallback? onBackButtonPressed;
  final List<Widget>? actions;
  final double elevation;
  final bool? centerTitle;

  CustomAppBars(
      {required this.title,
      required this.backgroundColor,
      this.iconColor,
      required this.titleColor,
      this.onBackButtonPressed,
      this.actions,
      this.elevation = 0.0,
      this.centerTitle});

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return AppBar(
      centerTitle: true,
      backgroundColor: backgroundColor,
      surfaceTintColor: backgroundColor,
      elevation: elevation,
      leadingWidth: 85,
      leading: Padding(
        padding: const EdgeInsets.only(left: 20, top: 8, bottom: 8, right: 20),
        child: BackIconButton(
          iconColor: getColorBasedOnActiveModuleId(),
          onTap: onBackButtonPressed ??
              () {
                Navigator.pop(context);
              },
        ),
      ),
      title: Text(title.translate(context),
          style: heading2Grey1(context).copyWith(color: titleColor)),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

//bottomSheetBar //

class DynamicBottomSheetContent extends StatefulWidget {
  final String title;
  final String description;
  final String firstButtontxt;
  final String secondButtontxt;
  final VoidCallback onpressed;
  final VoidCallback onpressed1;

  DynamicBottomSheetContent(
      {required this.title,
      required this.description,
      required this.firstButtontxt,
      required this.secondButtontxt,
      required this.onpressed,
      required this.onpressed1});

  @override
  State<DynamicBottomSheetContent> createState() =>
      _DynamicBottomSheetContentState();
}

class _DynamicBottomSheetContentState extends State<DynamicBottomSheetContent> {
  bool isCancelSelected = true; // Initially, the "Cancel" button is selected
  bool isDeleteSelected = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      // height:100,
      decoration: BoxDecoration(
          color: notifires.getblackwhiteColor,
          borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(0), topRight: Radius.circular(0))),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
              child: Text(widget.title.translate(context),
                  style: heading2Grey1(context).copyWith())),
          const SizedBox(height: 20),
          Divider(
            height: 1,
            color: notifires.getGrey3whiteColor,
          ),
          const SizedBox(height: 15),
          Flexible(
              child: Text(widget.description.translate(context),
                  style: heading3Grey1(context))),
          const SizedBox(height: 30),
          Expanded(
            child: Container(
              width: double.infinity,
              // height: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: ConstrainedBox(
                      constraints: BoxConstraints.expand(
                          height: 60,
                          width: MediaQuery.of(context).size.width * 0.38),
                      child: ElevatedButton(
                        onPressed: widget.onpressed,
                        child: Text(widget.firstButtontxt.translate(context),
                            style: heading3(context)),
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: notifires.getBoxColor,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(Dimensions.radiusLarge),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 25),
                  Flexible(
                    child: ConstrainedBox(
                      constraints: BoxConstraints.expand(
                          height: 60,
                          width: MediaQuery.of(context).size.width * 0.38),
                      child: ElevatedButton(
                        onPressed: widget.onpressed1,
                        child: Text(widget.secondButtontxt.translate(context),
                            style: heading3(context).copyWith(color: grey1)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: acentColor,
                          // onPrimary: WhiteColor, // Customize the text color
                          shape: RoundedRectangleBorder(
                            side: BorderSide(width: 1.0, color: acentColor),
                            borderRadius:
                                BorderRadius.circular(Dimensions.radiusLarge),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

void showDynamicBottomSheets(BuildContext context,
    {required String title,
    required String description,
    required String firstButtontxt,
    required String secondButtontxt,
    required final VoidCallback onpressed,
    required final VoidCallback onpressed1}) {
  showModalBottomSheet(
    isScrollControlled: false,
    constraints:
        const BoxConstraints.expand(width: double.infinity, height: 240),
    context: context,
    builder: (context) {
      return DynamicBottomSheetContent(
        title: title,
        description: description,
        firstButtontxt: firstButtontxt,
        secondButtontxt: secondButtontxt,
        onpressed: onpressed,
        onpressed1: onpressed1,
      );
    },
  );
}

class CustomAppBarLogins extends StatelessWidget
    implements PreferredSizeWidget {
  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return LayoutBuilder(builder: (context, constraints) {
      if (MediaQuery.of(context).size.width >= 850) {
        return Align(
          alignment: Alignment.center,
          child: Container(
              width: Dimensions.containerWidth,
              height: kToolbarHeight,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(width: 15),
                  Padding(
                    padding: const EdgeInsets.all(2.0),
                    child: Opacity(
                      opacity: 1.0,
                      child: Container(
                        width: 55,
                        height: 55,
                        decoration: BoxDecoration(
                          border: Border.all(
                              width: 5.0,
                              color: onoffColor.withValues(alpha: 0.7),
                              style: BorderStyle.solid),
                          borderRadius: BorderRadius.circular(
                              Dimensions.radiusExtraLarge),
                          color: whiteColor,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(
                              Dimensions.paddingSizeExtraSmall),
                          child: Center(
                            child: Card(
                              elevation: 0,
                              child: Image.asset(
                                'assets/images/UniLogoIcon.png',
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(
                        right: Dimensions.paddingSizeExtraLarge,
                        top: Dimensions.paddingSizeExtraSmall),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.05,
                      decoration: BoxDecoration(
                          border: Border.all(color: greyColor2, width: 1.5),
                          borderRadius: BorderRadius.circular(
                              Dimensions.radiusExtraLarge)),
                      child: ElevatedButton(
                          onPressed: () {
                            // Get.toNamed(Routes.homeMain);
                          },
                          style: ElevatedButton.styleFrom(
                              elevation: 0,
                              backgroundColor: notifires.getblackwhiteColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    Dimensions.radiusExtraLarge),
                              )),
                          child: Text(
                            'Skip'.translate(context),
                            style: appRegularText.copyWith(
                                color: notifires.getwhiteblackColor),
                          )),
                    ),
                  )
                ],
              )),
        );
      } else {
        return AppBar(
          automaticallyImplyLeading: false,
          elevation: 0,
          backgroundColor: notifires.getbgcolor,
          centerTitle: false,
          title: Padding(
            padding: const EdgeInsets.only(
                left: Dimensions.paddingSizeExtraSmall,
                top: Dimensions.paddingSizeExtraSmall,
                bottom: 8),
            child: Opacity(
              opacity: 1.0,
              child: Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  border: Border.all(
                      width: 5.0,
                      color: onoffColor.withValues(alpha: 0.7),
                      style: BorderStyle.solid),
                  borderRadius:
                      BorderRadius.circular(Dimensions.radiusExtraLarge),
                  color: whiteColor,
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                  child: Center(
                    child: Card(
                      elevation: 0,
                      child: Image.asset(
                        'assets/images/UniLogoIcon.png',
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(
                  right: Dimensions.paddingSizeExtraLarge,
                  top: Dimensions.paddingSizeExtraSmall),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.05,
                decoration: BoxDecoration(
                    border: Border.all(color: greyColor2, width: 1.5),
                    borderRadius:
                        BorderRadius.circular(Dimensions.radiusExtraLarge)),
                child: ElevatedButton(
                    onPressed: () {
                      // Get.toNamed(WebRoutes.homeMain);
                    },
                    style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: notifires.getblackwhiteColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              Dimensions.radiusExtraLarge),
                        )),
                    child: Text(
                      'Skip'.translate(context),
                      style: appRegularText.copyWith(
                          color: notifires.getwhiteblackColor),
                    )),
              ),
            )
          ],
        );
      }
    });
  }

  @override
  Size get preferredSize => const Size(200, kToolbarHeight);
// @override
// Size get preferredSize => Size.fromHeight(kToolbarHeight);
}

//DEMO //

class Demo extends StatelessWidget implements PreferredSizeWidget {
  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return LayoutBuilder(builder: (context, constraints) {
      if (MediaQuery.of(context).size.width >= 850) {
        return Align(
          alignment: Alignment.center,
          child: Container(
              alignment: Alignment.center,
              height: kToolbarHeight,
              color: const Color.fromARGB(255, 248, 236, 217),
              child: Container(
                width: Dimensions.containerWidthAppbar,
                child: Flexible(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(width: 5),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                                width: 3.0,
                                color: whiteColor,
                                style: BorderStyle.solid),
                            borderRadius: BorderRadius.circular(
                                Dimensions.radiusExtraLarge),
                            color: const Color.fromARGB(255, 248, 236, 217),
                          ),
                          child: Center(
                            child: Image.asset(
                              'assets/images/ub-logo.png',
                              height: 50,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 30),
                      Flexible(
                        flex: 2,
                        // gilroySemiBold.copyWith(fontSize:17)
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text('Home',
                                style: gilroySemiBold.copyWith(fontSize: 16)),
                            const SizedBox(width: 25),
                            Text('Category',
                                style: gilroySemiBold.copyWith(fontSize: 16)),
                            const SizedBox(width: 25),
                            Text('Stores',
                                style: gilroySemiBold.copyWith(fontSize: 16)),
                          ],
                        ),
                      ),
                      Flexible(
                        flex: 1,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            const Icon(
                              Icons.lock_outline,
                              size: 18,
                            ),
                            const SizedBox(width: 5),
                            Text('Sign In',
                                style: gilroySemiBold.copyWith(fontSize: 16)),
                            const SizedBox(width: 20),
                            const Icon(Icons.person, size: 18),
                            const SizedBox(width: 5),
                            Text('Join Us',
                                style: gilroySemiBold.copyWith(fontSize: 16)),
                            const SizedBox(width: 50),
                            const Icon(Icons.notifications, size: 20),
                            const SizedBox(width: 20),
                            const Icon(
                              Icons.search,
                              size: 20,
                            ),
                            const SizedBox(width: 20),
                            const Icon(Icons.menu, size: 20),
                            const SizedBox(width: 20),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              )),
        );
      } else {
        return const SizedBox();
      }
    });
  }

  @override
  Size get preferredSize => const Size(200, kToolbarHeight);
}

class CustomAppBarHeaders extends StatelessWidget
    implements PreferredSizeWidget {
  const CustomAppBarHeaders({super.key});

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return LayoutBuilder(builder: (context, constraints) {
      return const SizedBox();
    });
  }

  @override
  Size get preferredSize => const Size(200, kToolbarHeight);
}



class CustomAppBarHost extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Color backgroundColor;
  final Color? iconColor;
  final Color titleColor;
  final VoidCallback? onBackButtonPressed;
  final List<Widget>? actions;
  final double elevation;
  final bool? centerTitle;

  CustomAppBarHost(
      {required this.title,
      required this.backgroundColor,
      this.iconColor,
      required this.titleColor,
      this.onBackButtonPressed,
      this.actions,
      this.elevation = 0.0,
      this.centerTitle});

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return AppBar(
      centerTitle: true,
      backgroundColor: backgroundColor,
      surfaceTintColor: backgroundColor,
      elevation: elevation,
      leadingWidth: 85,
      leading: GestureDetector(
        onTap: onBackButtonPressed ??
            () {
              Navigator.pop(context);
            },
        child: Padding(
          padding:
              const EdgeInsets.only(left: 20, top: 8, bottom: 8, right: 20),
          child: PhysicalModel(
            color: Colors.transparent,
            shadowColor: notifires.getGrey4whiteColor,
            elevation: 1.0, // Adjust the elevation value as needed
            borderRadius: BorderRadius.circular(8),
            child: Container(
              alignment: Alignment.center,
              height: 30,
              width: 30,
              decoration: BoxDecoration(
                  color: getColorBasedOnActiveModuleId(),
                  borderRadius: BorderRadius.circular(8)),
              child: Icon(Icons.arrow_back, color: whiteColor),
            ),
          ),
        ),
      ),
      title: Text(title,
          style: plusJakartaSemiBold(context)
              .copyWith(color: titleColor, fontSize: 20)),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
