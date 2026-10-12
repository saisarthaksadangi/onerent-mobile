import 'package:connection_notifier/connection_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/user/search/search_variable_cubit.dart';
import 'package:unibooker_classify/presentation/screens/user/search/after_search.dart';
import 'package:unibooker_classify/presentation/screens/user/category/item_multi_categories.dart';
import 'package:unibooker_classify/presentation/screens/user/home_screen/slider_home.dart';
import 'package:unibooker_classify/presentation/screens/user/search/filter_screen.dart';
import 'package:unibooker_classify/presentation/screens/user/search/search_location_screen.dart';
import '../../../../core/extensions/workspace.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../cubits/user/home/home_cubit.dart';
import '../../../widgets/user/check_internet_connection.dart';
import '../../../widgets/user/shimmer_widget.dart';

import 'locationscreen.dart';
import '../../../cubits/user/home/general_cubit.dart';

class ItemHomeScreen extends StatefulWidget {
  const ItemHomeScreen({super.key});

  @override
  State<ItemHomeScreen> createState() => _ItemHomeScreenState();
}

class _ItemHomeScreenState extends State<ItemHomeScreen> {
  List<dynamic> categoryList = [];
  List<dynamic> nearItemsList = [];
  List<dynamic> mostViewList = [];
  List<dynamic> featuredItemList = [];
  List<dynamic> newArrivalItemList = [];
  List<dynamic> locationsList = [];

  int currentIndex = 0;
  RefreshController refreshController = RefreshController();
  late ColorNotifires notifires;
  bool isMostViewSelected = true;

  refresh() async {
    context.read<HomeDataCubit>().clear();
    await context.read<HomeDataCubit>().getHomeData();
    refreshController.refreshCompleted();
  }

  @override
  void initState() {
    super.initState();
    getUserDataLocallyToHandleTheState(context);
    context.read<HomeDataCubit>().getHomeData();
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);

    bool isModuleActive(String? value) =>
        value?.trim().toLowerCase() == "active";

    final isItemTypeActive =
        isModuleActive(context.watch<ItemTypeActive>().state.value);
    final isPopularRegionActive =
        isModuleActive(context.watch<PopularLocationActive>().state.value);
    final isFreshRecommendationActive = isModuleActive(
        context.watch<AppFreshRecommedationActive>().state.value);
    final isMostSearchedActive =
        isModuleActive(context.watch<AppMostSearchedActive>().state.value);
    final isMostViewActive =
        isModuleActive(context.watch<AppMostViewedActive>().state.value);

