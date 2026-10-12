import 'dart:convert';
import 'dart:io';
import 'package:unibooker_classify/core/utils/translate.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';

import '../../../core/extensions/workspace.dart';
import '../../../core/services/config.dart';

import '../../../core/extensions/helper/dynamic_builder.dart';
import '../../../core/utils/common_widgets.dart';
import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';
import '../../../domain/entities/location_host_model.dart';
import '../../cubits/seller/add_items/add_items_cubit.dart';
import '../../cubits/seller/add_items/edit_items_cubit.dart';
import '../../widgets/user/custom_text_form_field.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';

import 'package:http/http.dart' as http;

import 'common_widget_host.dart';
import 'items_host/addItems/amenities_screen.dart';

class LocationScreenHost extends StatefulWidget {
  final VoidCallback? onNextButtonPressed;
  final VoidCallback? onBackButtonPressed;
  final ScreenMode mode;

  const LocationScreenHost(
      {super.key,
      this.onNextButtonPressed,
      required this.mode,
      this.onBackButtonPressed});
  @override
  State<LocationScreenHost> createState() => _LocationScreenHostState();
}

class _LocationScreenHostState extends State<LocationScreenHost> {
  bool isselected = true;
  bool isnotselected = false;
  final _formKey = GlobalKey<FormState>();

  var markers = <Marker>{};
  late BitmapDescriptor searchMarkerIcon;
  late LatLng initialPosition;
  Future<void> updateMapLocation(LatLng newPosition, ScreenMode mode) async {
    selectedLat = newPosition.latitude.toString();
    selectedLong = newPosition.longitude.toString();
    await getPlaceDetailFromLatLng(
      newPosition.latitude,
      newPosition.longitude,
      mode,
    );
  }

  Future<void> getPlaceDetailFromLatLng(
      double lat, double lng, ScreenMode mode) async {
    final request =
        'https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=${Config.googleKey}';
    final response = await http.get(Uri.parse(request));
    if (response.statusCode == 200) {
      final result = json.decode(response.body);
      if (result['status'] == 'OK') {
        final placeId = result['results'][0]['place_id'];
        await getPlaceDetailFromId(placeId, mode);
      } else {
        throw Exception('Failed to fetch place details');
      }
    } else {
      throw Exception('Failed to fetch place details');
    }
  }

  void updatePosition(CameraPosition position) {
    setState(() {
      markers.removeWhere((marker) => marker.markerId.value == 'marker_2');
      markers.add(
        Marker(
          markerId: const MarkerId('marker_2'),
          position: LatLng(position.target.latitude, position.target.longitude),
          draggable: true,
          icon: BitmapDescriptor.defaultMarker,
          onDragEnd: (LatLng newPosition) {
            updateMapLocation(newPosition, widget.mode);
            setState(() {});
          },
        ),
      );
    });
  }

  void _onMapTapped(LatLng position) async {
    setState(() {
      markers.clear();
      markers.add(
        Marker(
          markerId: const MarkerId('marker_2'),
          position: position,
          draggable: true,
          icon: BitmapDescriptor.defaultMarker,
          onDragEnd: (LatLng newPosition) {
            updateMapLocation(newPosition, widget.mode);
          },
        ),
      );
    });
    updateMapLocation(position, widget.mode);
    String mainAddress =
        await getMainAddress(position.latitude, position.longitude);

    // Update the text field controller with the main address
    if (widget.mode == ScreenMode.edit) {
      fullAddress.text = mainAddress;
    } else {
      // textEditingControllerAddress.text = mainAddress;
    }
  }

  Future<String> getMainAddress(double latitude, double longitude) async {
    final response = await http.get(Uri.parse(
        'https://maps.googleapis.com/maps/api/geocode/json?latlng=$latitude,$longitude&key=${Config.googleKey}'));
    if (response.statusCode == 200) {
      final result = json.decode(response.body);
      if (result['status'] == 'OK') {
        List<dynamic> addressComponents =
            result['results'][0]['address_components'];
        for (var component in addressComponents) {
          if (component['types'].contains('street_address')) {
            return component['long_name'];
          }
        }
        return result['results'][0]['formatted_address'];
      } else {
        throw Exception('Failed to fetch address');
      }
    } else {
      throw Exception('Failed to fetch address');
    }
  }

