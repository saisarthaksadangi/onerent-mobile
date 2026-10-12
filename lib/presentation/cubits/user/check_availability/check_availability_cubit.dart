import 'dart:io';
import 'dart:math';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import '../../../../core/extensions/workspace.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../data/repositories/user/check_availability_repository.dart';
import '../../../../domain/entities/get_items_date_model.dart';
import '../../../../domain/entities/home_items_model.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';

abstract class CheckAvailabilityState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CheckAvailabilityInitial extends CheckAvailabilityState {}
class CheckAvailabilityLoading extends CheckAvailabilityState {}
class CheckAvailabilityReset extends CheckAvailabilityState {}
class CheckAvailabilitySuccess extends CheckAvailabilityState {
  final GetItemDatesModel getItemDatesModel;
  final List<dynamic> priceList;
  final List<DateTime> dateList;
  final List<DateTime> bookedDates;
  CheckAvailabilitySuccess(
    this.getItemDatesModel,
    this.priceList,
    this.dateList,
    this.bookedDates,
  );
  @override
  List<Object?> get props =>
      [getItemDatesModel, priceList, dateList, bookedDates];
}

class CheckAvailabilityFailure extends CheckAvailabilityState {
  final String error;
  CheckAvailabilityFailure(this.error);
  @override
  List<Object?> get props => [error];
}

class CheckAvailabilityCubit extends Cubit<CheckAvailabilityState> {
  final CheckAvailabilityRepository checkAvailabilityRepository;
  final AvailableDatesCubit availableDatesCubit;
  final AvailableDatesPriceCubit availableDatesPriceCubit;

  CheckAvailabilityCubit(
    this.checkAvailabilityRepository,
    this.availableDatesCubit,
    this.availableDatesPriceCubit,
  ) : super(CheckAvailabilityInitial());

  Future<void> getItemsAvailableDates({String? itemId}) async {
    try {
      emit(CheckAvailabilityLoading());
      final response = await checkAvailabilityRepository.getItemsAvailableDates(
          itemId: itemId);
      if (response['status'] == 200) {
        List<DateTime> dates = [];
        List<dynamic> price = [];
        List<DateTime> bookedDates = [];
        var availableDatesData =
            response['data']?['ItemDates']?['available_dates'];
        var bookedDatesData = response['data']?['ItemDates']?['booked_dates'];
        if (availableDatesData != null) {
          for (var dateInfo in availableDatesData) {
            if (dateInfo['date'] != null) {
              dates.add(DateTime.parse(dateInfo['date']));
            }
            if (dateInfo['price'] != null) {
              price.add(dateInfo['price']);
            }
          }
        }
        if (bookedDatesData != null) {
          for (var dateInfo in bookedDatesData) {
            if (dateInfo['date'] != null) {
              bookedDates.add(DateTime.parse(dateInfo['date']));
            }
          }
        }

        availableDatesCubit.setAvailableDates(dates);
        availableDatesPriceCubit.setAvailableDatesPrice(price);
        emit(CheckAvailabilitySuccess(
          GetItemDatesModel.fromJson(response),
          price,
          dates,
          bookedDates,
        ));
      } else {
        emit(CheckAvailabilityFailure(response['error'] ?? 'Unknown error'));
      }
    } catch (e) {
      emit(CheckAvailabilityFailure("Something went wrong: $e"));
    }
  }

  void clear() {
    emit(CheckAvailabilityInitial());
    emit(CheckAvailabilityReset());
  }
}

abstract class CheckDateApiState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CheckDateApiInitial extends CheckDateApiState {}

class CheckDateApiLoading extends CheckDateApiState {}

class CheckDateApiReset extends CheckDateApiState {}

class CheckDateApiFailure extends CheckDateApiState {
  final String error;
  CheckDateApiFailure(this.error);
  @override
  List<Object?> get props => [error];
}

