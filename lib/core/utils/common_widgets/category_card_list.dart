import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/presentation/screens/user/search/after_search.dart';
import '../theme/project_colors.dart';
import '../theme/theme_style.dart';
import '../../../app/routes.dart';
import '../../../presentation/cubits/user/search/search_variable_cubit.dart';
import '../../../presentation/screens/user/category/item_multi_categories.dart';
import 'common_helpers.dart';

class CategoryCardList extends StatefulWidget {
  final List<dynamic> categoryList;

  const CategoryCardList({
    super.key,
    required this.categoryList,
  });

  @override
  State<CategoryCardList> createState() => _CategoryCardListState();
}

class _CategoryCardListState extends State<CategoryCardList> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 99,
      child: Padding(
        padding: const EdgeInsets.only(left: 15),
        child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: widget.categoryList.length,
            itemBuilder: (context, index) {
              var data = widget.categoryList[index];
              return GestureDetector(
                onTap: () {
                  if (data.subcategories != null &&
                      data.subcategories.isNotEmpty) {
                    goTo(ItemsMultiCategoriesScreen(
                      subcategories: data.subcategories,
                    ));
                  } else {
                    context
                        .read<SearchVariablesCubit>()
                        .updateCategory(data.id.toString());
                    context
                        .read<SearchVariablesCubit>()
                        .updateCategoryName(data.name.toString());
                    goTo(AfterSearch());
                  }
                },
                child: Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Container(
                      height: 99,
                      width: 85,
                      decoration: BoxDecoration(
                        color: getColorBasedOnActiveModuleId(),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        // mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 8),
                          Container(
                            height: 46,
                            width: 46,
                            decoration: BoxDecoration(
                              color: whiteColor,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: data.image != null &&
                                      data.image!.isNotEmpty
                                  ? Image.network(
                                      data.image!,
                                      height: 25,
                                      color: getColorBasedOnActiveModuleId(),
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Icon(Icons.broken_image,
                                            color:
                                                getColorBasedOnActiveModuleId(),
                                            size: 25);
                                      },
                                    )
                                  : Icon(Icons.image,
                                      color: getColorBasedOnActiveModuleId(),
                                      size: 25),
                            ),
                          ),
                          SizedBox(
                            height: 5,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              data.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: plusJakartaSemiBold(context).copyWith(
                                fontSize: 12,
                                color: whiteColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
              );
            }),
      ),
    );
  }
}
