import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/extensions/workspace.dart';
import 'package:unibooker_classify/core/services/data_store.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/domain/entities/locations_model.dart';
import 'package:unibooker_classify/presentation/cubits/user/search/search_variable_cubit.dart';
import 'package:unibooker_classify/presentation/widgets/user/project_bar.dart';

import '../../../../core/utils/theme/theme_style.dart';
import '../../../cubits/user/home/home_cubit.dart';
import '../../../cubits/user/home/location_cubit.dart';
import '../../../widgets/user/data_not_found.dart';
import '../../../widgets/user/shimmer_widget.dart';

class SearchLocationScreen extends StatefulWidget {
  final bool fromHomePage;
  const SearchLocationScreen({super.key, required this.fromHomePage});

  @override
  State<SearchLocationScreen> createState() => _SearchLocationScreenState();
}

class _SearchLocationScreenState extends State<SearchLocationScreen> {
  List<Locations> locationsList = [];
  String? selectedLocation;

  @override
  void initState() {
    super.initState();
    context.read<LocationCubit>().getLocations();
    if (widget.fromHomePage) {
      selectedLocation = box.get("regional") ?? "";
    } else {
      selectedLocation =
          context.read<SearchVariablesCubit>().state.locationText;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: CustomAppBars(
        title: "Choose your location",
        backgroundColor: getColorBasedOnActiveModuleId(),
        titleColor: Colors.white,
      ),
      body: BlocBuilder<LocationCubit, LocationState>(
        builder: (context, state) {
          if (state is LocationLoadingState) {
            return buildShimmerLoader();
          } else if (state is LocationSuccessState) {
            locationsList = state.locationsModel.data!.locations!;
          } else if (state is LocationFailureState) {
            return Center(
              child: buildNoDataWidget(
                context,
                "Location not found".translate(context),
              ),
            );
          }

          final List<Map<String, dynamic>> displayList = [
            {
              "cityName": "",
              "image": null,
              "latitude": "",
              "longitude": "",
              "city_id": "",
            },
            ...locationsList.map((e) => {
                  "cityName": e.cityName,
                  "city_id": e.id.toString(),
                  "image": e.image,
                  "latitude": e.latitude,
                  "longitude": e.longitude,
                }),
          ];

          return Column(
            children: [
              const SizedBox(height: 15),

              /// Locations List
              Expanded(
                child: ListView.separated(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  itemCount: displayList.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    var data = displayList[index];
                    bool isSelected = selectedLocation == data["cityName"];

                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        setState(() {
                          selectedLocation = data["cityName"];
                          if (widget.fromHomePage) {
                            selectRegional = data["cityName"];
                            selectRegionalId = data["city_id"];
                            box.put("regional", selectRegional);
                            box.put("regional_id", selectRegionalId);
                            context.read<HomeDataCubit>().clear();
                            context.read<HomeDataCubit>().getHomeData();
                          } else {
                            context
                                .read<SearchVariablesCubit>()
                                .updateLocationText(data["cityName"]);
                            context
                                .read<SearchVariablesCubit>()
                                .updateCity(data["city_id"]);
                            context
                                .read<SearchVariablesCubit>()
                                .updateCentralLat(data["latitude"]);
                            context
                                .read<SearchVariablesCubit>()
                                .updateCentralLng(data["longitude"]);
                          }

                          goBack();
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? getColorBasedOnActiveModuleId()
                                  .withValues(alpha: 0.08)
                              : notifires.getboxcolor,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            )
                          ],
                          border: Border.all(
                            color: isSelected
                                ? getColorBasedOnActiveModuleId()
                                : Colors.grey.withValues(alpha: 0.2),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            /// 🌍 Image or Globe
                            Container(
                              height: 50,
                              width: 50,
                              decoration: BoxDecoration(
                                gradient: index == 0
                                    ? LinearGradient(colors: [
                                        getColorBasedOnActiveModuleId(),
                                        notifires.getGrey4whiteColor,
                                      ])
                                    : null,
                                color: index == 0
                                    ? null
                                    : getColorBasedOnActiveModuleId()
                                        .withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: data["image"] != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: myNetworkImageFitWidth(
                                          data["image"], BoxFit.cover),
                                    )
                                  : Icon(
                                      Icons.public,
                                      size: 26,
                                      color: index == 0
                                          ? Colors.white
                                          : Colors.grey,
                                    ),
                            ),

                            const SizedBox(width: 14),

                            /// 📝 Name
                            Expanded(
                              child: Text(
                                index == 0
                                    ? "All World"
                                    : data["cityName"] ?? "",
                                style: plusJakartaSemiBold(context).copyWith(
                                  fontSize: 15,
                                  color: notifires.getwhiteblackColor,
                                ),
                              ),
                            ),

                            /// ✅ Modern Toggle Tick
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              height: 26,
                              width: 26,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected
                                    ? getColorBasedOnActiveModuleId()
                                    : Colors.transparent,
                                border: Border.all(
                                  color: isSelected
                                      ? getColorBasedOnActiveModuleId()
                                      : Colors.grey.withValues(alpha: 0.5),
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                Icons.check,
                                size: 16,
                                color: isSelected
                                    ? Colors.white
                                    : Colors.transparent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
