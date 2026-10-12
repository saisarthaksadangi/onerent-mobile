import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import 'package:unibooker_classify/presentation/cubits/user/home/bottom_bar_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/search/search_variable_cubit.dart';
import 'package:unibooker_classify/presentation/screens/user/search/after_search.dart';
 import 'package:unibooker_classify/presentation/widgets/user/project_bar.dart';

import '../../../../core/utils/theme/project_colors.dart';
import '../../../cubits/user/home/home_cubit.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  List<dynamic> categoryList = [];

  List<dynamic>? currentList;

  List<List<dynamic>> categoryHistory = [];

  String currentTitle = "Explore Your Category";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: CustomAppBars(
        title: currentTitle,
        backgroundColor: getColorBasedOnActiveModuleId(),
        titleColor: whiteColor,
        onBackButtonPressed: () {
          if (categoryHistory.isNotEmpty) {
            setState(() {
              currentList = categoryHistory.removeLast();
              currentTitle = "Explore Your Category";
            });
          } else {
            context.read<BottomBarCubit>().changeTabIndex(0);
          }
        },
      ),
      body: BlocBuilder<HomeDataCubit, HomeDataState>(
        builder: (context, state) {
          if (state is HomeDataLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is HomeDataSuccess) {
            categoryList = state.homeItemsModel.categories;
            currentList ??= categoryList;
          }
          return Padding(
            padding: const EdgeInsets.all(15),
            child: GridView.builder(
              itemCount: currentList?.length ?? 0,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 1,
                mainAxisExtent: 80,
              ),
              itemBuilder: (context, index) {
                final item = currentList![index];

                return InkWell(
                  onTap: () {
                    if (item.subcategories != null &&
                        item.subcategories.isNotEmpty) {
                      setState(() {
                        categoryHistory.add(currentList!);
                        currentList = item.subcategories;
                        currentTitle = item.name;
                      });
                    } else {
                      context
                          .read<SearchVariablesCubit>()
                          .updateCategory(item.id.toString());
                      context
                          .read<SearchVariablesCubit>()
                          .updateCategoryName(item.name.toString());

                      goTo(AfterSearch());
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color:
                          notifires.getwhiteblackColor.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 50,
                          width: 50,
                          decoration: BoxDecoration(
                            color: getColorBasedOnActiveModuleId()
                                .withValues(alpha: .1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: item.image == null
                                ? Icon(Icons.image_not_supported,
                                    size: 24,
                                    color: getColorBasedOnActiveModuleId())
                                : Image.network(
                                    item.image,
                                    height: 26,
                                    width: 26,
                                    fit: BoxFit.contain,
                                    color: getColorBasedOnActiveModuleId(),
                                  ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Text(
                            item.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: plusJakartaSemiBold(context).copyWith(
                              fontSize: 14,
                              color: notifires.getwhiteblackColor,
                            ),
                          ),
                        ),

                        /// Arrow Icon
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
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
