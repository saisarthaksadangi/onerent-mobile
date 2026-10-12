import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:lottie/lottie.dart';
import 'package:unibooker_classify/presentation/cubits/user/booking/booking_payment_success_cubit.dart';

import '../../../../app/routes.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
 import '../../../cubits/user/home/bottom_bar_cubit.dart';
import '../bottom_bar/home_main.dart';

class BookingSuccessPage extends StatefulWidget {
  final String? bookingId;

  const BookingSuccessPage({super.key, this.bookingId});

  @override
  State<BookingSuccessPage> createState() => _BookingSuccessPageState();
}

class _BookingSuccessPageState extends State<BookingSuccessPage> {
  String status = "";
  int time = 3;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    context
        .read<BookingPaymentSuccessCubit>()
        .bookingPaymentSuccess(bookingId: widget.bookingId);
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timer.tick == 3) {
        timer.cancel();
        context.read<BottomBarCubit>().changeTabIndex(2);

        goToWithClear(HomeMain(
          initialIndex: 2,
        ));
      }
      setState(() {
        time--;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: notifires.getbgcolor,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: notifires.getbgcolor,
          title: Text(
            "Payment Confirmation".translate(context),
            style: poppinsSemiBold(context)
                .copyWith(fontSize: 16, color: deepGraphite),
          ),
        ),
        body: BlocBuilder<BookingPaymentSuccessCubit, BookingPaymentState>(
            builder: (context, state) {
          if (state is BookingPaymentLoadingState) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } else if (state is BookingPaymentSuccessState) {
            status = state.status;
          }
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(height: 150),
                Lottie.asset(
                  status == "Paid"
                      ? 'assets/lottie/success.json'
                      : 'assets/lottie/failed.json',
                  fit: BoxFit.fill,
                  repeat: false,
                ),
                InkWell(
                  onTap: () {},
                  child: Text(
                    status == "Paid"
                        ? "Booking Successful".translate(context)
                        : "Booking Failed".translate(context),
                    style: poppinsSemiBold(context).copyWith(
                        fontSize: 17, color: notifires.getGrey1whiteColor),
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "${"You will be redirected automatically in".translate(context)} $time",
                  style: poppinsSemiBold(context).copyWith(
                      fontSize: 12, color: notifires.getGrey2whiteColor),
                )
              ],
            ),
          );
        }),
      ),
    );
  }
}
