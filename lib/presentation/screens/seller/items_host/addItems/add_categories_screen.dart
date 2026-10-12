import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/extensions/workspace.dart';
import '../../../../../core/utils/common_widgets.dart';
import '../../../../../core/utils/theme/project_colors.dart';
import '../../../../../core/utils/theme/theme_style.dart';
import '../../../../cubits/seller/add_items/add_items_cubit.dart';
import '../../../../cubits/seller/add_items/amenities_cubit.dart';
import '../../../../widgets/user/user_miscellaneous_project_elements.dart';
import 'add_items_detail_page.dart';

class AddCategoriesScreen extends StatefulWidget {
  final List<dynamic>? subcategories;
  final String? categoryName;
  final VoidCallback? onNextButtonPressed;
  final dynamic categories;
  final ScreenMode mode;
  final String? selectedCategoryId;

  const AddCategoriesScreen({
    super.key,
    required this.subcategories,
    this.categoryName,
    this.onNextButtonPressed,
    required this.mode,
    this.categories,
    this.selectedCategoryId,
  });

  @override
  State<AddCategoriesScreen> createState() => _AddCategoriesScreenState();
}

class _AddCategoriesScreenState extends State<AddCategoriesScreen> {
  List<dynamic>? currentSubcategories;
  List<List<dynamic>> categoryHistory = [];
  String? currentCategoryName;
  int? selectedSubcategoryIndex;
  List<String> categoryPath = [];

  @override
  void initState() {
    super.initState();
    currentCategoryName = widget.categoryName ?? "Categories";
    currentSubcategories = widget.subcategories;

    context.read<AmenitiesDataCubit>().clearState();
  }

  /// ✅ Back to previous category list
  void _goBackCategory() {
    if (categoryHistory.isNotEmpty) {
      setState(() {
        currentSubcategories = categoryHistory.removeLast();
        categoryPath.removeLast();

        currentCategoryName =
            categoryPath.isEmpty ? "Categories" : categoryPath.last;

        selectedSubcategoryIndex = null;
      });
    }
  }

  bool isDialogShowing = false;

  @override
  Widget build(BuildContext context) {
    bool isInsideSubCategory = categoryHistory.isNotEmpty;

    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: AppBar(
        backgroundColor: notifires.getbgcolor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 60,

        /// Show back arrow only if inside nested subcategory
        leading: isInsideSubCategory
            ? Padding(
                padding: const EdgeInsets.only(left: 15, top: 5, bottom: 5),
                child: GestureDetector(
                    onTap: () {
                      _goBackCategory();
                    },
                    child: Row(
                      children: [
                        Container(
                          width: 43,
                          height: 43,
                          decoration: BoxDecoration(
                              color: getColorBasedOnActiveModuleId(),
                              borderRadius: BorderRadius.circular(45)),
                          child: Icon(
                            Icons.arrow_back,
                            color: whiteColor,
                          ),
                        ),
                      ],
                    )),
              )
            : Padding(
                padding: const EdgeInsets.only(left: 15, top: 5, bottom: 5),
                child: InkWell(
                    onTap: () {
                      goBack();
                    },
                    child: Row(
                      children: [
                        Container(
                          width: 43,
                          height: 43,
                          decoration: BoxDecoration(
                              color: getColorBasedOnActiveModuleId(),
                              borderRadius: BorderRadius.circular(45)),
                          child: Icon(
                            Icons.arrow_back,
                            color: whiteColor,
                          ),
                        ),
                      ],
                    )),
              ),

        title: Text(
          currentCategoryName.toString().translate(context),
          style: plusJakartaSemiBold(context).copyWith(
            fontSize: 16,
            color: notifires.getwhiteblackColor,
          ),
        ),
        centerTitle: false,
      ),
      body: BlocBuilder<AmenitiesDataCubit, AmenitiesState>(
        builder: (context, state) {
          if (state is AmenitiesDataLoading) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Widgets.showLoader(context);
            });
          }
          if (state is AmenitiesDataSuccess) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Widgets.hideLoder(context);
              context.read<AmenitiesDataCubit>().clearState();