class CheckDateApiSuccess extends CheckDateApiState {
  final dynamic data;
  CheckDateApiSuccess(this.data);
  @override
  List<Object?> get props => [data];
}

class CheckDateApiOverlap extends CheckDateApiState {
  final List<dynamic> bookingOverlapDetails;
  final String nextStartTime;
  CheckDateApiOverlap(this.bookingOverlapDetails, this.nextStartTime);
  @override
  List<Object?> get props => [bookingOverlapDetails, nextStartTime];
}

class CheckDateApiCubit extends Cubit<CheckDateApiState> {
  final CheckAvailabilityRepository checkAvailabilityRepository;

  CheckDateApiCubit(this.checkAvailabilityRepository,) : super(CheckDateApiInitial());
  bool checkDateResult = false;
  String checkDateMsg = "";
  dynamic id = "";
  String nextStartTime = "";
  bool handleTimeSlotsOnCurrentDate = false;
  String nextEndTime = "";
  List<String> currentTimeSlots = [];
  List<String> filteredTimeSlotsEndTime = [];
  List<String> availableSlots = [];
  List<DateTime> availableDates = [];
  List availableDatesPrice = [];
  bool isDateChecking = false;
  List<DateTime> alreadySelectedList = [];

  DateRangePickerController dateRangePickerController =
      DateRangePickerController();

  @override
  Future<void> close() {
    dateRangePickerController.dispose();
    return super.close();
  }

  DateTime? lastSelectionTime;
  DateTime? lastAlertTime;
  final Duration alertDebounceDuration = const Duration(minutes: 2);
  final Duration debounceDuration = const Duration(milliseconds: 300);
  DateTime? previousStartDate;
  DateTime? previousEndDate;
  bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  bool isBetween(DateTime startTime, DateTime endTime) {
    DateTime currentTime = DateTime.now();
    return currentTime.isAfter(startTime) && currentTime.isBefore(endTime);
  }

  DateTime convertToDateTime(String timeString) {
    List<String> parts = timeString.split(':');
    int hours = int.parse(parts[0]);
    int minutes = int.parse(parts[1].split(' ')[0]);
    String amOrPm = parts[1].split(' ')[1];
    if (amOrPm == 'PM' && hours < 12) {
      hours += 12;
    } else if (amOrPm == 'AM' && hours == 12) {
      hours = 0;
    }
    return DateTime(1, 1, 1, hours, minutes);
  }

  List<String> generateTimeSlots(DateTime selectedDate) {
    if (currentTimeSlots.isEmpty || !isToday(selectedDate)) {
      currentTimeSlots.clear();
    }
    DateTime currentTime = DateTime.now();
    if (selectedDate.year == currentTime.year &&
        selectedDate.month == currentTime.month &&
        selectedDate.day == currentTime.day) {
      int remainingMinutes = 30 - (currentTime.minute % 30);
      currentTime = currentTime.add(Duration(minutes: remainingMinutes));
      DateTime endDate = DateTime(
        currentTime.year,
        currentTime.month,
        currentTime.day,
        23,
        59,
      );
      if (currentTime.hour == 23 && currentTime.minute >= 30) {
        return [];
      }

      while (currentTime.isBefore(endDate) ||
          currentTime.isAtSameMomentAs(endDate)) {
        String period = (currentTime.hour < 12) ? 'AM' : 'PM';
        int hourIn12HourFormat = (currentTime.hour == 0)
            ? 12
            : ((currentTime.hour > 12)
                ? currentTime.hour - 12
                : currentTime.hour);

        String formattedTime =
            "$hourIn12HourFormat:${currentTime.minute.toString().padLeft(2, '0')} $period";
        currentTimeSlots.add(formattedTime);
        currentTime = currentTime.add(const Duration(minutes: 30));
      }
      return currentTimeSlots;
    } else {
      return [];
    }
  }

