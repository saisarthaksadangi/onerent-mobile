import 'dart:convert';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/presentation/widgets/user/project_bar.dart';
import 'package:unibooker_classify/presentation/widgets/user/shimmer_widget.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../../../../../core/extensions/workspace.dart';

import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../../domain/entities/calendar_model.dart';
import '../../../cubits/seller/add_items/add_items_cubit.dart';
import '../../../cubits/seller/calendar/calendar_cubit.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';

import 'calendar_shared.dart';
import 'edit_date_status_screen.dart';

class EditCalenderOnThirdStepCommon extends StatefulWidget {
  const EditCalenderOnThirdStepCommon({super.key});

  @override
  State<EditCalenderOnThirdStepCommon> createState() =>
      _EditCalenderOnThirdStepCommonState();
}

class _EditCalenderOnThirdStepCommonState
    extends State<EditCalenderOnThirdStepCommon> {
  DateRangePickerController _dateRangePickerController =
      DateRangePickerController();
  List<PickerDateRange> _selectedDates = [];
  bool _isDateSelected = false;
  List<Map<String, dynamic>> _selectedAvailableRange = [];
  List<Map<String, dynamic>> _selectedNotAvailableRange = [];
  List<dynamic> _myNewDateAndStatusListAvailable = [];
  List<dynamic> _myNewDateAndStatusListNotAvailable = [];
  List<PickerDateRange> _availableDates = [];
  List<PickerDateRange> _notAvailableDates = [];
  List<PickerDateRange> _bookedDates = [];
  CalendarItemId? _calendarItemId;
  ItemDates? _itemDates;
  List<String> _availablePrices = [];
  dynamic _bookedPrice;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  void _loadItems() {
    context.read<CalendarCubit>().getDateForThirdStep(
        itemId: "${item?.id ?? context.read<HostIdCubit>().state}");
  }

  void _refreshData() {
    setState(() {
      _myNewDateAndStatusListAvailable.clear();
      _myNewDateAndStatusListNotAvailable.clear();
      _selectedDates.clear();
      _selectedAvailableRange.clear();
      _selectedNotAvailableRange.clear();
      _availablePrices.clear();
      _bookedDates.clear();
      _calendarItemId = null;
      _availableDates.clear();
      _notAvailableDates.clear();
      _isDateSelected = false;
    });
    _loadItems();
  }

  Future<void> _submitMethod() async {
    final dateMap = context.read<DateMap>();
    final bool isChecked1 = dateMap.getFromMap("isChecked1") ?? false;
    final bool isChecked2 = dateMap.getFromMap("isChecked2") ?? false;
    final String priceText = dateMap.getFromMap("priceText") ?? "";

    if (!isChecked1 && !isChecked2) {
      showErrorToastMessage("Please Select the checkBox".translate(context));
      return;
    }

    final DateTime now = DateTime.now();
    final DateTime maxDate = now.add(const Duration(days: 120));

    if (isChecked1) {
      if (priceText.isEmpty || priceText == "0") {
        showErrorToastMessage(
            "price should not be zero or empty".translate(context));
        return;
      }

      for (var x in _selectedAvailableRange) {
        final DateTime startDate = x['date'].startDate ?? DateTime.now();
        final DateTime endDate = x['date'].endDate ?? DateTime.now();

        if (endDate.isAfter(maxDate)) {
          showErrorToastMessage(
              "The selected date range must be within the current date to the next 120 days."
                  .translate(context));
          return;
        }

        final Duration totalRange = endDate.difference(startDate);
        final List<dynamic> aList = [];

        for (int i = 0; i <= totalRange.inDays; i++) {
          aList.add(jsonEncode({
            "date": DateFormat("yyyy-MM-dd")
                .parse("${x['date'].startDate.add(Duration(days: i))}")
                .toString()
                .split(" ")[0],
            "status": x['status'],
            "price": x['value']
          }));
        }

        _myNewDateAndStatusListAvailable.add(aList);
      }
    }

    if (isChecked2) {
      for (var x in _selectedNotAvailableRange) {
        final DateTime startDate = x['date'].startDate ?? DateTime.now();
        final DateTime endDate = x['date'].endDate ?? DateTime.now();

        if (endDate.isAfter(maxDate)) {
          showErrorToastMessage(
              "The selected date range must be within the current date to the next 120 days.");
          return;
        }

        final Duration totalRange = endDate.difference(startDate);
        final List<dynamic> aList = [];

        for (int i = 0; i <= totalRange.inDays; i++) {
          aList.add(jsonEncode({
            "date": DateFormat("yyyy-MM-dd")
                .parse("${x['date'].startDate.add(Duration(days: i))}")
                .toString()
                .split(" ")[0],
            "status": x['status'],
            "price": "0".toString()
          }));
        }
        _myNewDateAndStatusListNotAvailable.add(aList);
      }
    }

    final Map<String, dynamic> map = {
      "availability_dates": isChecked1
          ? _myNewDateAndStatusListAvailable.toString()
          : _myNewDateAndStatusListNotAvailable.toString(),
      "id": (item?.id ?? context.read<HostIdCubit>().state).toString(),
    };

    context.read<CalendarCubit>().editDate(itemMap: map);
    goBack();
  }

  Widget _buildItemSelectionHeader() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Container(
        decoration: BoxDecoration(
          color: notifires.getBoxColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.fromSize(
                    size: const Size.fromRadius(180),
                    child: FadeInImage.assetNetwork(
                      fadeInCurve: Curves.easeInCirc,
                      placeholder: "assets/images/ezgif.com-crop.gif",
                      height: 50,
                      image: item?.frontImage?.thumbnail ?? "",
                      imageErrorBuilder: (context, error, stackTrace) {
                        return getErrorImage();
                      },
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item?.title ?? "No Title".translate(context),
                      style: heading3Grey1(context),
                    ),
                    Text(
                      item?.description ?? "No Description".translate(context),
                      style: regular2(context),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalendar() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: SizedBox(
        height: 800,
        child: SfDateRangePicker(
          headerStyle: DateRangePickerHeaderStyle(
            backgroundColor: notifires.getboxcolor,
            textAlign: TextAlign.start,
            textStyle: plusJakartaBold(context).copyWith(fontSize: 17),
          ),
          monthCellStyle: DateRangePickerMonthCellStyle(
            blackoutDateTextStyle: const TextStyle(color: Colors.white),
            blackoutDatesDecoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.green.shade100,
            ),
          ),
          controller: _dateRangePickerController,
          monthViewSettings: DateRangePickerMonthViewSettings(
            viewHeaderStyle: DateRangePickerViewHeaderStyle(
              backgroundColor:
                  getColorBasedOnActiveModuleId().withValues(alpha: .4),
              textStyle: plusJakartaSemiBold(context).copyWith(fontSize: 14),
            ),
          ),
          backgroundColor: notifires.getbgcolor,
          navigationDirection: DateRangePickerNavigationDirection.vertical,
          navigationMode: DateRangePickerNavigationMode.scroll,
          enableMultiView: true,
          allowViewNavigation: true,
          minDate: DateTime.now(),
          view: DateRangePickerView.month,
          selectionMode: DateRangePickerSelectionMode.range,
          onSelectionChanged: _handleSelectionChanged,
          cellBuilder: (context, cellDetails) => buildCalendarCell(
            context: context,
            cellDetails: cellDetails,
            bookedDates: _bookedDates,
            availableDates: _availableDates,
            notAvailableDates: _notAvailableDates,
            selectedDates: _selectedDates,
            availablePrices: _availablePrices,
            bookedPrice: _bookedPrice,
            currency: currency,
          ),
        ),
      ),
    );
  }

  void _handleSelectionChanged(DateRangePickerSelectionChangedArgs args) {
    final PickerDateRange? selectedRange = args.value;

    if (selectedRange != null) {
      _selectedDates = [selectedRange];
      final DateTime startDate = selectedRange.startDate ?? DateTime.now();
      final DateTime endDate = selectedRange.endDate ?? DateTime.now();
      final Duration totalRange = endDate.difference(startDate);
      final List<DateTime> allDates = [];

      for (int i = 0; i <= totalRange.inDays; i++) {
        allDates.add(startDate.add(Duration(days: i)));
      }

      setState(() {
        _isDateSelected = allDates.isNotEmpty;
      });

      if (_selectedDates.isNotEmpty) {
        final priceText = context.read<DateMap>().getFromMap("priceText") ?? "";
        _selectedAvailableRange = _selectedDates
            .map((date) => {
                  "date": date,
                  "value": priceText.isEmpty ? "0" : priceText,
                  'status': "Available",
                })
            .toList();

        _selectedNotAvailableRange = _selectedDates
            .map((date) => {
                  "date": date,
                  "value": priceText.isEmpty ? "0" : priceText,
                  'status': "Not Available",
                })
            .toList();
      }
    } else {
      setState(() {
        _isDateSelected = false;
      });
    }
  }

  void _processDateRanges(ItemDates itemDates) {
    final processed = processItemDateRanges(itemDates);
    _availableDates
      ..clear()
      ..addAll(processed.availableDates);
    _notAvailableDates
      ..clear()
      ..addAll(processed.notAvailableDates);
    _bookedDates
      ..clear()
      ..addAll(processed.bookedDates);
    _availablePrices
      ..clear()
      ..addAll(processed.availablePrices);
    _bookedPrice = processed.bookedPrice;
  }

  Widget _buildEditButton() {
    return SizedBox(
      height: 50,
      child: InkWell(
        onTap: () {
          showModalBottomSheet(
            constraints: const BoxConstraints.expand(),
            useRootNavigator: true,
            backgroundColor: notifires.getblackwhiteColor,
            isScrollControlled: true,
            useSafeArea: false,
            context: context,
            builder: (BuildContext context) {
              return UpdatedDateStatusScreen(
                selectedDates: _selectedDates,
                onPressed: _submitMethod,
                selectedAvailableRange: _selectedAvailableRange,
              );
            },
          );
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            InkWell(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.radiusExtraLarge,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: darkbox),
                  color: darkbox,
                  borderRadius:
                      BorderRadius.circular(Dimensions.radiusExtraLarge),
                ),
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 15, color: whiteColor),
                    const SizedBox(width: 5),
                    Text(
                      'Edit'.translate(context),
                      style: smallHeadigAirBd.copyWith(color: whiteColor),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: CustomAppBars(
          title: "Calendar",
          backgroundColor: getColorBasedOnActiveModuleId(),
          titleColor: whiteColor),
      body: BlocConsumer<CalendarCubit, CalendarState>(
          listener: (context, state) {
        if (state is EditDateSuccess) {
          showToastMessage(state.msg);
          _refreshData();
        }
      }, builder: (context, state) {
        if (state is CalendarLoading) {
          return calenderScreenShimmer();
        } else if (state is CalendarDateSuccess) {
          _calendarItemId = state.calendarItemId;

          if (_calendarItemId != null && _calendarItemId!.data != null) {
            _itemDates = _calendarItemId!.data!.itemDates;
            if (_itemDates != null) {
              _processDateRanges(_itemDates!);
            }
          }
          context.read<CalendarCubit>().clearState();
        }
        return ListView(
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _buildItemSelectionHeader(),
            const Divider(thickness: 2, endIndent: 12, indent: 12),
            buildCalendarLegend(context),
            const SizedBox(height: 10),
            _buildCalendar(),
          ],
        );
      }),
      floatingActionButton: _isDateSelected ? _buildEditButton() : null,
      // : null,
    );
  }
}
