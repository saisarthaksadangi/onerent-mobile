import 'package:flutter/material.dart';

import '../../../../app/routes.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../../core/utils/translate.dart';
import '../../../../domain/entities/payout_type_model.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';
import 'payment_methods_screen.dart';

/// The "Choose Payout Method" bottom sheet shown from [PayoutScreen] when
/// the seller taps Withdraw. Extracted out of the screen's State class -
/// it only needs the payout methods list plus a couple of callbacks, no
/// other screen state.
void showPayoutMethodBottomSheet(
  BuildContext context, {
  required List<PayoutMethod> payoutTypes,
  required void Function(String methodId) onWithdraw,
}) {
  final activePayoutTypes =
      payoutTypes.where((method) => method.details?.isActive == 1).toList();
  int? selectedMethodId =
      activePayoutTypes.isNotEmpty ? activePayoutTypes.first.id : null;

  showModalBottomSheet<void>(
    backgroundColor: notifires.getbgcolor,
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag indicator
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  "Choose Payout Method".translate(context),
                  style: heading2Grey1(context).copyWith(fontSize: 18),
                ),
                const SizedBox(height: 20),

                if (activePayoutTypes.isNotEmpty) ...[
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.45,
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      physics: const ClampingScrollPhysics(),
                      itemCount: activePayoutTypes.length,
                      itemBuilder: (context, index) {
                        final method = activePayoutTypes[index];
                        if (method.id == null) return const SizedBox.shrink();

                        final isSelected = selectedMethodId == method.id;
                        return InkWell(
                          onTap: () {
                            setState(() {
                              selectedMethodId = method.id;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? getColorBasedOnActiveModuleId()
                                      .withValues(alpha: 0.1)
                                  : notifires.getBoxColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? getColorBasedOnActiveModuleId()
                                    : Colors.grey.shade300,
                                width: isSelected ? 2 : 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      method.payoutMethod?.toLowerCase() ==
                                              "bank account"
                                          ? Icons.account_balance
                                          : Icons.account_balance_wallet,
                                      color: isSelected
                                          ? getColorBasedOnActiveModuleId()
                                          : Colors.grey,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        method.payoutMethod ?? 'Unknown',
                                        style: heading3(context).copyWith(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: isSelected
                                              ? getColorBasedOnActiveModuleId()
                                              : notifires.getGrey1whiteColor,
                                        ),
                                      ),
                                    ),
                                    if (isSelected)
                                      const Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                        size: 22,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                // Show details dynamically
                                if (method.payoutMethod?.toLowerCase() ==
                                    "bank account") ...[
                                  if (method.details?.accountName != null)
                                    Text(
                                        "${"Account Holder".translate(context)}: ${method.details!.accountName}",
                                        style: regular2(context)),
                                  if (method.details?.accountNumber != null)
                                    Text(
                                        "${"A/C Number".translate(context)}: ${method.details!.accountNumber}",
                                        style: regular2(context)),
                                  if (method.details?.bankName != null)
                                    Text(
                                        "${"Bank".translate(context)}: ${method.details!.bankName}",
                                        style: regular2(context)),
                                  if (method.details?.branchName != null)
                                    Text(
                                        "${"Branch".translate(context)}: ${method.details!.branchName}",
                                        style: regular2(context)),
                                  if (method.details?.iban != null)
                                    Text(
                                        "${"IBAN".translate(context)}: ${method.details!.iban}",
                                        style: regular2(context)),
                                  if (method.details?.swiftCode != null)
                                    Text(
                                        "${"SWIFT".translate(context)}: ${method.details!.swiftCode}",
                                        style: regular2(context)),
                                ] else ...[
                                  if (method.details?.email != null)
                                    Text(
                                        "${"Email/UPI".translate(context)}: ${method.details!.email}",
                                        style: regular2(context)),
                                  if (method.details?.note != null)
                                    Text(
                                        "${"Note".translate(context)}: ${method.details!.note}",
                                        style: regular2(context)),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ] else ...[
                  // Empty state UI with row button
                  Column(
                    children: [
                      Icon(Icons.account_balance_wallet_outlined,
                          size: 60, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      Text(
                        "No active payout account added yet."
                            .translate(context),
                        style: regular2(context).copyWith(
                            fontSize: 14, color: Colors.grey.shade600),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ],

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 45,
                        child: CustomsButtons(
                            text: "Cancel",
                            backgroundColor: notifires.getBaseColor,
                            textColor: notifires.getGrey1whiteColor,
                            onPressed: () {
                              Navigator.pop(context);
                            }),
                      ),
                    ),
                    if (activePayoutTypes.isNotEmpty) ...[
                      const SizedBox(width: 16),
                      Expanded(
                        child: SizedBox(
                          height: 45,
                          child: CustomsButtons(
                              text: "Proceed",
                              textColor: whiteColor,
                              backgroundColor: getColorBasedOnActiveModuleId(),
                              onPressed: () {
                                if (selectedMethodId == null) {
                                  showErrorToastMessage(
                                      "Please select a payment method.");
                                  return;
                                }
                                Navigator.pop(context, selectedMethodId);
                                onWithdraw(selectedMethodId.toString());
                              }),
                        ),
                      )
                    ],
                    if (activePayoutTypes.isEmpty) ...[
                      const SizedBox(
                        width: 16,
                      ),
                      Expanded(
                        child: SizedBox(
                          height: 45,
                          child: CustomsButtons(
                              text: "Add Account",
                              textColor: whiteColor,
                              backgroundColor: getColorBasedOnActiveModuleId(),
                              onPressed: () {
                                goBack();
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (builder) =>
                                        const PaymentMethodsScreen(),
                                  ),
                                );
                              }),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      );
    },
  );
}
