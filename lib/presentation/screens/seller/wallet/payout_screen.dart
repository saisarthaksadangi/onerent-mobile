import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

// Your existing imports would remain here
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/seller/my_account/payment_methods_cubit.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../../domain/entities/payment_method_model.dart';
import '../../../../domain/entities/payout_transaction.dart';
import '../../../../domain/entities/payout_type_model.dart';
import '../../../cubits/seller/wallet/payout_cubit.dart';
import '../../../../../core/utils/common_widgets.dart';
import '../../../../../core/extensions/workspace.dart';
import '../../../widgets/user/shimmer_widget.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../../widgets/user/project_bar.dart';
import 'payout_details_bottom_sheet.dart';
import 'payout_method_bottom_sheet.dart';

class PayoutScreen extends StatefulWidget {
  final double walletBalance;
  const PayoutScreen({super.key, required this.walletBalance});

  @override
  State<PayoutScreen> createState() => _PayoutScreenState();
}

class _PayoutScreenState extends State<PayoutScreen> {
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);
  final TextEditingController _amountController = TextEditingController();
  num _offset = 0;
  List<PayoutTransactions> _transactions = [];

  @override
  void initState() {
    super.initState();
    maxLimit = widget.walletBalance;
    context.read<PayoutTransactionCubit>().getPayoutTransaction(offset: "0");
  }

  Future<void> _fetchTransactions() async {
    _offset = 0;
    _transactions.clear();
    isOnload = false;
    final cubit = context.read<PayoutTransactionCubit>();
    await cubit.getPayoutTransaction(offset: '$_offset');
    _refreshController.refreshCompleted();
  }

  Future<void> onLoading() async {
    isOnload = true;
    final cubit = context.read<PayoutTransactionCubit>();
    await cubit.getPayoutTransaction(offset: '$_offset');
    _refreshController.loadComplete();
  }

  void _withdrawAmount(String methodId) async {
    final amount = _amountController.text.trim();
    if (amount.isEmpty) return;

    Widgets.showLoader(context);
    final cubit = context.read<AmountPayoutCubit>();
    await cubit.getAmount(amount: amount, methodId: methodId);
    // ignore: use_build_context_synchronously
    Widgets.hideLoder(context);

    if (cubit.state is AmountPayoutSuccess) {
      _amountController.clear();
      _fetchTransactions();
      showToastMessage("Withdrawal request submitted");
    } else if (cubit.state is AmountPayoutFailed) {
      showErrorToastMessage("Withdrawal failed");
    }
  }

  bool isShimmer = true;
  bool isOnload = false;
  double maxLimit = 0;
  List<PayoutMethod> paymentMethodsList = [];
  List<PayoutTypes> payOutList = [];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: CustomAppBars(
        title: "Payouts",
        titleColor: notifires.getGrey1whiteColor,
        backgroundColor: notifires.getbgcolor,
      ),
      body: BlocBuilder<PayoutTransactionCubit, PayoutTransactionState>(
          builder: (context, state) {
        if (state is PayoutTransactionLoading && isOnload == false) {
          isShimmer = true;
        } else if (state is PayoutTransactionSuccess) {
          isShimmer = false;
          if (_offset == 0) {
            _transactions =
                (state.payoutTransaction?.data?.payoutTransactions ?? []);
          } else {
            _transactions.addAll(
                state.payoutTransaction?.data?.payoutTransactions ?? []);
          }
          _offset = state.payoutTransaction?.data?.offset ?? 0;

          context.read<PayoutTransactionCubit>().clear();
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: notifires.getBoxColor,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: grey4.withValues(alpha: .1),
                          blurRadius: 3,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _amountController,
                            keyboardType: TextInputType.number,
                            style: regular2(context).copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            onChanged: (v) {
                              setState(() {});
                            },
                            decoration: InputDecoration(
                              hintText:
                                  "Enter withdrawal amount".translate(context),
                              hintStyle: regular2(context).copyWith(
                                color: notifires.getGrey1whiteColor
                                    .withValues(alpha: 0.6),
                              ),
                              filled: true,
                              fillColor: notifires.getbgcolor,
                              prefixIcon: Padding(
                                padding:
                                    const EdgeInsets.only(left: 16, right: 8),
                                child: Text(
                                  currency ?? "",
                                  style: regular3(context).copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: getColorBasedOnActiveModuleId(),
                                  ),
                                ),
                              ),
                              prefixIconConstraints: const BoxConstraints(
                                  minWidth: 0, minHeight: 0),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 16),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                    color: getColorBasedOnActiveModuleId(),
                                    width: 1.5),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Withdraw button only visible if amount is valid
                        if (_amountController.text.isNotEmpty &&
                            _isValidAmount(_amountController.text))
                          InkWell(
                            onTap: () {
                              final amount = _amountController.text.trim();
                              if (amount.isEmpty) return;
                              context
                                  .read<PaymentMethodCubits>()
                                  .getPaymentMethod(context);
                            },
                            child: BlocBuilder<PaymentMethodCubits,
                                PaymentMethodState>(
                              builder: (context, state) {
                                if (state is PaymentMethodLoading) {
                                  WidgetsBinding.instance
                                      .addPostFrameCallback((_) {
                                    Widgets.showLoader(context);
                                  });
                                }
                                if (state is PaymentMethodSuccess) {
                                  paymentMethodsList =
                                      state.model.data?.payoutMethods ?? [];
                                  context.read<PaymentMethodCubits>().clear();
                                  WidgetsBinding.instance
                                      .addPostFrameCallback((_) {
                                    Widgets.hideLoder(context);
                                    showPayoutMethodBottomSheet(
                                      context,
                                      payoutTypes: paymentMethodsList,
                                      onWithdraw: _withdrawAmount,
                                    );
                                  });
                                }
                                if (state is PayoutTypeSuccess) {
                                  payOutList =
                                      state.model.data?.payoutTypes ?? [];
                                  context.read<PaymentMethodCubits>().clear();
                                  WidgetsBinding.instance
                                      .addPostFrameCallback((_) {
                                    Widgets.hideLoder(context);
                                  });
                                }
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  height: 50,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: getColorBasedOnActiveModuleId(),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    "Withdraw".translate(context),
                                    style: heading3Grey1(context)
                                        .copyWith(color: whiteColor),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Max limit hint
                  Text(
                    "${"Maximum withdrawal amount is your current balance".translate(context)}: ₹$maxLimit"
                        .translate(context),
                    style: regular2(context).copyWith(
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Validation error
                  if (_amountController.text.isNotEmpty)
                    Builder(
                      builder: (_) {
                        final value =
                            double.tryParse(_amountController.text) ?? 0;
                        if (value <= 0) {
                          return Text(
                            "Amount must be greater than 0".translate(context),
                            style: regular2(context).copyWith(
                              fontSize: 12,
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        } else if (value > maxLimit) {
                          return Text(
                            "Amount exceeds maximum limit".translate(context),
                            style: regular2(context).copyWith(
                              fontSize: 12,
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        } else {
                          return const SizedBox.shrink();
                        }
                      },
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Text(
                    "Transaction History".translate(context),
                    style: heading3(context),
                  ),
                  const Spacer(),
                  if (_transactions.isNotEmpty)
                    Text(
                      "${_transactions.length} ${"transactions".translate(context)}",
                      style: TextStyle(
                          fontSize: 12, color: notifires.getGrey1whiteColor),
                    ),
                ],
              ),
            ),
            Expanded(
              child: SmartRefresher(
                controller: _refreshController,
                enablePullDown: true,
                enablePullUp: _offset == -1 ? false : true,
                onRefresh: () => _fetchTransactions(),
                onLoading: () => onLoading(),
                child: isShimmer && _transactions.isEmpty
                    ? buildShimmerLoader()
                    : _transactions.isEmpty
                        ? Center(
                            child: Text(
                            "No transactions found.".translate(context),
                            style: regular2(context),
                          ))
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _transactions.length,
                            itemBuilder: (context, index) {
                              final tx = _transactions[index];
                              return InkWell(
                                onTap: () {
                                  showPayoutDetailsBottomSheet(context, tx);
                                },
                                child: Card(
                                  color: notifires.getbgcolor,
                                  elevation: 2,
                                  shadowColor: Colors.black12,
                                  margin: const EdgeInsets.only(bottom: 10),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: () => showPayoutDetailsBottomSheet(
                                        context, tx),
                                    child: Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Row(
                                        children: [
                                          /// Status Icon
                                          Container(
                                            height: 46,
                                            width: 46,
                                            decoration: BoxDecoration(
                                              color: _getStatusColor(
                                                      tx.payoutStatus)
                                                  .withOpacity(.12),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Icon(
                                              _getStatusIcon(tx.payoutStatus),
                                              color: _getStatusColor(
                                                  tx.payoutStatus),
                                            ),
                                          ),

                                          const SizedBox(width: 12),

                                          /// Details
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        "₹${tx.amount}",
                                                        style: heading3Grey1(
                                                                context)
                                                            .copyWith(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize: 16,
                                                        ),
                                                      ),
                                                    ),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 8,
                                                        vertical: 3,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: _getStatusColor(
                                                                tx.payoutStatus)
                                                            .withOpacity(.1),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(20),
                                                      ),
                                                      child: Text(
                                                        tx.payoutStatus!
                                                            .toUpperCase(),
                                                        style: TextStyle(
                                                          color: _getStatusColor(
                                                              tx.payoutStatus),
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          fontSize: 11,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 6),
                                                Text(
                                                  formatPayoutDate(tx.createdAt),
                                                  style: TextStyle(
                                                    color: Colors.grey.shade600,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                Row(
                                                  children: [
                                                    Icon(
                                                      Icons.visibility_outlined,
                                                      size: 16,
                                                      color: Theme.of(context)
                                                          .primaryColor,
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      "View Details",
                                                      style: TextStyle(
                                                        color: Theme.of(context)
                                                            .primaryColor,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ),
          ],
        );
      }),
    );
  }

  bool _isValidAmount(String amount) {
    try {
      final value = double.parse(amount);
      return value > 0 &&
          value <= maxLimit; // ✅ 0 se bada aur maxLimit se kam/barabar
    } catch (e) {
      return false;
    }
  }

  IconData _getStatusIcon(String? status) {
    switch (status?.toLowerCase()) {
      case "success":
        return Icons.check_circle_outline;
      case 'pending':
        return Icons.timelapse;
      case 'failed':
        return Icons.cancel;
      default:
        return Icons.info_outline;
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'success':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  void dispose() {
    _refreshController.dispose();
    _amountController.dispose();
    super.dispose();
  }

}