  List<String> filterTimeSlotsfunctionSameDate(
      String startTimeString, String endTimeString) {
    filteredTimeSlotsEndTime.clear();
    DateTime startTime = convertToDateTime(startTimeString);
    DateTime endTime = convertToDateTime(endTimeString);

    int startIndex = manualTimeSlots
        .indexWhere((slot) => convertToDateTime(slot).isAfter(startTime));
    if (startIndex == -1) {
      startIndex = manualTimeSlots.length;
    }
    int endIndex = manualTimeSlots
        .lastIndexWhere((slot) => convertToDateTime(slot).isBefore(endTime));
    if (endIndex == -1) {
      endIndex = 0;
    }
    if (startIndex > endIndex) {
      int temp = startIndex;
      startIndex = endIndex;
      endIndex = temp;
    }

    filteredTimeSlotsEndTime = manualTimeSlots.sublist(
        max(0, startIndex), min(manualTimeSlots.length, endIndex + 1));
    return filteredTimeSlotsEndTime;
  }

  void compareAndGenerateSlots(
      DateTime selectedStartDate, String nextStartTime, String nextEndTime) {
    DateFormat dateFormat = DateFormat('h:mm a');
    DateTime parsedNextStartTime = dateFormat.parse(nextStartTime);
    DateTime nextStartTimeWithToday = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
      parsedNextStartTime.hour,
      parsedNextStartTime.minute,
    );
    DateTime currentTime = DateTime.now();
    availableSlots.clear();
    filteredTimeSlotsEndTime.clear();

