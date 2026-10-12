import 'dart:convert';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:unibooker_classify/presentation/cubits/user/home/bottom_bar_cubit.dart';
import 'package:unibooker_classify/presentation/widgets/user/project_bar.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../../domain/entities/calendar_model.dart';
import '../../../../domain/entities/my_items_model.dart';
import '../../../cubits/seller/calendar/calendar_cubit.dart';
import '../../../widgets/user/check_internet_connection.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../../widgets/user/shimmer_widget.dart';
import '../../../../../core/utils/common_widgets.dart';
import '../../../../../core/extensions/workspace.dart';

import '../common_widget_host.dart';
import '../initial_host_common_screen.dart';
import 'calendar_shared.dart';
import 'edit_date_status_screen.dart';

class CalendarCommonScreen extends StatefulWidget {
  const CalendarCommonScreen({super.key});

  @override
  State<CalendarCommonScreen> createState() => _CalendarCommonScreenState();
}

class _CalendarCommonScreenState extends State<CalendarCommonScreen> {
  final DateRangePickerController _dateRangePickerController =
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

  MyItemsModel? _myItemsModelHost;
  List<Items> _itemsList = [];
  num _offset = 0;
  num? _lastItemId;
  Items? _lastItems;
  Items? _selectedItem;

  @override
  void initState() {
    super.initState();
    _selectedItem = initialItems;
    _loadItems();
  }

  void _loadItems() {
    // _selectedItem = initialItems;
    context
        .read<CalendarCubit>()
        .getItem(offset: "$_offset", itemId: "${_selectedItem?.id}");
  }

