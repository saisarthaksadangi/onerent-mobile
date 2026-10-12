import 'dart:io';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/presentation/screens/seller/items_host/addItems/price_screen.dart';

import '../../../../../../core/extensions/workspace.dart';

import '../../../../../core/utils/common_widgets.dart';
import '../../../../../core/utils/theme/project_colors.dart';
import '../../../../../core/utils/theme/theme_style.dart';
import '../../../../../domain/entities/item_type_model.dart';
import '../../../../cubits/seller/add_items/add_items_cubit.dart';
import '../../../../cubits/seller/add_items/edit_items_cubit.dart';
import '../../../../widgets/user/custom_text_form_field.dart';
import '../../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../common_widget_host.dart';

class AddItemsDetails extends StatefulWidget {
  final VoidCallback? onNextButtonPressed;
  final ItemTypeModel? properties;
  final ScreenMode mode;

  const AddItemsDetails(
      {Key? key,
      this.onNextButtonPressed,
      required this.mode,
      this.properties});

  @override
  State<AddItemsDetails> createState() => _AddItemsDetailsState();
}

class _AddItemsDetailsState extends State<AddItemsDetails> {
  final _formKey = GlobalKey<FormState>();
  bool numericType = false;
  @override
  void initState() {
    super.initState();
    if (widget.mode == ScreenMode.edit) {
      editTitleName.text = item?.title ?? "";
      editDescriptions.text = item?.description ?? "";
    }
  }

  TextEditingController addTitleName = TextEditingController();
  TextEditingController addDescriptions = TextEditingController();
  TextEditingController editTitleName = TextEditingController();
  TextEditingController editDescriptions = TextEditingController();

  @override
  void dispose() {
    addTitleName.dispose();
    addDescriptions.dispose();
    editTitleName.dispose();
    editDescriptions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: widget.mode == ScreenMode.add
              ? AppText(txt: "Add items Detail".translate(context))
              : const SizedBox()),
      body: SingleChildScrollView(
        child: HostFlowBackground(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HostFlowHeroCard(
                badge: widget.mode == ScreenMode.edit
                    ? 'Refine your listing'.translate(context)
                    : 'Step 1 · Item details'.translate(context),
                title: widget.mode == ScreenMode.edit
                    ? 'Edit the core details'.translate(context)
                    : 'Capture the essence of your item'.translate(context),
                subtitle: widget.mode == ScreenMode.edit
                    ? 'Keep the same functionality while polishing the information user see first.'
                        .translate(context)
                    : 'Start with a strong title, a clear descriptions for a polished listing.'
                        .translate(context),
                icon: Icons.auto_awesome_rounded,
              ),
              const SizedBox(height: 18),
              HostFlowSectionCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Listing essentials'.translate(context),
                        style: plusJakartaSemiBold(context).copyWith(
                          fontSize: 16,
                          color: notifires.getwhiteblackColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Write in a way that feels premium, clear, and trustworthy.'
                            .translate(context),
                        style: regular2(context).copyWith(
                          color: notifires.getGrey1whiteColor,
                        ),
                      ),
                      const SizedBox(height: 18),
                      LabelNames(labelName: 'items Name'.translate(context)),
                      const SizedBox(height: 10),
                      TextFieldRefsForHost(
                        onChange: (value) {
                          context
                              .read<EditItemMap>()
                              .insertToMap("title", "$value");
                          return null;
                        },
                        textInputAction: TextInputAction.done,
                        maxlength: 100,
                        txt: 'Enter Title'.translate(context),
                        textEditingControllerCommon:
                            widget.mode == ScreenMode.edit
                                ? editTitleName
                                : addTitleName,
                        inputType: TextInputType.name,
                        inputAlignment: TextAlign.left,
                      ),
                      const SizedBox(height: 18),
                      LabelNames(
                          labelName: 'items Description'.translate(context)),
                      const SizedBox(height: 10),
                      TextFieldRefsForHost(
                          onChange: (value) {
                            context
                                .read<EditItemMap>()
                                .insertToMap("description", "$value");
                            return null;
                          },
                          textInputAction: TextInputAction.done,
                          txt: 'Enter Description'.translate(context),
                          textEditingControllerCommon:
                              widget.mode == ScreenMode.edit
                                  ? editDescriptions
                                  : addDescriptions,
                          inputType: TextInputType.multiline,
                          minlines: 12,
                          maxlength: 500,
                          maxlines: null,
                          inputAlignment: TextAlign.left),
                      const SizedBox(height: 6),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomHost(
        onTap: () {
          // addItemsHostController.enablepriceFeilds(widget.mode);
          if (widget.mode == ScreenMode.edit) {
            if (editTitleName.text.isEmpty) {
              showErrorToastMessage("The items name field is required");
              return;
            }
            if (editDescriptions.text.isEmpty) {
              showErrorToastMessage("The description field is required");
              return;
            }
            context
                .read<EditItemMap>()
                .insertToMap("title", editTitleName.text);
            context
                .read<EditItemMap>()
                .insertToMap("description", editDescriptions.text);

            widget.onNextButtonPressed!();
          } else {
            if (addTitleName.text.isEmpty) {
              showErrorToastMessage("The items name field is required");
              return;
            }
            if (addDescriptions.text.isEmpty) {
              showErrorToastMessage("The description field is required");
              return;
            }

            context.read<AddItemMap>().insertToMap("title", addTitleName.text);
            context
                .read<AddItemMap>()
                .insertToMap("description", addDescriptions.text);
            goTo(PriceScreen(mode: ScreenMode.add));
          }
        },
        txt: 'Next'.translate(context),
        backButtontxt: "Back".translate(context),
        backOnPressed: (() {
          navigatorKey.currentState!.pop();
        }),
      ),
      bottomSheet: MediaQuery.of(context).viewInsets.bottom == 0
          ? null
          : numericType && Platform.isIOS
              ? Row(
                  children: [
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        setState(() {
                          numericType = false;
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
    );
  }
}