    if (currentTime.isAfter(nextStartTimeWithToday)) {
      navigatorKey.currentState!.context
          .read<CurrentStatusCubit>()
          .updateStatus("CurrentDate");
      
      handleTimeSlotsOnCurrentDate = true;
      generateTimeSlots(selectedStartDate);
    } else {
      navigatorKey.currentState!.context
          .read<CurrentStatusCubit>()
          .updateStatus("CurrentDate");
      filterTimeSlotsfunctionSameDate(nextStartTime, nextEndTime);
    }
  }

  void showUnavailableDateError(DateTime now) {
    if (lastAlertTime == null ||
        now.difference(lastAlertTime!) >= alertDebounceDuration) {
      showErrorToastMessage("Selected Date Not Available for bookings..");
      lastAlertTime = now;
    }
  }

  bool isEndTimeBeforeStartTime(String startTime, String endTime) {
    DateFormat dateFormat = DateFormat('h:mm a');
    DateTime startTimeDateTime = dateFormat.parse(startTime);
    DateTime endTimeDateTime = dateFormat.parse(endTime);
    return endTimeDateTime.isBefore(startTimeDateTime) ||
        endTimeDateTime == startTimeDateTime;
  }

  List<DateTime> getDaysInBetween(DateTime startDate, DateTime endDate) {
    List<DateTime> days = [];
    for (int i = 0; i <= endDate.difference(startDate).inDays; i++) {
      days.add(startDate.add(Duration(days: i)));
    }
    return days;
  }

  List<String> manualTimeSlots = [
    '12:30 AM',
    '1:00 AM',
    '1:30 AM',
    '2:00 AM',
    '2:30 AM',
    '3:00 AM',
    '3:30 AM',
    '4:00 AM',
    '4:30 AM',
    '5:00 AM',
    '5:30 AM',
    '6:00 AM',
    '6:30 AM',
    '7:00 AM',
    '7:30 AM',
    '8:00 AM',
    '8:30 AM',
    '9:00 AM',
    '9:30 AM',
    '10:00 AM',
    '10:30 AM',
    '11:00 AM',
    '11:30 AM',
    '12:00 PM',
    '12:30 PM',
    '1:00 PM',
    '1:30 PM',
    '2:00 PM',
    '2:30 PM',
    '3:00 PM',
    '3:30 PM',
    '4:00 PM',
    '4:30 PM',
    '5:00 PM',
    '5:30 PM',
    '6:00 PM',
    '6:30 PM',
    '7:00 PM',
    '7:30 PM',
    '8:00 PM',
    '8:30 PM',
    '9:00 PM',
    '9:30 PM',
    '10:00 PM',
    '10:30 PM',
    '11:00 PM',
    '11:30 PM'
  ];

  Future<void> checkDateApi({
    BuildContext? context,
    String? itemId,
    String? startDate,
    String? endDate,
    String? selectedStartTime,
    String? selectedEndTime,
  }) async {
    try {
      emit(CheckDateApiLoading());
      final response = await checkAvailabilityRepository.checkDateApi(
        context: context,
        itemId: itemId,
        startDate: startDate,
        endDate: endDate,
        selectedStartTime: selectedStartTime,
        selectedEndTime: selectedEndTime,
      );
      if (response['status'] == 200) {
        checkDateResult = response["data"]['availability']['is_available'];

        if (response["data"]['availability']['next_start_time'] != null) {
          nextStartTime = response["data"]['availability']['next_start_time']??"";
          nextEndTime = response["data"]['availability']['next_end_time']??"11:30 AM";
        } else {
          nextStartTime = "12:00 AM";
          nextEndTime = "11:30 AM";
        }

        if (!checkDateResult) {
          showErrorToastMessage(checkDateMsg.isEmpty
              ? 'Booking not available at this date'
              : checkDateMsg);
        }

        if (isToday(selectedStartDate!)) {
          compareAndGenerateSlots(
              selectedStartDate!, nextStartTime, nextEndTime);
        } else {
          if (navigatorKey.currentState!.context.read<StartDateCubit>().state ==
              navigatorKey.currentState!.context.read<EndDateCubit>().state) {
            navigatorKey.currentState!.context
                .read<CurrentStatusCubit>()
                .updateStatus("SameDate");

            filterTimeSlotsfunctionSameDate(nextStartTime, nextEndTime);
          } else {
            filterTimeSlotsfunctionSameDate(nextStartTime, nextEndTime);
            navigatorKey.currentState!.context
                .read<CurrentStatusCubit>()
                .updateStatus("otherDates");
          }
        }
        setDefaultTime();

        emit(CheckDateApiSuccess(
          response["data"],
        ));
      } else if (response['status'] == 422) {
        final bookingDetails = response["data"]?["bookingOverlapDetails"] ?? [];

        if (bookingDetails is List && bookingDetails.isNotEmpty) {
          if (response["data"]?["next_start_time"] != null) {
            checkDateResult = true;
            nextStartTime = response["data"]["next_start_time"];
            nextEndTime = response["data"]["next_end_time"]??"11:30 AM";
          } else {
            nextStartTime = "12:00 AM";
            nextEndTime = "11:30 AM";
          }

          if (isToday(selectedStartDate!)) {
            compareAndGenerateSlots(
                selectedStartDate!, nextStartTime, nextEndTime);
          } else {
            if (navigatorKey.currentState!.context
                    .read<StartDateCubit>()
                    .state ==
                navigatorKey.currentState!.context.read<EndDateCubit>().state) {
              navigatorKey.currentState!.context
                  .read<CurrentStatusCubit>()
                  .updateStatus("SameDate");

              filterTimeSlotsfunctionSameDate(nextStartTime, nextEndTime);
            } else {
              filterTimeSlotsfunctionSameDate(nextStartTime, nextEndTime);
              navigatorKey.currentState!.context
                  .read<CurrentStatusCubit>()
                  .updateStatus("otherDates");
            }
          }
          setDefaultTime();
          emit(CheckDateApiOverlap(bookingDetails, nextStartTime));
        } else {
          checkDateResult = false;
          emit(CheckDateApiFailure(
              response['message'] ?? 'No valid overlap details'));
        }
      } else {
        showErrorToastMessage(response['message'] ?? 'Unknown error');
        emit(CheckDateApiFailure(response['message'] ?? 'Unknown error'));
      }
    } catch (e) {
      showErrorToastMessage("Something went wrong: $e");
      emit(CheckDateApiFailure("Something went wrong: $e"));
    }
  }

  void setDefaultTime() {
    List<String> startSlots = getSlotsStartTime();
    if (startSlots.isNotEmpty) {
      navigatorKey.currentState!.context
          .read<SelectedStartTimeCubit>()
          .setSelectedStartTime(startSlots.first);
    }

    List<String> endSlots = getSlotsEndTime();
    if (endSlots.isNotEmpty) {
      navigatorKey.currentState!.context
          .read<SelectedEndTimeCubit>()
          .setSelectedEndTime(endSlots.last);
    }
  }

  List<String> getSlotsStartTime() {
    switch (
        navigatorKey.currentState!.context.read<CurrentStatusCubit>().state) {
      case "CurrentDate":
        if (handleTimeSlotsOnCurrentDate == true) {
          return currentTimeSlots;
        } else {
          return filteredTimeSlotsEndTime;
        }

      case "SameDate":
        return filteredTimeSlotsEndTime;
      case "otherDates":
        return filteredTimeSlotsEndTime;
      default:
        return manualTimeSlots;
    }
  }

  List<String> getSlotsEndTime() {
    String startDate =
        navigatorKey.currentState!.context.read<StartDateCubit>().state;
    String endDate =
        navigatorKey.currentState!.context.read<EndDateCubit>().state;
    switch (
        navigatorKey.currentState!.context.read<CurrentStatusCubit>().state) {
      case "CurrentDate":
        if (startDate == endDate) {
          if (handleTimeSlotsOnCurrentDate == true) {
            return currentTimeSlots;
          } else {
            return filteredTimeSlotsEndTime;
          }
        } else {
          return manualTimeSlots;
        }
      case "SameDate":
        return filteredTimeSlotsEndTime;
      case "otherDates":
        if (startDate == endDate) {
          return filteredTimeSlotsEndTime;
        } else {
          return manualTimeSlots;
        }
      default:
        return manualTimeSlots;
    }
  }

  DateTime? selectedStartDate;
  DateTime? selectedEndDate;
  void onSelectionChanged(DateRangePickerSelectionChangedArgs args) {
    navigatorKey.currentState!.context
        .read<SelectedStartTimeCubit>()
        .setSelectedStartTime("");
    navigatorKey.currentState!.context
        .read<SelectedEndTimeCubit>()
        .setSelectedEndTime("");
    navigatorKey.currentState!.context
        .read<CurrentStatusCubit>()
        .updateStatus("");
    handleTimeSlotsOnCurrentDate = false;
    availableSlots.clear();
    navigatorKey.currentState!.context.read<AvailableSlotsCubit>().setSlots([]);

    final now = DateTime.now();
    if (lastSelectionTime != null &&
        now.difference(lastSelectionTime!) < debounceDuration) {
      return;
    }
    lastSelectionTime = now;

    if (args.value is PickerDateRange) {
      selectedStartDate = args.value.startDate as DateTime?;
      selectedEndDate = args.value.endDate as DateTime?;
      bool isStartDateBooked = selectedStartDate != null &&
          alreadySelectedList.contains(selectedStartDate);
      bool isEndDateBooked = selectedEndDate != null &&
          alreadySelectedList.contains(selectedEndDate);

      bool isStartDateAvailable = selectedStartDate != null &&
          availableDates.contains(selectedStartDate);
      bool isEndDateAvailable =
          selectedEndDate != null && availableDates.contains(selectedEndDate);
      if (isStartDateBooked || isEndDateBooked) {
        showUnavailableDateError(now);
        navigatorKey.currentState!.context.read<StartDateCubit>().setStartDate(
            previousStartDate != null
                ? DateFormat('yyyy-MM-dd').format(previousStartDate!)
                : '');
        navigatorKey.currentState!.context.read<EndDateCubit>().setEndDate(
            previousEndDate != null
                ? DateFormat('yyyy-MM-dd').format(previousEndDate!)
                : '');
        return;
      }

      if (!isStartDateAvailable ||
          (selectedEndDate != null && !isEndDateAvailable)) {
        showUnavailableDateError(now);
        navigatorKey.currentState!.context.read<StartDateCubit>().setStartDate(
            previousStartDate != null
                ? DateFormat('yyyy-MM-dd').format(previousStartDate!)
                : '');
        navigatorKey.currentState!.context.read<EndDateCubit>().setEndDate(
            previousEndDate != null
                ? DateFormat('yyyy-MM-dd').format(previousEndDate!)
                : '');
        return;
      }
      if (selectedEndDate == null) {
        navigatorKey.currentState!.context
            .read<StartDateCubit>()
            .setStartDate(DateFormat('yyyy-MM-dd').format(selectedStartDate!));
        navigatorKey.currentState!.context
            .read<EndDateCubit>()
            .setEndDate(DateFormat('yyyy-MM-dd').format(selectedStartDate!));
        previousStartDate = selectedStartDate;
        previousEndDate = selectedStartDate;
      } else {
        navigatorKey.currentState!.context
            .read<StartDateCubit>()
            .setStartDate(DateFormat('yyyy-MM-dd').format(selectedStartDate!));
        navigatorKey.currentState!.context
            .read<EndDateCubit>()
            .setEndDate(DateFormat('yyyy-MM-dd').format(selectedEndDate!));
        previousStartDate = selectedStartDate;
        previousEndDate = selectedEndDate;
      }

      bool isStartDateToday = isToday(selectedStartDate!);
      if (isStartDateToday) {
        DateTime startTime = DateTime(now.year, now.month, now.day, 23, 01);
        DateTime endTime = DateTime(now.year, now.month, now.day, 23, 59);
        bool isBetweenTimeRange = isBetween(startTime, endTime);

        if (isBetweenTimeRange) {
          showCustomSnackBar(
            title: 'Booking Unavailable'
                .translate(navigatorKey.currentState!.context),
            message: 'You cannot book the vehicle between 23:01 and 23:59.'
                .translate(navigatorKey.currentState!.context),
            color: redColor,
            contentType: ContentType.text,
            context: navigatorKey.currentState!.context,
          );
          currentTimeSlots.clear();
          availableSlots.clear();
          navigatorKey.currentState!.context
              .read<AvailableSlotsCubit>()
              .setSlots([]);

          return;
        }
      }

      navigatorKey.currentState!.context.read<CheckDateApiCubit>().checkDateApi(
            context: navigatorKey.currentState!.context,
            itemId: "$id",
            startDate:
                navigatorKey.currentState!.context.read<StartDateCubit>().state,
            endDate:
                navigatorKey.currentState!.context.read<EndDateCubit>().state,
            selectedStartTime: navigatorKey.currentState!.context
                .read<SelectedStartTimeCubit>()
                .state,
            selectedEndTime: navigatorKey.currentState!.context
                .read<SelectedEndTimeCubit>()
                .state,
          );
    }
  }

  void clear() {
    checkDateResult = false;
    checkDateMsg = "";
    emit(CheckDateApiInitial());
    emit(CheckDateApiReset());
  }
}

