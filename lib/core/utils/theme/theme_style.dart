

import 'package:flutter/material.dart';
 import 'package:provider/provider.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';


//Dimensions //

class Dimensions {
  static double fontSizeExtraSmall =  10;
  static double fontSizeSmall =  12;
  static double fontSizeDefault =  14;
  static double fontSizeLarge = 20;
  static double fontSizeExtraLarge =  18;
  static double fontSizeOverLarge =  25;

  static double fontSizeLargeNew =  22;
  static double fontSizeExtraLargeNew =  25;
  static double fontSizeOverLargeNew =  30;

  static const double paddingSizeExtraSmall = 5.0;
  static const double paddingSizeSmall = 12.0;
  static const double paddingSizeDefault = 15.0;
  static const double paddingSizeLarge = 15.0;
  static const double paddingSizeExtraLarge = 25.0;

  static const double radiusSmall = 5.0;
  static const double radiusDefault = 10.0;
  static const double radiusLarge = 20.0;
  static const double radiusExtraLarge = 30.0;

  static const double webMaxWidth = 1170;
  static const int messageInputLength = 250;
  static double get containerWidth => 1200.0;

  static const double containerWidthAppbar = 1235.0;
}

//font styling //

final gilroyBlackItalic = TextStyle(
  fontFamily: 'Gilroy-BlackItalic',
  fontWeight: FontWeight.w900,
  fontSize: Dimensions.fontSizeDefault,
);

final gilroyBold = TextStyle(
  fontFamily: 'AirBold',
  fontWeight: FontWeight.w700,
  fontSize: Dimensions.fontSizeDefault,
);

final gilroyMedium = TextStyle(
  fontFamily: 'AirMedium',
  fontWeight: FontWeight.w500,
  fontSize: Dimensions.fontSizeDefault,
);

final gilroyRegular = TextStyle(
  fontFamily: 'AirMedium',
  fontWeight: FontWeight.w400,
  fontSize: Dimensions.fontSizeDefault,
);

final gilroySemiBold = TextStyle(
  fontFamily: 'AirBold',
  fontWeight: FontWeight.w600,
  fontSize: Dimensions.fontSizeDefault,
);

final gilroyThin = TextStyle(
  fontFamily: 'AirLight',
  fontWeight: FontWeight.w100,
  fontSize: Dimensions.fontSizeDefault,
);

final gilroyUltraLight = TextStyle(
  fontFamily: 'AirBold',
  fontWeight: FontWeight.w200,
  fontSize: Dimensions.fontSizeDefault,
);
final langeHeading = TextStyle(
  fontFamily: 'AirBold',
  fontWeight: FontWeight.w600,
  fontSize: 20,
  color: blackColor,
);
final appBar = TextStyle(
    fontFamily: 'AirBold',
    fontWeight: FontWeight.w600,
    fontSize: 16,
    color: blackColor);

const smallHeading = TextStyle(
  fontFamily: 'AirMedium',
  fontWeight: FontWeight.w500,
  fontSize: 16,
);

const appRegularText = TextStyle(
  fontFamily: 'AirMedium',
  fontWeight: FontWeight.normal,
  fontSize: 14,
);

const appRegularTextBold = TextStyle(
  fontFamily: 'AirMedium',
  fontWeight: FontWeight.bold,
  fontSize: 14,
);
const appSmallText = TextStyle(
  fontFamily: 'AirMedium',
  fontWeight: FontWeight.normal,
  fontSize: 12,
);

const priceColorGrey = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Color.fromARGB(255, 97, 97, 97));
const appGlobalText = TextStyle(
  fontFamily: 'AirMedium',
  fontWeight: FontWeight.normal,
  fontSize: 12,
  color: Color.fromRGBO(119, 118, 118, 1),
  decoration: TextDecoration.none, // Make sure it doesn't have a strikethrough
);

final largeHeading = TextStyle(
  fontFamily: 'AirBold',
  fontWeight: FontWeight.w600,
  fontSize: 20,
  color: blackColor,
);

