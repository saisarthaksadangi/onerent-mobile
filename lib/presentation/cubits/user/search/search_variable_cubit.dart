import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';


class SearchVariablesState extends Equatable {
  final String? title;
  final String? price;
  final int ? minPrice;
  final int ? maxPrice;
  final String? limit;
  final dynamic offset;
  final String? selectedCategoryId;
  final String? selectedCategoryName;
  final String? checkIn;
  final String? checkout;
  final String? startTime;
  final String? endTime;
  final String? city;
  final String? zipCode;
  final String? country;
  final String? state;
  final String? centralLat;
  final String? centralLng;
  final String? radius;
  final String? controllerValue;
  final String? sort;
  final String? locationText; 
  final List<String>? selectedAmenities; 

  const SearchVariablesState({
    this.title,
    this.price,
    this.minPrice,
    this.maxPrice,
    this.limit,
    this.offset,
    this.selectedCategoryId,
    this.selectedCategoryName,
    this.checkIn,
    this.checkout,
    this.startTime,
    this.endTime,
    this.city,
    this.zipCode,
    this.country,
    this.state,
    this.centralLat,
    this.centralLng,
    this.radius,
    this.controllerValue,
    this.sort,
    this.locationText,
    this.selectedAmenities,
  });

  SearchVariablesState copyWith({
    String? title,
    String? price,
    int? minPrice,
    int? maxPrice,
    String? limit,
    dynamic offset,
    String? selectedCategoryId,
    String? selectedCategoryName,
    String? checkIn,
    String? checkout,
    String? startTime,
    String? endTime,
    String? city,
    String? zipCode,
    String? country,
    String? state,
    String? centralLat,
    String? centralLng,
    String? radius,
    String? controllerValue,
    String? sort,
    String? locationText,
    List<String>? selectedAmenities,
  }) {
    return SearchVariablesState(
      title: title ?? this.title,
      price: price ?? this.price,
      minPrice: minPrice ?? this.minPrice??0,
      maxPrice: maxPrice ?? this.maxPrice??100000,
      limit: limit ?? this.limit,
      offset: offset ?? this.offset,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      selectedCategoryName: selectedCategoryName ?? this.selectedCategoryName,
      checkIn: checkIn ?? this.checkIn,
      checkout: checkout ?? this.checkout,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      city: city ?? this.city,
      zipCode: zipCode ?? this.zipCode,
      country: country ?? this.country,
      state: state ?? this.state,
      centralLat: centralLat ?? this.centralLat,
      centralLng: centralLng ?? this.centralLng,
      radius: radius ?? this.radius,
      controllerValue: controllerValue ?? this.controllerValue,
      sort: sort ?? this.sort,
      locationText: locationText ?? this.locationText,
      selectedAmenities: selectedAmenities ?? this.selectedAmenities,
    );
  }

  @override
  List<Object?> get props => [
    title,
    price,
    minPrice,
    maxPrice,
    limit,
    offset,
    selectedCategoryId,
    selectedCategoryName,
    checkIn,
    checkout,
    startTime,
    endTime,
    city,
    zipCode,
    country,
    state,
    centralLat,
    centralLng,
    radius,
    controllerValue,
    sort,
    locationText,
    selectedAmenities
  ];

  bool get hasActiveFilters {
    return title != null && title!.isNotEmpty ||
        price != null && price!.isNotEmpty ||
        (minPrice != null && minPrice != 0) ||
        (maxPrice != null && maxPrice != 5000) ||
        limit != null && limit!.isNotEmpty ||
        offset != null ||
        selectedCategoryId != null && selectedCategoryId!.isNotEmpty ||
        selectedCategoryName != null && selectedCategoryName!.isNotEmpty ||
        checkIn != null && checkIn!.isNotEmpty ||
        checkout != null && checkout!.isNotEmpty ||
        startTime != null && startTime!.isNotEmpty ||
        endTime != null && endTime!.isNotEmpty ||
        city != null && city!.isNotEmpty ||
        zipCode != null && zipCode!.isNotEmpty ||
        country != null && country!.isNotEmpty ||
        state != null && state!.isNotEmpty ||
        centralLat != null && centralLat!.isNotEmpty ||
        centralLng != null && centralLng!.isNotEmpty ||
        radius != null && radius!.isNotEmpty ||
        controllerValue != null && controllerValue!.isNotEmpty ||
        sort != null && sort!.isNotEmpty ||
        locationText != null && locationText!.isNotEmpty ||
        (selectedAmenities != null && selectedAmenities!.isNotEmpty);
  }
}

class SearchVariablesCubit extends Cubit<SearchVariablesState> {
  SearchVariablesCubit() : super(const SearchVariablesState());

  void updateTitle(String value) => emit(state.copyWith(title: value));
  void updateCity(String value) => emit(state.copyWith(city: value));
  void updateCountry(String value) => emit(state.copyWith(country: value));
  void updateCategory(String value) => emit(state.copyWith(selectedCategoryId: value));
  void updateCategoryName(String value) => emit(state.copyWith(selectedCategoryName: value));
  void updateCheckIn(String value) => emit(state.copyWith(checkIn: value));
  void updateCheckOut(String value) => emit(state.copyWith(checkout: value));
  void updateMinMaxPrice(int min, int max) =>
      emit(state.copyWith(minPrice: min, maxPrice: max));
  void updateSort(String value) => emit(state.copyWith(sort: value));
  void updateOffset(dynamic value) => emit(state.copyWith(offset: value));
  void updateLimit(String value) => emit(state.copyWith(limit: value));
  void updateRadius(String value) => emit(state.copyWith(radius: value));
  void updateLocationText(String value) => emit(state.copyWith(locationText: value)); 
  void updateCentralLat(String value) =>
      emit(state.copyWith(centralLat: value));

  void updateCentralLng(String value) =>
      emit(state.copyWith(centralLng: value));

  void updateZip(String value) =>
      emit(state.copyWith(zipCode: value));

  void updateState(String value) =>
      emit(state.copyWith(state: value));
  void updateStartTime(String value) =>
      emit(state.copyWith(startTime: value));
  void updateEndTime(String value) =>
      emit(state.copyWith(endTime: value));

  void updateSelectedAmenities(List<String> value) =>
      emit(state.copyWith(selectedAmenities: value));


  void clearAll() => emit(const SearchVariablesState());


}
