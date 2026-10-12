import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/routes.dart';
import '../../../../core/utils/common_widgets/common_helpers.dart';
import '../../../../domain/entities/payout_transaction.dart';
import '../../../widgets/user/full_screen_image_view.dart';

/// The transaction-detail bottom sheet shown when a seller taps a payout
/// row on [PayoutScreen]. Extracted out of the screen's State class - it
/// only needs the transaction being shown, no other screen state.
void showPayoutDetailsBottomSheet(
  BuildContext context,
  PayoutTransactions tx,
) {
  final status = (tx.payoutStatus ?? "").toString().toLowerCase();

  Color statusColor;
  IconData statusIcon;
  String statusTitle;

  switch (status) {
    case "success":
    case "completed":
      statusColor = Colors.green;
      statusIcon = Icons.check_circle;
      statusTitle = "Payout Successful";
      break;

    case "pending":
      statusColor = Colors.orange;
      statusIcon = Icons.schedule;
      statusTitle = "Payout Pending";
      break;

    case "rejected":
    case "failed":
      statusColor = Colors.red;
      statusIcon = Icons.cancel;
      statusTitle = "Payout Rejected";
      break;

    default:
      statusColor = Colors.blueGrey;
      statusIcon = Icons.info;
      statusTitle = "Payout Status";
  }

  final proofUrl = (tx.payoutProofUrl ?? "").toString().trim();

  final hasProof = proofUrl.isNotEmpty &&
      proofUrl != "null" &&
      Uri.tryParse(proofUrl)?.hasAbsolutePath == true;
  final note = (tx.note ?? "").toString().trim();
  final hasNote = note.isNotEmpty && note.toLowerCase() != "null";
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 45,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(height: 20),
                CircleAvatar(
                  radius: 34,
                  backgroundColor: statusColor.withOpacity(.15),
                  child: Icon(
                    statusIcon,
                    color: statusColor,
                    size: 42,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  statusTitle,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "₹${tx.amount}",
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 25),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      _tile(
                        Icons.calendar_today_outlined,
                        "Date",
                        tx.createdAt ?? "",
                      ),
                      Divider(height: 1),
                      _tile(
                        Icons.account_balance_wallet_outlined,
                        "Method",
                        toTitleCaseFromCamel(tx.paymentMethod ?? ""),
                      ),
                      Divider(height: 1),
                      _tile(
                        Icons.calendar_today_outlined,
                        "Date",
                        formatPayoutDate(tx.createdAt),
                      ),
                    ],
                  ),
                ),
                if (hasNote) ...[
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Note",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.amber.shade200,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.sticky_note_2_outlined,
                          color: Colors.orange.shade700,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            note,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (hasProof) ...[
                  const SizedBox(height: 20),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Payout Proof",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () {
                      goTo(FullScreenGallery(
                        images: [proofUrl],
                        imagesIndex: 0,
                      ));
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: SizedBox(
                        height: 130,
                        width: double.infinity,
                        child: Image.network(
                          proofUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: Colors.grey.shade100,
                            child: const Center(
                              child: Icon(
                                Icons.broken_image_outlined,
                                size: 40,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

Widget _tile(
  IconData icon,
  String title,
  String value, {
  Color valueColor = Colors.black,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    child: Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Colors.grey.shade700,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    ),
  );
}

String formatPayoutDate(String? date) {
  if (date == null || date.isEmpty) return "-";

  try {
    final DateTime parsedDate = DateTime.parse(date);
    return DateFormat('dd MMM yyyy').format(parsedDate);
  } catch (e) {
    return date;
  }
}
