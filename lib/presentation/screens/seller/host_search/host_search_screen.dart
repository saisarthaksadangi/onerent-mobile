import 'dart:async';
 import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:unibooker_classify/presentation/widgets/user/project_bar.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../../domain/entities/general_data_model.dart';
 import '../../../../domain/entities/my_items_model.dart';

import '../../../cubits/seller/host_search/host_search_cubit.dart';
import '../../../widgets/user/data_not_found.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../../widgets/user/shimmer_widget.dart';
import '../../../../../core/utils/common_widgets.dart';
import '../../../../../core/extensions/workspace.dart';
import '../items_host/editItems/edit_first_screen.dart';

class HostSearchScreen extends StatefulWidget {
  const HostSearchScreen({super.key});
  @override
  State<HostSearchScreen> createState() => _HostSearchScreenState();
}

class _HostSearchScreenState extends State<HostSearchScreen> {
  TextEditingController searchText = TextEditingController();

  bool showSuggestions = false;
  final FocusNode _focusNode = FocusNode();
  List<Map<String, String>> recentSearches = [];

  MyItemsModel? myItemsModels;
  List<Items> list = [];
  RefreshController refreshController = RefreshController();
  num offset = 0;
  GeneralDataModel? generalDataModel;
  bool isShimmer = false;
  onLoading() {
    isShimmer = false;
    context
        .read<HostSearchCubit>()
        .hostSearch(search: searchText.text, offset: "$offset");
    refreshController.loadComplete();

    setState(() {});
  }

  onRefresh() {
    isShimmer = true;
    myItemsModels = null;
    list = [];
    setState(() {});
    offset = 0;
    context
        .read<HostSearchCubit>()
        .hostSearch(search: searchText.text, offset: "$offset");
    refreshController.loadComplete();
    refreshController.refreshCompleted();
  }

  @override
  void initState() {
    super.initState();
    item = null;
    initialItems = null;
    context.read<HostSearchCubit>().hostSearch(search: "", offset: "0");
    isShimmer = true;
  }

