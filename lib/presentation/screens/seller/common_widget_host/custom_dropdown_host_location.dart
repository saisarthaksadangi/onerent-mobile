import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import '../../../../core/extensions/workspace.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';

class CustomDropdownHostLocation extends StatefulWidget {
  final List options;
  final String hintText;
  final Function(List<dynamic> selected) onSelected;
  final Color checkmarkColor;
  final String? heading;
  final ScreenMode? mode;
  final dynamic selectedEditInitialValue;

  const CustomDropdownHostLocation(
      {super.key,
      this.mode,
      this.heading,
      required this.options,
      required this.onSelected,
      required this.checkmarkColor,
      this.hintText = 'Select One',
      this.selectedEditInitialValue});

  @override
  CustomDropdownHostLocationState createState() =>
      CustomDropdownHostLocationState();
}

class CustomDropdownHostLocationState
    extends State<CustomDropdownHostLocation> {
  @override
  void initState() {
    super.initState();
    setState(() {});
    getValue();
    getCode();
    setState(() {});
  }

  String? selectedValue;
  String? selectedCountryCode;

  int? selectedId;
  String? valuePlace;

  String? getValue() {
    String? result;
    if (selectedId == null) {
      for (var element in widget.options) {
        if (element.id.toString() == widget.selectedEditInitialValue) {
          setState(() {
            result = element.name;
          });

          // Return initial value if it matches
        }
      }
      return result;
    } else {
      for (var element in widget.options) {
        if (element.id.toString() == selectedId.toString()) {
          setState(() {
            result = element.name;
          });

          break;
        }
      }
      return result;
    }
  }

  String? getCode() {
    String? countryCode;
    if (selectedId == null) {
      for (var element in widget.options) {
        if (element.id.toString() == widget.selectedEditInitialValue) {
          setState(() {
            countryCode = element.countryCode;
          });

          // Return initial value if it matches
        }
      }
      return countryCode;
    } else {
      for (var element in widget.options) {
        if (element.id.toString() == selectedId.toString()) {
          setState(() {
            countryCode = element.countryCode;
          });

          break;
        }
      }
      return countryCode;
    }
  }

  void _openBottomSheet(BuildContext context) {
    showModalBottomSheet(
      // useSafeArea: true,
      backgroundColor: notifires.getbgcolor,
      shape: const BeveledRectangleBorder(),
      context: context,
      builder: (BuildContext context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration:
                  BoxDecoration(color: greyColor2.withValues(alpha: 0.4)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: Row(
                children: [
                  Text(
                    widget.heading ?? "",
                    style: heading3Grey1(context),
                  ),
                  const Spacer(),
                  InkWell(
                      onTap: (() {
                        navigatorKey.currentState!.pop();
                      }),
                      child: Icon(
                        Icons.close,
                        color: notifires.getwhiteblackColor,
                      ))
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                itemCount: widget.options.length,
                itemBuilder: (BuildContext context, int index) {
                  bool? isselected = widget.options[index].id.toString() ==
                          widget.selectedEditInitialValue &&
                      selectedId == null;
                  bool isSelected = widget.options[index].id == selectedId;
                  valuePlace = widget.options[index].id.toString() ==
                          widget.selectedEditInitialValue
                      ? widget.options[index].name
                      : "";

                  return Container(
                    color: isSelected
                        ? Colors.transparent
                        : Colors.transparent, // Highlight the selected item
                    child: ListTile(
                      title: Text(
                        widget.options[index].name,
                        style: regular2(context),
                      ),
                      trailing: (widget.mode == ScreenMode.edit)
                          ? (isselected
                              ? Icon(Icons.check, color: widget.checkmarkColor)
                              : isSelected
                                  ? Icon(Icons.check,
                                      color: widget.checkmarkColor)
                                  : null)
                          : (widget.mode == ScreenMode.add)
                              ? (isSelected
                                  ? Icon(Icons.check,
                                      color: widget.checkmarkColor)
                                  : null)
                              : null,
                      onTap: () {
                        setState(() {
                          selectedValue = widget.options[index].name;
                          selectedCountryCode =
                              widget.options[index].countryCode;
                          selectedId = widget.options[index].id;
                        });
                        widget.onSelected([
                          selectedId.toString(),
                          selectedCountryCode.toString(),
                        ]);

                        navigatorKey.currentState!.pop();
                      },
                    ),
                  );
                },
                separatorBuilder: (BuildContext context, int index) =>
                    const Divider(),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () {
          _openBottomSheet(context);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
          decoration: BoxDecoration(
            color: notifires.getboxcolor,
            border: Border.all(color: pureBlack.withValues(alpha: 0.2)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: widget.mode == ScreenMode.add
                    ? Text(
                        selectedValue ?? widget.hintText.translate(context),
                        style: regular2(context),
                        overflow: TextOverflow.ellipsis,
                      )
                    : Text(
                        getValue() ?? selectedValue ?? widget.hintText,
                        style: regular2(context),
                        overflow: TextOverflow.ellipsis,
                      ),
              ),
              Icon(
                Icons.arrow_drop_down,
                color: notifires.getwhiteblackColor,
              ),
            ],
          ),
        ));
  }
}
