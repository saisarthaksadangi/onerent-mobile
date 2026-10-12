import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/presentation/cubits/user/search/search_variable_cubit.dart';
import 'package:unibooker_classify/presentation/screens/user/search/after_search.dart';
 import 'package:unibooker_classify/presentation/widgets/user/project_bar.dart';
import 'package:unibooker_classify/presentation/widgets/user/shimmer_widget.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';

class ItemsMultiCategoriesScreen extends StatefulWidget {
  final List<dynamic>? subcategories;
  final String? categoryName;

  const ItemsMultiCategoriesScreen({
    super.key,
    this.subcategories,
    this.categoryName,
  });

  @override
  State<ItemsMultiCategoriesScreen> createState() =>
      _ItemsMultiCategoriesScreenState();
}

class _ItemsMultiCategoriesScreenState
    extends State<ItemsMultiCategoriesScreen> {
  List<dynamic>? currentSubcategories;
  List<List<dynamic>> categoryHistory = [];
  String? currentCategoryName;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    currentSubcategories = widget.subcategories;
    currentCategoryName = widget.categoryName;

    _startLoading();
  }

  Future<void> _startLoading() async {
    setState(() {
      isLoading = true;
    });

    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: CustomAppBars(
        title: widget.categoryName ?? "Categories",
        backgroundColor: getColorBasedOnActiveModuleId(),
        titleColor: whiteColor,
      ),
      body: isLoading
          ? categoriesShimmer()
          : ListView.separated(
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
                      if (subcategory.subcategories != null &&
                          subcategory.subcategories.isNotEmpty) {
                        setState(() {
                          categoryHistory.add(currentSubcategories!);
                          currentSubcategories = subcategory.subcategories;
                          currentCategoryName = subcategory.name;
                        });
                      } else {
                        context
                            .read<SearchVariablesCubit>()
                            .updateCategory(subcategory.id.toString());

                        context
                            .read<SearchVariablesCubit>()
                            .updateCategoryName(subcategory.name.toString());

                        goTo(AfterSearch());
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          /// Image / Icon
                          Container(
                            height: 50,
                            width: 50,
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
            ),
    );
  }
}
