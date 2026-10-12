import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/user/check_availability/check_availability_cubit.dart';
import '../../../../app/routes.dart';
import '../../../../core/extensions/workspace.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../../domain/entities/home_items_model.dart';
import '../../../widgets/user/data_not_found.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../bookings/items_booking_summary_screen.dart';

class CheckAvailability extends StatefulWidget {
  final dynamic idFeatured;
  final ItemInfo? itemDetails;
  final dynamic itemId;
  final dynamic hostFirstname;
  final dynamic hostId;
  final dynamic itemTitle;
  final dynamic imageUrl;
  final dynamic itemRating;
  final dynamic address;
  final dynamic distance;
  final List<dynamic>? rulesList;
  final dynamic cancellationTitle;
  final dynamic cancellationDescription;

  const CheckAvailability({
    super.key,
    this.idFeatured,
    this.itemDetails,
    this.itemId,
    this.hostFirstname,
    this.hostId,
    this.itemTitle,
    this.imageUrl,
    this.itemRating,
    this.address,
    this.distance,
    this.rulesList,
    this.cancellationTitle,
    this.cancellationDescription,
  });

  @override
  State<CheckAvailability> createState() => _CheckAvailabilityState();
}

class _CheckAvailabilityState extends State<CheckAvailability> {
  late ColorNotifires notifires;
  @override
  void initState() {
    super.initState();
    final checkDateCubit = context.read<CheckDateApiCubit>();
    final currentId = widget.idFeatured;
    final previousId = checkDateCubit.id;

    if (previousId != currentId) {
      clear();
    }

    checkDateCubit.id = currentId;
    context
        .read<CheckAvailabilityCubit>()
        .getItemsAvailableDates(itemId: currentId.toString());
    final startDate = context.read<StartDateCubit>().state;
    final endDate = context.read<EndDateCubit>().state;

    if (startDate.isNotEmpty && endDate.isNotEmpty && previousId == currentId) {
      try {
        final parsedStartDate = DateTime.parse(startDate);
        final parsedEndDate = DateTime.parse(endDate);

        checkDateCubit.dateRangePickerController.selectedRange =
            PickerDateRange(
          parsedStartDate,
          parsedEndDate,
        );

        if (checkDateCubit.isToday(parsedStartDate)) {
          checkDateCubit.checkDateApi(
            context: context,
            itemId: currentId.toString(),
            startDate: startDate,
            endDate: endDate,
            selectedStartTime: context.read<SelectedStartTimeCubit>().state,
            selectedEndTime: context.read<SelectedEndTimeCubit>().state,
          );
        }
      } catch (e) {
        clear();
      }
    }
  }

  void clear() {
    context.read<CheckDateApiCubit>().dateRangePickerController.selectedRange =
        null;
    context.read<CheckAvailabilityCubit>().clear();
    context.read<CheckDateApiCubit>().clear();
    context.read<AvailableDatesCubit>().clearDates();
    context.read<AvailableDatesPriceCubit>().clearDatesPrices();
    context.read<StartDateCubit>().setStartDate("");
    context.read<EndDateCubit>().setEndDate("");
    context.read<SelectedStartTimeCubit>().setSelectedStartTime("");
    context.read<SelectedEndTimeCubit>().setSelectedEndTime("");
    context.read<CurrentStatusCubit>().updateStatus("");
  }

  Future<void> onPress() async {
    if (context.read<SelectedStartTimeCubit>().state == "") {
      showErrorToastMessage("Select Start time to continue".translate(context));
      return;
    }
    if (context.read<SelectedEndTimeCubit>().state == "") {
      showErrorToastMessage("Select End time to continue".translate(context));
      return;
    }
    if (context.read<StartDateCubit>().state ==
        context.read<EndDateCubit>().state) {
      if (isEndTimeBeforeStartTime(
        context.read<SelectedStartTimeCubit>().state,
        context.read<SelectedEndTimeCubit>().state,
      )) {
        showErrorToastMessage(
            "End time must be after Start time".translate(context));
        return;
      }
    }

    try {
      commonNavigateToBookingSummary(
        context,
        widget.idFeatured,
        widget.itemDetails,
        widget.hostId,
        widget.itemId,
        widget.hostFirstname,
        widget.itemTitle,
        widget.imageUrl,
        widget.itemRating,
        widget.address,
        widget.rulesList,
        widget.cancellationTitle,
        widget.cancellationDescription,
        widget.distance,
      );
    } finally {
      setState(() {});
    }
  }