class AvailableDatesCubit extends Cubit<List<DateTime>> {
  AvailableDatesCubit() : super([]);

  void setAvailableDates(List<DateTime> dates) {
    emit(dates);
  }

  void removeDate(DateTime date) {
    emit(state.where((d) => d != date).toList());
  }

  void clearDates() {
    emit([]);
  }
}

class AvailableDatesPriceCubit extends Cubit<List<dynamic>> {
  AvailableDatesPriceCubit() : super([]);

  void setAvailableDatesPrice(List<dynamic> datesPrices) {
    emit(datesPrices);
  }

  void addDatePrice(dynamic datePrice) {
    emit([...state, datePrice]);
  }

  void removeDatePrice(dynamic datePrice) {
    emit(state.where((item) => item != datePrice).toList());
  }

  void clearDatesPrices() {
    emit([]);
  }
}


class StartDateCubit extends Cubit<String> {
  StartDateCubit() : super("");

  void setStartDate(String date) {
    emit(date);
  }
}


class EndDateCubit extends Cubit<String> {
  EndDateCubit() : super('');

  void setEndDate(String value) => emit(value);
}

class SelectedStartTimeCubit extends Cubit<String> {
  SelectedStartTimeCubit() : super("");

  void setSelectedStartTime(String value) {
    emit(value);
  }
}


