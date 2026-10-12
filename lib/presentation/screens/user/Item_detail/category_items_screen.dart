import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:unibooker_classify/core/utils/translate.dart';

import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../cubits/user/home/category_cubit.dart';
import '../../../widgets/user/data_not_found.dart';
import '../../../widgets/user/project_bar.dart';
import '../../../widgets/user/shimmer_widget.dart';

class CategoryItemsScreen extends StatefulWidget {
  final dynamic id;
  final dynamic categoryName;

  const CategoryItemsScreen({
    super.key,
    this.id,
    this.categoryName,
  });

  @override
  State<CategoryItemsScreen> createState() => _CategoryItemsScreenState();
}

class _CategoryItemsScreenState extends State<CategoryItemsScreen> {
  RefreshController refreshController = RefreshController();
  bool isShimmer = false;
  @override
  void initState() {
    super.initState();

    isShimmer = true;
    context.read<CategoryCubit>().getItemsByCategory(
        categoryId: "${widget.id}", offset: offset.toString());
  }

  @override
  void dispose() {
    refreshController.dispose();
    super.dispose();
  }

  onRefresh() {
    isShimmer = true;
    // categoriesByItemsModel = null;
    list = [];
    setState(() {});
    offset = 0;
    context.read<CategoryCubit>().getItemsByCategory(
        categoryId: "${widget.id}", offset: offset.toString());
    refreshController.refreshCompleted();
    refreshController.loadComplete();
  }

  onLoading() {
    isShimmer = false;
    context.read<CategoryCubit>().getItemsByCategory(
        categoryId: "${widget.id}", offset: offset.toString());
  }

  List<dynamic> list = [];
  num offset = 0;
  stateSetter(fn) => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: notifires.getbgcolor,
        appBar: CustomAppBars(
          title: '${widget.categoryName}',
          backgroundColor: getColorBasedOnActiveModuleId(),
          titleColor: whiteColor,
        ),
        body: Padding(
            padding: const EdgeInsets.only(top: 15, left: 15, right: 15),
            child: BlocBuilder<CategoryCubit, CategoryDataState>(
                builder: (context, state) {
              if (state is CategoryDataLoading) {
                if (isShimmer == true) {
                  return verticalShimmerWidgetBookable();
                }
              } else if (state is CategoryDataSuccess) {
                list.addAll(state.categoriesByItemsModel.data!.items!);
                offset = state.categoriesByItemsModel.data!.offset!;
              } else if (state is CategoryDataFailure) {
                return buildNoDataWidget(
                    context, "Something went wrong".translate(context));
              } else if (list.isEmpty) {
                return buildNoDataWidget(
                    context, "No Data founds".translate(context));
              }
              return SmartRefresher(
                controller: refreshController,
                onRefresh: onRefresh,
                onLoading: onLoading,
                enablePullUp: offset == -1 ? false : true,
                child: itemVerticalView(list, false, false, stateSetter, false),
              );
            })));
  }
}