  commonNavigateToBookingSummary(
    BuildContext context,
    idFeatured,
    itemInfo,
    hostId,
    itemId,
    hostFirstName,
    title,
    frontImageUrl,
    itemRating,
    address,
    rulesList,
    cancellationTitle,
    cancellationDescription,
    distance,
  ) {
    final startDate = context.read<StartDateCubit>().state;
    final endDate = context.read<EndDateCubit>().state;
    final startTime = context.read<SelectedStartTimeCubit>().state;
    final endTime = context.read<SelectedEndTimeCubit>().state;

    if (startDate.isEmpty || endDate.isEmpty) {
      showErrorToastMessage('Select date to continue'.translate(context));
      return;
    }

    if (startTime.isEmpty || endTime.isEmpty) {
      showErrorToastMessage("Select time to continue".translate(context));
      return;
    }

    if (startDate == endDate && isEndTimeBeforeStartTime(startTime, endTime)) {
      showErrorToastMessage(
          "End time must be after Start time".translate(context));
      return;
    }

    final totalNight = context
        .read<CheckDateApiCubit>()
        .getDaysInBetween(
          DateTime.tryParse(startDate)!,
          DateTime.tryParse(endDate)!,
        )
        .length;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ItemsBookingSummeryScreen(
          idFeatured: idFeatured,
          startTime: startTime,
          endTime: endTime,
          totalNight: totalNight,
          itemDetails: itemInfo,
          hostId: hostId,
          itemId: itemId,
          hostFirstname: hostFirstName,
          itemTitle: title,
          imageUrl: frontImageUrl,
          itemRating: itemRating,
          address: address,
          rulesList: rulesList,
          cancellationTitle: cancellationTitle,
          cancellationDescription: cancellationDescription,
          distance: distance,
          startDate: startDate,
          endDate: endDate,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    bool isOpen = false;
    final date = context
            .read<CheckDateApiCubit>()
            .dateRangePickerController
            .displayDate ??
        DateTime.now();
    final locale = Localizations.localeOf(context).languageCode.isNotEmpty
        ? Localizations.localeOf(context).languageCode
        : 'en';
    final monthName = getMonthName(date.month, locale: locale);
    final yearText = convertToLocaleDigits(
      date.year.toString(),
    );
    final screenSize = MediaQuery.sizeOf(context);
    final calendarHeight =
        (screenSize.height * .44).clamp(320.0, 390.0).toDouble();

    return Align(
      alignment: Alignment.center,
      child: Container(
        color: notifires.getbgnextcolor,
        width: Dimensions.containerWidth,
        child: Scaffold(
          backgroundColor: notifires.getbgcolor,
          appBar: AppBar(
            toolbarHeight: 58,
            leadingWidth: 56,
            centerTitle: true,
            scrolledUnderElevation: 0,
            backgroundColor: getColorBasedOnActiveModuleId(),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    clear();
                  },
                  child: Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color: whiteColor.withValues(alpha: .16),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: whiteColor.withValues(alpha: .28),
                        width: .7,
                      ),
                    ),
                    child: Icon(
                      Icons.delete_forever,
                      color: whiteColor,
                      size: 19,
                    ),
                  ),
                ),
              ),
            ],
            leading: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: whiteColor.withValues(alpha: .16),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: whiteColor.withValues(alpha: .28),
                      width: .7,
                    ),
                  ),
                  child: BackIconButton(
                    backgroundColor: Colors.transparent,
                    iconColor: whiteColor,
                  ),
                ),
              ),
            ),
            title: Text(
              'Check Availability'.translate(context),
              style: plusJakartaSemiBold(context).copyWith(
                color: whiteColor,
                fontSize: 15,
              ),
            ),
          ),
          body: BlocBuilder<CheckAvailabilityCubit, CheckAvailabilityState>(
              builder: (context, state) {
            if (state is CheckAvailabilityLoading) {
              return Center(
                  child: CircularProgressIndicator(
                color: getColorBasedOnActiveModuleId(),
              ));
            } else if (state is CheckAvailabilitySuccess) {
              context.read<CheckDateApiCubit>().availableDatesPrice =
                  state.priceList;
              context.read<CheckDateApiCubit>().availableDates = state.dateList;
              context.read<CheckDateApiCubit>().alreadySelectedList =
                  state.bookedDates;
            } else if (state is CheckAvailabilityFailure) {
              return buildNoDataWidget(
                  context, "Something went wrong".translate(context));
            }
            return BlocConsumer<CheckDateApiCubit, CheckDateApiState>(
              listener: (context, checkDateState) {
                if (checkDateState is CheckDateApiSuccess) {
                } else if (checkDateState is CheckDateApiOverlap) {
                  if (isOpen) {
                    return;
                  }
                  isOpen = true;
                  showBookingOverlapBottomSheet(
                    checkDateState.bookingOverlapDetails,
                    checkDateState.nextStartTime,
                  );
                } else if (checkDateState is CheckDateApiFailure) {
                  showErrorToastMessage(
                      checkDateState.error.translate(context));
                }
              },
              builder: (context, checkDateState) {
                return Stack(
                  children: [
                    SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          children: [
                            // Compact month navigator with contained actions.
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: notifires.getboxcolor,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: getColorBasedOnActiveModuleId()
                                      .withValues(alpha: .12),
                                  width: .7,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Select Date".translate(context),
                                    style:
                                        plusJakartaSemiBold(context).copyWith(
                                      color: getColorBasedOnActiveModuleId(),
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Row(
                                    children: [
                                      Container(
                                        height: 32,
                                        width: 32,
                                        decoration: BoxDecoration(
                                          color: getColorBasedOnActiveModuleId()
                                              .withValues(alpha: .08),
                                          shape: BoxShape.circle,
                                        ),
                                        child: IconButton(
                                          padding: EdgeInsets.zero,
                                          icon: Icon(
                                            Icons.arrow_back_ios_new_rounded,
                                            color:
                                                getColorBasedOnActiveModuleId(),
                                            size: 16,
                                          ),
                                          onPressed: () {
                                            final newDate = DateTime(
                                                date.year, date.month - 1, 1);
                                            context
                                                .read<CheckDateApiCubit>()
                                                .dateRangePickerController
                                                .displayDate = newDate;
                                            setState(() {});
                                          },
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          "$monthName $yearText",
                                          textAlign: TextAlign.center,
                                          style:
                                              plusJakartaBold(context).copyWith(
                                            color: notifires
                                                .getPureBlackWhiteColor,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        height: 32,
                                        width: 32,
                                        decoration: BoxDecoration(
                                          color: getColorBasedOnActiveModuleId()
                                              .withValues(alpha: .08),
                                          shape: BoxShape.circle,
                                        ),
                                        child: IconButton(
                                          padding: EdgeInsets.zero,
                                          icon: Icon(
                                            Icons.arrow_forward_ios_rounded,
                                            color:
                                                getColorBasedOnActiveModuleId(),
                                            size: 16,
                                          ),
                                          onPressed: () {
                                            final newDate = DateTime(
                                                date.year, date.month + 1, 1);
                                            context
                                                .read<CheckDateApiCubit>()
                                                .dateRangePickerController
                                                .displayDate = newDate;
                                            setState(() {});
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            // Responsive calendar card; picker behavior is unchanged.
                            Container(
                              height: calendarHeight,
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: notifires.getboxcolor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: getColorBasedOnActiveModuleId()
                                      .withValues(alpha: .12),
                                  width: .7,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: notifires.getPureBlackWhiteColor
                                        .withValues(alpha: .04),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: SfDateRangePicker(
                                headerHeight: 0,
                                backgroundColor: notifires.getboxcolor,
                                allowViewNavigation: false,
                                enablePastDates: true,
                                minDate: DateTime.now(),
                                controller: context
                                    .read<CheckDateApiCubit>()
                                    .dateRangePickerController,
                                selectionMode:
                                    DateRangePickerSelectionMode.range,
                                headerStyle: DateRangePickerHeaderStyle(
                                    textAlign: TextAlign.center,
                                    backgroundColor: notifires.getboxcolor,
                                    textStyle: heading2Grey1(context)),
                                monthViewSettings:
                                    DateRangePickerMonthViewSettings(
                                  dayFormat: 'EEE',
                                  viewHeaderStyle:
                                      DateRangePickerViewHeaderStyle(
                                    textStyle:
                                        plusJakartaBold(context).copyWith(
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                onSelectionChanged: context
                                    .read<CheckDateApiCubit>()
                                    .onSelectionChanged,
                                startRangeSelectionColor: Colors.transparent,
                                endRangeSelectionColor: Colors.transparent,
                                rangeSelectionColor: Colors.transparent,
                                selectionColor: Colors.transparent,
                                cellBuilder: (context, cellDetails) {
                                  DateTime now = DateTime.now();
                                  bool isDateAvailable = context
                                      .read<CheckDateApiCubit>()
                                      .availableDates
                                      .contains(cellDetails.date);
                                  String? priceText;
                                  if (isDateAvailable) {
                                    final index = context
                                        .read<CheckDateApiCubit>()
                                        .availableDates
                                        .indexOf(cellDetails.date);
                                    if (index != -1 &&
                                        index <
                                            context
                                                .read<CheckDateApiCubit>()
                                                .availableDatesPrice
                                                .length) {
                                      priceText =
                                          "$currency ${double.parse(context.read<CheckDateApiCubit>().availableDatesPrice[index].replaceAll(',', '')).toInt()}";
                                      if (priceText.length > 8) {
                                        priceText = priceText.substring(0, 8);
                                      }
                                    }
                                  }
                                  DateTime today =
                                      DateTime(now.year, now.month, now.day);
                                  DateTime cellDate = DateTime(
                                      cellDetails.date.year,
                                      cellDetails.date.month,
                                      cellDetails.date.day);
                                  return Container(
                                    margin: const EdgeInsets.all(1.5),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(9),
                                      border: Border.all(
                                        color: notifires.getGrey1whiteColor
                                            .withValues(alpha: .25),
                                        width: .6,
                                      ),
                                      color: (cellDate.isBefore(today) &&
                                                  cellDate != today) ||
                                              !isDateAvailable
                                          ? Colors.grey.withValues(alpha: .2)
                                          : context
                                                  .read<CheckDateApiCubit>()
                                                  .alreadySelectedList
                                                  .contains(cellDetails.date)
                                              ? pC1.withValues(alpha: .4)
                                              : context.read<StartDateCubit>().state.isNotEmpty &&
                                                      DateTime.parse(context.read<StartDateCubit>().state) ==
                                                          cellDetails.date
                                                  ? getColorBasedOnActiveModuleId()
                                                      .withValues(alpha: 0.4)
                                                  : context.read<EndDateCubit>().state.isNotEmpty &&
                                                          DateTime.parse(context
                                                                  .read<
                                                                      EndDateCubit>()
                                                                  .state) ==
                                                              cellDetails.date
                                                      ? getColorBasedOnActiveModuleId()
                                                          .withValues(
                                                              alpha: 0.4)
                                                      : context.read<StartDateCubit>().state.isNotEmpty &&
                                                              context
                                                                  .read<EndDateCubit>()
                                                                  .state
                                                                  .isNotEmpty &&
                                                              DateTime.parse(context.read<StartDateCubit>().state).isBefore(cellDetails.date) &&
                                                              DateTime.parse(context.read<EndDateCubit>().state).isAfter(cellDetails.date)
                                                          ? getColorBasedOnActiveModuleId().withValues(alpha: 0.4)
                                                          : Colors.transparent,
                                    ),
                                    child: Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            convertToLocaleDigits(cellDetails
                                                .date.day
                                                .toString()),
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontFamily: "PoppinsMedium",
                                              color: (cellDate
                                                          .isBefore(today) &&
                                                      cellDate != today)
                                                  ? Colors.grey.shade600
                                                  : context
                                                          .read<
                                                              CheckDateApiCubit>()
                                                          .alreadySelectedList
                                                          .contains(
                                                              cellDetails.date)
                                                      ? notifires
                                                          .getGrey2whiteColor
                                                      : isDateAvailable
                                                          ? notifires
                                                              .getGrey1whiteColor
                                                          : Colors
                                                              .grey.shade600,
                                              decoration: (cellDate.isBefore(
                                                              today) &&
                                                          cellDate != today) ||
                                                      !isDateAvailable
                                                  ? TextDecoration.lineThrough
                                                  : TextDecoration.none,
                                            ),
                                          ),
                                          if (priceText != null)
                                            Text(
                                              convertToLocaleDigits(
                                                  priceText.toString()),
                                              style: regular(context).copyWith(
                                                fontSize: 9,
                                                color:
                                                    (cellDate.isBefore(today) &&
                                                                cellDate !=
                                                                    today) ||
                                                            !isDateAvailable
                                                        ? notifires
                                                            .getGrey4whiteColor
                                                        : notifires
                                                            .getGrey2whiteColor,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 10),
                            // Responsive legend chips avoid narrow-screen overflow.
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: notifires.getboxcolor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: notifires.getGrey3whiteColor
                                      .withValues(alpha: .10),
                                  width: .6,
                                ),
                              ),
                              child: Wrap(
                                alignment: WrapAlignment.start,
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  _buildLegendChip(
                                    color: pC1.withValues(alpha: .55),
                                    label: "Not Available".translate(context),
                                  ),
                                  _buildLegendChip(
                                    color: getColorBasedOnActiveModuleId()
                                        .withValues(alpha: 0.4),
                                    label: "Selected for Booking"
                                        .translate(context),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            // Date values are grouped into compact themed cards.
                            Row(
                              children: [
                                Expanded(
                                  child: BlocBuilder<StartDateCubit, String>(
                                    builder: (context, startDate) {
                                      return _buildDateSelectionCard(
                                        label: "Trip Start date"
                                            .translate(context),
                                        value: startDate.isNotEmpty
                                            ? startDate
                                            : 'YYYY-MM-DD',
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildDateSelectionCard(
                                    label: "Trip End date".translate(context),
                                    value: context
                                            .watch<EndDateCubit>()
                                            .state
                                            .isNotEmpty
                                        ? context.watch<EndDateCubit>().state
                                        : 'YYYY-MM-DD',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            if (context
                                    .read<CheckDateApiCubit>()
                                    .checkDateResult ==
                                true)
                              Row(
                                children: [
                                  startTime(),
                                  const SizedBox(width: 10),
                                  endTime(),
                                ],
                              ),
                            SizedBox(
                              height: MediaQuery.paddingOf(context).bottom + 76,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (context.read<CheckDateApiCubit>().isDateChecking ||
                        checkDateState is CheckDateApiLoading)
                      Positioned(
                        top: 12,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: richBlack.withValues(alpha: .68),
                              border: Border.all(
                                color: getColorBasedOnActiveModuleId()
                                    .withValues(alpha: .35),
                                width: .7,
                              ),
                            ),
                            child: SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: getColorBasedOnActiveModuleId(),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            );
          }),
          bottomNavigationBar:
              BlocBuilder<CheckDateApiCubit, CheckDateApiState>(
            builder: (context, checkDateState) {
              return context.read<CheckDateApiCubit>().checkDateResult == true
                  ? SafeArea(
                      top: false,
                      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: onPress,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: getColorBasedOnActiveModuleId(),
                            foregroundColor: whiteColor,
                            elevation: 3,
                            shadowColor: getColorBasedOnActiveModuleId()
                                .withValues(alpha: .28),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Book Now".translate(context),
                                style: plusJakartaBold(context).copyWith(
                                  color: whiteColor,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.arrow_forward_rounded,
                                color: whiteColor,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : const SizedBox();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLegendChip({
    required Color color,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 9,
            width: 9,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: plusJakartaMedium(context).copyWith(
              fontSize: 10,
              color: notifires.getGrey1whiteColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelectionCard({
    required String label,
    required String value,
  }) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      decoration: BoxDecoration(
        color: notifires.getboxcolor,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: getColorBasedOnActiveModuleId().withValues(alpha: .13),
          width: .7,
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 32,
            width: 32,
            decoration: BoxDecoration(
              color: getColorBasedOnActiveModuleId().withValues(alpha: .10),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.calendar_today_outlined,
              color: getColorBasedOnActiveModuleId(),
              size: 16,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: plusJakartaRegular(context).copyWith(
                    fontSize: 10,
                    color: notifires.getGrey3whiteColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: plusJakartaSemiBold(context).copyWith(
                    fontSize: 11,
                    color: notifires.getPureBlackWhiteColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget startTime() {
    return Expanded(
      child: TimePickerPopup(
        hintText: "Start time".translate(context),
        timesList: context.read<CheckDateApiCubit>().getSlotsStartTime(),
        initialValue: context.read<SelectedStartTimeCubit>().state.isNotEmpty
            ? context.read<SelectedStartTimeCubit>().state
            : null,
        onSelected: (value) {
          context.read<SelectedStartTimeCubit>().setSelectedStartTime(value);
          List<String> endSlots =
              context.read<CheckDateApiCubit>().getSlotsEndTime();
          int startIndex = context
              .read<CheckDateApiCubit>()
              .getSlotsStartTime()
              .indexOf(value);
          int endIndex = startIndex + 3;
          final autoEndTime =
              (endIndex < endSlots.length) ? endSlots[endIndex] : endSlots.last;
          context.read<SelectedEndTimeCubit>().setSelectedEndTime(autoEndTime);
        },
        checkmarkColor: getColorBasedOnActiveModuleId(),
      ),
    );
  }

  Widget endTime() {
    return Expanded(
      child: TimePickerEndTime(
        hintText: "End time".translate(context),
        timesList: context.read<CheckDateApiCubit>().getSlotsEndTime(),
        initialValue: context.read<SelectedEndTimeCubit>().state.isNotEmpty
            ? context.read<SelectedEndTimeCubit>().state
            : null,
        onSelected: (value) {
          context.read<SelectedEndTimeCubit>().setSelectedEndTime(value);
        },
        checkmarkColor: getColorBasedOnActiveModuleId(),
      ),
    );
  }

  void showBookingOverlapBottomSheet(
      List bookingOverlapDetails, String nextStartTime) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .72,
          ),
          padding: EdgeInsets.fromLTRB(
            16,
            10,
            16,
            MediaQuery.paddingOf(context).bottom + 12,
          ),
          decoration: BoxDecoration(
            color: notifires.getboxcolor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
            border: Border.all(
              color: getColorBasedOnActiveModuleId().withValues(alpha: .10),
              width: .7,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Refined sheet handle and warning header.
              Align(
                alignment: Alignment.center,
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color:
                        getColorBasedOnActiveModuleId().withValues(alpha: .24),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    height: 34,
                    width: 34,
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: .12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.orange,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Booking Overlap Detected'.translate(context),
                      style: plusJakartaBold(context).copyWith(
                        fontSize: 15,
                        color: notifires.getPureBlackWhiteColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Text(
                'The selected time slots are booked. Please choose another time. The next available slot is shown below.'
                    .translate(context),
                style: plusJakartaRegular(context).copyWith(
                  fontSize: 12,
                  height: 1.4,
                  color: notifires.getGrey3whiteColor,
                ),
              ),
              const SizedBox(height: 10),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: bookingOverlapDetails.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 7),
                  itemBuilder: (context, index) {
                    final booking = bookingOverlapDetails[index];
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: notifires.getbgcolor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.orange.withValues(alpha: .18),
                          width: .7,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_today,
                                color: Colors.orange,
                                size: 16,
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  '${"Date".translate(context)}: ${booking["date"]}',
                                  style: plusJakartaMedium(context).copyWith(
                                    fontSize: 11,
                                    color: notifires.getPureBlackWhiteColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 7),
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time,
                                color: Colors.orange,
                                size: 16,
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  '${"Booked".translate(context)}: ${booking["start_time"]} - ${booking["end_time"]}',
                                  style: plusJakartaRegular(context).copyWith(
                                    fontSize: 11,
                                    color: notifires.getGrey1whiteColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: getColorBasedOnActiveModuleId().withValues(alpha: .09),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      color: getColorBasedOnActiveModuleId(),
                      size: 17,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        '${"Next Available After".translate(context)}: $nextStartTime',
                        style: plusJakartaSemiBold(context).copyWith(
                          fontSize: 11,
                          color: getColorBasedOnActiveModuleId(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              CustomsButtons(
                text: "Continue".translate(context),
                backgroundColor: getColorBasedOnActiveModuleId(),
                onPressed: () {
                  goBack();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
