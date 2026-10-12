import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../../domain/entities/get_vendor_wallet_transactions.dart';
import '../../../../domain/entities/vendor_wallet.dart';
import '../../../cubits/seller/my_account/host_wallet_cubit.dart';
import '../../../widgets/user/data_not_found.dart';

import '../../../../../core/extensions/workspace.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../../widgets/user/project_bar.dart';

class HostWallet extends StatefulWidget {
  const HostWallet({super.key});

  @override
  State<HostWallet> createState() => _HostWalletState();
}

class _HostWalletState extends State<HostWallet> {
  VendorWallet? vendorWallet;
  GetVendorWalletTransactions? getVendorWalletTransactions;
  List<WalletTransactionsDetails> list = [];
  RefreshController refreshController = RefreshController();
  num offset = 0;
  bool isLoading = true;
  @override
  void initState() {
    super.initState();
    context.read<HostWalletCubit>().getWallet();
    context.read<HostWalletCubit>().getTransaction(offset: "$offset");
  }

  String walletBalance = "0";
  String pendingWithdraw = "0";
  String totalWithdraw = "0";
  String totalEarning = "0";
  String totalRefund = "0";
  String incomingAmount = "0";

  onLoading() {
    isLoading = false;
    context.read<HostWalletCubit>().getTransaction(offset: "$offset");
    refreshController.loadComplete();
  }

