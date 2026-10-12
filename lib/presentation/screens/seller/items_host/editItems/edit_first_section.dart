import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/utils/common_widgets.dart';

import '../../../../../../core/extensions/workspace.dart';

import '../../../../../core/utils/theme/project_colors.dart';
import '../../../../../core/utils/theme/theme_style.dart';
import '../../../../cubits/seller/add_items/add_items_cubit.dart';
import '../../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../location_screen_host.dart';
import '../addItems/add_items_detail_page.dart';
import '../addItems/amenities_screen.dart';
import '../addItems/items_rules_screen.dart';
import '../addItems/price_screen.dart';

class EditFirstSection extends StatefulWidget {
  final ScreenMode? mode;

  const EditFirstSection({super.key, this.mode});
  @override
  State<EditFirstSection> createState() => _EditFirstSectionState();
}

class _EditFirstSectionState extends State<EditFirstSection>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> editboxProperties = [
    {'icon': Icons.home, 'title': 'Edit Detail'},
    {'icon': Icons.map, 'title': 'Price'},
    {'icon': Icons.location_on, 'title': 'Location'},
    {'icon': Icons.wifi_off, 'title': 'Features'},
    {'icon': Icons.rule_sharp, 'title': 'House & Rules'},
  ];
  List<Map<String, dynamic>> heading = [
    {'title': 'Edit items Detail'},
    {'title': 'What will be your expected price?'},
    {'title': "Where's your place located?"},
    {'title': "Do you offer any standout features?"},
    {'title': "Edit the Policies And rules"},
  ];

  TabController? _tabcontroller;
  int? index;

  @override
  void initState() {
    super.initState();

    _tabcontroller =
        TabController(length: editboxProperties.length, vsync: this);
    _tabcontroller?.addListener(() {
      setState(() {
        index = _tabcontroller?.index;
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AddItemCubit>().getRules();
      context.read<AddItemCubit>().getCancellationPolicy();
    });
  }

  void onBackButtonPressed() {
    if (_tabcontroller!.index > 0) {
      _tabcontroller!.animateTo(_tabcontroller!.index - 1);
    } else {}
  }

  void onNextButtonPressed() {
    if (_tabcontroller!.index < _tabcontroller!.length - 1) {
      _tabcontroller!.animateTo(_tabcontroller!.index + 1);
    } else {}
  }

  @override
  void dispose() {
    _tabcontroller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: notifires.getbgcolor,
      appBar: PreferredSize(
          preferredSize: const Size.fromHeight(156),
          child: AppBar(
            automaticallyImplyLeading: false,
            leading: backButton(context),
            leadingWidth: 80,
            title: Text(
              "Edit Items Detail".translate(context),
              style: heading2Grey1(context),
            ),
            backgroundColor: notifires.getbgcolor,
            surfaceTintColor: notifires.getAppBarColor,
            flexibleSpace: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 40, left: 10, right: 10),
                    child: TabBar(
                      overlayColor:
                          const WidgetStatePropertyAll(Colors.transparent),
                      dividerColor: Colors.transparent,
                      indicatorPadding: EdgeInsets.zero,
                      tabAlignment: TabAlignment.start,
                      isScrollable: true,
                      padding: const EdgeInsets.all(0),
                      controller: _tabcontroller,
                      indicator: null,
                      indicatorColor: Colors.transparent,
                      tabs: editboxProperties.asMap().entries.map((entry) {
                        int idx = entry.key;
                        Map<String, dynamic> item = entry.value;
                        final isActive = _tabcontroller?.index == idx;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Container(
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              color: isActive
                                  ? getColorBasedOnActiveModuleId()
                                  : notifires.getboxcolor,
                              border: Border.all(
                                color: isActive
                                    ? getColorBasedOnActiveModuleId()
                                    : getColorBasedOnActiveModuleId()
                                        .withValues(alpha: .12),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: getColorBasedOnActiveModuleId()
                                      .withValues(alpha: isActive ? .20 : .06),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Container(
                                  height: 30,
                                  width: 30,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                      color: isActive
                                          ? Colors.white.withValues(alpha: .18)
                                          : getColorBasedOnActiveModuleId()
                                              .withValues(alpha: .10),
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Icon(item['icon'],
                                      size: 16,
                                      color: isActive
                                          ? Colors.white
                                          : getColorBasedOnActiveModuleId()),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  item['title'].toString().translate(context),
                                  style: regular3(context).copyWith(
                                      fontSize: 11,
                                      color: isActive
                                          ? Colors.white
                                          : notifires.getGrey2whiteColor),
                                ),
                                const SizedBox(width: 10)
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 18, right: 18, top: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: heading.asMap().entries.map((entry) {
                        int idx = entry.key;
                        Map<String, dynamic> item = entry.value;
                        return _tabcontroller?.index == idx
                            ? Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: notifires.getboxcolor,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    item['title'].toString().translate(context),
                                    style: heading2(context).copyWith(
                                      fontSize: 14,
                                    ),
                                    softWrap: true,
                                  ),
                                ),
                              )
                            : const Text("");
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
              ),
            ),
          )),
      body: BlocBuilder<AddItemCubit, AddItemsState>(builder: (context, state) {
        if (state is ItemsRulesSuccess) {
          // addRulesModel=state.addRulesModel;
          context
              .read<AddRulesCubit>()
              .updateAddRulesCubitC(state.addRulesModel.data?.addRules ?? []);
        } else if (state is CancellationPoliciesSuccess) {
          context
              .read<CancellationPoliciesCubit>()
              .updateCancellationPoliciesCubit(
                  state.cancellationPoliciesModel.data?.cancellationPolicies ??
                      []);
          
        } else if (state is ItemsFailed) {
          showErrorToastMessage(state.error);
        }
        return TabBarView(
          controller: _tabcontroller,
          children: [
            AddItemsDetails(
              onNextButtonPressed: onNextButtonPressed,
              mode: ScreenMode.edit,
            ),
            PriceScreen(
              onNextButtonPressed: onNextButtonPressed,
              mode: ScreenMode.edit,
              onBackButtonPressed: onBackButtonPressed,
            ),
            LocationScreenHost(
              onNextButtonPressed: onNextButtonPressed,
              mode: ScreenMode.edit,
              onBackButtonPressed: onBackButtonPressed,
            ),
            AmentiesScreen(
              onNextButtonPressed: onNextButtonPressed,
              mode: ScreenMode.edit,
              onBackButtonPressed: onBackButtonPressed,
            ),
            ItemsRulesScreen(
              onNextButtonPressed: onNextButtonPressed,
              mode: ScreenMode.edit,
              onBackButtonPressed: onBackButtonPressed,
            ),
          ],
        );
      }),
    );
  }
}
