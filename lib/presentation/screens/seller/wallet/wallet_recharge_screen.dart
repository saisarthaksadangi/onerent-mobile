import 'package:flutter/material.dart';
import 'package:unibooker_classify/core/utils/translate.dart';

import '../../../../app/routes.dart';
import '../../../../core/extensions/workspace.dart';
import '../../../../core/services/config.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../widgets/user/project_bar.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../user/payment_screen/payment_screen.dart';

class WalletRechargeScreen extends StatefulWidget {
  const WalletRechargeScreen({super.key});

  @override
  State<WalletRechargeScreen> createState() => _WalletRechargeScreenState();
}

class _WalletRechargeScreenState extends State<WalletRechargeScreen> {
  final List<Map<String, String>> priceOptions = [
    {"price": "100"},
    {"price": "200"},
    {"price": "500"},
    {"price": "1000"},
    {"price": "1500"},
    {"price": "2000"},
  ];

  int selectedIndex = -1;
  final TextEditingController priceController = TextEditingController();

  @override
  void dispose() {
    priceController.dispose();
    super.dispose();
  }

  void navigateToUrl({
    required String endpoint,
    required Map<String, String> queryParams,
    required Widget Function(String url) pageBuilder,
  }) {
    String baseUrl = Config.baseUrl.replaceAll("/api/v1/", "");
    String queryString = queryParams.entries
        .map((e) =>
            "${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}")
        .join("&");

    String finalUrl = "$baseUrl$endpoint?$queryString";

    if (queryParams.values.any((value) => value.isEmpty)) {
      showErrorToastMessage("Please provide all required parameters.");
    } else {
      goTo(pageBuilder(finalUrl));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: CustomAppBars(
        title: "Add Money".translate(context),
        titleColor: notifires.getwhiteblackColor,
        backgroundColor: notifires.getbgcolor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 80,
                  width: 80,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        getColorBasedOnActiveModuleId().withValues(alpha: 0.2),
                        getColorBasedOnActiveModuleId()
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: getColorBasedOnActiveModuleId()
                            .withValues(alpha: 0.3),
                        blurRadius: 12,
                        spreadRadius: 2,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(Icons.account_balance_wallet_rounded,
                        color: Colors.black, size: 35),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 💵 Compact Amount Input
              Text(
                "Enter Amount".translate(context),
                style: plusJakartaMedium(context),
              ),
              const SizedBox(height: 8),
              // Option 2 - More Modern Design
              Container(
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      notifires.getbgcolor,
                      notifires.getbgcolor.withValues(alpha: 0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        getColorBasedOnActiveModuleId().withValues(alpha: 0.7),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    // Currency Badge
                    Container(
                      margin: const EdgeInsets.only(left: 16, right: 16),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: getColorBasedOnActiveModuleId(),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        currency ?? "",
                        style: plusJakartaBold(context).copyWith(
                            color: whiteColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 14),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Text Field
                    Expanded(
                      child: TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        cursorColor: getColorBasedOnActiveModuleId(),
                        onChanged: (v) => setState(() => selectedIndex = -1),
                        style: plusJakartaMedium(context),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: "Enter amount...".translate(context),
                          hintStyle: plusJakartaRegular(context),
                        ),
                      ),
                    ),

                    // Clear Button (Optional)
                    if (priceController.text.isNotEmpty)
                      IconButton(
                        icon: Icon(Icons.clear,
                            color: notifires.getGrey3whiteColor, size: 18),
                        onPressed: () {
                          setState(() {
                            priceController.clear();
                            selectedIndex = -1;
                          });
                        },
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Text(
                "Quick Select".translate(context),
                style: plusJakartaMedium(context),
              ),
              const SizedBox(height: 12),

              GridView.builder(
                itemCount: priceOptions.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  mainAxisExtent: 44,
                ),
                itemBuilder: (context, index) {
                  final isSelected = selectedIndex == index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? getColorBasedOnActiveModuleId()
                          : notifires.getBoxColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? getColorBasedOnActiveModuleId()
                            : notifires.getwhiteblackColor
                                .withValues(alpha: 0.1),
                        width: isSelected ? 1.5 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: getColorBasedOnActiveModuleId()
                                    .withValues(alpha: 0.3),
                                blurRadius: 6,
                                spreadRadius: 1,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          setState(() {
                            selectedIndex = index;
                            priceController.text =
                                priceOptions[index]["price"]!;
                          });
                        },
                        child: Center(
                          child: Text(
                            "$currency ${priceOptions[index]["price"]}",
                            style: plusJakartaMedium(context).copyWith(
                                color: isSelected
                                    ? whiteColor
                                    : notifires.getGrey1whiteColor,
                                fontSize: 13,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: CustomsButtons(
                  text: "Proceed to Pay",
                  backgroundColor: getColorBasedOnActiveModuleId(),
                  onPressed: () {
                    if (priceController.text.isEmpty) {
                      showErrorToastMessage(
                          "Please enter an amount".translate(context));
                      return;
                    }
                    navigateToUrl(
                      endpoint: "/wallet_recharge",
                      queryParams: {
                        "token": token,
                        "amount": priceController.text,
                        "currency": currency ?? "",
                      },
                      pageBuilder: (url) => PaymentScreen(
                        url: url,
                        fromBooking: false,
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // ℹ️ Compact Info Note
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.security,
                      size: 12,
                      color: getColorBasedOnActiveModuleId(),
                    ),
                    const SizedBox(
                      width: 5,
                    ),
                    Text(
                      "Secure payment powered by Unibooker".translate(context),
                      style: plusJakartaRegular(context).copyWith(
                          fontSize: 11, color: notifires.getGrey2whiteColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