  onRefresh() {
    isLoading = true;
    getVendorWalletTransactions = null;
    vendorWallet = null;
    list = [];
    context.read<HostWalletCubit>().clearState();
    setState(() {});
    offset = 0;
    context.read<HostWalletCubit>().getWallet();
    context.read<HostWalletCubit>().getTransaction(offset: "$offset");
    refreshController.refreshCompleted();
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return Scaffold(
        backgroundColor: notifires.getbgcolor,
        appBar: CustomAppBars(
          onBackButtonPressed: () {
            Navigator.of(context).pop();
          },
          title: 'Financial Report'.translate(context),
          centerTitle: true,
          backgroundColor: notifires.getbgcolor,
          iconColor: notifires.getwhiteblackColor,
          titleColor: notifires.getwhiteblackColor,
        ),
        body: BlocBuilder<HostWalletCubit, HostWalletState>(
            builder: (context, state) {
          if (state is WalletLoading) {
            if (isLoading == true) {
              return const Center(child: CircularProgressIndicator());
            }
          } else if (state is WalletDataSuccess) {
            
            vendorWallet = state.vendorWallet;
            walletBalance = state.vendorWallet?.data?.walletBalance ?? "0";
            pendingWithdraw =
                state.vendorWallet?.data?.pendingToWithdrawl ?? "0";
            totalWithdraw = state.vendorWallet?.data?.totalWithdrawled ?? "0";
            totalEarning = state.vendorWallet?.data?.totalEarning ?? "0";
            totalRefund = state.vendorWallet?.data?.refunded ?? "0";
            incomingAmount = state.vendorWallet?.data?.incomingAmount ?? "0";
          } else if (state is WalletTransactionsSuccess) {
            getVendorWalletTransactions = state.getVendorWalletTransactions;
            list.addAll(
                getVendorWalletTransactions?.data?.walletTransactionsDetails ??
                    []);
            offset = getVendorWalletTransactions?.data?.offset ?? 0;
          } else if (state is WalletFailed) {
            showErrorToastMessage(state.error);
          }

          return SmartRefresher(
            controller: refreshController,
            onRefresh: onRefresh,
            onLoading: onLoading,
            enablePullUp: offset == -1 ? false : true,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: getColorBasedOnActiveModuleId(),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Wallet Balance".translate(context),
                                style: headingH3.copyWith(color: whiteColor),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          const Icon(
                            Icons.wallet,
                            color: Colors.white,
                            size: 40,
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          Text(
                            "${currency ?? ''} $walletBalance",
                            style: headingH5.copyWith(
                                fontWeight: FontWeight.bold, color: whiteColor),
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          InkWell(
                            onTap: () {
                              // goTo(PayoutScreen(
                              //   walletBalance: walletBalance,
                              // ));
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  color: Colors.white),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Payout".translate(context),
                                    style: headingH5.copyWith(
                                        // fontWeight: FontWeight.bold,
                                        color: blackColor),

                                    // ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.cyan.shade400,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "$currency $pendingWithdraw",
                                    style:
                                        headingH5.copyWith(color: whiteColor),
                                  ),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  Text(
                                    "Pending Withdraw".translate(context),
                                    style: headingH5.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color:
                                          whiteColor, // Provide a default color if notifires.getwhiteblackcolor is null
                                    ),
                                  ),
                                ],
                              ),
                              const Icon(Icons.money_outlined)
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: yelloColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "$currency $totalWithdraw",
                                    style:
                                        headingH5.copyWith(color: whiteColor),
                                  ),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  Text(
                                    "Total Withdrawal Amount"
                                        .translate(context),
                                    style: headingH5.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color:
                                            whiteColor // Provide a default color if notifires.getwhiteblackcolor is null
                                        ),
                                  ),
                                ],
                              ),
                              const Icon(Icons.money_outlined)
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: redColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "$currency $totalEarning",
                                    style:
                                        headingH5.copyWith(color: whiteColor),
                                  ),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  Text(
                                    "Total Earnings".translate(context),
                                    style: headingH5.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color:
                                            whiteColor), // Provide a default color if notifires.getwhiteblackcolor is null
                                  ),
                                ],
                              ),
                              const Icon(Icons.money_outlined)
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 121, 68, 64),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "$currency $totalRefund",
                                    style:
                                        headingH5.copyWith(color: whiteColor),
                                  ),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  Text(
                                    "Total Refund".translate(context),
                                    style: headingH5.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color:
                                            whiteColor // Provide a default color if notifires.getwhiteblackcolor is null
                                        ),
                                  ),
                                ],
                              ),
                              const Icon(Icons.money_outlined)
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: getColorBasedOnActiveModuleId()
                            .withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "$currency $incomingAmount",
                                    style:
                                        headingH5.copyWith(color: whiteColor),
                                  ),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  Text(
                                    "Incoming Amount".translate(context),
                                    style: headingH5.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: whiteColor),
                                  ),
                                ],
                              ),
                              const Icon(Icons.money_outlined)
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 24,
                    ),
                    Row(
                      children: [
                        const SizedBox(
                          width: 8,
                        ),
                        Text(
                          "Transactions".translate(context),
                          style: headingH5.copyWith(
                            fontWeight: FontWeight.bold,
                            color: notifires.getwhiteblackColor ?? Colors.black,
                          ),
                        ),
                      ],
                    ),
                    // getVendorWalletTransactions == null
                    //     ? const Center(
                    //         child: CircularProgressIndicator(),
                    //       )
                    //     :
                    list.isEmpty
                        ? Center(
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(top: 40.0, bottom: 40),
                              child: Center(
                                  child: buildNoDataWidget(
                                context,
                                "No Transaction Available".translate(context),
                              )),
                            ),
                          )
                        : ListView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: list.length,
                            shrinkWrap: true,
                            itemBuilder: (itemBuilder, index) {
                              return Container(
                                margin: const EdgeInsets.only(top: 16),
                                decoration: BoxDecoration(
                                  color: notifires.getblackwhiteColor,
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(color: grey2),
                                ),
                                // height: 60,
                                child: ListTile(
                                  leading: Icon(
                                    Icons.wallet,
                                    size: 30,
                                    color: blackColor,
                                  ),
                                  title: Text(
                                    list.elementAt(index).description!,
                                    style: TextStyle(
                                        fontSize: 16,
                                        color: notifires.getwhiteblackColor),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(
                                        height: 4,
                                      ),
                                      Text(
                                        list.elementAt(index).type!,
                                        style: TextStyle(
                                          color: list[index].type == "debit"
                                              ? Colors.red
                                              : Colors.green,
                                          fontSize: 16,
                                          // fontFamily: FontStyles
                                          //     .AirbnbCereal_W_Lt
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 4,
                                      ),
                                      Text(
                                        list.elementAt(index).createdAt!,
                                        style: TextStyle(
                                            fontSize: 16,
                                            color: notifires.getwhiteblackColor
                                            // fontFamily: FontStyles
                                            //     .AirbnbCereal_W_Lt
                                            ),
                                      ),
                                    ],
                                  ),
                                  trailing: Text(
                                    "$currency\n${list.elementAt(index).amount!}",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontSize: 16,
                                        // fontFamily:
                                        //     FontStyles.AirbnbCereal_W_Lt,
                                        color: list.elementAt(index).type ==
                                                "credit"
                                            ? Colors.green
                                            : redColor),
                                  ),
                                ),
                              );
                            },
                          )
                  ],
                ),
              ),
            ),
          );
        }));
  }
}
