import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';

import 'package:unibooker_classify/presentation/cubits/user/search/search_variable_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/seller/add_items/amenities_cubit.dart';
import 'package:unibooker_classify/presentation/widgets/user/project_bar.dart';

import '../../../../core/utils/theme/theme_style.dart';

class SearchCategoryScreen extends StatefulWidget {
  final List<dynamic>? subcategories;
  const SearchCategoryScreen({super.key, this.subcategories});

  @override
  State<SearchCategoryScreen> createState() => _SearchCategoryScreenState();
}

class _SearchCategoryScreenState extends State<SearchCategoryScreen> {
  List<dynamic>? currentSubcategories;
  List<List<dynamic>> categoryHistory = [];
  String? currentCategoryName;

  @override
  void initState() {
    super.initState();
    currentSubcategories = widget.subcategories;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: notifires.getbgcolor,
        appBar: CustomAppBars(
          title: 'Categories',
          backgroundColor: getColorBasedOnActiveModuleId(),
          titleColor: whiteColor,
          onBackButtonPressed: () {
            if ((context
                        .read<SearchVariablesCubit>()
                        .state
                        .selectedCategoryId ??
                    "")
                .isNotEmpty) {
              context.read<AmenitiesDataCubit>().getAmenities(
                  categoryId: context
                      .read<SearchVariablesCubit>()
                      .state
                      .selectedCategoryId);
            }

            Navigator.pop(context);
          },
        ),
        body: ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: currentSubcategories?.length ?? 0,
          separatorBuilder: (context, index) => SizedBox(),
          itemBuilder: (context, index) {
            final subcategory = currentSubcategories?[index];

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: notifires.getwhiteblackColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () async {
                  context
                      .read<SearchVariablesCubit>()
                      .updateSelectedAmenities([]);

                  if (subcategory.subcategories != null &&
                      subcategory.subcategories.isNotEmpty) {
                    setState(() {
                      categoryHistory.add(currentSubcategories!);
                      currentSubcategories = subcategory.subcategories;
                      currentCategoryName = subcategory.name;

                      context
                          .read<SearchVariablesCubit>()
                          .updateCategory("${subcategory.id ?? ""}");
                      context
                          .read<SearchVariablesCubit>()
                          .updateCategoryName("${subcategory.name ?? ""}");
                    });
                  } else {
                    context
                        .read<SearchVariablesCubit>()
                        .updateCategory("${subcategory.id ?? ""}");
                    context
                        .read<SearchVariablesCubit>()
                        .updateCategoryName("${subcategory.name ?? ""}");

                    context
                        .read<AmenitiesDataCubit>()
                        .getAmenities(categoryId: subcategory.id.toString());

                    goBack();
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      /// Image/Icon
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: getColorBasedOnActiveModuleId()
                              .withValues(alpha: .1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: subcategory.image == null
                              ? Icon(
                                  Icons.image_not_supported,
                                  size: 24,
                                  color: getColorBasedOnActiveModuleId(),
                                )
                              : Image.network(
                                  subcategory.image,
                                  height: 26,
                                  width: 26,
                                  fit: BoxFit.contain,
                                  color: getColorBasedOnActiveModuleId(),
                                ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      /// Name
                      Expanded(
                        child: Text(
                          subcategory.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: plusJakartaSemiBold(context).copyWith(
                            fontSize: 14,
                            color: notifires.getwhiteblackColor,
                          ),
                        ),
                      ),

                      /// Arrow
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: getColorBasedOnActiveModuleId()
                              .withValues(alpha: .15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                          color: getColorBasedOnActiveModuleId(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ));
  }
}