class SelectedEndTimeCubit extends Cubit<String> {
  SelectedEndTimeCubit() : super("");

  void setSelectedEndTime(String value) {
    emit(value);
  }
}


class CurrentStatusCubit extends Cubit<String> {
  CurrentStatusCubit() : super("");
  void updateStatus(String newStatus) {
    emit(newStatus);
  }
}

class NextStartTimeCubit extends Cubit<String> {
  NextStartTimeCubit() : super("");
  void updateNextStartTime(String newStatus) {
    emit(newStatus);
  }
}

class AvailableSlotsCubit extends Cubit<List<String>> {
  AvailableSlotsCubit() : super([]);

  void setSlots(List<String> newSlots) {
    emit(newSlots);
  }
}

class TempWidgetState extends Equatable {
  final dynamic idFeatured;
  final dynamic hostId;
  final dynamic hostFirstname;
  final dynamic itemId;
  final ItemInfo? itemDetails;
  final dynamic itemTitle;
  final dynamic imageUrl;
  final dynamic itemRating;
  final dynamic address;
  final dynamic rulesList;
  final dynamic cancellationTitle;
  final dynamic cancellationDescription;
  final dynamic distance;

  const TempWidgetState({
    this.idFeatured,
    this.hostId,
    this.hostFirstname,
    this.itemId,
    this.itemDetails,
    this.itemTitle,
    this.imageUrl,
    this.itemRating,
    this.address,
    this.rulesList,
    this.cancellationTitle,
    this.cancellationDescription,
    this.distance,
  });

