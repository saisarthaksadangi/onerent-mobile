import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';

class ShimmerWidget {}

Color baseColor = notifires.getBaseColor;

Widget homeHostScreenShimmer() {
  return SizedBox(
    height: 1200,
    child: ListView(
      children: [SizedBox(height: 250, child: shimmerContainer())],
    ),
  );
}

Widget homeScreenShimmer() {
  return SizedBox(
    height: double.maxFinite,
    width: double.maxFinite,
    child: ListView(
      physics: const NeverScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 20),

        // Top Banner Shimmer
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Container(
            height: 220,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
            ),
            child: shimmerContainer(),
          ),
        ),

        const SizedBox(height: 30),

        // Categories Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 100,
                height: 20,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                child: shimmerContainer(),
              ),
              Container(
                width: 60,
                height: 18,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                child: shimmerContainer(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Categories Horizontal List
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: 5,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  children: [
                    Container(
                      height: 70,
                      width: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: shimmerContainer(),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 14,
                      width: 65,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: Colors.white,
                      ),
                      child: shimmerContainer(),
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 30),

        // Fresh Recommendation Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 160,
                height: 22,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                child: shimmerContainer(),
              ),
              Container(
                width: 60,
                height: 18,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                child: shimmerContainer(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Product Grid Shimmer (2-column)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: List.generate(2, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Row(
                  children: [
                    // First Product Card
                    Expanded(
                      child: Container(
                        height: 260,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.white,
                        ),
                        child: shimmerContainer(),
                      ),
                    ),
                    const SizedBox(width: 15),
                    // Second Product Card
                    Expanded(
                      child: Container(
                        height: 260,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.white,
                        ),
                        child: shimmerContainer(),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),

        const SizedBox(height: 20),
      ],
    ),
  );
}

Widget sliderShimmer() {
  return SizedBox(
    height: 180,
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeLarge,
      ),
      child: Shimmer.fromColors(
        baseColor: notifires.getBaseColor,
        highlightColor: notifires.getHighlightColor,
        child: Container(
          decoration: BoxDecoration(
            color: notifires.getWhiteToDarkGeryColor,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    ),
  );
}

Widget verticalViewCommon() {
  return SizedBox(
    height: 6540,
    child: ListView(
      children: [
        SizedBox(
          height: 180,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeLarge,
            ),
            child: Shimmer.fromColors(
              baseColor: notifires.getBaseColor,
              highlightColor: notifires.getHighlightColor,
              child: Container(
                decoration: BoxDecoration(
                  color: notifires.getWhiteToDarkGeryColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        SizedBox(
          height: 180,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeLarge,
            ),
            child: Shimmer.fromColors(
              baseColor: notifires.getBaseColor,
              highlightColor: notifires.getHighlightColor,
              child: Container(
                decoration: BoxDecoration(
                  color: notifires.getWhiteToDarkGeryColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        SizedBox(
          height: 180,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeLarge,
            ),
            child: Shimmer.fromColors(
              baseColor: notifires.getBaseColor,
              highlightColor: notifires.getHighlightColor,
              child: Container(
                decoration: BoxDecoration(
                  color: notifires.getWhiteToDarkGeryColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        SizedBox(
          height: 180,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeLarge,
            ),
            child: Shimmer.fromColors(
              baseColor: notifires.getBaseColor,
              highlightColor: notifires.getHighlightColor,
              child: Container(
                decoration: BoxDecoration(
                  color: notifires.getWhiteToDarkGeryColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        SizedBox(
          height: 180,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeLarge,
            ),
            child: Shimmer.fromColors(
              baseColor: notifires.getBaseColor,
              highlightColor: notifires.getHighlightColor,
              child: Container(
                decoration: BoxDecoration(
                  color: notifires.getWhiteToDarkGeryColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget shimmerContainer() {
  return Shimmer.fromColors(
    baseColor: notifires.getBaseColor,
    highlightColor: notifires.getHighlightColor,
    child: Container(
      decoration: BoxDecoration(
        color: notifires.getWhiteToDarkGeryColor,
        borderRadius: BorderRadius.circular(10),
      ),
    ),
  );
}

Widget locationShimmer() {
  return SizedBox(
    child: Shimmer.fromColors(
      baseColor: notifires.getBaseColor,
      highlightColor: notifires.getHighlightColor,
      child: Container(
        decoration: BoxDecoration(
          color: notifires.getWhiteToDarkGeryColor,
          borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        ),
      ),
    ),
  );
}

Widget categoriesShimmer() {
  return ListView.builder(
    padding: const EdgeInsets.all(15),
    itemCount: 8, // Kitne items dikhane hain shimmer mein
    itemBuilder: (context, index) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          height: 75,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: shimmerContainer(), // Yeh aapka existing shimmer widget hai
        ),
      );
    },
  );
}

Widget horizontalShimmerContainer() {
  return Shimmer.fromColors(
    baseColor: notifires.getBaseColor,
    highlightColor: notifires.getHighlightColor,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 160,
          decoration: BoxDecoration(
            color: notifires.getWhiteToDarkGeryColor,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(
          height: 8,
        ),
        Container(
          height: 18,
          width: 90,
          decoration: BoxDecoration(
            color: notifires.getWhiteToDarkGeryColor,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(
          height: 5,
        ),
        Container(
          height: 12,
          // width: 140,
          decoration: BoxDecoration(
            color: notifires.getWhiteToDarkGeryColor,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(
          height: 5,
        ),
        Container(
          height: 12,
          // width: 140,
          decoration: BoxDecoration(
            color: notifires.getWhiteToDarkGeryColor,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    ),
  );
}

Widget horiZontalShimmerWidget() {
  return SizedBox(
    height: 250,
    child: ListView.builder(
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(
              left: Dimensions.paddingSizeLarge, top: 5, bottom: 5),
          child: SizedBox(
              height: 250, width: 190, child: horizontalShimmerContainer()),
        );
      },
      itemCount: 4,
      scrollDirection: Axis.horizontal,
    ),
  );
}

Widget horiZontalShimmerWidgetVehicle() {
  return SizedBox(
    height: 270,
    child: ListView.builder(
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(
              left: Dimensions.paddingSizeLarge, top: 5, bottom: 5),
          child: SizedBox(
              height: 270,
              width: 230,
              child: Shimmer.fromColors(
                baseColor: notifires.getBaseColor,
                highlightColor: notifires.getHighlightColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 170,
                      decoration: BoxDecoration(
                        color: notifires.getWhiteToDarkGeryColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(
                      height: 8,
                    ),
                    Container(
                      height: 22,
                      width: 170,
                      decoration: BoxDecoration(
                        color: notifires.getWhiteToDarkGeryColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(
                      height: 8,
                    ),
                    Container(
                      height: 15,
                      decoration: BoxDecoration(
                        color: notifires.getWhiteToDarkGeryColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Container(
                      height: 13,
                      decoration: BoxDecoration(
                        color: notifires.getWhiteToDarkGeryColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Container(
                      height: 45,
                      decoration: BoxDecoration(
                        color: notifires.getWhiteToDarkGeryColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
              )),
        );
      },
      itemCount: 4,
      scrollDirection: Axis.horizontal,
    ),
  );
}

Widget verticalShimmerWidgetVehicle() {
  return SizedBox(
    child: ListView.builder(
      shrinkWrap: true,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(
              left: Dimensions.paddingSizeLarge,
              top: 10,
              bottom: 5,
              right: Dimensions.paddingSizeLarge),
          child: SizedBox(
              child: Shimmer.fromColors(
            baseColor: notifires.getBaseColor,
            highlightColor: notifires.getHighlightColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 190,
                  decoration: BoxDecoration(
                    color: notifires.getWhiteToDarkGeryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(
                  height: 8,
                ),
                Container(
                  height: 22,
                  width: 170,
                  decoration: BoxDecoration(
                    color: notifires.getWhiteToDarkGeryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(
                  height: 8,
                ),
                Container(
                  height: 20,
                  decoration: BoxDecoration(
                    color: notifires.getWhiteToDarkGeryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(
                  height: 5,
                ),
                Container(
                  height: 15,
                  decoration: BoxDecoration(
                    color: notifires.getWhiteToDarkGeryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: notifires.getWhiteToDarkGeryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
          )),
        );
      },
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      scrollDirection: Axis.vertical,
    ),
  );
}

Widget rectangleLocation() {
  return SizedBox(
    height: 125,
    child: ListView.builder(
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(left: Dimensions.paddingSizeLarge),
          child: SizedBox(height: 45, width: 150, child: locationShimmer()),
        );
      },
      itemCount: 6,
      scrollDirection: Axis.horizontal,
    ),
  );
}

Widget locationScreenShimmer() {
  return Padding(
    padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
    child: GridView.builder(
        itemCount: 18,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisExtent: 125,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10),
        itemBuilder: (context, index) {
          return locationShimmer();
        }),
  );
}

Widget topCategoriesScreenShimmer() {
  return Padding(
    padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
    child: GridView.builder(
        itemCount: 18,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisExtent: 170,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10),
        itemBuilder: (context, index) {
          return locationShimmer();
        }),
  );
}

Widget circleLocation() {
  return Shimmer.fromColors(
    baseColor: notifires.getBaseColor,
    highlightColor: notifires.getHighlightColor,
    child: SizedBox(
      height: 90,
      child: ListView.builder(
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(left: Dimensions.paddingSizeLarge),
            child: Column(
              children: [
                Container(
                  height: 90,
                  width: 90,
                  decoration: BoxDecoration(
                    color: notifires.getWhiteToDarkGeryColor,
                    borderRadius: BorderRadius.circular(55),
                  ),
                ),
              ],
            ),
          );
        },
        itemCount: 6,
        scrollDirection: Axis.horizontal,
      ),
    ),
  );
}

Widget boxLocation() {
  return Shimmer.fromColors(
    baseColor: notifires.getBaseColor,
    highlightColor: notifires.getHighlightColor,
    child: SizedBox(
      height: 40,
      child: ListView.builder(
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(left: Dimensions.paddingSizeLarge),
            child: Column(
              children: [
                Container(
                  height: 40,
                  width: 110,
                  decoration: BoxDecoration(
                    color: notifires.getWhiteToDarkGeryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
          );
        },
        itemCount: 6,
        scrollDirection: Axis.horizontal,
      ),
    ),
  );
}

Widget topCategoryBoatShimmer() {
  return Shimmer.fromColors(
    baseColor: notifires.getBaseColor,
    highlightColor: notifires.getHighlightColor,
    child: SizedBox(
      height: 80,
      child: ListView.builder(
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Column(
              children: [
                Container(
                  height: 75,
                  width: 75,
                  decoration: BoxDecoration(
                    color: notifires.getWhiteToDarkGeryColor,
                    borderRadius: BorderRadius.circular(55),
                  ),
                ),
              ],
            ),
          );
        },
        itemCount: 6,
        scrollDirection: Axis.horizontal,
      ),
    ),
  );
}

Widget chatMassageShimmer() {
  return SizedBox(
    width: double.maxFinite,
    height: double.maxFinite,
    child: Column(
      children: [
        ListTile(
          title: SizedBox(
            height: 20,
            width: 200,
            child: shimmerContainer(),
          ),
          subtitle: SizedBox(
            height: 15,
            width: 300,
            child: shimmerContainer(),
          ),
          leading: SizedBox(
            height: 50,
            width: 50,
            child: shimmerContainer(),
          ),
        ),
        Divider(
          color: notifires.getGrey5whiteColor,
        ),
        const SizedBox(
          height: 20,
        ),
        Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(
                height: 50,
                width: 50,
                child: shimmerContainer(),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 15, bottom: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                height: 30,
                width: 270,
                decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                )),
                child: shimmerContainer(),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 15, bottom: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                height: 30,
                width: 220,
                decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                )),
                child: shimmerContainer(),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 15, bottom: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                height: 30,
                width: 230,
                decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                )),
                child: shimmerContainer(),
              ),
            ],
          ),
        ),
        const SizedBox(
          height: 20,
        ),
        Padding(
          padding: const EdgeInsets.only(left: 15, bottom: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                height: 50,
                width: 50,
                decoration:
                    BoxDecoration(borderRadius: BorderRadius.circular(25)),
                child: shimmerContainer(),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 15, bottom: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                height: 30,
                width: 320,
                decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                  topRight: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                )),
                child: shimmerContainer(),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 15, bottom: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                height: 30,
                width: 260,
                decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                  topRight: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                )),
                child: shimmerContainer(),
              ),
            ],
          ),
        ),
        const SizedBox(
          height: 20,
        ),
        Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(
                height: 50,
                width: 50,
                child: shimmerContainer(),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 15, bottom: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                height: 30,
                width: 270,
                decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                )),
                child: shimmerContainer(),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 15, bottom: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                height: 30,
                width: 220,
                decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                )),
                child: shimmerContainer(),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 15, bottom: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                height: 30,
                width: 230,
                decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                )),
                child: shimmerContainer(),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 15, bottom: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                height: 30,
                width: 370,
                decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                )),
                child: shimmerContainer(),
              ),
            ],
          ),
        ),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.all(15),
          child: SizedBox(
            height: 60,
            width: double.maxFinite,
            child: shimmerContainer(),
          ),
        ),
      ],
    ),
  );
}

Widget topCategoryBookableShimmer() {
  return Shimmer.fromColors(
    baseColor: notifires.getBaseColor,
    highlightColor: notifires.getHighlightColor,
    child: SizedBox(
      height: 50,
      child: ListView.builder(
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Column(
              children: [
                Container(
                  height: 50,
                  width: 120,
                  decoration: BoxDecoration(
                    color: notifires.getWhiteToDarkGeryColor,
                    borderRadius: BorderRadius.circular(55),
                  ),
                ),
              ],
            ),
          );
        },
        itemCount: 6,
        scrollDirection: Axis.horizontal,
      ),
    ),
  );
}