  Timer? _debounce;
  @override
  void dispose() {
    _focusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  String _previousValue = '';

  void onSearchChanged(String value) {
    isShimmer = true;
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    if (value != _previousValue) {
      _debounce = Timer(const Duration(milliseconds: 1000), () {
        _previousValue = value;
        myItemsModels = null;
        list.clear();
        offset = 0;
        context
            .read<HostSearchCubit>()
            .hostSearch(search: value, offset: "$offset");
      });
    }
  }

  void resetSearch() {
    searchText.clear();
    isShimmer = true;
    myItemsModels = null;
    list = [];
    offset = 0;
    context.read<HostSearchCubit>().hostSearch(search: "", offset: "0");
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return Align(
      alignment: Alignment.center,
      child: SizedBox(
        width: Dimensions.containerWidth,
        child: Scaffold(
          backgroundColor: notifires.getbgcolor,
          appBar: CustomAppBars(
              title: "My Items".translate(context),
              backgroundColor: getColorBasedOnActiveModuleId(),
              titleColor: whiteColor),
          body: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                top: 60,
                child: BlocConsumer<HostSearchCubit, HostSearchState>(
                    listener: (contexts, state) {
                  if (state is SearchDeleteLoading) {
                    Widgets.showLoader(context);
                  }
                  if (state is SearchDeleteSuccess) {
                    Widgets.hideLoder(context);
                    list.removeWhere((item) => item.id.toString() == state.id);
                    showToastMessage(state.massege);
                    setState(() {});
                  } else if (state is SearchFailed) {
                    Widgets.hideLoder(context);

                    showErrorToastMessage(state.error);
                  }
                }, builder: (context, state) {
                  if (state is SearchSuccess) {
                    list.addAll(state.myItemsModel.data!.items!);
                    offset = state.myItemsModel.data!.offset!;
                    context.read<HostSearchCubit>().clearState();
                  } else if (state is SearchFailed) {
                    showErrorToastMessage(state.error);
                  }

                  if (state is SearchLoading) {
                    if (isShimmer == true) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: verticalShimmerWidgetBookable(),
                      );
                    }
                  }

                  return Padding(
                    padding:
                        const EdgeInsets.only(left: 0, right: 0, bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        const SizedBox(height: 10),
                        Expanded(
                          child: SmartRefresher(
                            controller: refreshController,
                            onRefresh: onRefresh,
                            onLoading: onLoading,
                            enablePullUp: offset == -1 ? false : true,
                            child: ListView(
                              children: [
                                list.isEmpty
                                    ? Padding(
                                        padding:
                                            const EdgeInsets.only(top: 250),
                                        child: Center(
                                          child: buildNoDataWidget(
                                            context,
                                            "Product not found"
                                                .translate(context),
                                          ),
                                        ),
                                      )
                                    : ListView.builder(
                                        itemCount: list.length,
                                        shrinkWrap: true,
                                        physics: NeverScrollableScrollPhysics(),
                                        itemBuilder: (context, index) {
                                         
                                          
                                        
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                                left: 15,
                                                right: 15,
                                                bottom: 15),
                                            child: Container(
                                              // height: 360,
                                              width: MediaQuery.of(context)
                                                  .size
                                                  .width,
                                              decoration: BoxDecoration(
                                                color: notifires.getboxcolor,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black
                                                        .withValues(alpha: 0.2),
                                                    blurRadius: 6,
                                                    offset: Offset(0, 4),
                                                  ),
                                                ],
                                              ),
                                              child: Column(
                                                children: [
                                                  Container(
                                                    height: 156,
                                                    width:
                                                        MediaQuery.of(context)
                                                            .size
                                                            .width,
                                                    child: list[index]
                                                                .frontImage
                                                                ?.thumbnail ==
                                                            null
                                                        ? getErrorImage()
                                                        : ClipRRect(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .only(
                                                              topRight: Radius
                                                                  .circular(12),
                                                              topLeft: Radius
                                                                  .circular(12),
                                                            ),
                                                            child: myNetworkImageFitWidth(
                                                                "${list[index].frontImage!.thumbnail}",
                                                                BoxFit.cover),
                                                          ),

                                                    // Image.asset("assets/images/green__rbnj2er55kam_xlarge_2x.png",),
                                                  ),
                                                  SizedBox(
                                                    height: 10,
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 15),
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Expanded(
                                                            child: Text(
                                                          list[index]
                                                              .title
                                                              .toString(),
                                                          maxLines: 1,
                                                          style:
                                                              plusJakartaSemiBold(
                                                                      context)
                                                                  .copyWith(
                                                            fontSize: 15,
                                                          ),
                                                        )),
                                                        // const Spacer(),
                                                        Text(
                                                          "${currency} ${list[index].price}/day",
                                                          maxLines: 1,
                                                          style:
                                                              plusJakartaRegular(
                                                                      context)
                                                                  .copyWith(
                                                            fontSize: 14,
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    height: 3,
                                                  ),
                                                  Divider(),
                                                  SizedBox(
                                                    height: 3,
                                                  ),
                                                  _buildItemLocationAndStatus(
                                                      list[index]),
                                                  SizedBox(
                                                    height: 10,
                                                  ),
                                                  _buildActionButtons(index),
                                                  SizedBox(
                                                    height: 20,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        }),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  height: 60,
                  color: getColorBasedOnActiveModuleId(),
                  child: TextFormField(
                    onChanged: (value) {
                      onSearchChanged(value);
                    },
                    focusNode: _focusNode,
                    style: regular2(context),
                    controller: searchText,
                    decoration: InputDecoration(
                      suffixIcon: searchText.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear,
                                  color: notifires.getgreycolor2),
                              onPressed: () {
                                resetSearch();
                                setState(() {});
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: notifires.getboxcolor,
                      prefixIcon: Icon(Icons.search,
                          color: getColorBasedOnActiveModuleId()),
                      hintStyle: regular2(context),
                      contentPadding: const EdgeInsets.only(top: 0, bottom: 0),
                      hintText: "Search".translate(context),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: grey5, width: 1)),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: grey5, width: 1)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: grey5, width: 1)),
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToEditScreen(int index) {
    item = list[index];

    navigatorKey.currentState!
        .push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            EditFirstScreen(mode: ScreenMode.edit),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      ),
    )
        .then((value) {
      myItemsModels = null;
      offset = 0;
      list.clear();
      context
          .read<HostSearchCubit>()
          .hostSearch(search: searchText.text, offset: "$offset");
      setState(() {});
    });
  }

  Widget _buildItemLocationAndStatus(Items item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        children: [
          SvgPicture.asset(
            "assets/images/location_arrow.svg",
            colorFilter:
                ColorFilter.mode(notifires.getGrey2whiteColor, BlendMode.srcIn),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              (item.address ?? '').length > 50
                  ? "${item.address!.substring(0, 50)}..."
                  : (item.address ?? ''),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: poppinsMedium(context).copyWith(
                fontSize: 11,
              ),
            ),
          ),
          const Spacer(),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: item.status == "0" ? scarletRed : vibrantGreen,
              borderRadius: BorderRadius.circular(5),
            ),
            child: Center(
              child: Text(
                item.status == "0"
                    ? "UnPublish".translate(context)
                    : "Publish".translate(context),
                style: plusJakartaMedium(context).copyWith(
                  fontSize: 11,
                  color: whiteColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildActionButton(
            text: "Delete".translate(context),
            backgroundColor: getColorBasedOnActiveModuleId(),
            textColor: whiteColor,
            onPressed: () => showDeleteDialog(context, index),
          ),
          _buildActionButton(
            text: "EDIT".translate(context),
            backgroundColor: softBlush,
            textColor: getColorBasedOnActiveModuleId(),
            onPressed: () => _navigateToEditScreen(index),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String text,
    required Color backgroundColor,
    required Color textColor,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 45,
        width: MediaQuery.of(context).size.width / 2.5,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            text,
            style: poppinsSemiBold(context).copyWith(
              fontSize: 13,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> showDeleteDialog(BuildContext context, index) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: notifires.getbgcolor,
          surfaceTintColor: notifires.getblackwhiteColor,
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                const Icon(
                  Icons.error,
                  size: 55,
                  color: Colors.red,
                ),
                Text(
                    'Do you want to delete ${list[index].title!.length > 15 ? list[index].title!.substring(0, 16) : list[index].title!} ?'
                        .translate(context),
                    textAlign: TextAlign.center,
                    style: plusJakartaSemiBold(context).copyWith(fontSize: 16)),
              ],
            ),
          ),
          actions: <Widget>[
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                        child: InkWell(
                            onTap: () {},
                            child: InkWell(
                                onTap: () {
                                  navigatorKey.currentState!.pop();
                                },
                                child: Container(
                                    margin: const EdgeInsets.only(
                                        left: 8, right: 8),
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                        border: Border.all(
                                            color:
                                                getColorBasedOnActiveModuleId()),
                                        color: notifires.getbgcolor,
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                    child: Center(
                                        child: Text("Cancel".translate(context),
                                            style: plusJakartaBold(context)
                                                .copyWith(fontSize: 14))))))),
                    Expanded(
                        child: InkWell(
                            onTap: () {
                              navigatorKey.currentState!.pop();

                              // deleteMethod(index);
                              context
                                  .read<HostSearchCubit>()
                                  .deleteItem(id: list[index].id.toString());
                            },
                            child: Container(
                                margin:
                                    const EdgeInsets.only(left: 8, right: 8),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        color: getColorBasedOnActiveModuleId()),
                                    color: getColorBasedOnActiveModuleId(),
                                    borderRadius: BorderRadius.circular(10)),
                                child: Center(
                                    child: Text(
                                  "Yes".translate(context),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                ))))),
                  ],
                ),
                const SizedBox(
                  height: 8,
                )
              ],
            )
          ],
        );
      },
    );
  }
}