final largeHeadigAiBd = TextStyle(
  fontFamily: 'AirBold',
  fontWeight: FontWeight.w700,
  fontSize: Dimensions.fontSizeExtraLargeNew,
);
final smallHeadigAirBd = TextStyle(
  fontFamily: 'AirBold',
  fontWeight: FontWeight.w700,
  fontSize: Dimensions.fontSizeLarge,
);

final largeHeadingAirBd = TextStyle(
    fontFamily: 'AirMedium',
    fontSize: Dimensions.fontSizeLargeNew,
    fontWeight: FontWeight.w500);

final smallHeadingAirMd = TextStyle(
    fontFamily: 'AirMedium',
    fontSize: Dimensions.fontSizeLarge,
    fontWeight: FontWeight.w500);

final extraLargeHeadingAirMd = TextStyle(
    fontFamily: 'AirMedium',
    fontSize: Dimensions.fontSizeOverLargeNew,
    fontWeight: FontWeight.w500);

final bottomBarfontAirMd = TextStyle(
    fontFamily: 'AirMedium',
    fontSize: Dimensions.fontSizeDefault,
    fontWeight: FontWeight.w500);

final labelHeadingAirMd = TextStyle(
    fontFamily: 'AirMedium',
    fontSize: Dimensions.fontSizeLarge,
    fontWeight: FontWeight.w500);

final buttonTextAirMd = TextStyle(
    fontFamily: 'AirMedium',
    fontSize: Dimensions.fontSizeExtraLarge,
    fontWeight: FontWeight.w500);

final normalAirBk = TextStyle(
    fontFamily: 'AirBlack',
    fontSize: Dimensions.fontSizeDefault,
    fontWeight: FontWeight.w400);

final smallAirBk = TextStyle(
    fontFamily: 'AirBlack',
    fontSize: Dimensions.fontSizeSmall,
    fontWeight: FontWeight.w400);

final airBlackBold = TextStyle(
  fontFamily: 'AirBlackBold',
  fontSize: Dimensions.fontSizeDefault,
);

final airLight = TextStyle(
  fontFamily: 'AirLight',
  fontSize: Dimensions.fontSizeDefault,
);
const bigHeadingH1 = TextStyle(
    fontFamily: 'AirMedium', fontSize: 30, fontWeight: FontWeight.w500);
const mainHeadingH2 = TextStyle(
    fontFamily: 'AirBlack', fontSize: 27, fontWeight: FontWeight.w500);
const headingH3 = TextStyle(
    fontFamily: 'AirMedium', fontSize: 24, fontWeight: FontWeight.w500);
const headingH4 = TextStyle(
    fontFamily: 'AirMedium', fontSize: 21, fontWeight: FontWeight.w500);
const headingH5 = TextStyle(
    fontFamily: 'AirLight', fontSize: 18, fontWeight: FontWeight.w500);
final headingH6 = TextStyle(
    color: notifires.getwhiteblackColor,
    fontFamily: 'AirMedium',
    fontSize: 15,
    fontWeight: FontWeight.w500);
const textStyles = TextStyle(
    fontFamily: 'AirLight', fontSize: 14, fontWeight: FontWeight.w500);
const appNormelText = TextStyle(
    fontFamily: 'AirLight', fontSize: 14, fontWeight: FontWeight.w500);

final appBarHeading = TextStyle(
  fontFamily: 'AirBold',
  fontWeight: FontWeight.w700,
  fontSize: Dimensions.fontSizeLarge,
);
const receiptText = TextStyle(
  fontFamily: 'AirLight',
  fontSize: 15,
);
final starColor = themeColor;

//new styles============

var heading_01 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    fontFamily: "ManropeBold",
    color: notifires.getGrey2whiteColor);
var heading_02 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    fontFamily: "ManropeBold",
    color: notifires.getGrey2whiteColor);
var heading_03 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    fontFamily: "ManropeBold",
    color: notifires.getGrey2whiteColor);
var regular_2 = TextStyle(
    fontSize: 14,
    fontFamily: "ManropeMedium",
    color: notifires.getGrey2whiteColor);
var regular_1 = TextStyle(
    fontSize: 12,
    fontFamily: "ManropeMedium",
    color: notifires.getGrey2whiteColor);
var interRegular = TextStyle(
    fontSize: 16,
    fontFamily: "ManropeRegular",
    color: notifires.getGrey3whiteColor);