  @override
  List<Object?> get props => [
        idFeatured,
        hostId,
        hostFirstname,
        itemId,
        itemDetails,
        itemTitle,
        imageUrl,
        itemRating,
        address,
        rulesList,
        cancellationTitle,
        cancellationDescription,
        distance,
      ];
}

class TempWidgetCubit extends Cubit<TempWidgetState> {
  TempWidgetCubit()
      : super(const TempWidgetState(
          idFeatured: null,
          hostId: null,
          hostFirstname: null,
          itemId: null,
          itemDetails: null,
          itemTitle: null,
          imageUrl: null,
          itemRating: null,
          address: null,
          rulesList: null,
          cancellationTitle: null,
          cancellationDescription: null,
          distance: null,
        ));

  void saveCheckAvailabilityParams({
    required dynamic idFeatured,
    required dynamic hostId,
    required dynamic hostFirstname,
    required dynamic itemId,
    required ItemInfo? itemDetails,
    required dynamic itemTitle,
    required dynamic imageUrl,
    required dynamic itemRating,
    required dynamic address,
    required dynamic rulesList,
    required dynamic cancellationTitle,
    required dynamic cancellationDescription,
    required dynamic distance,
  }) {
    emit(TempWidgetState(
      idFeatured: idFeatured,
      hostId: hostId,
      hostFirstname: hostFirstname,
      itemId: itemId,
      itemDetails: itemDetails,
      itemTitle: itemTitle,
      imageUrl: imageUrl,
      itemRating: itemRating,
      address: address,
      rulesList: rulesList,
      cancellationTitle: cancellationTitle,
      cancellationDescription: cancellationDescription,
      distance: distance,
    ));
  }
}
