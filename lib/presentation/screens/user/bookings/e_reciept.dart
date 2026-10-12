import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import '../../../../app/routes.dart';
import '../../../../core/extensions/workspace.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../../domain/entities/booking_model.dart';
import '../../../../domain/entities/item_details_model.dart';
import '../../../widgets/user/full_screen_image_view.dart';
import '../../../widgets/user/project_bar.dart';

class EReceiptScreen extends StatefulWidget {
  final Bookings? bookings;
  final bool? fromPropBooking;
  final bool? hideAppbar;

  const EReceiptScreen(
      {super.key, this.bookings, this.fromPropBooking, this.hideAppbar});

  @override
  State<EReceiptScreen> createState() => _EReceiptScreenState();
}

class _EReceiptScreenState extends State<EReceiptScreen> {
  ItemDetails? itemDetails;
  bool exp = false;
  String categoryId = "";
  String subCategoryId = "";
  String address = "";
  List<String> imageUrls = [];

  num _parseAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 0;
    }

    return num.tryParse(value.replaceAll(',', '').trim()) ?? 0;
  }

  bool _hasAmount(String? value) {
    return _parseAmount(value) > 0;
  }

  String _formatAmount(String? value) {
    final sanitized = value?.replaceAll(',', '').trim() ?? '';
    if (sanitized.isEmpty) {
      return '0.00';
    }

    final parsedValue = num.tryParse(sanitized);
    if (parsedValue == null) {
      return sanitized;
    }

    return parsedValue.toStringAsFixed(2);
  }

  String _formatCurrencyAmount(String? value) {
    return '${widget.bookings!.currencyCode} ${_formatAmount(value)}';
  }

  String _buildBaseAmount() {
    final perNight = _parseAmount(widget.bookings!.perNight);
    final totalNight = _parseAmount(widget.bookings!.totalNight);
    return '${widget.bookings!.currencyCode} ${(perNight * totalNight).toStringAsFixed(2)}';
  }

  @override
  void initState() {
    super.initState();
    _parseItemData();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _parseItemData() {
    if (widget.bookings?.itemData == null) return;

    try {
      final itemData = widget.bookings!.itemData;
      if (itemData.startsWith("[") && itemData.endsWith("]")) {
        final jsonString = itemData.substring(1, itemData.length - 1);
        itemDetails = ItemDetails.fromJson(jsonDecode(jsonString));
      } else {
        itemDetails = ItemDetails.fromJson(jsonDecode(itemData));
      }

      _parseInteriorImages();

      final decodedData = jsonDecode(itemData) as List<dynamic>;
      if (decodedData.isNotEmpty) {
        categoryId = decodedData[0]['category_name'] ?? "";
        subCategoryId = decodedData[0]['subcategory_name'] ?? "";
        address = decodedData[0]['address'] ?? "";
      }

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      
    }
  }

  void _parseInteriorImages() {
    try {
      final List<BookingItemImageModel> imageList =
          widget.bookings?.iteriorImage ?? [];
      imageUrls = imageList
          .map((image) => image.url?.toString() ?? '')
          .where((url) => url.isNotEmpty)
          .toList();
    } catch (e) {
      
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: widget.hideAppbar == true
          ? null
          : CustomAppBars(
              title: 'Customer Receipt'.translate(context),
              backgroundColor: notifires.getbgcolor,
              iconColor: notifires.getwhiteblackColor,
              titleColor: notifires.getwhiteblackColor,
            ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _buildReceiptContent(),
      ),
    );
  }

  Widget _buildReceiptContent() {
    if (activeModuleId == 1 || activeModuleId == 2) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderSection(),
          const SizedBox(height: 20),
          _buildBookingInfoCard(),
          const SizedBox(height: 16),
          _buildSectionTitle("Items Details".translate(context)),
          const SizedBox(height: 8),
          _buildItemDetailsCard(),
          const SizedBox(height: 16),
          _buildSectionTitle("Owner Details".translate(context)),
          const SizedBox(height: 8),
          _buildOwnerDetailsCard(),
          const SizedBox(height: 16),
          _buildSectionTitle("Booking Details".translate(context)),
          const SizedBox(height: 8),
          _buildBookingDetailsCard(),
          const SizedBox(height: 16),
          _buildSectionTitle("Renter info".translate(context)),
          const SizedBox(height: 8),
          _buildRenterInfoCard(),
          const SizedBox(height: 16),
          _buildSectionTitle("Billing".translate(context)),
          const SizedBox(height: 8),
          _buildBillingCard(),
          const SizedBox(height: 12),
          _buildTotalCard(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                  child: _buildStatusCard(
                "Payment Status".translate(context),
                widget.bookings!.paymentStatus ?? "",
              )),
              const SizedBox(width: 12),
              Expanded(
                  child: _buildStatusCard(
                "Booking Status".translate(context),
                widget.bookings!.status ?? "",
              )),
            ],
          ),
          const SizedBox(height: 24),
          if (imageUrls.isNotEmpty) ...[
            Text("Item Images".translate(context),
                style: heading2Grey1(context))
          ],
          const SizedBox(height: 10),
          imageUrls.isEmpty
              ? const SizedBox()
              : SizedBox(
                  height: 110,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: imageUrls.length,
                    itemBuilder: (context, index) {
                      final imageUrl = imageUrls[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 20),
                        child: GestureDetector(
                          onTap: () => goTo(FullScreenGallery(
                            images: imageUrls,
                            imagesIndex: index,
                          )),
                          child: Container(
                            width: 110,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: notifires.getGrey4whiteColor),
                              image: imageUrl.isNotEmpty
                                  ? DecorationImage(
                                      image: NetworkImage(imageUrl),
                                      fit: BoxFit.cover)
                                  : null,
                              color: Colors.grey[200],
                            ),
                            child: imageUrl.isEmpty
                                ? const Icon(Icons.image_not_supported,
                                    color: Colors.grey)
                                : null,
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ],
      );
    }

    return Center(
      child: Text(
        "No receipt data available".translate(context),
        style: regular2(context),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Customer receipt".translate(context),
            style: heading1(context).copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${"Receipt".translate(context)} #'.translate(context),
                    style: regular2(context).copyWith(
                      fontSize: 11,
                      color:
                          notifires.getGrey1whiteColor.withValues(alpha: 0.6),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.bookings!.id.toString(),
                    style: regular2(context).copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Date'.translate(context),
                    style: regular2(context).copyWith(
                      fontSize: 11,
                      color:
                          notifires.getGrey1whiteColor.withValues(alpha: 0.6),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.bookings!.createdAt!.split(" ")[0],
                    style: regular2(context).copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(
            color: getColorBasedOnActiveModuleId().withValues(alpha: 0.2),
            thickness: 0.8,
            height: 0,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: heading2Grey1(context).copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: getColorBasedOnActiveModuleId(),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 1.5,
          width: 40,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                getColorBasedOnActiveModuleId(),
                getColorBasedOnActiveModuleId().withValues(alpha: 0.3),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBookingInfoCard() {
    return _buildCard(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildInfoRow(
              "Booked by".translate(context),
              "${loginModel!.data!.firstName!} ${loginModel!.data!.lastName!}",
            ),
            _buildInfoRow(
              "Reservation code".translate(context),
              "#${widget.bookings!.token}",
            ),
          ],
        ),
        if (widget.bookings!.transaction != null) ...[
          const SizedBox(height: 12),
          _buildInfoRow(
            "Transaction Id".translate(context),
            "#${widget.bookings?.transaction ?? ""}",
          ),
        ],
      ],
    );
  }

  Widget _buildItemDetailsCard() {
    return _buildCard(
      children: [
        Text(
          widget.bookings!.propTitle ?? "",
          style: regular2(context).copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildLabelValuePair(
              "Category".translate(context),
              subCategoryId,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildLabelValuePair(
          "Location".translate(context),
          address,
          crossAxisAlignment: CrossAxisAlignment.start,
        ),
      ],
    );
  }

  Widget _buildOwnerDetailsCard() {
    return _buildCard(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildLabelValuePair(
              "Name".translate(context),
              widget.bookings!.hostName ?? "",
            ),
            _buildLabelValuePair(
              "Phone".translate(context),
              widget.bookings!.hostNumber ?? "",
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildLabelValuePair(
          "Email".translate(context),
          widget.bookings!.hostEmail ?? "",
        ),
      ],
    );
  }

  Widget _buildBookingDetailsCard() {
    return _buildCard(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildLabelValuePair(
              "Booking Start".translate(context),
              "${widget.bookings!.checkIn}\n${widget.bookings!.startTime}",
              valueStyle: regular2(context).copyWith(height: 1.4),
              crossAxisAlignment: CrossAxisAlignment.start,
            ),
            _buildLabelValuePair(
              "Booking End".translate(context),
              "${widget.bookings!.checkOut}\n${widget.bookings!.endTime}",
              valueStyle: regular2(context).copyWith(height: 1.4),
              crossAxisAlignment: CrossAxisAlignment.start,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildLabelValuePair(
          "Duration".translate(context),
          widget.bookings!.totalNight == "1"
              ? "${widget.bookings!.totalNight} ${"day".translate(context)}"
              : "${widget.bookings!.totalNight} ${"days".translate(context)}",
        ),
      ],
    );
  }

  Widget _buildRenterInfoCard() {
    return _buildCard(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildInfoRow(
              "Name".translate(context),
              "${loginModel!.data!.firstName!} ${loginModel!.data!.lastName!}",
            ),
            _buildInfoRow(
              "Country".translate(context),
              loginModel!.data!.defaultCountry ?? "",
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBillingCard() {
    return _buildCard(
      children: [
        _buildBillingRow(
          widget.bookings!.totalNight == "1"
              ? "${"Amount".translate(context)} (${widget.bookings!.totalNight} ${"day".translate(context)})"
              : "${"Amount".translate(context)} (${widget.bookings!.totalNight} ${"days".translate(context)})",
          _buildBaseAmount(),
        ),
        if (_hasAmount(widget.bookings!.ivaTax)) ...[
          const SizedBox(height: 8),
          _buildBillingRow(
            "Tax".translate(context),
            _formatCurrencyAmount(widget.bookings!.ivaTax),
          ),
        ],
        if (_hasAmount(widget.bookings!.serviceCharge)) ...[
          const SizedBox(height: 8),
          _buildBillingRow(
            "Service Charge".translate(context),
            _formatCurrencyAmount(widget.bookings!.serviceCharge),
          ),
        ],
        if (_hasAmount(widget.bookings!.securityMoney)) ...[
          const SizedBox(height: 8),
          _buildBillingRow(
            "Security Money".translate(context),
            _formatCurrencyAmount(widget.bookings!.securityMoney),
          ),
        ],
        if (_hasAmount(widget.bookings!.cancelledCharge)) ...[
          const SizedBox(height: 8),
          _buildBillingRow(
            "Cancelled Charge".translate(context),
            _formatCurrencyAmount(widget.bookings!.cancelledCharge),
          ),
        ],
      ],
    );
  }

  Widget _buildTotalCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: getColorBasedOnActiveModuleId().withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: getColorBasedOnActiveModuleId().withValues(alpha: 0.25),
          width: 1.2,
        ),
      ),
      child: _buildBillingRow(
        "Total".translate(context),
        _formatCurrencyAmount(widget.bookings!.total),
        labelStyle: heading3(context).copyWith(fontWeight: FontWeight.bold),
        valueStyle: heading3(context).copyWith(
          fontWeight: FontWeight.bold,
          color: getColorBasedOnActiveModuleId(),
        ),
      ),
    );
  }

  Widget _buildStatusCard(String title, String status) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: getColorBasedOnActiveModuleId().withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: getColorBasedOnActiveModuleId().withValues(alpha: 0.2),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: regular2(context).copyWith(
              fontSize: 11,
              color: notifires.getGrey1whiteColor.withValues(alpha: 0.65),
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            status.translate(context),
            style: regular2(context).copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: getColorBasedOnActiveModuleId(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 0),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: notifires.getGrey3whiteColor.withValues(alpha: 0.15),
            width: 0.8,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: regular2(context).copyWith(
            fontSize: 11,
            color: notifires.getGrey1whiteColor.withValues(alpha: 0.6),
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: regular2(context).copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildLabelValuePair(
    String label,
    String value, {
    CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.start,
    TextStyle? valueStyle,
  }) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Text(
          label,
          style: regular2(context).copyWith(
            fontSize: 11,
            color: notifires.getGrey1whiteColor.withValues(alpha: 0.6),
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: valueStyle ??
              regular2(context).copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
          textAlign: crossAxisAlignment == CrossAxisAlignment.start
              ? TextAlign.left
              : TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildBillingRow(
    String label,
    String value, {
    TextStyle? labelStyle,
    TextStyle? valueStyle,
  }) {
    final isTotal = label.toLowerCase().contains('total');
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: labelStyle ??
              regular2(context).copyWith(
                fontSize: isTotal ? 13 : 12,
                fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
                color: isTotal
                    ? notifires.getwhiteblackColor
                    : notifires.getGrey1whiteColor.withValues(alpha: 0.75),
              ),
        ),
        Text(
          value,
          style: valueStyle ??
              regular2(context).copyWith(
                fontSize: isTotal ? 14 : 12,
                fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
                color: isTotal
                    ? getColorBasedOnActiveModuleId()
                    : notifires.getwhiteblackColor,
                letterSpacing: isTotal ? 0.5 : 0,
              ),
        ),
      ],
    );
  }
}
