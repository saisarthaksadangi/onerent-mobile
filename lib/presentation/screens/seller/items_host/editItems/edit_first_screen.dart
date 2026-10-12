import 'dart:convert';

import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/extensions/workspace.dart';

import '../../../../../core/utils/theme/project_colors.dart';
import '../../../../../core/utils/theme/theme_style.dart';
import '../../../../cubits/seller/add_items/add_items_cubit.dart';
import '../../../../cubits/seller/add_items/amenities_cubit.dart';
import '../../../../cubits/seller/add_items/edit_items_cubit.dart';
import '../../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../calender/edit_calander_third_step_common.dart';
import '../../common_widget_host.dart';
import '../../upload_image_screen.dart';
import 'edit_first_section.dart';

class EditFirstScreen extends StatefulWidget {
  final EditOptions? op1;
  final EditOptions? op2;
  final EditOptions? op3;
  final ScreenMode? mode;
  const EditFirstScreen({super.key, this.op1, this.op2, this.op3, this.mode});

  @override
  State<EditFirstScreen> createState() => _EditFirstScreenState();
}

class _EditFirstScreenState extends State<EditFirstScreen> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EditMetaDataMap>().clearMap();
      context.read<ItemDataMap>().clearMap();
      context.read<EditItemMap>().clearMap();
      fetchItemData();
      context.read<AddItemCubit>().getVendorHomeData(context);
      context.read<AmenitiesDataCubit>().getAmenitiesForEdit(
          categoryId: context
              .read<ItemDataMap>()
              .getFromMap("subcategory_id")
              .toString());
      context.read<EditMetaDataMap>().insertToMap("category_id",
          "${context.read<ItemDataMap>().getFromMap("category_id") ?? context.read<ItemDataMap>().getFromMap("subcategory_id")}");
    });
  }

  Future<void> fetchItemData() async {
    if (item != null) {
      if (item!.placeId != null) {
        context
            .read<ItemDataMap>()
            .insertToMap("cityName", item!.placeId.toString());
        context
            .read<EditItemMap>()
            .insertToMap("place_id", item!.placeId.toString());
      }
      if (item!.title != null) {
        context
            .read<ItemDataMap>()
            .insertToMap("title", item!.title!.toString());
        context
            .read<EditItemMap>()
            .insertToMap("title", item!.title!.toString());
      }
      if (item!.description != null) {
        context
            .read<ItemDataMap>()
            .insertToMap("desc", item!.description!.toString());
        context
            .read<EditItemMap>()
            .insertToMap("description", item!.description!.toString());
      }
      if (item!.address != null) {
        context
            .read<ItemDataMap>()
            .insertToMap("address", item!.address!.toString());
        context
            .read<EditItemMap>()
            .insertToMap("address", item!.address!.toString());
      }
      if (item!.price != null) {
        context
            .read<ItemDataMap>()
            .insertToMap("price", item!.price!.toString());
        context
            .read<EditItemMap>()
            .insertToMap("price", item!.price!.toString());
      }
      if (item!.weeklyDiscount != null) {
        context
            .read<ItemDataMap>()
            .insertToMap("weeklyDiscount", item!.weeklyDiscount!.toString());
        context
            .read<EditItemMap>()
            .insertToMap("weekly_discount", item!.weeklyDiscount!.toString());
      }
      if (item!.monthlyDiscount != null) {
        context
            .read<ItemDataMap>()
            .insertToMap("monthlyDiscount", item!.monthlyDiscount!.toString());
        context
            .read<EditItemMap>()
            .insertToMap("monthly_discount", item!.monthlyDiscount!.toString());
      }
      if (item!.weeklyDiscountType != null) {
        context.read<ItemDataMap>().insertToMap(
            "weeklyDiscountType", item!.weeklyDiscountType!.toString());
        context.read<EditItemMap>().insertToMap(
            "weekly_discount_type", item!.weeklyDiscountType!.toString());
      }
      if (item!.monthlyDiscountType != null) {
        context.read<ItemDataMap>().insertToMap(
            "monthlyDiscountType", item!.monthlyDiscountType!.toString());
        context.read<EditItemMap>().insertToMap(
            "monthly_discount_type", item!.monthlyDiscountType!.toString());
      }
      if (item!.latitude != null) {
        context
            .read<ItemDataMap>()
            .insertToMap("latitude", item!.latitude!.toString());
        context
            .read<EditItemMap>()
            .insertToMap("platitude", item!.latitude!.toString());
      }
      if (item!.longitude != null) {
        context
            .read<ItemDataMap>()
            .insertToMap("longitude", item!.longitude!.toString());
        context
            .read<EditItemMap>()
            .insertToMap("plongitude", item!.longitude!.toString());
      }
      if (item!.zipPostalCode != null) {
        context
            .read<ItemDataMap>()
            .insertToMap("zipPostalCode", item!.zipPostalCode!.toString());
        context
            .read<EditItemMap>()
            .insertToMap("zip_postal_code", item!.zipPostalCode!.toString());
      }
      if (item!.stateRegion != null) {
        context
            .read<ItemDataMap>()
            .insertToMap("stateRegion", item!.stateRegion!.toString());
        context
            .read<EditItemMap>()
            .insertToMap("state_region", item!.stateRegion!.toString());
      }
      if (item!.city != null) {
        context.read<ItemDataMap>().insertToMap("city", item!.city!.toString());
        context
            .read<EditItemMap>()
            .insertToMap("city_name", item!.city!.toString());
      }
      if (item!.country != null) {
        context
            .read<ItemDataMap>()
            .insertToMap("country", item!.country!.toString());
        context
            .read<EditItemMap>()
            .insertToMap("country", item!.country!.toString());
      }
      if (item!.bookingPoliciesId != null) {
        context
            .read<ItemDataMap>()
            .insertToMap("bookingPoliciesId", item!.bookingPoliciesId!);
        context
            .read<EditItemMap>()
            .insertToMap("booking_policies_id", item!.bookingPoliciesId!);
      }
      if (item!.amenitiesId != null) {
        context.read<ItemDataMap>().insertToMap(
            "amenitiesId",
            item!.amenitiesId!
                .split(",")
                .map((s) {
                  try {
                    return int.parse(s.trim());
                  } catch (e) {
                    return null;
                  }
                })
                .where((id) => id != null)
                .toList());
        context.read<EditItemMap>().insertToMap(
            "features_id",
            "${item!.amenitiesId!.split(",").map((s) {
                  try {
                    return int.parse(s.trim());
                  } catch (e) {
                    return null;
                  }
                }).where((id) => id != null).toList()}");
      }

      if (item!.metaData != null) {
        var itemInfoDescription = json.decode(item!.metaData!);
        context
            .read<ItemDataMap>()
            .insertToMap("rules", itemInfoDescription["rules"]);
        context
            .read<EditMetaDataMap>()
            .insertToMap("rules", "${itemInfoDescription["rules"]}");

        context.read<ItemDataMap>().insertToMap(
            "subcategory_id", itemInfoDescription["subcategory_id".toString()]);
        context.read<ItemDataMap>().insertToMap(
            "category_id", itemInfoDescription["category_id".toString()]);

        context.read<ItemDataMap>().insertToMap("insurance_fee",
            itemInfoDescription["insurance_fee".toString()]?.toString() ?? '');
        context.read<EditMetaDataMap>().insertToMap("insurance_fee",
            itemInfoDescription["insurance_fee".toString()]?.toString() ?? '');

        context.read<ItemDataMap>().insertToMap("serial_no",
            itemInfoDescription["serial_no".toString()]?.toString() ?? '');
        context.read<EditMetaDataMap>().insertToMap("serial_no",
            itemInfoDescription["serial_no".toString()]?.toString() ?? '');

        context.read<ItemDataMap>().insertToMap("doorStep_price",
            itemInfoDescription["doorStep_price".toString()]?.toString() ?? '');
        context.read<EditMetaDataMap>().insertToMap("doorStep_price",
            itemInfoDescription["doorStep_price".toString()]?.toString() ?? '');

        context.read<ItemDataMap>().insertToMap(
            "service_type",
            itemInfoDescription["service_type"].toString() != ""
                ? itemInfoDescription["service_type"].toString()
                : "booking");

        context.read<EditMetaDataMap>().insertToMap(
            "service_type",
            itemInfoDescription["service_type"].toString() != ""
                ? itemInfoDescription["service_type"].toString()
                : "booking");
      }
      if (item!.itemInfo != null) {
        var itemInfo = json.decode(item!.itemInfo!);
        if (itemInfo["additional_rule"]?.toString() != "") {
          context.read<ItemDataMap>().insertToMap("isAdditionalRule", true);
          context.read<ItemDataMap>().insertToMap(
              "additional_rule", itemInfo["additional_rule"]?.toString() ?? '');
          context.read<EditMetaDataMap>().insertToMap(
              "additional_rule", itemInfo["additional_rule"]?.toString() ?? '');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        context.read<UpdateCheckCubit>().updateStep1(false);
        context.read<UpdateCheckCubit>().updateStep2(false);
        goBack();
        return false;
      },
      child: Scaffold(
        backgroundColor: notifires.getbgcolor,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: AppBar(
            backgroundColor: notifires.getbgcolor,
            surfaceTintColor: notifires.getbgcolor,
            automaticallyImplyLeading: false,
            title: Text('Become a Host'.translate(context),
                style: plusJakartaBold(context).copyWith(fontSize: 18)),
            centerTitle: true,
            actions: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                child: InkWell(
                    onTap: () {
                      context.read<UpdateCheckCubit>().updateStep1(false);
                      context.read<UpdateCheckCubit>().updateStep2(false);

                      goBack();
                    },
                    child: Card(
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: notifires.getBoxColor),
                        child: Icon(
                          Icons.close,
                          size: 25,
                          color: getColorBasedOnActiveModuleId(),
                        ),
                      ),
                    )),
              ),
            ],
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.only(left: 18, right: 18),
          child: BlocBuilder<UpdateCheckCubit, UpdateCheckState>(
              builder: (context, state) {
            return HostFlowBackground(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HostFlowHeroCard(
                    badge: 'Edit journey'.translate(context),
                    title: 'Refine your listing in three polished steps'
                        .translate(context),
                    subtitle:
                        'Move through content, visuals, and availability with the same flow and better visual rhythm.'
                            .translate(context),
                    icon: Icons.tune_rounded,
                  ),
                  const SizedBox(height: 14),
                  LabelNames(labelName: 'Step #1'.translate(context)),
                  const SizedBox(height: 8),
                  AbsorbPointer(
                    absorbing:
                        context.read<UpdateCheckCubit>().state.checkUpdateStep1,
                    child: EditContainer(
                      op1: widget.op1,
                      icon: Icon(
                        Icons.local_florist,
                        color: Colors.white,
                      ),
                      title: "Capture the Essence of Your Items"
                          .translate(context),
                      bgcolor: context
                              .read<UpdateCheckCubit>()
                              .state
                              .checkUpdateStep1
                          ? notifires.getInVisibleBoxColor
                          : notifires.getboxcolor,
                      subtitle:
                          "Item categories, amenities, discounts, and location details"
                              .translate(context),
                      onTap: () async {
                        await goTo(EditFirstSection(mode: ScreenMode.edit));
                        setState(() {});
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  LabelNames(labelName: 'Step #2'.translate(context)),
                  const SizedBox(height: 8),
                  AbsorbPointer(
                    absorbing:
                        context.read<UpdateCheckCubit>().state.checkUpdateStep2,
                    child: EditContainer(
                      icon: Icon(
                        Icons.inbox,
                        color: Colors.white,
                      ),
                      title: "Set the Scene for Your Items".translate(context),
                      bgcolor: context
                              .read<UpdateCheckCubit>()
                              .state
                              .checkUpdateStep2
                          ? notifires.getInVisibleBoxColor
                          : notifires.getboxcolor,
                      subtitle:
                          "Upload photos from gallery or camera to showcase your items"
                              .translate(context),
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const UploadImageScreen(
                                    mode: ScreenMode.edit)));
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  LabelNames(labelName: 'Step #3'.translate(context)),
                  const SizedBox(height: 8),
                  EditContainer(
                    op3: widget.op3,
                    icon:
                        const Icon(Icons.thumb_up_off_alt, color: Colors.white),
                    title: "Prepare Your Items for Guests".translate(context),
                    bgcolor: notifires.getboxcolor,
                    subtitle:
                        "Effortless Management with a Dynamic Calendar and Enhanced Availability"
                            .translate(context),
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const EditCalenderOnThirdStepCommon()));
                    },
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}
