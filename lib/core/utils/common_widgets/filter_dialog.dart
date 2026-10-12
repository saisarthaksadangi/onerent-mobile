import 'package:flutter/material.dart';
import '../theme/project_colors.dart';
import '../theme/theme_style.dart';
import '../translate.dart';
import 'common_helpers.dart';

class FilterDialog extends StatefulWidget {
  @override
  _FilterDialogState createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {
  RangeValues _priceRange = RangeValues(5, 95);

  final List<String> brandList = [
    "assets/images/Asus.png",
    "assets/images/Nokia.png",
    "assets/images/Vivo.png",
    "assets/images/Realme.png"
  ];

  final List<String> storageList = ['64', '128', '256', '512'];
  final List<String> ramList = ['8gb', '12gb', '64gb'];
  final List<String> batteryCapacityList = ['4000 mah', '5000 mah', '6000 mah'];
  final List<String> screenSizeList = [
    '6 inch & above',
    '6.4 inch above',
    '6.3 inch & above'
  ];
  List<bool> isCheckedList = [];
  List<bool> isCheckedRamList = [];
  List<bool> isCheckedCapacityList = [];
  List<bool> isCheckedScreenSizeList = [];

  @override
  void initState() {
    super.initState();
    isCheckedList = List.filled(storageList.length, false);
    isCheckedRamList = List.filled(ramList.length, false);
    isCheckedCapacityList = List.filled(batteryCapacityList.length, false);
    isCheckedScreenSizeList = List.filled(screenSizeList.length, false);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: notifires.getboxcolor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        // padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filters',
                    style: poppinsSemiBold(context).copyWith(
                        fontSize: 13, color: getColorBasedOnActiveModuleId()),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close,
                      color: notifires.getDarkNeutralWhiteColor,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),

            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Recommended for you',
                          style: plusJakartaRegular(context).copyWith(
                              fontSize: 11,
                              color: notifires.getMidnightSlateWhiteColor)),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 35,
                        child: ListView.builder(
                            itemCount: brandList.length,
                            scrollDirection: Axis.horizontal,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 20),
                                child: Image.asset(
                                  brandList[index],
                                  width: 54,
                                ),
                              );
                            }),
                      ),
                      SizedBox(height: 24),

                      Text('Price Range',
                          style: plusJakartaRegular(context).copyWith(
                              fontSize: 11,
                              color: notifires.getDarkNeutralWhiteColor)),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            '£${_priceRange.start.round()}',
                            style: interMedium(context).copyWith(
                                fontSize: 10,
                                color: notifires.getDarkNeutralWhiteColor),
                          ),
                          Spacer(),
                          Text(
                            '£${_priceRange.end.round()}',
                            style: interMedium(context).copyWith(
                                fontSize: 10,
                                color: notifires.getDarkNeutralWhiteColor),
                          ),
                        ],
                      ),

                      RangeSlider(
                        activeColor: getColorBasedOnActiveModuleId(),
                        values: _priceRange,
                        min: 0,
                        max: 100,
                        divisions: 20,
                        onChanged: (RangeValues values) {
                          setState(() {
                            _priceRange = values;
                          });
                        },
                      ),

                      SizedBox(height: 24),

                      Text("Storage".translate(context),
                          style: plusJakartaRegular(context).copyWith(
                              fontSize: 11,
                              color: notifires.getDarkNeutralWhiteColor)),
                      SizedBox(
                        height: 5,
                      ),
                      SizedBox(
                        height: 25,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: storageList.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 15),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Checkbox(
                                    value: isCheckedList[index],
                                    onChanged: (bool? value) {
                                      setState(() {
                                        isCheckedList[index] = value ?? false;
                                      });
                                    },
                                    visualDensity: VisualDensity.compact,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    side:
                                        BorderSide(color: silverMist, width: 2),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    activeColor:
                                        getColorBasedOnActiveModuleId(),
                                    checkColor: whiteColor,
                                  ),
                                  Text(
                                    storageList[index],
                                    style: plusJakartaRegular(context).copyWith(
                                        fontSize: 12,
                                        color:
                                            notifires.getPureBlackWhiteColor),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),

                      SizedBox(height: 15),

                      Text("Ram".translate(context),
                          style: plusJakartaRegular(context).copyWith(
                              fontSize: 11,
                              color: notifires.getDarkNeutralWhiteColor)),
                      SizedBox(
                        height: 5,
                      ),
                      SizedBox(
                        height: 25,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: ramList.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 15),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Checkbox(
                                    value: isCheckedRamList[index],
                                    onChanged: (bool? value) {
                                      setState(() {
                                        isCheckedRamList[index] =
                                            value ?? false;
                                      });
                                    },
                                    visualDensity: VisualDensity.compact,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    side:
                                        BorderSide(color: silverMist, width: 2),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    activeColor:
                                        getColorBasedOnActiveModuleId(),
                                    checkColor: whiteColor,
                                  ),
                                  Text(
                                    ramList[index],
                                    style: plusJakartaRegular(context).copyWith(
                                        fontSize: 12,
                                        color:
                                            notifires.getPureBlackWhiteColor),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: 15),

                      // Battery Capacity
                      Text("Battery Capacity".translate(context),
                          style: plusJakartaRegular(context).copyWith(
                              fontSize: 11,
                              color: notifires.getDarkNeutralWhiteColor)),
                      SizedBox(
                        height: 5,
                      ),
                      SizedBox(
                        // height: 25,
                        child: ListView.builder(
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: batteryCapacityList.length,
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 15),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Checkbox(
                                    value: isCheckedCapacityList[index],
                                    onChanged: (bool? value) {
                                      setState(() {
                                        isCheckedCapacityList[index] =
                                            value ?? false;
                                      });
                                    },
                                    visualDensity: VisualDensity.compact,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    side:
                                        BorderSide(color: silverMist, width: 2),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    activeColor:
                                        getColorBasedOnActiveModuleId(),
                                    checkColor: whiteColor,
                                  ),
                                  Text(
                                    batteryCapacityList[index],
                                    style: plusJakartaRegular(context).copyWith(
                                        fontSize: 12,
                                        color:
                                            notifires.getPureBlackWhiteColor),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: 15),

                      Text("Screen Size".translate(context),
                          style: plusJakartaRegular(context).copyWith(
                              fontSize: 11,
                              color: notifires.getDarkNeutralWhiteColor)),
                      SizedBox(
                        height: 5,
                      ),
                      SizedBox(
                        // height: 25,
                        child: ListView.builder(
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: screenSizeList.length,
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 15),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Checkbox(
                                    value: isCheckedScreenSizeList[index],
                                    onChanged: (bool? value) {
                                      setState(() {
                                        isCheckedScreenSizeList[index] =
                                            value ?? false;
                                      });
                                    },
                                    visualDensity: VisualDensity.compact,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    side:
                                        BorderSide(color: silverMist, width: 2),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    activeColor:
                                        getColorBasedOnActiveModuleId(),
                                    checkColor: whiteColor,
                                  ),
                                  Text(
                                    screenSizeList[index],
                                    style: plusJakartaRegular(context).copyWith(
                                        fontSize: 12,
                                        color:
                                            notifires.getPureBlackWhiteColor),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom buttons
            SizedBox(height: 20),
            Container(
              height: 58,
              decoration: BoxDecoration(
                color: notifires.getboxcolor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .1),
                    blurRadius: 6,
                    spreadRadius: 1,
                    offset: Offset(0, 3),
                  ),
                ],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 20, right: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Clear All",
                      style: poppinsSemiBold(context).copyWith(
                          fontSize: 11,
                          color: notifires.getGunmetalGrayWhiteColor),
                    ),
                    Container(
                        decoration: BoxDecoration(
                            color: getColorBasedOnActiveModuleId(),
                            borderRadius: BorderRadius.circular(5)),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            "Show Cars",
                            style: poppinsSemiBold(context)
                                .copyWith(fontSize: 11, color: whiteColor),
                          ),
                        ))
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
