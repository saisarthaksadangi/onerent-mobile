import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:intl/intl.dart';
import 'package:unibooker_classify/core/extensions/workspace.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/translate.dart';
import '../../../../domain/entities/get_user_wallet_transactions.dart';
import '../../../../domain/entities/wallet_model.dart';
import '../../../cubits/user/wallet/wallet_cubit.dart';
import '../../../widgets/user/shimmer_widget.dart';
import '../../../widgets/user/data_not_found.dart';
import '../../../widgets/user/project_bar.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../seller/wallet/wallet_recharge_screen.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final RefreshController _refreshController = RefreshController();
  final NumberFormat currencyFormatter = NumberFormat("#,##0.00");

  bool isLoadingWallet = false;
  WalletModel? wallet;
  bool isOnload = false;
  num offset = 0;
  List<WalletTransactionsDetails> walletTransactions = [];

  @override
  void initState() {
    super.initState();
    context.read<UserWalletDataCubit>().getWallet();
    context.read<UserWalletTransactionsCubit>().getTransactions(offset: "0");
  }

  void _onRefresh() async {
    isOnload = false;
    walletTransactions.clear();
    context.read<UserWalletDataCubit>().getWallet();
    context.read<UserWalletTransactionsCubit>().getTransactions(offset: "0");
    _refreshController.refreshCompleted();
  }

  void onLoading() async {
    isOnload = true;
    context
        .read<UserWalletTransactionsCubit>()
        .getTransactions(offset: "$offset");
    _refreshController.loadComplete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: CustomAppBars(
        title: "My Wallet".translate(context),
        backgroundColor: getColorBasedOnActiveModuleId(),
        titleColor: Colors.white,
      ),
      body: BlocBuilder<UserWalletDataCubit, UserWalletDataState>(
        builder: (context, walletState) {
          if (walletState is UserWalletDataLoading) {
            isLoadingWallet = true;
          } else if (walletState is UserWalletDataSuccess) {
            isLoadingWallet = false;
            wallet = walletState.userWallet;
          }

          return Column(
            children: [
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      getColorBasedOnActiveModuleId().withValues(alpha: .85),
                      getColorBasedOnActiveModuleId().withValues(alpha: .65),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: getColorBasedOnActiveModuleId()
                          .withValues(alpha: .25),
                      blurRadius: 10,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Wallet Icon + Title
                    Row(
                      children: [
                        const Icon(Icons.account_balance_wallet_rounded,
                            color: Colors.white, size: 40),
                        const SizedBox(width: 10),
                        Text(
                          "Available Balance".translate(context),
                          style: plusJakartaMedium(context)
                              .copyWith(color: whiteColor),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Wallet Balance
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      child: isLoadingWallet
                          ? Text("$currency .........",
                              style: plusJakartaBold(context)
                                  .copyWith(color: whiteColor, fontSize: 20))
                          : Text(
                              "$currency ${wallet?.data?.walletBalance ?? 0}",
                              style: plusJakartaBold(context)
                                  .copyWith(color: whiteColor, fontSize: 20),
                            ),
                    ),

                    const SizedBox(height: 18),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: getColorBasedOnActiveModuleId(),
                              elevation: 2,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            icon: const Icon(Icons.add_circle_outline_rounded),
                            label: Text(
                              "Add Money".translate(context),
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            onPressed: () async {
                              final result =
                                  await navigatorKey.currentState!.push(
                                PageRouteBuilder(
                                  pageBuilder: (_, __, ___) =>
                                      const WalletRechargeScreen(),
                                  transitionsBuilder: (_, a, __, child) =>
                                      FadeTransition(opacity: a, child: child),
                                ),
                              );
                              if (result == true) _onRefresh();
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Transactions header
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Icon(Icons.receipt_long_outlined,
                        color: notifires.getGrey1whiteColor),
                    const SizedBox(width: 8),
                    Text(
                      "Transaction History".translate(context),
                      style: plusJakartaMedium(context),
                    ),
                  ],
                ),
              ),

              // Transactions list
              Expanded(
                child: BlocBuilder<UserWalletTransactionsCubit,
                    UserWalletTransactionsState>(
                  builder: (context, state) {
                    if (state is UserWalletTransactionsLoading && !isOnload) {
                      return buildShimmerLoader();
                    } else if (state is UserWalletTransactionsSuccess) {
                      isOnload = false;
                      offset = state.transactions?.data?.offset ?? 0;
                      walletTransactions.addAll(
                        state.transactions?.data?.walletTransactionsDetails ??
                            [],
                      );
                      context.read<UserWalletTransactionsCubit>().clear();
                    }

                    return SmartRefresher(
                      controller: _refreshController,
                      onRefresh: _onRefresh,
                      enablePullDown: true,
                      enablePullUp: offset != -1,
                      onLoading: onLoading,
                      header: WaterDropHeader(
                        waterDropColor: getColorBasedOnActiveModuleId(),
                        complete: const Icon(Icons.check, color: Colors.green),
                      ),
                      child: walletTransactions.isEmpty
                          ? buildNoDataWidget(context, "No transaction found")
                          : ListView.builder(
                              padding: const EdgeInsets.only(bottom: 80),
                              itemCount: walletTransactions.length,
                              itemBuilder: (context, index) =>
                                  _buildTransactionTile(
                                      walletTransactions[index]),
                            ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTransactionTile(
      WalletTransactionsDetails walletTransactionDetail) {
    bool isCredit =
        walletTransactionDetail.type.toString().toLowerCase() == "credit";
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: notifires.getboxcolor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor:
                    isCredit ? Colors.green.shade100 : Colors.red.shade100,
                child: Icon(
                  isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                  color: isCredit ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          walletTransactionDetail.type?.translate(context) ??
                              "",
                          style: heading3Grey1(context)),
                      const SizedBox(height: 0),
                      Text(walletTransactionDetail.description ?? "",
                          style: regular(context)),
                      Text(
                        "${walletTransactionDetail.createdAt}",
                        style: regular(context).copyWith(color: grey4),
                      )
                    ]),
              ),
              Text(
                "$currency ${walletTransactionDetail.amount ?? ""}",
                style: TextStyle(
                  fontSize: 14,
                  color: isCredit ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              )
            ],
          ),
        ],
      ),
    );
  }
}