  bool _isKeyboardOpened = false;
  var validateOption;
  bool forLacation = false;
  bool numericType = false;
  void _toggleKeyboard() {
    if (_isKeyboardOpened) {
      _focusNode.unfocus(); // Close keyboard
      setState(() {
        _isKeyboardOpened = false;
      });
    } else {
      _focusNode.requestFocus(); // Open keyboard
      setState(() {
        _isKeyboardOpened = true;
      });
    }
  }

  FocusNode _focusNode = FocusNode();

  String selectedCityName = "";
  String selectedCityShortName = "";
  String selectedLat = "";
  String selectedLong = "";
  bool selectLocation = false;
  bool forLocation = false;
  TextEditingController fullAddress = TextEditingController();
  TextEditingController countryText = TextEditingController();
  TextEditingController stateText = TextEditingController();
  TextEditingController cityText = TextEditingController();
  TextEditingController zipCodeText = TextEditingController();

  List<LocationsHost> listLocation = [];
  @override
  void initState() {
    super.initState();
    if (context.read<LocationListCubit>().state.isEmpty) {
      context.read<AddItemCubit>().getLocation();
    }
    listLocation = context.read<LocationListCubit>().state;
    _focusNode = FocusNode();

    if (widget.mode == ScreenMode.edit) {
      selectedCityName =
          context.read<ItemDataMap>().getFromMap("cityName") ?? "";
      selectedCityShortName = "";
      selectedLat = context.read<ItemDataMap>().getFromMap("latitude") ?? "";
      selectedLong = context.read<ItemDataMap>().getFromMap("longitude") ?? "";
      fullAddress.text =
          context.read<ItemDataMap>().getFromMap("address") ?? "";
      countryText.text =
          context.read<ItemDataMap>().getFromMap("country") ?? "";
      stateText.text =
          context.read<ItemDataMap>().getFromMap("stateRegion") ?? "";
      cityText.text = context.read<ItemDataMap>().getFromMap("city") ?? "";
      zipCodeText.text =
          context.read<ItemDataMap>().getFromMap("zipPostalCode") ?? "";
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    fullAddress.dispose();
    countryText.dispose();
    stateText.dispose();
    cityText.dispose();
    zipCodeText.dispose();
    mapController?.dispose();
    super.dispose();
  }

  bool numerictype = false;

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: plusJakartaSemiBold(context).copyWith(
            fontSize: 14,
            color: notifires.getwhiteblackColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: regular2(context).copyWith(
            fontSize: 11,
            color: notifires.getGrey1whiteColor,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final mapHeight = screenHeight < 760 ? 280.0 : 340.0;
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: widget.mode == ScreenMode.add
              ? AppText(txt: "Where's your place located?".translate(context))
              : const SizedBox()),
      body: BlocBuilder<AddItemCubit, AddItemsState>(builder: (context, state) {
        if (state is ItemsLocationSuccess) {
          var model = state.locationsHostModel;
          listLocation = model.data?.locations ?? [];
        }
        return HostFlowBackground(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HostFlowHeroCard(
                  badge: widget.mode == ScreenMode.edit
                      ? 'Update location'.translate(context)
                      : 'Step 3 · Location'.translate(context),
                  title: 'Place your item precisely'.translate(context),
                  subtitle:
                      'Choose the region, refine the address, and pin the exact spot on the map.'
                          .translate(context),
                  icon: Icons.explore_rounded,
                ),
                const SizedBox(height: 14),
                HostFlowSectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader(
                        'Address details'.translate(context),
                        'Keep the location clean and easy for guests to understand.'
                            .translate(context),
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                          onTap: () {
                            
                            
                          },
                          child: LabelNames(
                              labelName: 'Region'.translate(context))),
                      const SizedBox(height: 8),
                      CustomDropdownHostLocation(
                          mode: widget.mode,
                          heading: "Choose Regin type".translate(context),
                          selectedEditInitialValue: selectedCityName,
                          options: listLocation,
                          onSelected: (List<dynamic> list) {
                            selectedCityName = list[0].toString();
                            selectedCityShortName = list[1].toString();

                            selectLocation = true;
                            forLocation = false;
                            setState(() {});
                            
                            
                          },
                          checkmarkColor: getColorBasedOnActiveModuleId()),
                      const SizedBox(height: 12),
                      LabelNames(labelName: 'Full Address'.translate(context)),
                      const SizedBox(height: 8),
                      FormField(
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          validator: (value) {
                            final addressController = fullAddress;

                            // Check if the controller's text is empty
                            if (addressController.text.isEmpty) {
                              return 'Please enter the address'
                                  .translate(context);
                            }
                            return null;
                          },
                          builder: (state) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                InkWell(
                                  onTap: () {
                                    if (selectedCityShortName.isEmpty == true) {
                                      showErrorToastMessage(
                                          "Select Region first"
                                              .translate(context));
                                      return;
                                    }
                                  },
                                  child: SizedBox(
                                    height: 53,
                                    child: AbsorbPointer(
                                      absorbing: widget.mode == ScreenMode.edit
                                          ? false
                                          : selectedCityShortName.isEmpty,
                                      child: GestureDetector(
                                        onTap: () {
                                          _toggleKeyboard();
                                        },
                                        child: GooglePlaceAutoCompleteTextField(
                                          focusNode: _focusNode,
                                          textStyle: regular2(context),
                                          boxDecoration: BoxDecoration(
                                              color: notifires.getboxcolor,
                                              border: Border.all(
                                                  color: pureBlack.withValues(
                                                      alpha: 0.2)),
                                              borderRadius:
                                                  BorderRadius.circular(12)),
                                          textEditingController: fullAddress,
                                          googleAPIKey: Config.googleKey,
                                          countries: [
                                            selectedCityShortName.toString()
                                          ],
                                          inputDecoration: InputDecoration(
                                              prefixIcon: Icon(
                                                Icons.location_on,
                                                color:
                                                    getColorBasedOnActiveModuleId(),
                                              ),
                                              hintText: "Enter Address"
                                                  .translate(context),
                                              contentPadding: const EdgeInsets
                                                  .symmetric(
                                                  vertical: 12,
                                                  horizontal:
                                                      15), // Adjust contentPadding
                                              hintStyle: regular2(context),
                                              border: InputBorder.none),
                                          isLatLngRequired: true,
                                          getPlaceDetailWithLatLng:
                                              (Prediction prediction) {
                                            countryText.clear();

                                            stateText.clear();

                                            cityText.clear();

                                            zipCodeText.clear();
                                            setState(() {
                                              selectedLat =
                                                  prediction.lat.toString();
                                              selectedLong =
                                                  prediction.lng.toString();
                                            });
                                            _focusNode.unfocus();
                                            final addressController =
                                                fullAddress;
                                            state.didChange(addressController);
                                            getPlaceDetailFromId(
                                                prediction.placeId,
                                                widget.mode);
                                            updateMapLocationForSeachWithAutoSuggestation();
                                          },
                                          itemClick: (Prediction prediction) {
                                            fullAddress.text =
                                                prediction.description!;
                                            fullAddress.selection =
                                                TextSelection.fromPosition(
                                                    TextPosition(
                                                        offset: prediction
                                                            .description!
                                                            .length));
                                            getPlaceDetailFromId(
                                                prediction.placeId,
                                                widget.mode);
                                            _focusNode.unfocus();
                                          },
                                          itemBuilder: (context, index,
                                              Prediction prediction) {
                                            return Container(
                                              decoration: BoxDecoration(
                                                color: notifires.getboxcolor,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 0,
                                                      vertical: 2),
                                              child: Column(
                                                children: [
                                                  Row(
                                                    children: [
                                                      Icon(
                                                        Icons.location_on,
                                                        color: notifires
                                                            .getgreycolor2,
                                                      ),
                                                      const SizedBox(width: 7),
                                                      Expanded(
                                                        child: Text(
                                                          prediction
                                                                  .description ??
                                                              "",
                                                          style:
                                                              regular2(context),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(
                                                    height: 2,
                                                  ),
                                                  Divider(
                                                    color:
                                                        notifires.getgreycolor2,
                                                    thickness: 1,
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                          seperatedBuilder: const SizedBox(),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }),
                      const SizedBox(height: 12),
                      LabelNames(labelName: 'Country'.translate(context)),
                      const SizedBox(height: 8),
                      TextFieldRefsForHost(
                          txt: "Enter Country".translate(context),
                          textEditingControllerCommon: countryText,
                          inputType: TextInputType.text,
                          inputAlignment: TextAlign.left),
                      const SizedBox(height: 12),
                      LabelNames(labelName: 'State'.translate(context)),
                      const SizedBox(height: 8),
                      TextFieldRefsForHost(
                          txt: "Enter State".translate(context),
                          textEditingControllerCommon: stateText,
                          inputType: TextInputType.text,
                          inputAlignment: TextAlign.left),
                      const SizedBox(height: 12),
                      LabelNames(labelName: 'City'.translate(context)),
                      const SizedBox(height: 8),
                      TextFieldRefsForHost(
                          txt: "Enter City".translate(context),
                          textEditingControllerCommon: cityText,
                          inputType: TextInputType.text,
                          inputAlignment: TextAlign.left),
                      const SizedBox(height: 12),
                      LabelNames(labelName: 'Zip Code'.translate(context)),
                      const SizedBox(height: 8),
                      TextFieldRefsForHost(
                          onTap: () {
                            numerictype = true;
                          },
                          txt: 'Enter Zip Code'.translate(context),
                          textEditingControllerCommon: zipCodeText,
                          inputType: TextInputType.number,
                          inputAlignment: TextAlign.left),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                HostFlowSectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader(
                        'Map location'.translate(context),
                        'Tap on the map to fine-tune the exact pickup or stay position.'
                            .translate(context),
                      ),
                      const SizedBox(height: 12),
                      Stack(
                        children: [
                          // Check if latitude and longitude are available to display Google Map

                          selectedLat != "" && selectedLong != ""
                              ? SizedBox(
                                  height: mapHeight,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(18),
                                    child: GoogleMap(
                                      myLocationEnabled: true,
                                      myLocationButtonEnabled: true,
                                      mapType: MapType.normal,
                                      scrollGesturesEnabled: true,
                                      rotateGesturesEnabled: true,
                                      zoomControlsEnabled: true,
                                      zoomGesturesEnabled: true,
                                      compassEnabled: true,
                                      mapToolbarEnabled: true,
                                      onMapCreated: (controller) =>
                                          onMapCreated(controller),
                                      markers: markers,
                                      onTap: _onMapTapped,
                                      onCameraMove: updatePosition,
                                      initialCameraPosition: CameraPosition(
                                        target: parseLatLng(
                                              selectedLat,
                                              selectedLong,
                                            ) ??
                                            const LatLng(0, 0),
                                        zoom: 20,
                                      ),
                                    ),
                                  ),
                                )
                              // Display a message if the map is not available
                              : Center(
                                  child: Text(
                                    'Map is not available'.translate(context),
                                    style: regular(context),
                                  ),
                                ),

                          // Additional controls for Android
                          isWeb() || Platform.isAndroid
                              ? const SizedBox()
                              : Positioned(
                                  top: 58,
                                  right: 16,
                                  child: Material(
                                    elevation: 2,
                                    borderRadius: BorderRadius.circular(8),
                                    child: InkWell(
                                      onTap: () {
                                        zoomOut();
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: const Text(
                                          "-",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                          // Additional controls for Android
                          isWeb() || Platform.isAndroid
                              ? const SizedBox()
                              : Positioned(
                                  top: 16,
                                  right: 16,
                                  child: Material(
                                    elevation: 2,
                                    borderRadius: BorderRadius.circular(8),
                                    child: InkWell(
                                      onTap: () {
                                        setState(() {});
                                        zoomIn();
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: const Icon(Icons.add),
                                      ),
                                    ),
                                  ),
                                ),
                        ],
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
      bottomNavigationBar: BottomHost(
        onTap: () {
          FocusScope.of(context).unfocus();
          validateLocation(
              context: context,
              formKey: _formKey,
              mode: widget.mode,
              isAddItem: true,
              onNextButtonPressed: widget.onNextButtonPressed);
        },
        txt: 'Next'.translate(context),
        backButtontxt: "Back".translate(context),
        backOnPressed: () {
          if (widget.mode == ScreenMode.edit) {
            widget.onBackButtonPressed!();
          } else {
            navigatorKey.currentState!.pop();

            ;
          }
        },
      ),
      bottomSheet: MediaQuery.of(context).viewInsets.bottom == 0
          ? null
          : numericType && Platform.isIOS
              ? Row(
                  children: [
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        setState(() {
                          numericType = false;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: getColorBasedOnActiveModuleId(),
                          ),
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            " DONE ".translate(context),
                            style: TextStyle(color: whiteColor),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : const SizedBox(),
    );
  }

  validateLocation({
    required BuildContext context,
    required GlobalKey<FormState> formKey,
    required ScreenMode mode,
    VoidCallback? onNextButtonPressed,
    bool isVehicle = false,
    bool isboat = false,
    bool isAddItem = false,
  }) {
    if (mode == ScreenMode.edit
        ? fullAddress.text.isEmpty
        : fullAddress.text.isEmpty) {
      return showErrorToastMessage(
          "Enter the address field".translate(context));
    }

    if (selectedCityName == '') {
      showErrorToastMessage("Please Select Location".translate(context));
      return;
    }
    try {
      if (formKey.currentState!.validate()) {
        if (mode == ScreenMode.edit) {
          onNextButtonPressed!();
          context.read<EditItemMap>().insertToMap("place_id", selectedCityName);
          context.read<EditItemMap>().insertToMap("address", fullAddress.text);
          context.read<EditItemMap>().insertToMap("country", countryText.text);
          context
              .read<EditItemMap>()
              .insertToMap("state_region", stateText.text);
          context.read<EditItemMap>().insertToMap("city_name", cityText.text);
          context
              .read<EditItemMap>()
              .insertToMap("zip_postal_code", zipCodeText.text);
          context.read<EditItemMap>().insertToMap("platitude", selectedLat);
          context.read<EditItemMap>().insertToMap("plongitude", selectedLong);
          context.read<EditItemMap>().insertToMap("place_id", selectedCityName);
        } else {
          context.read<AddItemMap>().insertToMap("address", fullAddress.text);
          context.read<AddItemMap>().insertToMap("country", countryText.text);
          context
              .read<AddItemMap>()
              .insertToMap("state_region", stateText.text);
          context.read<AddItemMap>().insertToMap("city_name", cityText.text);
          context
              .read<AddItemMap>()
              .insertToMap("zip_postal_code", zipCodeText.text);
          context.read<AddItemMap>().insertToMap("platitude", selectedLat);
          context.read<AddItemMap>().insertToMap("plongitude", selectedLong);
          context.read<AddItemMap>().insertToMap("place_id", selectedCityName);
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const AmentiesScreen(
                        mode: ScreenMode.add,
                      )));
        }
      }
    } catch (e) {
      //
    }
  }

  Future<void> getPlaceDetailFromId(placeId, ScreenMode mode) async {
    final request =
        'https://maps.googleapis.com/maps/api/geocode/json?place_id=$placeId&key=${Config.googleKey}';
    final response = await http.get(Uri.parse(request));
    if (response.statusCode == 200) {
      final result = json.decode(response.body);
      if (result['status'] == 'OK') {
        final components =
            result['results'][0]['address_components'] as List<dynamic>;
        String? city;
        String? zipCode;
        String? country;
        String? state;
        for (var component in components) {
          final types = component['types'] as List<dynamic>;
          if (types.contains('postal_code')) {
            zipCode = component['long_name'];
          }
          if (types.contains('country')) {
            country = component['long_name'];
          }
          if (types.contains('administrative_area_level_1')) {
            state = component['long_name'];
          }
          if (types.contains('locality') ||
              types.contains('administrative_area_level_3')) {
            city = component['long_name'];
          }
        }

        if (zipCode != null) {
          if (mode == ScreenMode.add) {
            zipCodeText.text = zipCode;
          } else if (mode == ScreenMode.edit) {
            // textEditingControllerEditZip.text = zipCode;
          }
        }
        if (country != null) {
          if (mode == ScreenMode.add) {
            countryText.text = country;
          } else if (mode == ScreenMode.edit) {
            // textEditingControllerEditCountry.text = country;
          }
        }
        if (state != null) {
          if (mode == ScreenMode.add) {
            stateText.text = state;
          } else if (mode == ScreenMode.edit) {
            // textEditingControllerEditState.text = state;
          }
        }
        if (city != null) {
          if (mode == ScreenMode.add) {
            cityText.text = city;
          } else if (mode == ScreenMode.edit) {
            // textEditingControllerEditCity.text = city;
          }
        }
      } else {
        throw Exception('Failed to fetch suggestion');
      }
    } else {
      throw Exception('Failed to fetch place details');
    }
  }

  GoogleMapController? mapController;

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  void zoomIn() {
    mapController?.animateCamera(
      CameraUpdate.zoomIn(),
    );
  }

  void zoomOut() {
    mapController?.animateCamera(
      CameraUpdate.zoomOut(),
    );
  }

  void updateMapLocationForSeachWithAutoSuggestation() {
    if (mapController != null) {
      mapController!.animateCamera(
        CameraUpdate.newLatLng(
          parseLatLng(
            selectedLat,
            selectedLong,
          )!,
        ),
      );
      setState(() {});
    }
  }

  LatLng? parseLatLng(String? latitude, String? longitude) {
    try {
      if (latitude != null && longitude != null) {
        return LatLng(double.parse(latitude), double.parse(longitude));
      }
    } catch (e) {
    
    }
    return null;
  }
}
