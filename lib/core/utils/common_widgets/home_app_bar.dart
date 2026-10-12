import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/presentation/screens/user/wishlist_screen/wishlist_screen.dart';
import '../theme/project_colors.dart';
import '../theme/theme_style.dart';
import '../translate.dart';
import '../../../app/routes.dart';
import '../../../presentation/cubits/user/search/search_variable_cubit.dart';
import 'common_helpers.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String selectedCity;
  final String selectedCountry;
  final Function() onLocationTap;
  final Function() onSearchTap;

  const HomeAppBar({
    Key? key,
    required this.selectedCity,
    required this.selectedCountry,
    required this.onLocationTap,
    required this.onSearchTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: getColorBasedOnActiveModuleId(),
      elevation: 0,
      toolbarHeight: 120,
      titleSpacing: 0,
      title: BlocBuilder<SearchVariablesCubit, SearchVariablesState>(
          builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: onLocationTap,
                      child: Row(
                        children: [
                          Container(
                            height: 40,
                            width: 40,
                            decoration: BoxDecoration(
                              color: notifires.getbgcolor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.location_on,
                                color: getColorBasedOnActiveModuleId(),
                                size: 20),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  selectedCity.isNotEmpty
                                      ? "${selectedCity}"
                                      : "Select Locations".translate(context),
                                  style: plusJakartaBold(context)
                                      .copyWith(color: whiteColor),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // const Spacer(),

                  /// Favorite Button
                  CircleAvatar(
                    backgroundColor: Colors.white.withValues(alpha: 0.15),
                    child: IconButton(
                      onPressed: () {
                        goTo(WishListScreen());
                      },
                      icon: const Icon(Icons.favorite_border,
                          color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: onSearchTap,
                child: Container(
                  height: 46,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: notifires.getbgcolor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Row(
                    children: [
                      Container(
                          decoration: BoxDecoration(
                              color: getColorBasedOnActiveModuleId()
                                  .withValues(alpha: .1),
                              borderRadius: BorderRadius.circular(12)),
                          height: 35,
                          width: 35,
                          child: Icon(Icons.search,
                              color: getColorBasedOnActiveModuleId(),
                              size: 22)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(
                        "Find what you need".translate(context) +
                            "...".translate(context),
                        style: plusJakartaRegular(context).copyWith(
                            fontSize: 13, color: notifires.getGrey2whiteColor),
                      )),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(120);
}
