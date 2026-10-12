import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/presentation/widgets/user/shimmer_widget.dart';
import 'package:unibooker_classify/presentation/widgets/user/user_miscellaneous_project_elements.dart';
import '../../../../../../core/extensions/workspace.dart';
import '../../../../../app/routes.dart';
import '../../../../../core/utils/common_widgets.dart';
import '../../../../../core/utils/theme/project_colors.dart';
import '../../../../../core/utils/theme/theme_style.dart';
import '../../../../cubits/seller/add_items/add_items_cubit.dart';
import '../../../../cubits/seller/add_items/amenities_cubit.dart';
import '../../../../cubits/seller/add_items/edit_items_cubit.dart';
import '../../common_widget_host.dart';
import 'items_rules_screen.dart';

class AmentiesScreen extends StatefulWidget {
  final VoidCallback? onNextButtonPressed;
  final VoidCallback? onBackButtonPressed;
  final ScreenMode mode;

  const AmentiesScreen({
    super.key,
    this.onNextButtonPressed,
    required this.mode,
    this.onBackButtonPressed,
  });

  @override
  State<AmentiesScreen> createState() => _AmentiesScreenState();
}

class _AmentiesScreenState extends State<AmentiesScreen> {
  bool selectColor = false;
  List selectedAmenitiesList = [];
  @override
  void initState() {
    super.initState();

    if (widget.mode == ScreenMode.edit) {
      context.read<AmenitiesDataCubit>().getAmenities(
            categoryId: context
                .read<ItemDataMap>()
                .getFromMap("subcategory_id")
                .toString(),
          );
      selectedAmenitiesList =
          context.read<ItemDataMap>().getFromMap("amenitiesId");
      
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: notifires.getbgcolor,
        appBar: PreferredSize(
            preferredSize: const Size.fromHeight(85),
            child: widget.mode == ScreenMode.add
                ? InkWell(
                    onTap: () {
                      
                    },
                    child: AppText(
                        txt: "Do you offer any standout \namenities?"
                            .translate(context)),
                  )
                : const SizedBox()),
        body: BlocBuilder<AmenitiesDataCubit, AmenitiesState>(
            builder: (context, state) {
          if (state is AmenitiesDataLoading) {
            return SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 15),
                  AmenitiesShimmer(),
                ],
              ),
            );
          }
          if (state is AmenitiesDataSuccess) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Widgets.hideLoder(context);
            });
            context.read<AmenitiesListCubit>().updateAmenitiesCubit(
                state.amenitiesModel.data?.amenities ?? []);
          }
          if (state is AmenitiesDataFailed) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Widgets.hideLoder(context);
            });
          }
          return HostFlowBackground(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HostFlowHeroCard(
                badge: widget.mode == ScreenMode.edit
                    ? 'Refresh your features'.translate(context)
                    : 'Step 3 · Amenities'.translate(context),
                title: 'Show what makes your item special'.translate(context),
                subtitle:
                    'Select standout amenities to make the listing feel richer and easier to compare.'
                        .translate(context),
                icon: Icons.workspace_premium_rounded,
              ),
              const SizedBox(height: 18),
              HostFlowSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Choose your highlights'.translate(context),
                      style: plusJakartaSemiBold(context).copyWith(
                        fontSize: 16,
                        color: notifires.getwhiteblackColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Guests scan this list quickly, so keep only the features that matter.'
                          .translate(context),
                      style: regular2(context).copyWith(
                        color: notifires.getGrey1whiteColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (context.read<AmenitiesListCubit>().state.isEmpty)
                      Center(child: Text("No Data Found".translate(context)))
                    else
                      Column(
                        children: context
                            .read<AmenitiesListCubit>()
                            .state
                            .map((amenity) {
                          bool isSelected =
                              selectedAmenitiesList.contains(amenity.id);
                           return Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: HostFlowTile(
                              selected: isSelected,
                              onTap: () {
                                if (isSelected) {
                                  selectedAmenitiesList.remove(amenity.id);
                                } else {
                                  selectedAmenitiesList.add(amenity.id);
                                }
                                setState(() {});
                              },
                              leading: Container(
                                height: 40,
                                width: 40,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  color: getColorBasedOnActiveModuleId()
                                      .withValues(alpha: .10),
                                ),
                                child: Icon(
                                  Icons.star_border_rounded,
                                  color: getColorBasedOnActiveModuleId(),
                                ),
                              ),
                              title: amenity.name ?? '',
                              subtitle:
                                  'Tap to include this feature in your listing.'
                                      .translate(context),
                              trailing: Checkbox(
                                side: BorderSide(
                                    color: getColorBasedOnActiveModuleId(),
                                    width: 1),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(3),
                                ),
                                activeColor: getColorBasedOnActiveModuleId(),
                                value: isSelected,
                                onChanged: (newValue) {
                                  if (isSelected) {
                                    selectedAmenitiesList.remove(amenity.id);
                                    context.read<EditItemMap>().insertToMap(
                                        "features_id",
                                        "$selectedAmenitiesList");
                                  } else {
                                    selectedAmenitiesList.add(amenity.id);
                                    context.read<EditItemMap>().insertToMap(
                                        "features_id",
                                        "$selectedAmenitiesList");
                                  }
                                  setState(() {});
                                },
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ],
          ));
        }),
        bottomNavigationBar: BottomHost(
          onTap: () {
            if (widget.mode == ScreenMode.edit) {
              if (selectedAmenitiesList.isEmpty) {
                showErrorToastMessage("Please select any amenities");
                return;
              }
              context
                  .read<EditItemMap>()
                  .insertToMap("features_id", "$selectedAmenitiesList");

              widget.onNextButtonPressed!();
            } else {
              if (selectedAmenitiesList.isEmpty) {
                showErrorToastMessage("Please select any amenities");
                return;
              }

              context
                  .read<AddItemMap>()
                  .insertToMap("features_id", "$selectedAmenitiesList");
              goTo(ItemsRulesScreen(
                mode: ScreenMode.add,
              ));
            }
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
}