  void _refreshData() {
    setState(() {
      _myItemsModelHost = null;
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
      _offset = 0;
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
      "id": (_selectedItem?.id ?? _lastItemId).toString(),
    };

    context.read<CalendarCubit>().editDate(itemMap: map);
    goBack();
    _offset = 0;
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 100,
                height: 100,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.fromSize(
                    size: const Size.fromRadius(180),
                    child: FadeInImage.assetNetwork(
                      fadeInCurve: Curves.easeInCirc,
                      placeholder: "assets/images/ezgif.com-crop.gif",
                      height: 50,
                      image: (_selectedItem?.frontImage?.thumbnail ??
                              _lastItems?.frontImage?.thumbnail) ??
                          '',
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
                      _selectedItem?.title ??
                          _lastItems?.title ??
                          "No Title".translate(context),
                      style: heading3Grey1(context),
                    ),
                    Text(
                      _selectedItem?.description ??
                          _lastItems?.description ??
                          "No Description".translate(context),
                      style: regular2(context),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              InkWell(
                onTap: () {
                  _showItemListDialog(context, _itemsList);
                },
                child: Container(
                  width: 20,
                  height: 55,
                  alignment: Alignment.topCenter,
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    size: 30,
                    color: notifires.getwhiteblackColor,
                  ),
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
            backgroundColor: notifires.getBoxColor,
            textAlign: TextAlign.start,
            textStyle: plusJakartaSemiBold(context).copyWith(fontSize: 17),
          ),
          monthCellStyle: DateRangePickerMonthCellStyle(
            blackoutDateTextStyle: const TextStyle(color: Colors.white),
            blackoutDatesDecoration: BoxDecoration(
              shape: BoxShape.circle,
              color: notifires.getBoxColor,
            ),
          ),
          controller: _dateRangePickerController,
          monthViewSettings: DateRangePickerMonthViewSettings(
            viewHeaderStyle: DateRangePickerViewHeaderStyle(
              backgroundColor:
                  getColorBasedOnActiveModuleId().withValues(alpha: .5),
              textStyle: plusJakartaBold(context).copyWith(fontSize: 12),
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

  void _showItemListDialog(BuildContext context, List<Items> list) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: notifires.getblackwhiteColor,
          surfaceTintColor: notifires.getblackwhiteColor,
          contentPadding: const EdgeInsets.only(left: 4, right: 4),
          titlePadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(width: 10),
              Text(
                'Select an Item'.translate(context),
                style: plusJakartaBold(context).copyWith(
                    color: notifires.getGrey1whiteColor, fontSize: 18),
              ),
              const Spacer(),
              InkWell(
                onTap: () => Navigator.of(context).pop(),
                child: Card(
                  elevation: 5,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: notifires.getboxcolor,
                    ),
                    child: Icon(size: 20, Icons.close, color: grey1),
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, index) {
                return InkWell(
                  onTap: () {
                    Navigator.of(context).pop();
                    setState(() {
                      _selectedItem = list[index];
                    });

                    _refreshData();
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: notifires.getboxcolor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: notifires.getGrey3whiteColor
                                .withValues(alpha: 0.1),
                            spreadRadius: 3,
                            blurRadius: 5,
                            offset: const Offset(0, 0),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 64,
                              height: 64,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: SizedBox.fromSize(
                                  size: const Size.fromRadius(180),
                                  child: FadeInImage.assetNetwork(
                                    fadeInCurve: Curves.easeInCirc,
                                    placeholder:
                                        "assets/images/ezgif.com-crop.gif",
                                    height: 50,
                                    image: list[index].frontImage == null
                                        ? ''
                                        : "${list[index].frontImage!.thumbnail}",
                                    imageErrorBuilder:
                                        (context, error, stackTrace) {
                                      return getErrorImage();
                                    },
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    list[index].title!.length > 40
                                        ? list[index].title!.substring(0, 39)
                                        : list[index].title!,
                                    style: heading3Grey1(context),
                                  ),
                                  Text(
                                    list[index].description!.length > 25
                                        ? list[index]
                                            .description!
                                            .substring(0, 24)
                                        : list[index].description!,
                                    style: regular2(context),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      // ignore: deprecated_member_use
      onPopInvoked: (v) {
        context.read<BottomBarCubit>().changeTabIndex(0);
      },
      child: CustomConnectionNotifier(
        child: Scaffold(
          backgroundColor: notifires.getbgcolor,
          appBar: CustomAppBars(
            title: "Calendar",
            backgroundColor: getColorBasedOnActiveModuleId(),
            titleColor: whiteColor,
            onBackButtonPressed: () {
              context.read<BottomBarCubit>().changeTabIndex(0);
            },
          ),
          body: BlocConsumer<CalendarCubit, CalendarState>(
            listener: (context, state) {
              if (state is EditDateSuccess) {
                showToastMessage(state.msg);
                _refreshData();
              }
            },
            builder: (context, state) {
              if (state is CalendarItemSuccess) {
                _myItemsModelHost = state.myItemsModel;
                if (state.myItemsModel.data != null) {
                  _itemsList = state.myItemsModel.data!.items!;
                  _offset = state.myItemsModel.data!.offset!;
                  checkItemPiblicationLimit = state.myItemsModel.data!.limit;
                  if (_itemsList.isNotEmpty) {
                    _lastItems = _itemsList.last;
                    _lastItemId = _lastItems!.id!;
                  }
                }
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

              return _myItemsModelHost == null
                  ? calenderScreenShimmer()
                  : _itemsList.isEmpty
                      ? AddItems(
                          title: "You don't have any List".translate(context),
                          subTitle: staticContantForHost(context),
                          btnTxt: "Add New List".translate(context),
                          onTap: () {
                            if (showerrorWhenloginwithOtherDevice ==
                                "token not match") {
                              showErrorToastMessage(
                                  "Please login again".translate(context));
                              return;
                            }
                            if (checkItemPiblicationLimit.toString() == "0") {
                              showErrorToastMessage(
                                  "You have reached the limit for publishing items. Please contact the admin for further assistance.");
                              return;
                            }
                            goTo(InitialHostCommonScreen());
                          },
                        )
                      : ListView(
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _buildItemSelectionHeader(),
                            const Divider(
                                thickness: 2, endIndent: 12, indent: 12),
                            buildCalendarLegend(context),
                            _buildCalendar(),
                          ],
                        );
            },
          ),
          floatingActionButton: _isDateSelected ? _buildEditButton() : null,
        ),
      ),
    );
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
}
