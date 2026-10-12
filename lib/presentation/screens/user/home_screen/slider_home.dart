import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/domain/entities/general_data_model.dart';
import 'package:unibooker_classify/presentation/cubits/user/home/general_cubit.dart';
import 'package:unibooker_classify/presentation/widgets/user/shimmer_widget.dart';

import 'package:url_launcher/url_launcher.dart';

class HomeSliderWidget extends StatefulWidget {
  const HomeSliderWidget({super.key});

  @override
  State<HomeSliderWidget> createState() => _HomeSliderWidgetState();
}

class _HomeSliderWidgetState extends State<HomeSliderWidget> {
  int currentIndex = 0;
  final CarouselSliderController _controller = CarouselSliderController();

  List<SliderModel> sliderData = [];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GeneralCubit, GeneralState>(
      builder: (context, state) {
        if (state is GeneralLoading) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: SizedBox(
              height: 195,
              width: double.infinity,
              child: shimmerContainer(),
            ),
          );
        } else if (state is GeneralSuccess) {
          sliderData = state.generalDataModel.data?.metaData?.sliders ?? [];
        }

        if (sliderData.isEmpty) return const SizedBox();

        return Column(
          children: [
            CarouselSlider(
              carouselController: _controller,
              items: sliderData.map((item) {
                return GestureDetector(
                  onTap: () {
                    launchUrlLink(item.url);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(17.3),
                      child: Image.network(
                        item.image,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                  ),
                );
              }).toList(),
              options: CarouselOptions(
                height: 195,
                autoPlay: true, // ✅ AUTO SLIDE
                autoPlayInterval: const Duration(seconds: 3),
                autoPlayAnimationDuration: const Duration(milliseconds: 500),
                viewportFraction: 1,
                enlargeCenterPage: false,
                onPageChanged: (index, reason) {
                  setState(() => currentIndex = index);
                },
              ),
            ),

            const SizedBox(height: 12),

            /// DOT INDICATOR
            AnimatedSmoothIndicator(
              activeIndex: currentIndex,
              count: sliderData.length,
              effect: WormEffect(
                dotHeight: 8,
                dotWidth: 8,
                spacing: 8,
                activeDotColor: getColorBasedOnActiveModuleId(),
                dotColor: notifires.getGrey3whiteColor,
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> launchUrlLink(String url) async {
    final Uri uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication, // browser / app me open hoga
      );
    } else {}
  }
}
