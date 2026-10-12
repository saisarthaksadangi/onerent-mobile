import 'dart:io';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../../core/extensions/workspace.dart';
import '../../../../../core/utils/common_widgets.dart';
import '../../../../../core/utils/theme/project_colors.dart';
import '../../../../../core/utils/theme/theme_style.dart';
import '../../../../cubits/seller/add_items/add_items_cubit.dart';
import '../../../../cubits/seller/add_items/edit_items_cubit.dart';
import '../../../../widgets/user/custom_text_form_field.dart';
import '../../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../common_widget_host.dart';
import '../../location_screen_host.dart';

class PriceScreen extends StatefulWidget {
  final VoidCallback? onNextButtonPressed;
  final VoidCallback? onBackButtonPressed;
  final ScreenMode mode;
  const PriceScreen(
      {super.key,
      this.onNextButtonPressed,
      required this.mode,
      this.onBackButtonPressed});

  @override
  State<PriceScreen> createState() => _PriceScreenState();
}

class _PriceScreenState extends State<PriceScreen> {
  stateSetter(fn) => setState(() {});

  Widget _buildOptionalPriceTile({
    required String title,
    required IconData icon,
    required bool value,
    required VoidCallback onTap,
    required ValueChanged<bool?> onChanged,
    required Widget child,
  }) {
    return Column(
      children: [
        HostFlowTile(
          onTap: onTap,
          selected: value,
          leading: Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: getColorBasedOnActiveModuleId().withValues(alpha: .10),
            ),
            child: Icon(
              icon,
              color: getColorBasedOnActiveModuleId(),
            ),
          ),
          title: title,
          subtitle: 'Enable only when you want to charge this extra amount.'
              .translate(context),
          trailing: Checkbox(
            activeColor: getColorBasedOnActiveModuleId(),
            value: value,
            onChanged: onChanged,
          ),
        ),
        if (value) ...[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 10, right: 10, bottom: 10),
            child: child,
          ),
        ],
        const SizedBox(height: 12),
      ],
    );
  }

  void syncOptionalPriceField(
    TextEditingController controller,
    void Function(bool) updateCheck,
  ) {
    final value = num.tryParse(controller.text.trim());
    final hasPositiveValue = value != null && value > 0;

    if (!hasPositiveValue) {
      controller.clear();
    }

    updateCheck(hasPositiveValue);
  }

  String? serviceType = "";
  String? convertFirstLettertoCapital = "";
  @override
  void initState() {
    super.initState();
    if (widget.mode == ScreenMode.add) {
      convertFirstLettertoCapital = "Booking";
      serviceType = "booking";
    } else {
      if (widget.mode == ScreenMode.edit) {
        serviceType = context.read<ItemDataMap>().getFromMap("service_type");
        priceText.text = item?.price ?? "";
        weeklyPrice.text = item?.weeklyDiscount ?? "";
        monthlyPrice.text = item?.monthlyDiscount ?? "";
        insurancePrice.text =
            context.read<ItemDataMap>().getFromMap("insurance_fee");
        doorStepPrice.text =
            context.read<ItemDataMap>().getFromMap("doorStep_price");

        syncOptionalPriceField(weeklyPrice, (value) => weeklyCheck = value);
        syncOptionalPriceField(monthlyPrice, (value) => monthlyCheck = value);
        syncOptionalPriceField(doorStepPrice, (value) => doorStepCheck = value);
        syncOptionalPriceField(
            insurancePrice, (value) => insuranceCheck = value);
      }
    }
  }

  TextEditingController priceText = TextEditingController();
  TextEditingController weeklyPrice = TextEditingController();
  TextEditingController monthlyPrice = TextEditingController();
  TextEditingController doorStepPrice = TextEditingController();
  TextEditingController insurancePrice = TextEditingController();
  bool weeklyCheck = false;
  bool monthlyCheck = false;
  bool doorStepCheck = false;
  bool insuranceCheck = false;

  String selectedMonthlyDiscountType = "percent";
  String selectedWeeklyDiscountType = "percent";
  bool numerictype = false;

  bool isselected = false;

  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    priceText.dispose();
    weeklyPrice.dispose();
    monthlyPrice.dispose();
    doorStepPrice.dispose();
    insurancePrice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: notifires.getbgcolor,
        appBar: PreferredSize(
            preferredSize: const Size.fromHeight(80),
            child: widget.mode == ScreenMode.add
                ? AppText(txt: "What will be expected price".translate(context))
                : const SizedBox()),
        body: HostFlowBackground(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HostFlowHeroCard(
                badge: widget.mode == ScreenMode.edit
                    ? 'Adjust your pricing'.translate(context)
                    : 'Step 2 · Pricing'.translate(context),
                title: 'Set prices with confidence'.translate(context),
                subtitle:
                    'Build a premium price structure with optional discounts and service fees while keeping the same validation flow.'
                        .translate(context),
                icon: Icons.local_fire_department_rounded,
              ),
              const SizedBox(height: 18),
              HostFlowSectionCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Core pricing'.translate(context),
                        style: plusJakartaSemiBold(context).copyWith(
                          fontSize: 16,
                          color: notifires.getwhiteblackColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Keep the first number simple, then layer optional offers only if needed.'
                            .translate(context),
                        style: regular2(context).copyWith(
                          color: notifires.getGrey1whiteColor,
                        ),
                      ),
                      const SizedBox(height: 18),
                      serviceType.toString() == "booking"
                          ? LabelNames(
                              labelName: 'Price$nightCommon'.translate(context))
                          : LabelNames(labelName: 'Price'.translate(context)),
                      const SizedBox(height: 10),
                      TextFieldRefsForHost(
                        onChange: (value) {
                          context
                              .read<EditItemMap>()
                              .insertToMap("price", "$value");
                          return null;
                        },
                        suffixtext: "$currency",
                        onTap: () {
                          setState(() {
                            numerictype = true;
                          });
                        },
                        txt: 'Enter price'.translate(context),
                        textEditingControllerCommon: priceText,
                        inputType: TextInputType.number,
                        inputAlignment: TextAlign.start,
                      ),
                      const SizedBox(height: 22),
                      if (serviceType.toString() == "booking") othersPrice(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomSheet: MediaQuery.of(context).viewInsets.bottom == 0
            ? null
            : numerictype && Platform.isIOS
                ? Row(
                    children: [
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          FocusManager.instance.primaryFocus?.unfocus();
                          setState(() {
                            numerictype = false;
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              color: getColorBasedOnActiveModuleId(),
                            ),
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              " DONE ".translate(context),
                              style: TextStyle(color: whiteColor),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : const SizedBox(),
        bottomNavigationBar: BottomHost(
          onTap: () {
            validateprice(
                context: context,
                formKey: _formKey,
                mode: widget.mode,
                isAddItems: true,
                onNextButtonPressed: widget.onNextButtonPressed);
          },
          txt: 'Next'.translate(context),
          backButtontxt: "Back".translate(context),
          backOnPressed: () {
            if (widget.mode == ScreenMode.edit) {
              widget.onBackButtonPressed!();
            } else {
              navigatorKey.currentState!.pop();
            }
          },
        ));
  }

  Widget othersPrice() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Flexible extras'.translate(context),
          style: plusJakartaSemiBold(context).copyWith(
            fontSize: 16,
            color: notifires.getwhiteblackColor,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Optional charges and discounts stay hidden until you switch them on.'
              .translate(context),
          style: regular2(context).copyWith(
            color: notifires.getGrey1whiteColor,
          ),
        ),
        const SizedBox(height: 16),
        _buildOptionalPriceTile(
          title: "${"Weekly discount".translate(context)} % ",
          icon: Icons.calendar_view_week_rounded,
          value: weeklyCheck,
          onTap: () {
            setState(() {
              weeklyCheck = !weeklyCheck;
            });
          },
          onChanged: (value) {
            setState(() {
              weeklyCheck = value!;
            });
          },
          child: TextFieldRefsForHost(
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChange: (v) {
              context
                  .read<EditItemMap>()
                  .insertToMap("weekly_discount", v.toString());
              return;
            },
            validator: (value) {
              if (value!.length > 1) {
                if (value.startsWith("0")) {
                  weeklyPrice.text = value.substring(1, value.length);
                  weeklyPrice.selection = TextSelection.fromPosition(
                    TextPosition(
                      offset: weeklyPrice.text.length,
                    ),
                  );
                }
              }
              return null; // No validation error
            },
            suffixtext: "$currency",
            onTap: () {
              setState(() {
                numerictype = true;
              });
            },
            txt: 'Enter price'.translate(context),
            textEditingControllerCommon: weeklyPrice,
            inputType: TextInputType.number,
            inputAlignment: TextAlign.left,
          ),
        ),
        _buildOptionalPriceTile(
          title: "${"Monthly discount".translate(context)} % ",
          icon: Icons.calendar_month_rounded,
          value: monthlyCheck,
          onTap: () {
            setState(() {
              monthlyCheck = !monthlyCheck;
            });
          },
          onChanged: (value) {
            setState(() {
              monthlyCheck = value!;
            });
          },
          child: TextFieldRefsForHost(
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChange: (v) {
              context
                  .read<EditItemMap>()
                  .insertToMap("monthly_discount", v.toString());
              return;
            },
            validator: (value) {
              if (value!.length > 1) {
                if (value.startsWith("0")) {
                  monthlyPrice.text = value.substring(1, value.length);
                  monthlyPrice.selection = TextSelection.fromPosition(
                    TextPosition(offset: monthlyPrice.text.length),
                  );
                }
              }
              return null;
            },
            suffixtext: "$currency",
            onTap: () {
              setState(() {
                numerictype = true;
              });
            },
            txt: 'Enter price'.translate(context),
            textEditingControllerCommon: monthlyPrice,
            inputType: TextInputType.number,
            inputAlignment: TextAlign.left,
          ),
        ),
        _buildOptionalPriceTile(
          title: "DoorStep Delivery Price".translate(context),
          icon: Icons.local_shipping_rounded,
          value: doorStepCheck,
          onTap: () {
            setState(() {
              doorStepCheck = !doorStepCheck;
            });
          },
          onChanged: (value) {
            setState(() {
              doorStepCheck = value!;
            });
          },
          child: TextFieldRefsForHost(
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChange: (v) {
              context
                  .read<EditMetaDataMap>()
                  .insertToMap("doorStep_price", v.toString());
              return;
            },
            validator: (value) {
              if (value!.length > 1) {
                if (value.startsWith("0")) {
                  doorStepPrice.text = value.substring(1, value.length);
                  doorStepPrice.selection = TextSelection.fromPosition(
                    TextPosition(offset: doorStepPrice.text.length),
                  );
                }
              }
              return null;
            },
            suffixtext: "$currency",
            onTap: () {
              setState(() {
                numerictype = true;
              });
            },
            txt: 'Enter price'.translate(context),
            textEditingControllerCommon: doorStepPrice,
            inputType: TextInputType.number,
            inputAlignment: TextAlign.left,
          ),
        ),
        _buildOptionalPriceTile(
          title: "Insurance Price".translate(context),
          icon: Icons.verified_user_rounded,
          value: insuranceCheck,
          onTap: () {
            setState(() {
              insuranceCheck = !insuranceCheck;
            });
          },
          onChanged: (value) {
            setState(() {
              insuranceCheck = value!;
            });
          },
          child: TextFieldRefsForHost(
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChange: (value) {
              context
                  .read<EditMetaDataMap>()
                  .insertToMap("insurance_fee", "$value");
              return null;
            },
            validator: (value) {
              if (value!.length > 1) {
                if (value.startsWith("0")) {
                  insurancePrice.text = value.substring(1, value.length);
                  insurancePrice.selection = TextSelection.fromPosition(
                    TextPosition(offset: insurancePrice.text.length),
                  );
                }
              }
              return null;
            },
            suffixtext: "$currency",
            onTap: () {
              setState(() {
                numerictype = true;
              });
            },
            txt: 'Enter price'.translate(context),
            textEditingControllerCommon: insurancePrice,
            inputType: TextInputType.number,
            inputAlignment: TextAlign.left,
          ),
        ),
      ],
    );
  }

  void validateprice({
    required BuildContext context,
    required GlobalKey<FormState> formKey,
    required ScreenMode mode,
    VoidCallback? onNextButtonPressed,
    bool isVehicle = false,
    bool isAddItems = false,
  }) {
    String price = mode == ScreenMode.edit ? priceText.text : priceText.text;
    String weekDiscount =
        mode == ScreenMode.add ? weeklyPrice.text : weeklyPrice.text;
    String monthDiscount =
        mode == ScreenMode.add ? monthlyPrice.text : monthlyPrice.text;
    String doorStep =
        mode == ScreenMode.add ? doorStepPrice.text : doorStepPrice.text;
    String insurance =
        mode == ScreenMode.add ? insurancePrice.text : insurancePrice.text;

    num? priceValue = num.tryParse(price);
    num? weeklyDiscount =
        weekDiscount.isEmpty ? null : num.tryParse(weekDiscount);
    num? monthlyDiscount =
        monthDiscount.isEmpty ? null : num.tryParse(monthDiscount);
    num? doorStepNum = doorStep.isEmpty ? null : num.tryParse(doorStep);
    num? insuranceNum = insurance.isEmpty ? null : num.tryParse(insurance);
    if (priceValue == null) {
      showErrorToastMessage(
          "Please enter a valid number for the price.".translate(context));
      return;
    }
    if (priceValue == 0) {
      showErrorToastMessage("Price cannot be zero.".translate(context));
      return;
    }

    if (weeklyCheck) {
      if (weeklyDiscount == null || weeklyDiscount == 0) {
        showErrorToastMessage(
            "Please enter weekly discount.".translate(context));
        return;
      }

      if (weeklyDiscount > 90) {
        showErrorToastMessage(
            "Weekly discount cannot exceed 90%.".translate(context));
        return;
      }
    }

    if (monthlyCheck) {
      if (monthlyDiscount == null || monthlyDiscount == 0) {
        showErrorToastMessage(
            "Please enter monthly discount.".translate(context));
        return;
      }

      if (monthlyDiscount > 90) {
        showErrorToastMessage(
            "Monthly discount cannot exceed 90%.".translate(context));
        return;
      }
    }

// ✅ Doorstep Price Validation
    if (doorStepCheck) {
      if (doorStepNum == null || doorStepNum == 0) {
        showErrorToastMessage(
            "Doorstep price cannot be empty or zero.".translate(context));
        return;
      }
    }

// ✅ Insurance Price Validation
    if (insuranceCheck) {
      if (insuranceNum == null || insuranceNum == 0) {
        showErrorToastMessage(
            "Insurance price cannot be empty or zero.".translate(context));
        return;
      }
    }

    try {
      if (formKey.currentState!.validate()) {
        if (mode == ScreenMode.edit) {
          context
              .read<EditMetaDataMap>()
              .insertToMap("insurance_fee", insurancePrice.text);
          context
              .read<EditMetaDataMap>()
              .insertToMap("doorStep_price", doorStepPrice.text);
          context
              .read<EditItemMap>()
              .insertToMap("weekly_discount", weeklyPrice.text);
          context
              .read<EditItemMap>()
              .insertToMap("monthly_discount", monthlyPrice.text);
          context.read<EditItemMap>().insertToMap("price", priceText.text);
          context
              .read<EditItemMap>()
              .insertToMap("weekly_discount_type", selectedWeeklyDiscountType);
          context.read<EditItemMap>().insertToMap(
              "monthly_discount_type", selectedMonthlyDiscountType);

          onNextButtonPressed!();
        } else {
          context
              .read<MetaDataMap>()
              .insertToMap("insurance_fee", insurancePrice.text);
          context
              .read<MetaDataMap>()
              .insertToMap("doorStep_price", doorStepPrice.text);
          context
              .read<AddItemMap>()
              .insertToMap("weekly_discount", weeklyPrice.text);
          context
              .read<AddItemMap>()
              .insertToMap("monthly_discount", monthlyPrice.text);
          context.read<AddItemMap>().insertToMap("price", priceText.text);
          context
              .read<AddItemMap>()
              .insertToMap("weekly_discount_type", selectedWeeklyDiscountType);
          context.read<AddItemMap>().insertToMap(
              "monthly_discount_type", selectedMonthlyDiscountType);
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const LocationScreenHost(
                        mode: ScreenMode.add,
                      )));
        }
      }
    } catch (e) {
      // Handle potential errors
    }
  }
}