var boldTextstyle = TextStyle(
    fontSize: 16,
    fontFamily: "ManropeBold",
    color: notifires.getGrey3whiteColor);

TextStyle heading1(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: 24,
    fontFamily: "ManropeBold",
    color: notifires.getGrey2whiteColor,
  );
}

TextStyle heading2(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
      fontFamily: "ManropeBold",
      color: notifires.getGrey2whiteColor);
}

TextStyle heading3(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      fontFamily: "ManropeBold",
      color: notifires.getGrey2whiteColor);
}

TextStyle regular2(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 14,
      fontFamily: "ManropeMedium",
      color: notifires.getGrey2whiteColor);
}

TextStyle regular(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 12,
      fontFamily: "ManropeMedium",
      color: notifires.getGrey2whiteColor);
}

TextStyle regular3(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 16,
      fontFamily: "ManropeRegular",
      color: notifires.getGrey2whiteColor);
}

TextStyle boldstyle(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 16,
      fontFamily: "ManropeBold",
      color: notifires.getGrey3whiteColor);
}

TextStyle heading1Grey1(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    fontFamily: "ManropeBold",
    color: notifires.getGrey1whiteColor,
  );
}

TextStyle heading2Grey1(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: 17,
    fontFamily: "ManropeMedium",
    color: notifires.getGrey1whiteColor,
  );
}

TextStyle heading3Grey1(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 14,
      fontFamily: "ManropeMedium",
      color: notifires.getGrey1whiteColor);
}
 

 

 

TextStyle poppinsRegular(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 16,
      fontFamily: "Poppins Regular",
      color: notifires.getSlateGrayWhiteColor);
}

TextStyle poppinsMedium(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 18,
      fontFamily: "Poppins Medium",
      color: notifires.getSlateGrayWhiteColor);
}

TextStyle poppinsSemiBold(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 20,
      fontFamily: "Poppins SemiBold",
      color: notifires.getPureBlackColor);
}


TextStyle poppinsBold(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 14,
      fontFamily: "Poppins Bold",
      color: notifires.getGrey1whiteColor);
}


TextStyle openSansRegular(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 14,
      fontFamily: "OpenSans Regular",
      color: notifires.getGrey1whiteColor);
}

TextStyle openSansMedium(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      fontFamily: "OpenSans Regular",
      color: notifires.getFooterGrayWhiteColor);
}

TextStyle openSansSemiBold(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 16,
      fontFamily: "OpenSans SemiBold",
      color: notifires.getCharcoalBlackWhiteColor);
}

TextStyle openSansBold(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 14,
      fontFamily: "OpenSans Bold",
      color: notifires.getGrey1whiteColor);
}


//-----------------------

TextStyle plusJakartaRegular(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 11,
      fontFamily: "PlusJakartaSans Regular",
      color: notifires.getPureBlackWhiteColor);
}

TextStyle plusJakartaMedium(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 14,
      fontFamily: "PlusJakartaSans Medium",
      color: notifires.getPureBlackWhiteColor);
}

TextStyle plusJakartaSemiBold(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 14,
      fontFamily: "PlusJakartaSans SemiBold",
      color: notifires.getPureBlackWhiteColor);
}

TextStyle plusJakartaBold(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 14,
      fontFamily: "PlusJakartaSans Bold",
      color: notifires.getGrey1whiteColor);
}


//======================


TextStyle robotoRegular(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 15,
      fontFamily: "Roboto Regular",
      color: notifires.getPureBlackColor);
}

TextStyle robotoMedium(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 14,
      fontFamily: "Roboto Medium",
      color: notifires.getPureBlackColor);
}

TextStyle robotoSemiBold(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 16,
      fontFamily: "Roboto SemiBold",
      color: notifires.getPureBlackColor);
}

TextStyle robotoBold(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 14,
      fontFamily: "Roboto Bold",
      color: notifires.getGrey1whiteColor);
}

TextStyle interBold(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 13,
      fontFamily: "InterBold",
      color: notifires.getPureBlackColor);
}

TextStyle interMedium(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
      fontSize: 13,
      fontFamily: "InterMedium",
      color: notifires.getPureBlackColor);
}