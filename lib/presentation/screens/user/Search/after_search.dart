import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/user/home/home_cubit.dart';
import 'package:unibooker_classify/presentation/screens/user/search/filter_screen.dart';
import 'package:unibooker_classify/presentation/screens/user/search/search_category_screen.dart';
import 'package:unibooker_classify/presentation/screens/user/search/search_location_screen.dart';
import 'package:unibooker_classify/presentation/widgets/user/user_miscellaneous_project_elements.dart';
import '../../../../domain/entities/locations_model.dart';
import '../../../cubits/user/search/search_cubit.dart';
import '../../../cubits/user/search/search_variable_cubit.dart';
import '../../../widgets/user/data_not_found.dart';
import '../../../widgets/user/shimmer_widget.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/common_widgets.dart';

class AfterSearch extends StatefulWidget {
  final List<dynamic>? itemList;
  AfterSearch({super.key, this.itemList});

  @override
  State<AfterSearch> createState() => _AfterSearchState();
}

class _AfterSearchState extends State<AfterSearch> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final RefreshController _refreshController = RefreshController();
  Timer? _debounce;

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    _debounce?.cancel();

    super.dispose();
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 600), () {
      offset = 0;
      showShimmer = true;
      _fetchItems(offset: "0");
    });
    setState(() {});
  }

  List<dynamic>? currentSubcategories;
  List<Locations> locationsList = [];

  bool showShimmer = true;

  void onRefresh() {
    showShimmer = true;
    offset = 0;
    _fetchItems(offset: "0");
    _refreshController.refreshCompleted();
    setState(() {});
  }

  void onLoading() {
    showShimmer = false;

    _fetchItems(offset: "$offset");
    _refreshController.loadComplete();
    setState(() {});
  }

  void _fetchItems({required String offset}) {
    final vars = context.read<SearchVariablesCubit>().state;
    context.read<SearchCubit>().searchItems(
        title: _searchController.text,
        offset: offset,
        limit: "10",
        price: "${vars.minPrice ?? 0} - ${vars.maxPrice ?? 5000}",
        controllervalue: vars.locationText ?? "",
        selectedCategoryId: vars.selectedCategoryId ?? "",
        checkIn: vars.checkIn ?? "",
        checkout: vars.checkout ?? "",
        city: vars.city ?? "",
        zipCode: vars.zipCode ?? "",
        country: vars.country ?? "",
        state: vars.state ?? "",
        radius: vars.radius ?? "",
        centralLat: vars.centralLat ?? "",
        centralLng: vars.centralLng ?? "",
        selectredeShortByvalue: vars.sort ?? "",
        startTime: vars.startTime ?? "",
        endTime: vars.endTime ?? "",
        selectedFeatures: vars.selectedAmenities ?? []);
  }

  List<dynamic> itemList = [];

  @override
  void initState() {
    super.initState();
    if ((widget.itemList ?? []).isEmpty) {
      _fetchItems(offset: '0');
    } else {
      itemList.addAll(widget.itemList ?? []);
    }
  }

  bool isRowView = false;
  num offset = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: _buildSearchAppBar(context),
      body: Stack(
        children: [
          Positioned(
            top: 60,
            left: 0,
            right: 0,
            bottom: 0,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: BlocBuilder<SearchCubit, SearchState>(
                builder: (context, state) {
                  if (state is SearchLoadingState && showShimmer) {
                    return verticalShimmerWidgetBookable();
                  } else if (state is SearchFailureState) {
                    context.read<SearchCubit>().clear();
                    itemList = [];
                    showErrorToastMessage(state.error);
                  } else if (state is SearchSuccessState) {
                    if (offset == 0) {
                      itemList = List.of(state.itemModel.data?.items ?? []);
                    } else {
                      itemList = List.of(itemList)
                        ..addAll(state.itemModel.data?.items ?? []);
                    }
                    offset = state.itemModel.data?.offset ?? 0;
                    context.read<SearchCubit>().clear();
                  }
                  return SmartRefresher(
                    controller: _refreshController,
                    enablePullUp: offset != -1,
                    onRefresh: onRefresh,
                    onLoading: onLoading,
                    child: itemList.isEmpty
                        ? buildNoDataWidget(context, "No Items Found")
                        : isRowView
                            ? itemRowView(
                                itemList,
                                false,
                                setState,
                              )
                            : itemVerticalView(
                                itemList, false, false, setState, false),
                  );
                },
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: getColorBasedOnActiveModuleId(),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Stack(
                        children: [
                          _FancyActionButton(
                            icon: Icons.filter_alt_rounded,
                            label: "Filter".translate(context),
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (_) => SearchFilterDialog(onApply: () {
                                  goBack();
                                  itemList.clear();
                                  setState(() {});
                                  _fetchItems(offset: "0");
                                }, onClear: () {
                                  goBack();
                                  itemList.clear();
                                  setState(() {});
                                  _fetchItems(offset: "0");
                                }),
                              );
                            },
                          ),
                          context
                                  .read<SearchVariablesCubit>()
                                  .state
                                  .hasActiveFilters
                              ? Positioned(
                                  right: 5,
                                  top: 5,
                                  child: ClipOval(
                                      child: Container(
                                    height: 8,
                                    width: 8,
                                    color: appgreen,
                                  )))
                              : SizedBox()
                        ],
                      ),
                      const SizedBox(width: 10),
                      _FancyActionButton(
                        icon: Icons.sort_rounded,
                        label: "Sort".translate(context),
                        onTap: () {
                          _showSortBottomSheet(context);
                        },
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      _ViewSwitchButton(
                        icon: Icons.view_agenda_rounded,
                        selected: isRowView,
                        onTap: () => setState(() => isRowView = true),
                      ),
                      _ViewSwitchButton(
                        icon: Icons.grid_view_rounded,
                        selected: !isRowView,
                        onTap: () => setState(() => isRowView = false),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  AppBar _buildSearchAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: getColorBasedOnActiveModuleId(),
      automaticallyImplyLeading: false,
      scrolledUnderElevation: 0,
      toolbarHeight: 100,
      elevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 🔹 Location & Category Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Location with dropdown
              InkWell(
                onTap: () async {
                  await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => SearchLocationScreen(
                                fromHomePage: false,
                              )));
                  _fetchItems(offset: "0");
                  offset = 0;
                  showShimmer = true;
                  setState(() {});
                },
                child: Row(
                  children: [
                    Icon(Icons.location_on, size: 18, color: whiteColor),
                    const SizedBox(width: 4),
                    Text(
                      (context
                                      .read<SearchVariablesCubit>()
                                      .state
                                      .locationText ??
                                  "")
                              .isEmpty
                          ? "All World".translate(context)
                          : "${context.read<SearchVariablesCubit>().state.locationText}",
                      style: plusJakartaBold(context).copyWith(
                        fontSize: 14,
                        color: whiteColor,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(Icons.keyboard_arrow_down,
                        size: 18, color: whiteColor),
                  ],
                ),
              ),

              // Category
              if (context
                          .read<SearchVariablesCubit>()
                          .state
                          .selectedCategoryId !=
                      null ||
                  (context
                              .read<SearchVariablesCubit>()
                              .state
                              .selectedCategoryId ??
                          "")
                      .isEmpty)
                BlocBuilder<HomeDataCubit, HomeDataState>(
                    builder: (context, state) {
                  if (state is HomeDataLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is HomeDataSuccess) {
                    currentSubcategories = state.homeItemsModel.categories;
                  }
                  return InkWell(
                    onTap: () async {
                      await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => SearchCategoryScreen(
                                    subcategories: currentSubcategories,
                                  )));
                      _fetchItems(offset: "0");
                      offset = 0;
                      showShimmer = true;
                      setState(() {});
                    },
                    child: Row(
                      children: [
                        Icon(Icons.category, size: 18, color: whiteColor),
                        const SizedBox(width: 4),
                        Text(
                          context
                                  .read<SearchVariablesCubit>()
                                  .state
                                  .selectedCategoryName ??
                              "All".translate(context),
                          style: plusJakartaBold(context).copyWith(
                            fontSize: 14,
                            color: whiteColor,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),

          const SizedBox(height: 8),

          /// 🔹 Back + Search Bar
          Row(
            children: [
              BackIconButton(iconColor: getColorBasedOnActiveModuleId()),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: notifires.getbgcolor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _focusNode,
                    onChanged: _onSearchChanged,
                    cursorColor: getColorBasedOnActiveModuleId(),
                    style: plusJakartaMedium(context)
                        .copyWith(color: notifires.getGrey1whiteColor),
                    decoration: InputDecoration(
                      hintStyle: plusJakartaMedium(context)
                          .copyWith(color: notifires.getGrey3whiteColor),
                      hintText: "Search items".translate(context) + "...",
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.search,
                          color: getColorBasedOnActiveModuleId()),
                      contentPadding: const EdgeInsets.symmetric(vertical: 6),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showSortBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: notifires.getbgcolor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        String? selectedOption;

        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: BlocBuilder<SearchVariablesCubit, SearchVariablesState>(
                  builder: (context, state) {
                selectedOption = state.sort ?? "";
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: InkWell(
                        onTap: () {},
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    Text(
                      "Sort By".translate(context),
                      style: heading2Grey1(context),
                    ),
                    const SizedBox(height: 20),

                    _SortOptionTile(
                      title: "Nearest Location".translate(context),
                      icon: Icons.near_me_rounded,
                      selected: selectedOption == "nearest_location",
                      onTap: () {
                        setState(() => selectedOption = "nearest_location");
                        Navigator.pop(context);

                        context
                            .read<SearchVariablesCubit>()
                            .updateSort(selectedOption ?? "");
                        onRefresh();
                      },
                    ),

                    /// 🔹 Cheapest Price Option
                    _SortOptionTile(
                      title: "Price High to Low".translate(context),
                      icon: Icons.currency_rupee_rounded,
                      selected: selectedOption == "highest_price",
                      onTap: () {
                        setState(() => selectedOption = "highest_price");
                        Navigator.pop(context);

                        context
                            .read<SearchVariablesCubit>()
                            .updateSort(selectedOption ?? "");
                        onRefresh();
                      },
                    ),
                    _SortOptionTile(
                      title: "Price Low to High".translate(context),
                      icon: Icons.currency_rupee_rounded,
                      selected: selectedOption == "cheapest_price",
                      onTap: () {
                        setState(() => selectedOption = "cheapest_price");
                        Navigator.pop(context);

                        context
                            .read<SearchVariablesCubit>()
                            .updateSort(selectedOption ?? "");
                        onRefresh();
                      },
                    ),
                    _SortOptionTile(
                      title: "New to Old".translate(context),
                      icon: Icons.currency_rupee_rounded,
                      selected: selectedOption == "newest_items",
                      onTap: () {
                        setState(() => selectedOption = "newest_items");
                        Navigator.pop(context);

                        context
                            .read<SearchVariablesCubit>()
                            .updateSort(selectedOption ?? "");
                        onRefresh();
                      },
                    ),

                    const SizedBox(height: 10),
                  ],
                );
              }),
            );
          },
        );
      },
    );
  }
}

class _FancyActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _FancyActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: .3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .15),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewSwitchButton extends StatelessWidget {
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ViewSwitchButton({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 22,
          color: selected ? getColorBasedOnActiveModuleId() : Colors.white,
        ),
      ),
    );
  }
}

class _SortOptionTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SortOptionTile({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? getColorBasedOnActiveModuleId().withValues(alpha: 0.1)
              : notifires.getBoxColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                selected ? getColorBasedOnActiveModuleId() : Colors.transparent,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                color: selected
                    ? getColorBasedOnActiveModuleId()
                    : notifires.getGrey1whiteColor,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
            const Spacer(),
            selected
                ? Icon(Icons.check_circle,
                    color: getColorBasedOnActiveModuleId())
                : Icon(
                    Icons.circle_outlined,
                    color: notifires.getGrey3whiteColor,
                  )
          ],
        ),
      ),
    );
  }
}
