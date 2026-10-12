import 'dart:convert';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../../core/extensions/workspace.dart';
import '../../../../../core/utils/theme/project_colors.dart';
import '../../../../../core/utils/theme/theme_style.dart';
import '../../../../../domain/entities/add_rules_model.dart';
import '../../../../../domain/entities/cancellation_policies_model.dart';
import '../../../../cubits/seller/add_items/add_items_cubit.dart';
import '../../../../cubits/seller/add_items/edit_items_cubit.dart';
import '../../../../widgets/user/custom_text_form_field.dart';
import '../../../../widgets/user/shimmer_widget.dart';
import '../../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../common_widget_host.dart';
import '../../upload_image_screen.dart';

class ItemsRulesScreen extends StatefulWidget {
  final VoidCallback? onNextButtonPressed;
  final VoidCallback? onBackButtonPressed;
  final ScreenMode mode;
  const ItemsRulesScreen(
      {super.key,
      this.onNextButtonPressed,
      required this.mode,
      this.onBackButtonPressed});

  @override
  State<ItemsRulesScreen> createState() => _ItemsRulesScreenState();
}

class _ItemsRulesScreenState extends State<ItemsRulesScreen> {
  int selectedRadio = 0;
  bool isChecked = false;
  TextEditingController otherRulesText = TextEditingController();
  List selectedRulesList = [];
  int _pendingInitialRequests = 0;

  bool get _isInitialLoading => _pendingInitialRequests > 0;

