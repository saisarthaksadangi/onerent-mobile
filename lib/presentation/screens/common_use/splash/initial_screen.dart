import 'dart:async';
import 'package:unibooker_classify/presentation/screens/common_use/on_boarding/on_boarding_screen.dart';
import 'package:unibooker_classify/presentation/screens/common_use/splash/splash_screen.dart';
import 'package:unibooker_classify/presentation/screens/seller/bottom_bar_host.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';

import '../../../../core/utils/theme/project_colors.dart';
import '../../../cubits/user/home/bottom_bar_cubit.dart';
import '../../user/bottom_bar/home_main.dart';

class InitialScreen extends StatefulWidget {
  const InitialScreen({super.key});

  @override
  State<InitialScreen> createState() => _InitialScreenState();
}

class _InitialScreenState extends State<InitialScreen> {
  @override
  void initState() {
    super.initState();
    setScreen(context);
  }

  Future<void> setScreen(BuildContext context) async {
    var box = Hive.box('appBox');

    final duration = Duration(
      seconds: box.get('Firstuser', defaultValue: null) == null ? 4 : 0,
    );

    Timer(duration, () {
      if (box.get('Firstuser', defaultValue: false) != true) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const OnboardingScreen(),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => context.read<IsHostModeCubit>().state == true
                ? HomeMainScreen(initialIndex: 0)
                : HomeMain(initialIndex: 0),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return Scaffold(
        backgroundColor: notifires.getbgcolor, body: const SplashScreen());
  }
}
