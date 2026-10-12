import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/presentation/screens/user/search/after_search.dart';
import '../theme/project_colors.dart';
import '../theme/theme_style.dart';
import '../translate.dart';
import '../../../app/routes.dart';
import '../../../presentation/cubits/user/search/search_variable_cubit.dart';
import '../../../presentation/widgets/user/shimmer_widget.dart';
import 'network_image_widgets.dart';

homeLocations(List<dynamic>? list, notifire) {
  if (list == null || list.isEmpty) {
    return SizedBox(
      height: 146.0,
      child: Container(
        color: const Color.fromARGB(255, 250, 247, 247),
        child: Center(
          child: Text(
            "No data found",
            style: TextStyle(
              color: notifires.getwhiteblackColor,
              fontSize: 16, // Adjust font size as needed
            ),
          ),
        ),
      ),
    );
  }
  return SizedBox(
    width: double.infinity,
    height: 88.0,
    child: Padding(
      padding: const EdgeInsets.only(left: Dimensions.paddingSizeLarge),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: (list.length) > 5 ? 5 : (list.length),
        itemBuilder: (context, index) {
          return list.isEmpty
              ? Text("locations Not Found".translate(context))
              : Padding(
                  padding: const EdgeInsets.only(right: 5),
                  child: GestureDetector(
                    onTap: () {
                      context
                          .read<SearchVariablesCubit>()
                          .updateLocationText(list[index].cityName);
                      context
                          .read<SearchVariablesCubit>()
                          .updateCentralLat(list[index].latitude);
                      context
                          .read<SearchVariablesCubit>()
                          .updateCentralLng(list[index].longitude);

                      goTo(AfterSearch());
                    },
                    child: Card(
                        color: whiteColor,
                        child: Container(
                          height: 86,
                          width: 108,
                          decoration: BoxDecoration(),
                          child: Padding(
                            padding: const EdgeInsets.all(3.0),
                            child: Stack(
                              children: [
                                ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(
                                      list.elementAt(index).image,
                                      fit: BoxFit.fill,
                                      loadingBuilder: (BuildContext context,
                                          Widget child,
                                          ImageChunkEvent? loadingProgress) {
                                        if (loadingProgress == null) {
                                          return child;
                                        } else {
                                          return shimmerContainer();
                                        }
                                      },
                                      errorBuilder:
                                          (context, exception, stackTrace) {
                                        return getErrorImage();
                                      },
                                      width: 106,
                                      height: 86,
                                    )),
                                Positioned(
                                  bottom: 0,
                                  child: Container(
                                    height: 21,
                                    width: 104,
                                    decoration: BoxDecoration(
                                        color: pureBlack.withValues(alpha: 0.5),
                                        borderRadius: BorderRadius.only(
                                            bottomLeft: Radius.circular(10),
                                            bottomRight: Radius.circular(14))),
                                  ),
                                ),
                                Positioned(
                                  bottom: 3,
                                  left: 0,
                                  right: 0,
                                  child: Center(
                                    child: Text(
                                      list.elementAt(index).cityName!.length >
                                              10
                                          ? list
                                              .elementAt(index)
                                              .cityName!
                                              .substring(0, 9)
                                          : list.elementAt(index).cityName ??
                                              "".translate(context),
                                      style:
                                          plusJakartaSemiBold(context).copyWith(
                                        color: whiteColor,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        )),
                  ),
                );
        },
      ),
    ),
  );
}
