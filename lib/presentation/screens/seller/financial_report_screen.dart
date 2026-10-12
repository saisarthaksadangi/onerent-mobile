import 'package:flutter/material.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/screens/seller/wallet_screen.dart';
import '../../../core/utils/theme/project_colors.dart';
import '../../widgets/user/project_bar.dart';
import 'earning_screen.dart';

class FinanceMainScreen extends StatefulWidget {
  final bool isFormHome;
  const FinanceMainScreen({super.key, required this.isFormHome});

  @override
  State<FinanceMainScreen> createState() => _FinanceMainScreenState();
}

class _FinanceMainScreenState extends State<FinanceMainScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: CustomAppBars(
        title: 'Financial Report'.translate(context),
        centerTitle: true,
        backgroundColor: notifires.getbgcolor,
        titleColor: whiteColor,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                buildTabItem(0, "Wallet".translate(context)),
                const SizedBox(width: 10),
                buildTabItem(1, "Earning".translate(context))
              ],
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: selectedIndex == 0
                ? const Center(child: HostWalletScreen())
                : const Center(child: HostEarning()),
          ),
        ],
      ),
    );
  }

  Widget buildTabItem(int index, String title) {
    bool isSelected = selectedIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? getColorBasedOnActiveModuleId()
              : notifires.getboxcolor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isSelected ? themeColor : Colors.transparent, width: 1.5),
          boxShadow: isSelected == false
              ? [BoxShadow(color: grey5, blurRadius: 5)]
              : [],
        ),
        child: Text(
          title,
          style: plusJakartaMedium(context).copyWith(
              color: isSelected ? whiteColor : notifires.getGrey2whiteColor,
              fontWeight: FontWeight.w700,
              fontSize: 13),
        ),
      ),
    );
  }
}
