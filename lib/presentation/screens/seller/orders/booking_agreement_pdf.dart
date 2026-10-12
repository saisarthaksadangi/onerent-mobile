import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/extensions/workspace.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../domain/entities/booking_model.dart';


class BookingAgreementPdfBuilder {
  final Bookings bookings;
  final String termsContent;
  final pw.MemoryImage logoImage;
  final pw.MemoryImage userSignature;
  final pw.MemoryImage vendorSignature;
  final List<pw.MemoryImage> vehicleImages;

  BookingAgreementPdfBuilder({
    required this.bookings,
    required this.termsContent,
    required this.logoImage,
    required this.userSignature,
    required this.vendorSignature,
    required this.vehicleImages,
  });

  pw.Document build() {
    final pdf = pw.Document();

    final termsText = termsContent
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .toList();

    final termsWidgets = termsText.map((line) {
      final isHeading = line.contains(':') || line.trim().length < 50;
      return pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 4),
        child: pw.Text(
          line.trim(),
          style: isHeading
              ? pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)
              : pw.TextStyle(fontSize: 11),
        ),
      );
    }).toList();

    final color = PdfColors.white;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(20),
        build: (context) => [
          _buildPdfHeader(logoImage, color),
          pw.SizedBox(height: 15),
          _buildPdfSection("Booking Agreement Header", [
            _buildPdfRow("Receipt #", "${bookings.id}"),
            _buildPdfRow("Date", bookings.createdAt!.split(" ")[0]),
            _buildPdfRow(
              "Booked by",
              "${loginModel!.data!.firstName!} ${loginModel!.data!.lastName!}",
            ),
            _buildPdfRow("Reservation Code", bookings.token ?? "N/A"),
            if (bookings.transaction != null)
              _buildPdfRow("Transaction ID", "#${bookings.transaction}"),
            _buildPdfRow("Payment Status", bookings.paymentStatus ?? "N/A"),
            _buildPdfRow("Booking Status", bookings.status ?? "N/A"),
          ]),
          pw.SizedBox(height: 12),
          _buildPdfSection("Item Information", [
            _buildPdfRow("Item Name", bookings.propTitle ?? "N/A"),
            if (bookings.checkIn != null)
              _buildPdfRow("Check-In Date & Time",
                  "${bookings.checkIn} ${bookings.startTime}"),
            if (bookings.checkOut != null)
              _buildPdfRow("Check-Out Date & Time",
                  "${bookings.checkOut} ${bookings.endTime}"),
            _buildPdfRow(
              "Duration",
              "${bookings.totalNight} ${bookings.totalNight == "1" ? "day" : "days"}",
            ),
          ]),
          pw.SizedBox(height: 12),
          _buildPdfSection("Owner/Host Information", [
            _buildPdfRow("Full Name", bookings.hostName ?? "N/A"),
            _buildPdfRow("Phone Number", bookings.hostNumber ?? "N/A"),
            _buildPdfRow("Email Address", bookings.hostEmail ?? "N/A"),
          ]),
          pw.SizedBox(height: 12),
          _buildPdfSection("Renter/Guest Information", [
            _buildPdfRow("Full Name", bookings.userName ?? "N/A"),
            _buildPdfRow("Phone Number", bookings.userNumber ?? "N/A"),
            _buildPdfRow("Email Address", bookings.userEmail ?? "N/A"),
          ]),
          pw.SizedBox(height: 12),
          _buildPdfSection("Billing Summary", _buildBillingRows()),
          pw.SizedBox(height: 12),
          _buildPdfTotalRow(
            "TOTAL AMOUNT",
            "${bookings.currencyCode} ${bookings.total}",
          ),
          pw.SizedBox(height: 15),
          _buildPdfSection("Terms and Conditions", termsWidgets),
          pw.SizedBox(height: 20),
          if (vehicleImages.isNotEmpty) ...[
            pw.Text(
              "Item Images",
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 10),
            pw.Wrap(
              spacing: 10,
              runSpacing: 10,
              children: vehicleImages.map((image) {
                return pw.Container(
                  width: 140,
                  height: 140,
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300),
                    borderRadius: const pw.BorderRadius.all(
                      pw.Radius.circular(8),
                    ),
                  ),
                  child: pw.ClipRRect(
                    horizontalRadius: 8,
                    verticalRadius: 8,
                    child: pw.Image(image, fit: pw.BoxFit.cover),
                  ),
                );
              }).toList(),
            ),
            pw.SizedBox(height: 20),
          ],
          pw.Text(
            "Digital Signatures",
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 10),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    "Renter Signature",
                    style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    bookings.userName ?? "Guest",
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                  pw.SizedBox(height: 5),
                  pw.Container(
                    width: 150,
                    height: 70,
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.black),
                    ),
                    child: pw.Image(userSignature, fit: pw.BoxFit.contain),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    "Date: ${bookings.createdAt!.split(" ")[0]}",
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    "Owner/Host Signature",
                    style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    bookings.hostName ?? "Owner",
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                  pw.SizedBox(height: 5),
                  pw.Container(
                    width: 150,
                    height: 70,
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.black),
                    ),
                    child: pw.Image(vendorSignature, fit: pw.BoxFit.contain),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    "Date: ${bookings.createdAt!.split(" ")[0]}",
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Divider(),
          pw.Center(
            child: pw.Text(
              "This is a legally binding agreement between the renter and owner.",
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey),
            ),
          ),
        ],
      ),
    );

    return pdf;
  }

  pw.Widget _buildPdfHeader(
    pw.MemoryImage logoImage,
    PdfColor color,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Center(
          child: pw.Container(
            width: 60,
            height: 60,
            decoration: pw.BoxDecoration(
              shape: pw.BoxShape.circle,
              color: color,
            ),
            child: pw.ClipOval(
              child: pw.Image(logoImage, fit: pw.BoxFit.cover),
            ),
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          "Unibooker Classify",
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          "Booking Agreement & Digital Signature",
          style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey),
        ),
        pw.Divider(),
      ],
    );
  }

  pw.Widget _buildPdfSection(String title, List<pw.Widget> children) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 8),
          decoration: pw.BoxDecoration(
            border: pw.Border(
              bottom: pw.BorderSide(color: PdfColors.blueGrey, width: 1.5),
            ),
          ),
          child: pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blueGrey,
            ),
          ),
        ),
        pw.SizedBox(height: 6),
        ...children,
      ],
    );
  }

  pw.Widget _buildPdfRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
          ),
          pw.Text(
            value,
            style: const pw.TextStyle(fontSize: 11),
            textAlign: pw.TextAlign.right,
          ),
        ],
      ),
    );
  }

  List<pw.Widget> _buildBillingRows() {
    final billingRows = <pw.Widget>[];

    if (bookings.perNight != null && bookings.perNight != "0.00") {
      billingRows.add(
        _buildPdfRow(
          "Base Amount (${bookings.totalNight} days)",
          "${bookings.currencyCode} ${(double.parse(formatAmount(bookings.perNight!)) * double.parse(formatAmount(bookings.totalNight!))).toStringAsFixed(2)}",
        ),
      );
    }

    if (bookings.doorStepPrice != null && bookings.doorStepPrice != "0.00") {
      billingRows.add(
        _buildPdfRow(
          "Doorstep Price",
          "${bookings.currencyCode} ${formatAmount(bookings.doorStepPrice)}",
        ),
      );
    }

    if (bookings.ivaTax != null && bookings.ivaTax != "0.00") {
      billingRows.add(
        _buildPdfRow(
          "Tax (IVA)",
          "${bookings.currencyCode} ${formatAmount(bookings.ivaTax)}",
        ),
      );
    }

    if (bookings.serviceCharge != null && bookings.serviceCharge != "0.00") {
      billingRows.add(
        _buildPdfRow(
          "Service Charge",
          "${bookings.currencyCode} ${formatAmount(bookings.serviceCharge)}",
        ),
      );
    }

    if (bookings.securityMoney != null && bookings.securityMoney != "0.00") {
      billingRows.add(
        _buildPdfRow(
          "Security Deposit",
          "${bookings.currencyCode} ${formatAmount(bookings.securityMoney)}",
        ),
      );
    }

    if (bookings.cancelledCharge != null &&
        bookings.cancelledCharge != "0.00") {
      billingRows.add(
        _buildPdfRow(
          "Cancellation Charge",
          "${bookings.currencyCode} ${formatAmount(bookings.cancelledCharge)}",
        ),
      );
    }

    if (billingRows.isEmpty) {
      billingRows.add(
        pw.Text(
          "No billing details available",
          style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey),
        ),
      );
    }

    return billingRows;
  }

  pw.Widget _buildPdfTotalRow(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: pw.BoxDecoration(
        color: PdfColors.blueGrey,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
        border: pw.Border.all(color: PdfColors.blueGrey, width: 1.5),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blueGrey,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blueGrey,
            ),
          ),
        ],
      ),
    );
  }
}