              final listAmenities = state.amenitiesModel.data?.amenities ?? [];
              context
                  .read<AmenitiesListCubit>()
                  .updateAmenitiesCubit(listAmenities);
              context.read<MetaDataMap>().insertToMap(
                    "category_id",
                    context.read<CategoryIdCubit>().state.toString(),
                  );

              if (listAmenities.isEmpty) {
                showErrorToastMessage(
                  "Selected category does not have any features. Choose another item."
                      .translate(context),
                );
              } else {
                if (widget.mode == ScreenMode.add) {
                  goTo(AddItemsDetails(mode: ScreenMode.add));
                }
              }
            });
          } else if (state is AmenitiesDataFailed) {
            if (isDialogShowing) {
              isDialogShowing = false;
              if (Navigator.canPop(context)) navigatorKey.currentState!.pop();
            }
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Widgets.hideLoder(context);
              showErrorToastMessage(state.error);
            });
          }
          return Column(
            children: [
              Expanded(
                child: currentSubcategories == null ||
                        currentSubcategories!.isEmpty
                    ? const Center(
                        child: Text("No Subcategories Available"),
                      )
                    : Padding(
                        padding: const EdgeInsets.all(15),
                        child: ListView.builder(
                          itemCount: currentSubcategories!.length,
                          itemBuilder: (context, index) {
                            final subcategory = currentSubcategories![index];

                            return InkWell(
                              onTap: () {
                                if (subcategory.subcategories != null &&
                                    subcategory.subcategories.isNotEmpty) {
                                  setState(() {
                                    categoryHistory.add(currentSubcategories!);
                                    currentSubcategories =
                                        subcategory.subcategories;

                                    categoryPath.add(subcategory.name);
                                    currentCategoryName = subcategory.name;

                                    selectedSubcategoryIndex = null;
                                  });
                                } else {
                                  context
                                      .read<CategoryIdCubit>()
                                      .updateCategoryId(subcategory.id);

                                  setState(() {
                                    selectedSubcategoryIndex = index;
                                  });

                                  if (widget.mode == ScreenMode.add) {
                                    context
                                        .read<AmenitiesDataCubit>()
                                        .getAmenities(
                                          categoryId: context
                                              .read<CategoryIdCubit>()
                                              .state
                                              .toString(),
                                        );
                                  } else {
                                    widget.onNextButtonPressed!();
                                  }
                                }
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 0),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: notifires.getboxcolor,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: selectedSubcategoryIndex == index
                                        ? getColorBasedOnActiveModuleId()
                                        : Colors.transparent,
                                    width: 1.3,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      height: 48,
                                      width: 48,
                                      decoration: BoxDecoration(
                                        color: getColorBasedOnActiveModuleId()
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Center(
                                        child: subcategory.image == null
                                            ? Icon(
                                                Icons.category,
                                                color:
                                                    getColorBasedOnActiveModuleId(),
                                              )
                                            : Image.network(
                                                subcategory.image,
                                                height: 26,
                                                width: 26,
                                                fit: BoxFit.contain,
                                              ),
                                      ),
                                    ),

                                    const SizedBox(width: 12),

                                    Expanded(
                                      child: Text(
                                        subcategory.name,
                                        style: plusJakartaSemiBold(context)
                                            .copyWith(
                                          fontSize: 14,
                                          color: notifires.getwhiteblackColor,
                                        ),
                                      ),
                                    ),

                                    /// Arrow if has more subcategories
                                    if (subcategory.subcategories != null &&
                                        subcategory.subcategories.isNotEmpty)
                                      Icon(
                                        Icons.arrow_forward_ios_rounded,
                                        size: 16,
                                        color: getColorBasedOnActiveModuleId(),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
