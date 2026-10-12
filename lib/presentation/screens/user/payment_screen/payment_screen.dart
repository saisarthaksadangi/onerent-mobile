import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import '../../../../core/services/config.dart';
import '../../../../core/services/http_service.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../widgets/user/project_bar.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../bookings/booking_success_page.dart';

class PaymentScreen extends StatefulWidget {
  final String? url;
  final String? bookingId;
  final dynamic price;
  final bool? fromBooking;

  const PaymentScreen(
      {super.key, this.url, this.bookingId, this.price, this.fromBooking});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  void backToSummery() {
    getData();
    goBack();
  }

  alert(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: notifires.getbgcolor, //
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                SizedBox(height: 100, width: 100, child: commonlyUserLogo()),
                const SizedBox(
                  height: 5,
                ),
                Text(
                  "Are you sure you want to go to back??".translate(context),
                  textAlign: TextAlign.center,
                  style: smallHeadigAirBd.copyWith(
                      color: notifires.getwhiteblackColor, fontSize: 16),
                )
              ],
            ),
          ),
          actions: <Widget>[
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                        child: InkWell(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Container(
                                margin:
                                    const EdgeInsets.only(left: 8, right: 8),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        color: notifires.getwhiteblackColor),
                                    borderRadius: BorderRadius.circular(10)),
                                child: Center(
                                    child: Text(
                                  "Cancel".translate(context),
                                  style: regular2(context),
                                ))))),
                    Expanded(
                        child: InkWell(
                            onTap: () {
                              backToSummery();
                            },
                            child: Container(
                                margin:
                                    const EdgeInsets.only(left: 8, right: 8),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        color: notifires.getwhiteblackColor),
                                    color: themeColor,
                                    borderRadius: BorderRadius.circular(10)),
                                child: Center(
                                    child: Text(
                                  "Yes".translate(context),
                                  style: regular2(context)
                                      .copyWith(color: whiteColor),
                                ))))),
                  ],
                ),
                const SizedBox(
                  height: 8,
                )
              ],
            )
          ],
        );
      },
    );
  }

  Future<void> showCustomBackAlert(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: notifires.getbgcolor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ✅ Top logo with soft background
                Container(
                  height: 80,
                  width: 80,
                  decoration: BoxDecoration(
                    color: themeColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: commonlyUserLogo(),
                  ),
                ),
                const SizedBox(height: 16),

                // ✅ Title
                Text(
                  "Go Back?",
                  textAlign: TextAlign.center,
                  style: heading1(context).copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: notifires.getwhiteblackColor,
                  ),
                ),
                const SizedBox(height: 10),

                // ✅ Description
                Text(
                  "Are you sure you want to go back?".translate(context),
                  textAlign: TextAlign.center,
                  style: regular2(context).copyWith(
                    color: Colors.grey,
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),

                // ✅ Buttons Row
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: notifires.getwhiteblackColor,
                                width: 1.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              "Cancel".translate(context),
                              style: regular2(context).copyWith(
                                color: notifires.getwhiteblackColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          backToSummery();
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: themeColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              "Yes".translate(context),
                              style: regular2(context).copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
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
    );
  }

  late InAppWebViewController webViewController;
  bool _isLoading = true;
  Timer? _timer;
  int _secondsRemaining = 600;
  bool _isTimerActive = true;

  @override
  void initState() {
    super.initState();
    _startTimer();
    KeyboardVisibilityController().onChange.listen((bool visible) {
      if (!visible) {
        webViewController.evaluateJavascript(source: """
          const inputs = document.querySelectorAll('input, textarea');
          const formData = {};
          inputs.forEach(input => {
            if (input.name) formData[input.name] = input.value;
          });
          window.formData = formData;
        """);
      } else {
        webViewController.evaluateJavascript(source: """
          if (window.formData) {
            const inputs = document.querySelectorAll('input, textarea');
            inputs.forEach(input => {
              if (input.name && window.formData[input.name]) {
                input.value = window.formData[input.name];
              }
            });
          }
        """);
      }
    });
  }

  getData() async {
    try {
      var response = await httpPost(Config.bookingpaymentsuccess, {
        "booking_id": widget.bookingId,
      });

      if (response != null && mounted) {
        setState(() {});
      }
    } catch (e) {
      // Non-fatal: payment status polling will retry on the next timer tick.
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isTimerActive) {
        timer.cancel();
        return;
      }
      setState(() {
        _secondsRemaining--;
        if (_secondsRemaining <= 0) {
          timer.cancel();
          getData();
          _showTimeoutBottomSheet();
        }
      });
    });
  }

  void _stopTimer() {
    setState(() {
      _isTimerActive = false;
      _timer?.cancel();
    });
  }

  void _showTimeoutBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: notifires.getbgcolor,
      builder: (BuildContext context) {
        Future.delayed(const Duration(seconds: 3), () {
          backToSummery();
        });

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.timer_off,
                size: 48,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 16),
              Text('Payment Time Expired', style: regular3(context)),
              const SizedBox(height: 12),
              Text(
                'The payment session has timed out. Redirecting to booking summery...',
                style: regular3(context),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              LinearProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).primaryColor),
                backgroundColor: Colors.grey[200],
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$secs';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      // ignore: deprecated_member_use
      onPopInvoked: (v) {},
      child: Scaffold(
        backgroundColor: notifires.getbgcolor,
        resizeToAvoidBottomInset: true,
        appBar: CustomAppBars(
          backgroundColor: notifires.getbgcolor,
          actions: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Icon(
                    Icons.timer,
                    color: notifires.getwhiteblackColor,
                  ),
                  Text(
                    _formatTime(_secondsRemaining),
                    style: TextStyle(
                      color: notifires.getwhiteblackColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
          title: "Payment ${widget.fromBooking == true ? widget.price : ""}",
          onBackButtonPressed: () {
            showCustomBackAlert(context);
          },
          titleColor: notifires.getwhiteblackColor,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            child: SizedBox(
              height: MediaQuery.of(context).size.height,
              child: Stack(
                children: [
                  InAppWebView(
                    initialUrlRequest: widget.url != null
                        ? URLRequest(url: WebUri(widget.url!))
                        : null,
                    initialSettings: InAppWebViewSettings(
                      transparentBackground: true,
                      javaScriptEnabled: true,
                      useShouldOverrideUrlLoading: true,
                      allowsInlineMediaPlayback: true,
                      mediaPlaybackRequiresUserGesture: false,
                      useHybridComposition: false,
                    ),
                    onWebViewCreated: (controller) {
                      webViewController = controller;
                      controller.evaluateJavascript(source: """
                        document.addEventListener('focusout', function(e) {
                          if (e.target.tagName === 'INPUT' || e.target.tagName === 'TEXTAREA') {
                            setTimeout(function() {
                              e.target.focus();
                            }, 0);
                          }
                        });
                      """);
                    },
                    onLoadStart: (controller, url) {
                      setState(() {
                        _isLoading = true;
                      });
                    },
                    onLoadStop: (controller, url) {
                      setState(() {
                        _isLoading = false;
                      });
                      _handleNavigation(url?.toString() ?? "");

                      controller.evaluateJavascript(source: """
                        document.querySelectorAll('input, textarea').forEach(input => {
                          input.addEventListener('blur', function(e) {
                            e.preventDefault();
                            e.stopPropagation();
                          });
                        });
                      """);
                    },
                    shouldOverrideUrlLoading:
                        (controller, navigationAction) async {
                      final url =
                          navigationAction.request.url?.toString() ?? "";
                      _handleNavigation(url);
                      return NavigationActionPolicy.ALLOW;
                    },
                    onReceivedError: (controller, request, error) {},
                  ),
                  if (_isLoading)
                    const Center(
                      child: CircularProgressIndicator(),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleNavigation(String url) {
    if (url.contains("wallet_recharge_success") ||
        url.contains("wallet_recharge_fail")) {
      _stopTimer();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (url.contains("wallet_recharge_success")) {
          Navigator.pop(context, true);
          if (Navigator.canPop(context)) {
            // Navigator.pop(context,true);
          }
        } else {
          showErrorToastMessage("Your recharge failed");
          Navigator.pop(context, false);
        }
      });
    } else if (url.contains("payment_fail")) {
      _stopTimer();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showErrorToastMessage("Your booking failed");
        goBack();
      });
    } else if (url.contains("payment_success")) {
      _stopTimer();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context)
            .pushReplacement(
              MaterialPageRoute(
                builder: (context) => BookingSuccessPage(
                  bookingId: widget.bookingId!,
                  // initialStatus: "Paid",
                ),
              ),
            )
            .then((_) {});
      });
    } else if (url.contains("/invalid-order")) {
      _stopTimer();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        goBack();
      });
    }
  }
}
