import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../auth/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final List<Map<String, String>> content = [
    {
      "image": "assets/images/onboarding1.png",
    },
    {
      "image": "assets/images/onboarding2.png",
    },
     
  ];

  late final PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToLogin() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
              LoginScreen(fromInside: false,),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          var tween = Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
              .chain(CurveTween(curve: Curves.ease));
          return SlideTransition(
              position: animation.drive(tween), child: child);
        },
      ),
    );
  }

  void _nextPage() {
    if (_currentIndex < content.length - 1) {
      _pageController.nextPage(
          duration: const Duration(milliseconds: 400),
          curve: Curves.fastLinearToSlowEaseIn);
    } else {
      _goToLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: whiteColor,
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: content.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) {
                final item = content[index];
                return Center(
                  child: _OnboardingPage(
                    image: item["image"]??"",
                   
                  ),
                );
              },
            ),
          ),
          SmoothPageIndicator(
            controller: _pageController,
            count: content.length,
            effect: ExpandingDotsEffect(
              activeDotColor: themeColor,
              dotColor: Colors.grey.shade300,
              dotHeight: 8,
              dotWidth: 8,
              expansionFactor: 3.5,
              spacing: 8,
              radius: 20,
            ),
          ),
          _BottomControls(
            onSkip: _goToLogin,
            onNext: _nextPage,
          ),
        ],
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final String image;
 

  const _OnboardingPage({
    required this.image,
   
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(image),
    );
  }
}

class _BottomControls extends StatelessWidget {
  final VoidCallback onSkip;
  final VoidCallback onNext;

  const _BottomControls({
    required this.onSkip,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: onSkip,
            child: Text("Skip", style: poppinsMedium(context)),
          ),
          GestureDetector(
            onTap: onNext,
            child: Container(
              height: 64,
              width: 64,
              decoration: BoxDecoration(
                color: themeColor,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.arrow_forward, size: 28, color: whiteColor),
            ),
          ),
        ],
      ),
    );
  }
}
