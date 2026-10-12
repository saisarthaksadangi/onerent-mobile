import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:unibooker_classify/core/utils/translate.dart';

import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../domain/entities/items_model.dart';
import '../../../cubits/user/items/items_cubit.dart';
import '../../../widgets/user/data_not_found.dart';
import '../../../widgets/user/project_bar.dart';
import '../../../widgets/user/shimmer_widget.dart';

// ignore: must_be_immutable
class RecommendationScreen extends StatefulWidget {
  String? title;

  String? userId;

  List<dynamic>? dataItemList;
  RecommendationScreen({super.key, this.title, this.userId, this.dataItemList});

  @override
  State<RecommendationScreen> createState() => _RecommendationScreenState();
}

class _RecommendationScreenState extends State<RecommendationScreen> {
  ItemModel? itemModel;
  RefreshController refreshController = RefreshController();
  num offset = 0;
  var list = [];

  List<dynamic> itemList = [];

  @override
  void initState() {
    super.initState();

    itemList = List.from(widget.dataItemList ?? []);
    offset = itemList.length;
  }

  @override
  void dispose() {
    refreshController.dispose();
    super.dispose();
  }

  var isLoading = false;
  var isShimmer = false;

  Future<void> onLoading() async {
    context.read<ItemsCubit>().getUserItems(
          userId: widget.userId,
          offset: offset.toString(),
        );
  }

  Future<void> onRefresh() async {
    offset = 0;
    itemList.clear();

    context.read<ItemsCubit>().getUserItems(
          userId: widget.userId,
          offset: "0",
        );
  }

  stateSetter(fn) => setState(() {});

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: CustomAppBars(
          title: "${widget.title}",
          backgroundColor: getColorBasedOnActiveModuleId(),
          titleColor: whiteColor,
        ),
        backgroundColor: notifires.getbgcolor,
        body: Padding(
            padding: const EdgeInsets.only(top: 15, left: 15, right: 15),
            child:
                BlocBuilder<ItemsCubit, ItemsState>(builder: (context, state) {
              if (state is ItemsLoadingState && itemList.isEmpty) {
                return verticalShimmerWidgetBookable();
              } else if (state is UserItemsSuccessState) {
                if (offset == 0) {
                  itemList.clear();
                }

                itemList.addAll(state.itemModel.data?.items ?? []);

                offset = state.itemModel.data?.offset ?? -1;

                refreshController.refreshCompleted();
                refreshController.loadComplete();
              } else if (state is ItemsFailureState) {
                refreshController.refreshFailed();
                refreshController.loadFailed();

                return buildNoDataWidget(
                  context,
                  state.error,
                );
              }
              return SmartRefresher(
                controller: refreshController,
                enablePullDown: true,
                enablePullUp: offset != -1,
                onRefresh: onRefresh,
                onLoading: onLoading,
                child: itemList.isEmpty
                    ? buildNoDataWidget(
                        context,
                        "No Data Found".translate(context),
                      )
                    : itemVerticalView(
                        itemList,
                        false,
                        false,
                        stateSetter,
                        false,
                      ),
              );
            })),
      ),
    );
  }
}