Widget verticalShimmerWidgetParking() {
  return Shimmer.fromColors(
    baseColor: notifires.getBaseColor,
    highlightColor: notifires.getHighlightColor,
    child: SizedBox(
      child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 1,
            crossAxisSpacing: 5,
            mainAxisExtent: 125,
            mainAxisSpacing: 3,
          ),
          shrinkWrap: true,
          itemCount: 8,
          physics: const NeverScrollableScrollPhysics(),
          scrollDirection: Axis.vertical,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(left: 15, right: 15, top: 5),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.only(top: 5),
                    leading: Container(
                      height: 60,
                      width: 60,
                      decoration: BoxDecoration(
                          color: notifires.getdarkwhiteColor,
                          borderRadius: BorderRadius.circular(30)),
                    ),
                    title: Container(
                      height: 17,
                      width: 140,
                      decoration: BoxDecoration(
                          color: notifires.getdarkwhiteColor,
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    subtitle: Container(
                      height: 13,
                      width: 130,
                      decoration: BoxDecoration(
                          color: notifires.getdarkwhiteColor,
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 18,
                          // width: 90,
                          decoration: BoxDecoration(
                            color: notifires.getWhiteToDarkGeryColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(
                        width: 15,
                      ),
                      Expanded(
                        child: Container(
                          height: 18,
                          // width: 90,
                          decoration: BoxDecoration(
                            color: notifires.getWhiteToDarkGeryColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(
                        width: 15,
                      ),
                      Expanded(
                        child: Container(
                          height: 18,
                          // width: 90,
                          decoration: BoxDecoration(
                            color: notifires.getWhiteToDarkGeryColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      )
                    ],
                  )
                ],
              ),
            );
          }),
    ),
  );
}

Widget horizontalShimmerWidgetParking() {
  return SizedBox(
    height: 50,
    child: ListView.builder(
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(
              left: Dimensions.paddingSizeLarge, top: 5, bottom: 5, right: 5),
          child: SizedBox(
              height: 50,
              width: index == 0 ? 60 : 120,
              child: shimmerContainer()),
        );
      },
      itemCount: 6,
      scrollDirection: Axis.horizontal,
    ),
  );
}

