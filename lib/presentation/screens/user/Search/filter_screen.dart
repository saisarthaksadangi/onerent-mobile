import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/user/home/general_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/seller/add_items/amenities_cubit.dart';
import 'package:unibooker_classify/presentation/screens/user/search/search_category_screen.dart';
import 'package:unibooker_classify/presentation/screens/user/search/search_location_screen.dart';
import '../../../../core/extensions/workspace.dart';
import '../../../cubits/user/home/home_cubit.dart';
import '../../../cubits/user/search/search_variable_cubit.dart';

class SearchFilterDialog extends StatefulWidget {
  final VoidCallback? onApply;
  final VoidCallback? onClear;

  const SearchFilterDialog({super.key, this.onApply, this.onClear});

  @override
  State<SearchFilterDialog> createState() => _SearchFilterDialogState();
}

class _SearchFilterDialogState extends State<SearchFilterDialog>
    with SingleTickerProviderStateMixin {
  final TextEditingController locationController = TextEditingController();
  DateTime? checkIn;
  DateTime? checkOut;

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    final state = context.read<SearchVariablesCubit>().state;
    if (state.city != null) locationController.text = state.locationText ?? "";
    if (state.checkIn != null) checkIn = DateTime.tryParse(state.checkIn!);
    if (state.checkout != null) checkOut = DateTime.tryParse(state.checkout!);

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    _scaleAnimation =
        CurvedAnimation(parent: _animationController, curve: Curves.easeOut);

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    locationController.dispose();
    super.dispose();
  }

  void _onDateSelectionChanged(DateRangePickerSelectionChangedArgs args) {
    if (args.value is PickerDateRange) {
      final range = args.value as PickerDateRange;
      setState(() {
        checkIn = range.startDate;
        checkOut = range.endDate;
      });

      final cubit = context.read<SearchVariablesCubit>();
      cubit.updateCheckIn(
          checkIn != null ? DateFormat("yyyy-MM-dd").format(checkIn!) : "");
      cubit.updateCheckOut(
          checkOut != null ? DateFormat("yyyy-MM-dd").format(checkOut!) : "");
    }
  }

  void _clearAll() {
    final cubit = context.read<SearchVariablesCubit>();
    cubit.clearAll();
    context.read<AmenitiesDataCubit>().clearState();
    setState(() {
      checkIn = null;
      checkOut = null;
      locationController.clear();
      isClear = true;
      isClear2 = true;
    });
    _clearFilters();
  }

  void _applyFilters() {
    if (widget.onApply != null) {
      widget.onApply!();
    }
  }

  void _clearFilters() {
    if (widget.onClear != null) {
      widget.onClear!();
    }
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        color: getColorBasedOnActiveModuleId(),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.slidersHorizontal,
                  color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text("Search Filters".translate(context),
                  style: plusJakartaSemiBold(context).copyWith(
                    color: whiteColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  )),
            ],
          ),
          Row(
            children: [
              context.read<SearchVariablesCubit>().state.hasActiveFilters
                  ? GestureDetector(
                      onTap: _clearAll,
                      child: Container(
                          decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(8)),
                          alignment: Alignment.center,
                          padding:
                              EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          child: Text(
                            "Clear All".translate(context),
                            style: plusJakartaBold(context)
                                .copyWith(color: Colors.white),
                          )),
                    )
                  : SizedBox(),
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 8, bottom: 8),
                child: ClipOval(
                  child: GestureDetector(
                    onTap: () {
                      goBack();
                    },
                    child: Container(
                      height: 40,
                      width: 40,
                      color: notifires.getbgcolor,
                      child: Icon(
                        Icons.close,
                        color: getColorBasedOnActiveModuleId(),
                        size: 22,
                      ),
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

  Widget _buildLocationField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Select Location".translate(context),
            style: plusJakartaBold(context)),
        const SizedBox(height: 10),
        BlocBuilder<SearchVariablesCubit, SearchVariablesState>(
            builder: (context, state) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: notifires.getBoxColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                // 🔹 Left Icon + Text
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: getColorBasedOnActiveModuleId()
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        LucideIcons.locate,
                        color: getColorBasedOnActiveModuleId(),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      (context
                                      .read<SearchVariablesCubit>()
                                      .state
                                      .locationText ??
                                  "")
                              .isEmpty
                          ? "All World".translate(context)
                          : context
                                  .read<SearchVariablesCubit>()
                                  .state
                                  .locationText ??
                              "Choose your location".translate(context),
                      style: plusJakartaMedium(context).copyWith(
                        fontSize: 15,
                        color: notifires.getGrey1whiteColor,
                      ),
                    ),
                  ],
                ),
                const Spacer(),

                // 🔹 Right Action Button
                InkWell(
                  onTap: () {
                    goTo(SearchLocationScreen(
                      fromHomePage: false,
                    ));
                  },
                  child: Container(
                    height: 38,
                    width: 38,
                    decoration: BoxDecoration(
                      color: getColorBasedOnActiveModuleId(),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: getColorBasedOnActiveModuleId()
                              .withValues(alpha: 0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.arrow_forward_ios,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildTimeField(BuildContext context) {
    return BlocBuilder<SearchVariablesCubit, SearchVariablesState>(
      builder: (context, state) {
        Future<void> pickTime({required bool isStart}) async {
          final picked = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.now(),
            helpText: isStart ? "Select Start Time" : "Select End Time",
          );

          if (picked != null) {
            final formattedTime = DateFormat.jm().format(
              DateTime(0, 1, 1, picked.hour, picked.minute),
            );

            if (isStart) {
              context
                  .read<SearchVariablesCubit>()
                  .updateStartTime(formattedTime);
            } else {
              context.read<SearchVariablesCubit>().updateEndTime(formattedTime);
            }
          }
        }

        // Helper to format string or TimeOfDay
        String formatTime(String? time) {
          if (time == null || time.isEmpty) return "-- : --";
          try {
            final parsed = DateFormat.jm().parse(time);
            return DateFormat.jm().format(parsed);
          } catch (_) {
            return time;
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Select Time".translate(context),
                style: plusJakartaBold(context)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: notifires.getBoxColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  // 🔹 Start Time
                  Expanded(
                    child: InkWell(
                      onTap: () => pickTime(isStart: true),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: getColorBasedOnActiveModuleId()
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.access_time,
                              color: getColorBasedOnActiveModuleId(),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Start Time".translate(context),
                                style: plusJakartaMedium(context).copyWith(
                                  fontSize: 13,
                                  color: notifires.getGrey1whiteColor
                                      .withValues(alpha: 0.7),
                                ),
                              ),
                              Text(
                                formatTime(state.startTime),
                                style: plusJakartaMedium(context).copyWith(
                                  fontSize: 15,
                                  color: notifires.getGrey1whiteColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 20),
                  Container(
                      width: 1,
                      height: 40,
                      color: Colors.grey.withValues(alpha: 0.3)),
                  const SizedBox(width: 20),

                  // 🔹 End Time
                  Expanded(
                    child: InkWell(
                      onTap: () => pickTime(isStart: false),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: getColorBasedOnActiveModuleId()
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.access_time_filled,
                              color: getColorBasedOnActiveModuleId(),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "End Time".translate(context),
                                style: plusJakartaMedium(context).copyWith(
                                  fontSize: 13,
                                  color: notifires.getGrey1whiteColor
                                      .withValues(alpha: 0.7),
                                ),
                              ),
                              Text(
                                formatTime(state.endTime),
                                style: plusJakartaMedium(context).copyWith(
                                  fontSize: 15,
                                  color: notifires.getGrey1whiteColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPriceRange() {
    return PriceRangeSelector(
      minValue: double.parse(
          context.read<MinSearchPriceCubit>().state.value.toString()),
      maxValue: double.parse(
          context.read<MaxSearchPriceCubit>().state.value.toString()),
      onChanged: (min, max) {
        isClear = false;
        context
            .read<SearchVariablesCubit>()
            .updateMinMaxPrice(min.toInt(), max.toInt());
      },
    );
  }

  bool _showCalendar = false;

  Widget _buildDatePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Choose Start & End Date for Rent".translate(context),
            style: plusJakartaBold(context)),
        const SizedBox(height: 10),

        // 🔹 Date Display / Button
        GestureDetector(
          onTap: () {
            setState(() {
              _showCalendar = !_showCalendar; // toggle calendar
            });
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              color: notifires.getBoxColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  checkIn != null && checkOut != null
                      ? "${DateFormat("dd MMM yyyy").format(checkIn!)}  to  ${DateFormat("dd MMM yyyy").format(checkOut!)}"
                      : "Select start & end date".translate(context),
                  style: plusJakartaMedium(context).copyWith(
                    fontSize: 14,
                  ),
                ),
                Icon(
                  _showCalendar
                      ? Icons.keyboard_arrow_up
                      : Icons.calendar_month_sharp,
                  color: getColorBasedOnActiveModuleId(),
                ),
              ],
            ),
          ),
        ),

        // 🔹 Calendar (toggle)
        if (_showCalendar) ...[
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: notifires.getBoxColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: SfDateRangePicker(
              headerStyle: DateRangePickerHeaderStyle(
                backgroundColor: notifires.getBoxColor,
                textAlign: TextAlign.center,
                textStyle: plusJakartaSemiBold(context)
                    .copyWith(color: getColorBasedOnActiveModuleId()),
              ),
              monthCellStyle: DateRangePickerMonthCellStyle(
                textStyle: plusJakartaRegular(context),
                cellDecoration: BoxDecoration(
                    color: notifires.getboxcolor, shape: BoxShape.circle),
              ),
              monthViewSettings: DateRangePickerMonthViewSettings(
                viewHeaderStyle: DateRangePickerViewHeaderStyle(
                  textStyle: plusJakartaSemiBold(context).copyWith(
                    fontSize: 13,
                    color:
                        getColorBasedOnActiveModuleId(), // Change weekday color
                  ),
                ),
              ),
              allowViewNavigation: false,
              backgroundColor: notifires.getbgcolor,
              selectionMode: DateRangePickerSelectionMode.range,
              startRangeSelectionColor: getColorBasedOnActiveModuleId(),
              endRangeSelectionColor: getColorBasedOnActiveModuleId(),
              rangeSelectionColor:
                  getColorBasedOnActiveModuleId().withValues(alpha: .2),
              todayHighlightColor: getColorBasedOnActiveModuleId(),
              initialSelectedRange: checkIn != null && checkOut != null
                  ? PickerDateRange(checkIn, checkOut)
                  : null,
              onSelectionChanged: (args) {
                _onDateSelectionChanged(args);
                if (args.value is PickerDateRange) {
                  final range = args.value as PickerDateRange;
                  if (range.startDate != null && range.endDate != null) {
                    Future.delayed(const Duration(milliseconds: 300), () {
                      setState(() => _showCalendar = false);
                    });
                  }
                }
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCategoryGrid() {
    return BlocBuilder<HomeDataCubit, HomeDataState>(
      builder: (context, state) {
        if (state is HomeDataLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is HomeDataSuccess) {
          return BlocBuilder<SearchVariablesCubit, SearchVariablesState>(
              builder: (context, searchState) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Choose Category Type".translate(context),
                    style: plusJakartaBold(context)),
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  decoration: BoxDecoration(
                    color: notifires.getBoxColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      // 🔹 Left Icon + Text
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: getColorBasedOnActiveModuleId()
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              LucideIcons.tags,
                              color: getColorBasedOnActiveModuleId(),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            (context
                                            .read<SearchVariablesCubit>()
                                            .state
                                            .selectedCategoryName ??
                                        "")
                                    .isEmpty
                                ? "Choose Category Type".translate(context)
                                : context
                                        .read<SearchVariablesCubit>()
                                        .state
                                        .selectedCategoryName ??
                                    "Choose Category Type".translate(context),
                            style: plusJakartaMedium(context).copyWith(
                              fontSize: 15,
                              color: notifires.getGrey1whiteColor,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),

                      // 🔹 Right Action Button
                      InkWell(
                        onTap: () {
                          goTo(SearchCategoryScreen(
                            subcategories: state.homeItemsModel.categories,
                          ));
                        },
                        child: Container(
                          height: 38,
                          width: 38,
                          decoration: BoxDecoration(
                            color: getColorBasedOnActiveModuleId(),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: getColorBasedOnActiveModuleId()
                                    .withValues(alpha: 0.4),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_forward_ios,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          });
        }
        return const SizedBox();
      },
    );
  }

  Widget buildFeatured() {
    return BlocBuilder<AmenitiesDataCubit, AmenitiesState>(
      builder: (context, state) {
        if (state is AmenitiesDataLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is AmenitiesDataSuccess) {
          final amenities = state.amenitiesModel.data?.amenities ?? [];

          if (amenities.isEmpty) return const SizedBox();

          return BlocBuilder<SearchVariablesCubit, SearchVariablesState>(
            builder: (context, searchState) {
              // maintain selected amenities (for example, in cubit or local state)
              final selected = searchState.selectedAmenities ?? [];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Choose Features".translate(context),
                    style: plusJakartaBold(context).copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: amenities.map((e) {
                      final isSelected = selected.contains(e.id.toString());
                      return GestureDetector(
                        onTap: () {
                          final updated = List<String>.from(selected);
                          if (isSelected) {
                            updated.remove(e.id.toString());
                          } else {
                            updated.add(e.id.toString());
                          }
                          context
                              .read<SearchVariablesCubit>()
                              .updateSelectedAmenities(updated);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? getColorBasedOnActiveModuleId()
                                    .withValues(alpha: .1)
                                : notifires.getBoxColor,
                            border: Border.all(
                              color: isSelected
                                  ? getColorBasedOnActiveModuleId()
                                  : notifires.getGrey3whiteColor,
                              width: 1.3,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isSelected
                                    ? Icons.check_box_rounded
                                    : Icons.check_box_outline_blank_rounded,
                                color: isSelected
                                    ? getColorBasedOnActiveModuleId()
                                    : notifires.getGrey2whiteColor,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                e.name.toString(),
                                style: plusJakartaMedium(context).copyWith(
                                  fontSize: 14,
                                  color: isSelected
                                      ? getColorBasedOnActiveModuleId()
                                      : notifires.getGrey2whiteColor,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              );
            },
          );
        }

        return const SizedBox();
      },
    );
  }

  Widget _buildApplyButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          backgroundColor: getColorBasedOnActiveModuleId(),
          foregroundColor: Colors.white,
        ),
        onPressed: _applyFilters,
        icon: const Icon(LucideIcons.checkCircle, size: 20),
        label: Text(
          "Apply Filters".translate(context),
          style: plusJakartaBold(context).copyWith(color: whiteColor),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLargeScreen = MediaQuery.of(context).size.width > 600;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(
          horizontal: isLargeScreen ? 48 : 16,
          vertical: isLargeScreen ? 72 : 24,
        ),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: isLargeScreen ? 640 : double.infinity,
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          decoration: BoxDecoration(
            color: notifires.getboxcolor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: BlocBuilder<SearchVariablesCubit, SearchVariablesState>(
              builder: (context, searchState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLocationField(),
                        const SizedBox(height: 24),
                        _buildPriceRange(),
                        const SizedBox(height: 24),
                        _buildDatePicker(),
                        (context.read<SearchVariablesCubit>().state.checkIn ??
                                        "")
                                    .toString()
                                    .isNotEmpty &&
                                (context
                                            .read<SearchVariablesCubit>()
                                            .state
                                            .checkout ??
                                        "")
                                    .toString()
                                    .isNotEmpty
                            ? const SizedBox(height: 24)
                            : SizedBox(),
                        (context.read<SearchVariablesCubit>().state.checkIn ??
                                        "")
                                    .toString()
                                    .isNotEmpty &&
                                (context
                                            .read<SearchVariablesCubit>()
                                            .state
                                            .checkout ??
                                        "")
                                    .toString()
                                    .isNotEmpty
                            ? _buildTimeField(context)
                            : SizedBox(),
                        const SizedBox(height: 24),
                        _buildCategoryGrid(),
                        const SizedBox(height: 28),
                        buildFeatured(),
                        const SizedBox(height: 28),
                        _buildApplyButton(),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
