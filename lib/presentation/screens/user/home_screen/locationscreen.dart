import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/app/routes.dart';

import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/user/search/search_variable_cubit.dart';
import 'package:unibooker_classify/presentation/screens/user/search/after_search.dart';

import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../cubits/user/home/location_cubit.dart';
import '../../../widgets/user/data_not_found.dart';
import '../../../widgets/user/project_bar.dart';
import '../../../widgets/user/shimmer_widget.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});
  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  List<dynamic> locationsList = [];
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getData();
      context.read<LocationCubit>().getLocations();
    });
  }

  getData() async {
    setState(() {});

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: SizedBox(
        width: Dimensions.containerWidth,
        child: Scaffold(
            backgroundColor: notifires.getbgcolor,
            appBar: CustomAppBars(
              title: "Popular Region".translate(context),
              backgroundColor: notifires.getbgcolor,
              iconColor: notifires.getwhiteblackColor,
              titleColor: notifires.getwhiteblackColor,
            ),
            body: BlocBuilder<LocationCubit, LocationState>(
                builder: (context, state) {
              if (state is LocationLoadingState) {
                return locationScreenShimmer();
              } else if (state is LocationSuccessState) {
                locationsList = state.locationsModel.data!.locations!;
              } else if (state is LocationFailureState) {
                return Center(
                    child: buildNoDataWidget(
                        context, "Location not found".translate(context)));
              }
              return Padding(
                padding: const EdgeInsets.only(top: 20, left: 18, right: 9),
                child: GridView.builder(
                  itemCount: locationsList.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisExtent: 125,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 2),
                  itemBuilder: (context, index) {
                    return InkWell(
                      onTap: () {},
                      child: InkWell(
                        onTap: () {
                          context
                              .read<SearchVariablesCubit>()
                              .updateLocationText(
                                  locationsList[index].cityName);
                          context
                              .read<SearchVariablesCubit>()
                              .updateCentralLat(locationsList[index].latitude);
                          context
                              .read<SearchVariablesCubit>()
                              .updateCentralLng(locationsList[index].longitude);

                          goTo(AfterSearch());
                        },
                        onHover: (value) {},
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(
                                  width: 120,
                                  height: 125,
                                  child: myNetworkImage(
                                      "${locationsList.elementAt(index).image}")),
                            ),
                            Column(
                              children: [
                                const Expanded(child: SizedBox()),
                                SizedBox(
                                  width: 120,
                                  child: Container(
                                    decoration: BoxDecoration(
                                        borderRadius: const BorderRadius.only(
                                            bottomRight: Radius.circular(12),
                                            bottomLeft: Radius.circular(12)),
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.transparent,
                                            Colors.black.withValues(alpha: .7),
                                          ],
                                        )),
                                    padding: const EdgeInsets.all(8),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          (locationsList
                                                          .elementAt(index)
                                                          .cityName
                                                          ?.length ??
                                                      0) >
                                                  10
                                              ? "${locationsList.elementAt(index).cityName!.substring(0, 9)}..."
                                              : locationsList
                                                      .elementAt(index)
                                                      .cityName ??
                                                  "",
                                          style: boldstyle(context)
                                              .copyWith(color: whiteColor),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            })),
      ),
    );
  }
}