    return PopScope(
      canPop: false,
      onPopInvoked: (v) async => dialogExit(context),
      child: CustomConnectionNotifier(
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: notifires.getbgcolor,
          appBar: HomeAppBar(
            selectedCity: selectRegional,
            selectedCountry: selectRegionalId,
            onLocationTap: () async {
              await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          SearchLocationScreen(fromHomePage: true)));
              setState(() {});
            },
            onSearchTap: () {
              showDialog(
                context: context,
                builder: (context) => SearchFilterDialog(
                  onApply: () {
                    goBack();
                    goTo(AfterSearch());
                  },
                  onClear: () => goBack(),
                ),
              );
            },
          ),
          body: Column(
            children: [
              ConnectionNotifierToggler(
                loading: const CircularProgressIndicator(),
                connected: const SizedBox.shrink(),
                disconnected: const SizedBox.shrink(),
              ),
              Expanded(
                child: SmartRefresher(
                  controller: refreshController,
                  onRefresh: refresh,
                  enablePullUp: false,
                  header: const MaterialClassicHeader(),
                  physics: const BouncingScrollPhysics(),
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        SizedBox(
                          width: Dimensions.containerWidth,
                          child: BlocBuilder<HomeDataCubit, HomeDataState>(
                            builder: (context, state) {
                              if (state is HomeDataLoading) {
                                return homeScreenShimmer();
                              } else if (state is HomeDataSuccess) {
                                categoryList = state.homeItemsModel.categories;
                                nearItemsList =
                                    state.homeItemsModel.nearbyItems;
                                mostViewList =
                                    state.homeItemsModel.mostViewedItems;
                                featuredItemList =
                                    state.homeItemsModel.featuredItems;
                                newArrivalItemList =
                                    state.homeItemsModel.newArrivalItems;
                                locationsList = state.homeItemsModel.locations;
                              }

                              return Column(
                                children: [
                                  const SizedBox(height: 25),
                                  const HomeSliderWidget(),
                                  const SizedBox(height: 10),

                                  // Categories
                                  if (isItemTypeActive) ...[
                                    SectionHeader(
                                      title: "Categories".translate(context),
                                      onTap: () => goTo(
                                          ItemsMultiCategoriesScreen(
                                              subcategories: categoryList)),
                                    ),
                                    const SizedBox(height: 15),
                                    CategoryCardList(
                                        categoryList: categoryList),
                                    const SizedBox(height: 15),
                                  ],

                                  // Fresh Recommendation
                                  if (isFreshRecommendationActive) ...[
                                    SectionHeader(
                                      title: "Fresh Recommendation"
                                          .translate(context),
                                      onTap: () {
                                        context
                                            .read<SearchVariablesCubit>()
                                            .clearAll();
                                        goTo(AfterSearch(
                                            itemList: nearItemsList));
                                      },
                                    ),
                                    const SizedBox(height: 5),
                                    itemHorizontalView(nearItemsList,
                                        (fn) => setState(fn), notifires),
                                    const SizedBox(height: 15),
                                  ],

                                  // Popular Region
                                  if (isPopularRegionActive) ...[
                                    SectionHeader(
                                      title:
                                          "Popular Region".translate(context),
                                      onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (_) =>
                                                  const LocationScreen())),
                                    ),
                                    const SizedBox(height: 15),
                                    homeLocations(locationsList, notifires),
                                    const SizedBox(height: 15),
                                  ],

                                  // Most View / Most Search
                                  if (isMostViewActive &&
                                      isMostSearchedActive) ...[
                                    Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 15),
                                        child: Row(
                                          children: [
                                            GestureDetector(
                                              onTap: () => setState(() =>
                                                  isMostViewSelected = true),
                                              child: Container(
                                                height: 35,
                                                width: 84,
                                                decoration: BoxDecoration(
                                                  boxShadow: [
                                                    BoxShadow(
                                                        color: Colors.black
                                                            .withOpacity(0.1),
                                                        blurRadius: 4,
                                                        offset:
                                                            const Offset(0, 2))
                                                  ],
                                                  color: isMostViewSelected
                                                      ? getColorBasedOnActiveModuleId()
                                                      : notifires.getBoxColor,
                                                  borderRadius:
                                                      const BorderRadius.only(
                                                          topLeft:
                                                              Radius.circular(
                                                                  20),
                                                          bottomLeft:
                                                              Radius.circular(
                                                                  20)),
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    "Most View"
                                                        .translate(context),
                                                    style: plusJakartaSemiBold(
                                                            context)
                                                        .copyWith(
                                                            fontSize: 10,
                                                            color: isMostViewSelected
                                                                ? whiteColor
                                                                : notifires
                                                                    .getPureBlackColor),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () => setState(() =>
                                                  isMostViewSelected = false),
                                              child: Container(
                                                height: 35,
                                                width: 84,
                                                decoration: BoxDecoration(
                                                  boxShadow: [
                                                    BoxShadow(
                                                        color: Colors.black
                                                            .withOpacity(0.1),
                                                        blurRadius: 4,
                                                        offset:
                                                            const Offset(0, 2))
                                                  ],
                                                  color: !isMostViewSelected
                                                      ? getColorBasedOnActiveModuleId()
                                                      : notifires.getBoxColor,
                                                  borderRadius:
                                                      const BorderRadius.only(
                                                          topRight:
                                                              Radius.circular(
                                                                  20),
                                                          bottomRight:
                                                              Radius.circular(
                                                                  20)),
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    "Most Search"
                                                        .translate(context),
                                                    style: plusJakartaSemiBold(
                                                            context)
                                                        .copyWith(
                                                            fontSize: 10,
                                                            color: !isMostViewSelected
                                                                ? whiteColor
                                                                : notifires
                                                                    .getPureBlackColor),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const Spacer(),
                                            InkWell(
                                              onTap: () {
                                                context
                                                    .read<
                                                        SearchVariablesCubit>()
                                                    .clearAll();
                                                goTo(AfterSearch(
                                                    itemList: isMostViewSelected
                                                        ? mostViewList
                                                        : featuredItemList));
                                              },
                                              child: Text(
                                                "See All",
                                                style: plusJakartaMedium(
                                                        context)
                                                    .copyWith(
                                                        fontSize: 14,
                                                        color: notifires
                                                            .getPureBlackWhiteColor),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    itemHorizontalMostView(
                                      isMostViewSelected
                                          ? mostViewList
                                          : featuredItemList,
                                      (fn) => setState(fn),
                                      notifires,
                                    ),
                                  ],

                                  const SizedBox(height: 60),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