Widget verticalShimmerWidgetBookable() {
  return SizedBox(
    child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 0,
          mainAxisSpacing: 10,
          mainAxisExtent: 250,
        ),
        shrinkWrap: true,
        itemCount: 8,
        physics: const NeverScrollableScrollPhysics(),
        scrollDirection: Axis.vertical,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.all(0),
            child: Padding(
              padding: const EdgeInsets.only(
                  left: Dimensions.paddingSizeLarge,
                  top: 5,
                  bottom: 5,
                  right: Dimensions.paddingSizeLarge),
              child: SizedBox(
                  child: Shimmer.fromColors(
                baseColor: notifires.getBaseColor,
                highlightColor: notifires.getHighlightColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 160,
                      decoration: BoxDecoration(
                        color: notifires.getWhiteToDarkGeryColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(
                      height: 8,
                    ),
                    Container(
                      height: 18,
                      width: 90,
                      decoration: BoxDecoration(
                        color: notifires.getWhiteToDarkGeryColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: notifires.getWhiteToDarkGeryColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: notifires.getWhiteToDarkGeryColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              )),
            ),
          );
        }),
  );
}

//for Details............

Widget publicProfileScreenShimmer() {
  return Shimmer.fromColors(
    baseColor: notifires.getBaseColor,
    highlightColor: notifires.getHighlightColor,
    child: ListView(
      children: [
        Stack(
          children: [
            Container(
              alignment: Alignment.topCenter,
              height: 140,
            ),
            Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Center(
                  child: Shimmer.fromColors(
                    baseColor: notifires.getBaseColor,
                    highlightColor: notifires.getHighlightColor,
                    child: Container(
                      height: 130,
                      width: 130,
                      decoration: BoxDecoration(
                          color: notifires.getdarkwhiteColor,
                          borderRadius: BorderRadius.circular(65)),
                    ),
                  ),
                ))
          ],
        ),
        const SizedBox(
          height: 20,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(
              width: 15,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Shimmer.fromColors(
                  baseColor: notifires.getBaseColor,
                  highlightColor: notifires.getHighlightColor,
                  child: Container(
                    height: 15,
                    width: 130,
                    decoration: BoxDecoration(
                        color: notifires.getdarkwhiteColor,
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Shimmer.fromColors(
                  baseColor: notifires.getBaseColor,
                  highlightColor: notifires.getHighlightColor,
                  child: Container(
                    height: 13,
                    width: 120,
                    decoration: BoxDecoration(
                        color: notifires.getdarkwhiteColor,
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            )
          ],
        ),
        const SizedBox(
          height: 50,
        ),
        Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              Shimmer.fromColors(
                baseColor: notifires.getBaseColor,
                highlightColor: notifires.getHighlightColor,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          height: 45,
                          decoration: BoxDecoration(
                              color: notifires.getdarkwhiteColor,
                              borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      Expanded(
                        child: Container(
                          height: 45,
                          decoration: BoxDecoration(
                              color: notifires.getdarkwhiteColor,
                              borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      Expanded(
                        child: Container(
                          height: 45,
                          decoration: BoxDecoration(
                              color: notifires.getdarkwhiteColor,
                              borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      // SizedBox(width: 10,)
                    ],
                  ),
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                      color: notifires.getdarkwhiteColor,
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                      color: notifires.getdarkwhiteColor,
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                      color: notifires.getdarkwhiteColor,
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                      color: notifires.getdarkwhiteColor,
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                      color: notifires.getdarkwhiteColor,
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                      color: notifires.getdarkwhiteColor,
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(
                height: 15,
              ),
              Container(
                height: 45,
                decoration: BoxDecoration(
                    color: notifires.getdarkwhiteColor,
                    borderRadius: BorderRadius.circular(8)),
              ),
              const SizedBox(
                height: 10,
              ),
              Container(
                height: 45,
                decoration: BoxDecoration(
                    color: notifires.getdarkwhiteColor,
                    borderRadius: BorderRadius.circular(8)),
              ),
              const SizedBox(
                height: 10,
              ),
              Container(
                height: 45,
                decoration: BoxDecoration(
                    color: notifires.getdarkwhiteColor,
                    borderRadius: BorderRadius.circular(8)),
              ),
              const SizedBox(
                height: 15,
              ),
              Row(
                children: [
                  Container(
                    height: 20,
                    width: 170,
                    decoration: BoxDecoration(
                        color: notifires.getdarkwhiteColor,
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Container(
                  height: 110,
                  decoration: BoxDecoration(
                      color: notifires.getdarkwhiteColor,
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        )
      ],
    ),
  );
}

Widget myBookingScreenShimmer() {
  return ListView.builder(
    itemBuilder: (context, index) {
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: SizedBox(
          height: 380,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                    width: double.maxFinite,
                    height: 160,
                    child: shimmerContainer()),
                const SizedBox(
                  height: 10,
                ),
                SizedBox(width: 270, height: 20, child: shimmerContainer()),
                const SizedBox(
                  height: 10,
                ),
                SizedBox(width: 250, height: 20, child: shimmerContainer()),
                const SizedBox(
                  height: 10,
                ),
                SizedBox(width: 250, height: 20, child: shimmerContainer()),
                const SizedBox(
                  height: 10,
                ),
                SizedBox(width: 240, height: 20, child: shimmerContainer()),
                const SizedBox(
                  height: 10,
                ),
                Row(
                  children: [
                    SizedBox(width: 235, height: 20, child: shimmerContainer()),
                    const Spacer(),
                    SizedBox(width: 70, height: 20, child: shimmerContainer()),
                  ],
                ),
                const SizedBox(
                  height: 10,
                ),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(height: 40, child: shimmerContainer()),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    const Spacer(),
                    Expanded(
                      child: SizedBox(height: 40, child: shimmerContainer()),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Expanded(
                      child: SizedBox(height: 40, child: shimmerContainer()),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      );
    },
    scrollDirection: Axis.vertical,
    itemCount: 4,
  );
}

Widget chatInboxScreenShimmer() {
  return ListView.builder(
    itemBuilder: (context, index) {
      return ListTile(
        title: SizedBox(height: 13, child: shimmerContainer()),
        subtitle: SizedBox(height: 13, width: 170, child: shimmerContainer()),
        leading: SizedBox(height: 60, width: 60, child: shimmerContainer()),
      );
    },
    itemCount: 10,
    scrollDirection: Axis.vertical,
  );
}

Widget calenderScreenShimmer() {
  return Padding(
    padding: const EdgeInsets.all(10),
    child: ListView(
      children: [
        const SizedBox(
          height: 30,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
                flex: 1,
                child: SizedBox(
                  height: 100,
                  child: shimmerContainer(),
                )),
            const SizedBox(
              width: 20,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 20,
                  ),
                  SizedBox(
                    height: 20,
                    child: shimmerContainer(),
                  ),
                  const SizedBox(
                    height: 14,
                  ),
                  SizedBox(
                    height: 14,
                    width: 150,
                    child: shimmerContainer(),
                  ),
                ],
              ),
            )
          ],
        ),
        const SizedBox(
          height: 30,
        ),
        SizedBox(
          height: 20,
          child: shimmerContainer(),
        ),
        const SizedBox(
          height: 8,
        ),
        Row(
          children: [
            SizedBox(
              height: 20,
              width: 200,
              child: shimmerContainer(),
            ),
          ],
        ),
        const SizedBox(
          height: 15,
        ),
        SizedBox(
          height: 24,
          child: shimmerContainer(),
        ),
        const SizedBox(
          height: 20,
        ),
        Row(
          children: [
            SizedBox(
              height: 17,
              width: 120,
              child: shimmerContainer(),
            ),
          ],
        ),
        const SizedBox(
          height: 10,
        ),
        SizedBox(
          height: 300,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisExtent: 50,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10),
            itemBuilder: (context, index) {
              return index == 0 ? const SizedBox() : shimmerContainer();
            },
            itemCount: 31,
            physics: const NeverScrollableScrollPhysics(),
          ),
        ),
        const SizedBox(
          height: 40,
        ),
        Row(
          children: [
            SizedBox(
              height: 17,
              width: 120,
              child: shimmerContainer(),
            ),
          ],
        ),
        const SizedBox(
          height: 10,
        ),
        SizedBox(
          height: 300,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisExtent: 50,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10),
            itemBuilder: (context, index) {
              return index == 0 ? const SizedBox() : shimmerContainer();
            },
            itemCount: 31,
            physics: const NeverScrollableScrollPhysics(),
          ),
        )
      ],
    ),
  );
}

Widget verticalForHome() {
  return SizedBox(
    child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 0,
          mainAxisSpacing: 10,
          mainAxisExtent: 250,
        ),
        shrinkWrap: true,
        itemCount: 4,
        physics: const NeverScrollableScrollPhysics(),
        scrollDirection: Axis.vertical,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.all(0),
            child: Padding(
              padding: const EdgeInsets.only(
                  left: Dimensions.paddingSizeLarge,
                  top: 5,
                  bottom: 5,
                  right: Dimensions.paddingSizeLarge),
              child: SizedBox(
                  child: Shimmer.fromColors(
                baseColor: notifires.getBaseColor,
                highlightColor: notifires.getHighlightColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 160,
                      decoration: BoxDecoration(
                        color: notifires.getWhiteToDarkGeryColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(
                      height: 8,
                    ),
                    Container(
                      height: 18,
                      width: 90,
                      decoration: BoxDecoration(
                        color: notifires.getWhiteToDarkGeryColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: notifires.getWhiteToDarkGeryColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: notifires.getWhiteToDarkGeryColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              )),
            ),
          );
        }),
  );
}

Widget buildShimmerLoader() {
  return ListView.builder(
    padding: const EdgeInsets.all(16),
    itemCount: 13,
    itemBuilder: (_, __) {
      return Shimmer.fromColors(
        baseColor: notifires.getBaseColor,
        highlightColor: notifires.getHighlightColor,
        child: Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Container(
              width: 30,
              height: 30,
              color: notifires.getWhiteToDarkGeryColor,
            ),
            title: Container(
              width: 80,
              height: 14,
              color: notifires.getWhiteToDarkGeryColor,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 100,
                  height: 12,
                  margin: const EdgeInsets.only(top: 4),
                  color: notifires.getWhiteToDarkGeryColor,
                ),
                Container(
                  width: 60,
                  height: 12,
                  margin: const EdgeInsets.only(top: 4),
                  color: notifires.getWhiteToDarkGeryColor,
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class AmenitiesShimmer extends StatelessWidget {
  const AmenitiesShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: List.generate(
          8,
          (index) => Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Shimmer.fromColors(
              baseColor: Colors.grey.shade300,
              highlightColor: Colors.grey.shade100,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
