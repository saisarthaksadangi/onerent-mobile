import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:unibooker_classify/presentation/widgets/user/project_bar.dart';
import '../../../core/utils/common_widgets.dart';
import '../../../core/extensions/workspace.dart';
import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';
import '../../../domain/entities/home_items_model.dart';
import '../../cubits/seller/add_items/add_items_cubit.dart';
import '../../widgets/user/user_miscellaneous_project_elements.dart';
import 'items_host/addItems/add_categories_screen.dart';

class InitialHostCommonScreen extends StatefulWidget {
  const InitialHostCommonScreen({super.key});

  @override
  State<InitialHostCommonScreen> createState() =>
      _InitialHostCommonScreenState();
}

class _InitialHostCommonScreenState extends State<InitialHostCommonScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  HomeItemsModel? homeModel;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
        duration: const Duration(milliseconds: 1200), vsync: this);
    _slideController = AnimationController(
        duration: const Duration(milliseconds: 1000), vsync: this);

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    _fadeController.forward();
    _slideController.forward();

    SchedulerBinding.instance.addPostFrameCallback((_) {
      context.read<MetaDataMap>().clearMap();
      context.read<AddItemMap>().clearMap();
      context.read<AddItemCubit>().clearState();
      context.read<AddItemCubit>().getVendorHomeData(context);

      if (loginModel?.data?.profileImage?.containsKey('url') == true) {
        myImage = loginModel!.data!.profileImage!['url'];
      }
      if (loginModel?.data?.firstName != null) {
        myName = loginModel!.data!.firstName!;
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: CustomAppBars(
        title: "",
        backgroundColor: notifires.getbgcolor,
        titleColor: grey1,
      ),
      body: BlocBuilder<AddItemCubit, AddItemsState>(
        builder: (context, state) {
          if (state is HostHomeDataSuccess) {
            homeModel = state.homeItemsModel;
          } else if (state is ItemsFailed) {
            showErrorToastMessage(state.error);
          }

          final isSmall = MediaQuery.of(context).size.width < 360;
          final pad = isSmall ? 16.0 : 24.0;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                SizedBox(height: isSmall ? 20 : 40),
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      children: [
                        Container(
                          width: isSmall ? 100 : 130,
                          height: isSmall ? 100 : 130,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: getColorBasedOnActiveModuleId()
                                    .withValues(alpha: .2),
                                blurRadius: 20,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: SvgPicture.asset(
                              "assets/images/vendor_image.svg",
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        SizedBox(height: isSmall ? 24 : 32),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: pad),
                          child: RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: "Welcome".translate(context),
                                  style: heading1(context).copyWith(
                                    fontSize: isSmall ? 22 : 28,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(
                                  text: " $myName",
                                  style: heading1(context).copyWith(
                                    fontSize: isSmall ? 22 : 28,
                                    fontWeight: FontWeight.w700,
                                    color: getColorBasedOnActiveModuleId(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: isSmall ? 12 : 16),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: pad),
                          child: Text(
                            "Start earning by adding your items"
                                .translate(context),
                            textAlign: TextAlign.center,
                            style: plusJakartaMedium(context).copyWith(
                              fontSize: isSmall ? 13 : 15,
                              color: themeColor.withValues(alpha: .6),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: isSmall ? 40 : 60),
                FadeTransition(
                  opacity: Tween<double>(begin: 0, end: 1).animate(
                    CurvedAnimation(
                      parent: _slideController,
                      curve: const Interval(0.3, 1),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: pad),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: homeModel?.categories == null
                            ? null
                            : () {
                                context
                                    .read<CategoryIdCubit>()
                                    .updateCategoryId("");
                                goTo(AddCategoriesScreen(
                                  subcategories: homeModel?.categories,
                                  mode: ScreenMode.add,
                                ));
                              },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            vertical: isSmall ? 14 : 16,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: LinearGradient(
                              colors: [
                                getColorBasedOnActiveModuleId(),
                                getColorBasedOnActiveModuleId()
                                    .withValues(alpha: .85),
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: getColorBasedOnActiveModuleId()
                                    .withValues(alpha: .3),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_circle_rounded,
                                  color: whiteColor, size: isSmall ? 20 : 22),
                              SizedBox(width: isSmall ? 8 : 10),
                              Text(
                                homeModel?.categories == null
                                    ? "Loading...".translate(context)
                                    : "Start Adding Items".translate(context),
                                style: plusJakartaMedium(context).copyWith(
                                  fontSize: isSmall ? 15 : 16,
                                  fontWeight: FontWeight.w700,
                                  color: whiteColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: isSmall ? 30 : 50),
              ],
            ),
          );
        },
      ),
    );
  }
}
