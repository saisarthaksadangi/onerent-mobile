import 'dart:io';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import '../../../../../core/utils/common_widgets.dart';
import '../../../../../core/extensions/helper/dynamic_builder.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../cubits/seller/calendar/calendar_cubit.dart';
import '../../../widgets/user/custom_text_form_field.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';

class UpdatedDateStatusScreen extends StatefulWidget {
  final List<PickerDateRange> selectedDates;
  final List selectedAvailableRange;
  final VoidCallback onPressed; //

  const UpdatedDateStatusScreen({
    super.key,
    required this.selectedDates,
    required this.selectedAvailableRange,
    required this.onPressed,
  });

  @override
  State<UpdatedDateStatusScreen> createState() =>
      _UpdatedDateStatusScreenState();
}

class _UpdatedDateStatusScreenState extends State<UpdatedDateStatusScreen> {
  TextEditingController textEditingControllerFuturePrice =
      TextEditingController();
  @override
  void initState() {
    super.initState();
    context.read<DateMap>().clearMap();
  }

  @override
  void dispose() {
    textEditingControllerFuturePrice.dispose();
    super.dispose();
  }

  bool isChecked1 = false;
  bool isChecked2 = false;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CalendarCubit, CalendarState>(builder: (context, state) {

      return SingleChildScrollView(
        child: Padding(
          padding:   EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 70,
              ),
              InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      Dimensions.radiusLarge,
                    ),
                    color: notifires.getblackwhiteColor,
                    border: Border.all(
                      width: 1.0,
                      color: notifires.getgreywhite,
                    ),
                  ),
                  child: Icon(
                    Icons.cancel,
                    color: notifires.getwhiteblackColor,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Availability".translate(context),
                      style: heading3Grey1(context)),
                  const SizedBox(width: 40),
                  Column(
                    children: [
                      Row(
                        children: [
                          Transform.translate(
                              offset: const Offset(-12, 0),
                              child: Checkbox(
                                activeColor: getColorBasedOnActiveModuleId(),
                                value: isChecked1,
                                onChanged: (value) {
                                  isChecked1 = value!;
                                  isChecked2 = !isChecked1;

                                  context
                                      .read<DateMap>()
                                      .insertToMap("isChecked1", isChecked1);
                                  context
                                      .read<DateMap>()
                                      .insertToMap("isChecked2", isChecked2);
                                  setState(() {});
                                },
                              )),
                          Transform.translate(
                              offset: const Offset(-12, 0),
                              child: Text('Available'.translate(context),
                                  style: regular2(context))),
                        ],
                      ),
                      Row(
                        children: [
                          Transform.translate(
                              offset: const Offset(-12, -10),
                              child: Checkbox(
                                activeColor: getColorBasedOnActiveModuleId(),
                                value: isChecked2,
                                onChanged: (value) {
                                  isChecked2 = value!;
                                  isChecked1 = !isChecked2;

                                  context
                                      .read<DateMap>()
                                      .insertToMap("isChecked1", isChecked1);
                                  context
                                      .read<DateMap>()
                                      .insertToMap("isChecked2", isChecked2);
                                  setState(() {});
                                },
                              )),
                          Transform.translate(
                              offset: const Offset(-12, -10),
                              child: Text('Block'.translate(context),
                                  style: regular2(context)))
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                children: List.generate(widget.selectedDates.length, (index) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_month_outlined,
                            color: notifires.getwhiteblackColor,
                          ),
                          const SizedBox(width: 10),
                          Text(
                              "${DateFormat('yyyy/MM/dd').format(widget.selectedDates[index].startDate!)}${widget.selectedDates[index].endDate != null ? ' - ${DateFormat('yyyy/MM/dd').format(widget.selectedDates[index].endDate!)}' : ''}",
                              style: regular2(context)),
                          const SizedBox(width: 8),
                        ],
                      ),
                      const SizedBox(
                        height: 16,
                      ),
                      isChecked1
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                LabelNames(
                                    labelName:
                                        "Price per day".translate(context)),
                                const SizedBox(
                                  height: 15,
                                ),
                                const SizedBox(height: 20),
                                TextFieldRefs(
                                  txt: "Enter the price".translate(context),
                                  textEditingControllerCommon:
                                      textEditingControllerFuturePrice,
                                  inputType: isWeb()
                                      ? TextInputType.number
                                      : Platform.isIOS
                                          ? const TextInputType
                                              .numberWithOptions(
                                              signed: true, decimal: true)
                                          : TextInputType.number,
                                  textInputAction: TextInputAction.done,
                                  inputAlignment: TextAlign.left,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                        RegExp(r'^\d+\.?\d{0,4}'))
                                  ],
                                  onEditingComplete: () {
                                    FocusScope.of(context).unfocus();
                                  },
                                  onChange: (value) {
                                    if (value == "0") {
                                      textEditingControllerFuturePrice.text =
                                          "";
                                      showErrorToastMessage(
                                          "Price Shound not be zero");
                                      context.read<DateMap>().insertToMap(
                                          "priceText",
                                          textEditingControllerFuturePrice
                                              .text);
                                      return;
                                    }
                                    context.read<DateMap>().insertToMap(
                                        "priceText",
                                        textEditingControllerFuturePrice.text);
                                    widget.selectedAvailableRange[index]
                                        ['value'] = value;
                                    return null;
                                  },
                                ),
                              ],
                            )
                          : const SizedBox(),
                    ],
                  );
                }),
              ),
              const SizedBox(height: 20),
              CustomsButtons(
                  text: "Save".translate(context),
                  backgroundColor: getColorBasedOnActiveModuleId(),
                  onPressed: widget.onPressed),
              const SizedBox(
                height: 8,
              ),
            ],
          ),
        ),
      );
    });
  }
}