  Widget _buildLeadingBadge(IconData icon) {
    return Container(
      height: 40,
      width: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: getColorBasedOnActiveModuleId().withValues(alpha: .10),
      ),
      child: Icon(
        icon,
        color: getColorBasedOnActiveModuleId(),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    if (widget.mode == ScreenMode.edit) {
      selectedRadio =
          context.read<ItemDataMap>().getFromMap("bookingPoliciesId");
      selectedRulesList = context.read<ItemDataMap>().getFromMap("rules");
      otherRulesText.text =
          context.read<ItemDataMap>().getFromMap("additional_rule") ?? "";
      isChecked =
          context.read<ItemDataMap>().getFromMap("isAdditionalRule") ?? false;
    }
    _fetchInitialRulesAndPolicies();
  }

  void _fetchInitialRulesAndPolicies() {
    _pendingInitialRequests = 2;
    context
        .read<CancellationPoliciesCubit>()
        .updateCancellationPoliciesCubit([]);
    context.read<AddRulesCubit>().updateAddRulesCubitC([]);
    context.read<AddItemCubit>().getCancellationPolicy();
    context.read<AddItemCubit>().getRules();
  }

  void _consumeInitialResponse() {
    if (_pendingInitialRequests == 0 || !mounted) {
      return;
    }
    setState(() {
      _pendingInitialRequests = (_pendingInitialRequests - 1).clamp(0, 2);
    });
  }

  Widget _buildRulesScreenShimmer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 18,
          width: 180,
          child: shimmerContainer(),
        ),
        const SizedBox(height: 14),
        ...List.generate(
          3,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SizedBox(height: 72, child: shimmerContainer()),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 18,
          width: 120,
          child: shimmerContainer(),
        ),
        const SizedBox(height: 14),
        ...List.generate(
          4,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SizedBox(height: 72, child: shimmerContainer()),
          ),
        ),
      ],
    );
  }

  bool isLoading = false;
  @override
  void dispose() {
    otherRulesText.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: notifires.getbgcolor,
        appBar: PreferredSize(
            preferredSize: const Size.fromHeight(85),
            child: widget.mode == ScreenMode.add
                ? AppText(txt: "Policies & Rules".translate(context))
                : const SizedBox()),
        body: BlocConsumer<AddItemCubit, AddItemsState>(
          listener: (context, state) {
            if (state is AddItemsLoading) {
              Widgets.showLoader(context);
            }
            if (state is CancellationPoliciesSuccess) {
              context
                  .read<CancellationPoliciesCubit>()
                  .updateCancellationPoliciesCubit(state
                          .cancellationPoliciesModel
                          .data
                          ?.cancellationPolicies ??
                      []);
              _consumeInitialResponse();
            } else if (state is ItemsRulesSuccess) {
              context.read<AddRulesCubit>().updateAddRulesCubitC(
                  state.addRulesModel.data?.addRules ?? []);
              _consumeInitialResponse();
            }
            if (state is AddItemSuccess) {
              Widgets.hideLoder(context);
              var fatchId = state.fetchItemId;
              context
                  .read<HostIdCubit>()
                  .updateHostIdCubit(fatchId.insertItemHost?.id.toString());
              showToastMessage(fatchId.message);
              if (widget.mode == ScreenMode.edit) {
                context.read<UpdateCheckCubit>().updateStep1(true);
                goBack();
              } else {
                goTo(UploadImageScreen(mode: ScreenMode.add));
              }
            } else if (state is ItemsFailed) {
              Widgets.hideLoder(context);
              _consumeInitialResponse();
              showErrorToastMessage(state.error);
            }
          },
          builder: (context, state) {
            return HostFlowBackground(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HostFlowHeroCard(
                    badge: widget.mode == ScreenMode.edit
                        ? 'Finalize your rules'.translate(context)
                        : 'Step 4 · Policies'.translate(context),
                    title: 'Create a refined booking policy'.translate(context),
                    subtitle:
                        'Balance clarity and flexibility with policies,rules, and optional custom notes.'
                            .translate(context),
                    icon: Icons.gavel_rounded,
                  ),
                  const SizedBox(height: 18),
                  HostFlowSectionCard(
                    child: _isInitialLoading
                        ? _buildRulesScreenShimmer()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Cancellation policies".translate(context) +
                                    " :".translate(context),
                                style: plusJakartaSemiBold(context).copyWith(
                                    fontSize: 15,
                                    color: notifires.getPureBlackWhiteColor),
                              ),
                              const SizedBox(height: 14),
                              ListView.separated(
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemCount: context
                                    .read<CancellationPoliciesCubit>()
                                    .state
                                    .length,
                                itemBuilder: (itemBuilder, index) {
                                  CancellationPolicies currentRule = context
                                      .read<CancellationPoliciesCubit>()
                                      .state[index];
                                  final isSelected =
                                      selectedRadio == currentRule.id?.toInt();
                                  return HostFlowTile(
                                    selected: isSelected,
                                    onTap: () {
                                      selectedRadio = currentRule.id!.toInt();
                                      context.read<AddItemMap>().insertToMap(
                                          "booking_policies_id",
                                          "$selectedRadio");
                                      setState(() {});
                                    },
                                    leading: _buildLeadingBadge(
                                        Icons.policy_rounded),
                                    title: context
                                        .read<CancellationPoliciesCubit>()
                                        .state[index]
                                        .name
                                        .toString()
                                        .translate(context),
                                    subtitle:
                                        'Tap to apply this cancellation policy.'
                                            .translate(context),
                                    trailing: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        InkWell(
                                          onTap: () {
                                            showBottomSheetDescription(
                                                context,
                                                context
                                                    .read<
                                                        CancellationPoliciesCubit>()
                                                    .state[index]);
                                          },
                                          child: Text(
                                            "View".translate(context),
                                            style: plusJakartaRegular(context).copyWith(
                                                fontSize: 11,
                                                decoration:
                                                    TextDecoration.underline,
                                                decorationColor:
                                                    getColorBasedOnActiveModuleId(),
                                                color:
                                                    getColorBasedOnActiveModuleId()),
                                          ),
                                        ),
                                        Transform.scale(
                                          scale: 1,
                                          child: Radio(
                                            activeColor:
                                                getColorBasedOnActiveModuleId(),
                                            value: currentRule.id,
                                            onChanged: (value) {
                                              selectedRadio =
                                                  currentRule.id!.toInt();
                                              context
                                                  .read<AddItemMap>()
                                                  .insertToMap(
                                                      "booking_policies_id",
                                                      "$selectedRadio");
                                              setState(() {});
                                            },
                                            groupValue: selectedRadio,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                separatorBuilder:
                                    (BuildContext context, int index) {
                                  return const SizedBox(
                                    height: 5,
                                  );
                                },
                              ),
                              const SizedBox(height: 22),
                              Text(
                                "Adding Rules".translate(context) +
                                    " :".translate(context),
                                style: plusJakartaSemiBold(context).copyWith(
                                    fontSize: 15,
                                    color: notifires.getPureBlackWhiteColor),
                              ),
                              const SizedBox(height: 14),
                              ListView.separated(
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemCount:
                                    context.read<AddRulesCubit>().state.length,
                                itemBuilder: (itemBuilder, index) {
                                  AddRules currentRule = context
                                      .read<AddRulesCubit>()
                                      .state[index];
                                  final isSelected = selectedRulesList
                                      .contains(currentRule.id);
                                  return HostFlowTile(
                                    selected: isSelected,
                                    onTap: () {
                                      setState(() {
                                        if (isSelected) {
                                          selectedRulesList
                                              .remove(currentRule.id);
                                        } else {
                                          selectedRulesList.add(currentRule.id);
                                        }
                                      });
                                    },
                                    leading: _buildLeadingBadge(
                                        Icons.rule_folder_outlined),
                                    title: '${currentRule.name}',
                                    subtitle: 'Tap to include this rule.'
                                        .translate(context),
                                    trailing: Checkbox(
                                      activeColor:
                                          getColorBasedOnActiveModuleId(),
                                      side: BorderSide(
                                          color:
                                              getColorBasedOnActiveModuleId(),
                                          width: 1),
                                      onChanged: (value) {
                                        setState(() {
                                          if (value == true) {
                                            selectedRulesList
                                                .add(currentRule.id);
                                          } else {
                                            selectedRulesList
                                                .remove(currentRule.id);
                                          }
                                        });
                                      },
                                      value: isSelected,
                                    ),
                                  );
                                },
                                separatorBuilder:
                                    (BuildContext context, int index) {
                                  return const SizedBox(
                                    height: 5,
                                  );
                                },
                              ),
                              const SizedBox(height: 10),
                              HostFlowTile(
                                selected: isChecked,
                                onTap: () {
                                  setState(() {
                                    isChecked = !isChecked;
                                  });
                                  if (isChecked == false) {
                                    otherRulesText.clear();
                                  }
                                },
                                leading:
                                    _buildLeadingBadge(Icons.edit_note_rounded),
                                title: "Other".translate(context),
                                subtitle:
                                    'Add a custom rule if the preset options are not enough.'
                                        .translate(context),
                                trailing: Checkbox(
                                  activeColor: getColorBasedOnActiveModuleId(),
                                  side: BorderSide(
                                      color: getColorBasedOnActiveModuleId(),
                                      width: 1),
                                  onChanged: (value) {
                                    setState(() {
                                      isChecked = value ?? false;
                                    });
                                    if (isChecked == false) {
                                      otherRulesText.clear();
                                    }
                                  },
                                  value: isChecked,
                                ),
                              ),
                              const SizedBox(
                                height: 10,
                              ),
                              Visibility(
                                  visible: isChecked,
                                  child: TextFieldRefs(
                                      txt: "Add Rules".translate(context),
                                      textEditingControllerCommon:
                                          otherRulesText,
                                      inputType: TextInputType.text,
                                      inputAlignment: TextAlign.start)),
                              const SizedBox(height: 10)
                            ],
                          ),
                  ),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: BottomHost(
          onTap: () {
            if (_isInitialLoading) {
              showErrorToastMessage("Please wait, loading policies and rules..."
                  .translate(context));
              return;
            }
            if (widget.mode == ScreenMode.edit) {
              if (isChecked && otherRulesText.text.isEmpty) {
                showErrorToastMessage(
                    "Please add rules or uncheck the other rules option"
                        .translate(context));
                return;
              }
              context
                  .read<EditMetaDataMap>()
                  .insertToMap("rules", selectedRulesList);
              context
                  .read<EditMetaDataMap>()
                  .insertToMap("additional_rule", otherRulesText.text);
              context
                  .read<EditMetaDataMap>()
                  .insertToMap("service_type", "booking");
              context
                  .read<EditItemMap>()
                  .insertToMap("id", item!.id.toString());
              context
                  .read<EditItemMap>()
                  .insertToMap("booking_policies_id", "$selectedRadio");
              context.read<EditItemMap>().insertToMap("metaData",
                  jsonEncode(context.read<EditMetaDataMap>().state));

              context.read<AddItemCubit>().updateItem(
                  itemMap: context.read<EditItemMap>().state, context: context);
            } else {
              if (selectedRadio == 0) {
                showErrorToastMessage(
                    "Cancelletation Policy is required".translate(context));
                return;
              }
              if (isChecked && otherRulesText.text.isEmpty) {
                showErrorToastMessage(
                    "Please add rules or uncheck the other rules option"
                        .translate(context));
                return;
              }
              context
                  .read<MetaDataMap>()
                  .insertToMap("rules", selectedRulesList);
              context
                  .read<MetaDataMap>()
                  .insertToMap("additional_rule", otherRulesText.text);
              context
                  .read<MetaDataMap>()
                  .insertToMap("service_type", "booking");
              context.read<AddItemMap>().insertToMap(
                  "metaData", jsonEncode(context.read<MetaDataMap>().state));

              context.read<AddItemCubit>().addItemData(
                  itemMap: context.read<AddItemMap>().state, context: context);
            }
          },
          txt: widget.mode == ScreenMode.add
              ? 'Submit'.translate(context)
              : "Update".translate(context),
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
}
