import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/presentation/widgets/user/project_bar.dart';
import '../../../core/utils/theme/project_colors.dart';
import '../../../core/utils/theme/theme_style.dart';
import '../../../domain/entities/booking_model.dart';
import '../../../domain/entities/cancellation_reason_model.dart';
import '../../cubits/seller/orders/orders_cubit.dart';
import '../../widgets/user/custom_bottom_sheet.dart';
import '../../widgets/user/full_screen_image_view.dart';
import '../../../core/utils/common_widgets.dart';
import '../../../core/extensions/workspace.dart';

class HostEreciept extends StatefulWidget {
  final Bookings bookings;
  final bool fromPropBooking;
  final bool? hideAppbar;
  final String? conformBooking;
  const HostEreciept({
    super.key,
    required this.bookings,
    required this.fromPropBooking,
    this.conformBooking,
    this.hideAppbar,
  });

  @override
  State<HostEreciept> createState() => _HostErecieptState();
}

class _HostErecieptState extends State<HostEreciept> {
  bool exp = false;
  bool showstatusButton = false;
  bool showConformStatus = false;
  bool showCancelStatus = false;
  String? address;
  String? bookingTypeDetail;
  String? dateStart;
  String? bookingDetailType;
  String? bookingDetailMake;
  String? bookingDateStart;
  String? bookingDateEnd;
  String? subcategory;
  String? category;
  List<dynamic> bookingMetaList = [];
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
    return '${widget.bookings.currencyCode} ${_formatAmount(value)}';
  }

  void moduleBasedData({required Bookings bookings}) {
    String? bookingMeta = bookings.bookingMeta;
    String jsonItemData = bookings.itemData;
    List<dynamic> decodedData = jsonDecode(jsonItemData);
    if (bookingMeta != null) {
      bookingMetaList = json.decode(bookingMeta);
    }
    try {
      final List<BookingItemImageModel> imageList =
          widget.bookings.iteriorImage;
      imageUrls = imageList
          .map((image) => image.url?.toString() ?? '')
          .where((url) => url.isNotEmpty)
          .toList();
    } catch (e) {
      
    }
    bookingDateStart = "Booking Start";
    bookingDateEnd = "Booking end";
    category = decodedData[0]['category_name'] ?? "";
    subcategory = decodedData[0]['subcategory_name'] ?? "";
    address = decodedData[0]['address'] ?? "";
  }

  @override
  void initState() {
    super.initState();
    moduleBasedData(bookings: widget.bookings);
  }

  String _formatDateTime(String? dateString) {
    if (dateString == null || dateString.isEmpty) return "N/A";
    try {
      final DateTime dateTime = DateTime.parse(dateString);
      final DateFormat formatter = DateFormat('dd-MMM-yyyy');
      return formatter.format(dateTime).toLowerCase();
    } catch (e) {
      return dateString;
    }
  }

  CancellationReasonModel? model;

  @override
  Widget build(BuildContext context) {
    bool isMatching = isStartDateMatchingCurrentDate(widget.bookings.checkIn);

    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: widget.hideAppbar == true
          ? null
          : CustomAppBars(
              title: 'Customer Receipt',
              backgroundColor: getColorBasedOnActiveModuleId(),
              titleColor: Colors.white),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: BlocListener<MyOrderCubit, MyOrdersState>(
                listener: (context, state) {
                  if (state is AcceptSuccess) {
                    widget.bookings.statusSetter = "Confirmed";
                    showstatusButton = true;
                    setState(() {});
                  }
                },
                child: _buildReceiptContent(context),
              ),
            ),
          ),
          if (widget.bookings.userName != null &&
              widget.conformBooking == "UpComing" &&
              widget.bookings.status == "Pending" &&
              showstatusButton == false)
            _buildActionButtons(context, isMatching),
        ],
      ),
    );
  }

  Widget _buildReceiptContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Section
        _buildHeaderSection(context),

        // Booking Information Card
        _buildInfoCard(
          context,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoRow(
                  context,
                  title: "Booked by".translate(context),
                  value: widget.bookings.userName ?? "User not Found",
                  valueStyle:
                      regular2(context).copyWith(fontWeight: FontWeight.w600),
                ),
                _buildInfoRow(
                  context,
                  title: "Reservation code".translate(context),
                  value: "#${widget.bookings.token}",
                ),
              ],
            ),
            if (widget.bookings.transaction != null) ...[
              const SizedBox(height: 12),
              _buildInfoRow(
                context,
                title: "Transaction Id".translate(context),
                value: "#${widget.bookings.transaction}",
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),

        // Items Details Section
        _buildSectionTitle("Items Details".translate(context)),
        const SizedBox(height: 8),
        _buildInfoCard(
          context,
          children: [
            Text(
              widget.bookings.propTitle ?? "",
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
                  context,
                  label: "Category".translate(context),
                  value: subcategory ?? "",
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildLabelValuePair(
              context,
              label: "Location".translate(context),
              value: address ?? "",
              crossAxisAlignment: CrossAxisAlignment.start,
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (widget.bookings.userName != null) ...[
          _buildSectionTitle("User Details".translate(context)),
          const SizedBox(height: 8),
          _buildInfoCard(
            context,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildLabelValuePair(
                    context,
                    label: "Name".translate(context),
                    value: widget.bookings.userName ?? "",
                  ),
                  _buildLabelValuePair(
                    context,
                    label: "Phone".translate(context),
                    value: widget.bookings.userNumber ?? "",
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildLabelValuePair(
                context,
                label: "Email".translate(context),
                value: widget.bookings.userEmail ?? "",
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],

        _buildSectionTitle("Booking Details".translate(context)),
        const SizedBox(height: 8),
        _buildInfoCard(
          context,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildLabelValuePair(
                  context,
                  label:
                      bookingDateStart?.translate(context) ?? "Booking Start",
                  value: _formatDateTime(widget.bookings.checkIn),
                  valueStyle: regular2(context).copyWith(height: 1.4),
                  crossAxisAlignment: CrossAxisAlignment.start,
                ),
                _buildLabelValuePair(
                  context,
                  label: bookingDateEnd?.translate(context) ?? "Booking End",
                  value: _formatDateTime(widget.bookings.checkOut),
                  valueStyle: regular2(context).copyWith(height: 1.4),
                  crossAxisAlignment: CrossAxisAlignment.start,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildLabelValuePair(
              context,
              label: "Duration".translate(context),
              value: widget.bookings.totalNight == "1"
                  ? "${widget.bookings.totalNight} ${"day".translate(context)}"
                  : "${widget.bookings.totalNight} ${"days".translate(context)}",
            ),
            const SizedBox(height: 8),
            _buildLabelValuePair(
              context,
              label: "Country".translate(context),
              value: loginModel?.data?.defaultCountry ?? "",
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Billing Section
        _buildSectionTitle("Billing".translate(context)),
        const SizedBox(height: 8),
        _buildInfoCard(
          context,
          children: [
            _buildBillingRow(
              context,
              label:
                  "${"Amount".translate(context)} (${widget.bookings.totalNight} ${"days".translate(context)})",
              value: _formatCurrencyAmount(widget.bookings.basePrice),
            ),
            if (_hasAmount(widget.bookings.ivaTax)) ...[
              const SizedBox(height: 8),
              _buildBillingRow(
                context,
                label: "Tax".translate(context),
                value: _formatCurrencyAmount(widget.bookings.ivaTax),
              ),
            ],
            if (_hasAmount(widget.bookings.serviceCharge)) ...[
              const SizedBox(height: 8),
              _buildBillingRow(
                context,
                label: "Service Charge".translate(context),
                value: _formatCurrencyAmount(widget.bookings.serviceCharge),
              ),
            ],
            if (_hasAmount(widget.bookings.securityMoney)) ...[
              const SizedBox(height: 8),
              _buildBillingRow(
                context,
                label: "Security Money".translate(context),
                value: _formatCurrencyAmount(widget.bookings.securityMoney),
              ),
            ],
            if (_hasAmount(widget.bookings.cancelledCharge)) ...[
              const SizedBox(height: 8),
              _buildBillingRow(
                context,
                label: "Cancelled Charge".translate(context),
                value: _formatCurrencyAmount(widget.bookings.cancelledCharge),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),

        // Total Amount Card
        _buildHighlightCard(
          context,
          child: _buildBillingRow(
            context,
            label: "Total".translate(context),
            value: _formatCurrencyAmount(widget.bookings.total),
            labelStyle: heading3(context).copyWith(fontWeight: FontWeight.bold),
            valueStyle: heading3(context).copyWith(
              fontWeight: FontWeight.bold,
              color: getColorBasedOnActiveModuleId(),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Status Cards
        Row(
          children: [
            Expanded(
              child: _buildStatusCard(
                context,
                title: "Payment Status".translate(context),
                status: widget.bookings.paymentStatus ?? "",
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatusCard(
                context,
                title: "Booking Status".translate(context),
                status: showConformStatus
                    ? "Confirmed"
                    : showCancelStatus
                        ? "Cancelled"
                        : widget.bookings.status ?? "",
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        imageUrls.isEmpty
            ? SizedBox()
            : _buildSectionTitle(
                "Item Images".translate(context),
              ),
        const SizedBox(height: 10),
        imageUrls.isEmpty
            ? SizedBox()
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
                            border:
                                Border.all(color: notifires.getGrey4whiteColor),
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
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildHeaderSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${'Customer receipt'.translate(context)}",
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
                    widget.bookings.id.toString(),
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
                    "Date".translate(context),
                    style: regular2(context).copyWith(
                      fontSize: 11,
                      color:
                          notifires.getGrey1whiteColor.withValues(alpha: 0.6),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatDateTime(widget.bookings.createdAt),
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
                getColorBasedOnActiveModuleId().withValues(alpha: .3),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(BuildContext context,
      {required List<Widget> children}) {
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

  Widget _buildHighlightCard(BuildContext context, {required Widget child}) {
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
      child: child,
    );
  }

  Widget _buildStatusCard(BuildContext context,
      {required String title, required String status}) {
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

  Widget _buildInfoRow(
    BuildContext context, {
    required String title,
    required String value,
    TextStyle? valueStyle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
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
        ),
      ],
    );
  }

  Widget _buildLabelValuePair(
    BuildContext context, {
    required String label,
    required String value,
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
    BuildContext context, {
    required String label,
    required String value,
    TextStyle? labelStyle,
    TextStyle? valueStyle,
  }) {
    bool isTotal = label.toLowerCase().contains('total');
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

  Widget _buildActionButtons(BuildContext context, bool isMatching) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: notifires.getbgcolor,
        border: Border(
          top: BorderSide(
            color: notifires.getGrey3whiteColor.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          if (!isMatching)
            Expanded(
              child: CustomsButtons(
                text: "Cancel",
                backgroundColor: redColor,
                onPressed: () => _showCancelConfirmation(context),
              ),
            ),
          if (!isMatching) const SizedBox(width: 12),
          Expanded(
            child: CustomsButtons(
              text: "Confirm",
              backgroundColor: getColorBasedOnActiveModuleId(),
              onPressed: () => _showConfirmConfirmation(context),
            ),
          ),
        ],
      ),
    );
  }

  void _showCancelConfirmation(BuildContext context) async {
    context.read<MyOrderCubit>().getCancelReason();

    await showModalBottomSheet(
      backgroundColor: notifires.getbgcolor,
      showDragHandle: true,
      enableDrag: true,
      context: context,
      builder: (context) {
        return BlocBuilder<MyOrderCubit, MyOrdersState>(
          builder: (context, state) {
            if (state is ReasonLoading) {
              return Center(
                  child: CircularProgressIndicator(
                      color: getColorBasedOnActiveModuleId()));
            }
            if (state is CancelReasonSuccess) {
              model = state.cancellationReasonModel;
            }
            if (model == null) {
              return const SizedBox();
            }

            return CustomBottomSheet(model: model!);
          },
        );
      },
    ).then((value) async {
      if (value != null) {
        showDialog<void>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: notifires.getbgcolor,
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SizedBox(
                      height: 80,
                      child: Image.asset("assets/images/alert.png"),
                    ),
                    const SizedBox(height: 16),
                    Icon(
                      Icons.error,
                      size: 32,
                      color: getColorBasedOnActiveModuleId(),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.bookings.status == "Confirmed"
                          ? 'Your booking is confirmed. Do you still want to cancel it?'
                              .translate(context)
                          : 'Do you want to cancel this booking?'
                              .translate(context),
                      textAlign: TextAlign.center,
                      style: regular2(context),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          backgroundColor: notifires.getBoxColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.all(12),
                        ),
                        child: Text(
                          "No".translate(context),
                          style: heading3Grey1(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pop(context);
                          context.read<MyOrderCubit>().cancelOrder(
                                bookingId:
                                    "${widget.bookings.id}".translate(context),
                                cancellationReason: "$value".translate(context),
                              );
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: getColorBasedOnActiveModuleId(),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.all(12),
                        ),
                        child: Text(
                          "Yes".translate(context),
                          style:
                              heading3(context).copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      }
    });
  }

  void _showConfirmConfirmation(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: notifires.getbgcolor,
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.check_circle,
                  size: 55,
                  color: getColorBasedOnActiveModuleId(),
                ),
                const SizedBox(height: 12),
                Text(
                  'Do you want to Confirm this booking?'.translate(context),
                  textAlign: TextAlign.center,
                  style: plusJakartaMedium(context),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      backgroundColor: notifires.getBoxColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.all(12),
                    ),
                    child: Text(
                      "No".translate(context),
                      style: plusJakartaSemiBold(context),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      context.read<MyOrderCubit>().acceptOrder(
                            id: widget.bookings.id.toString(),
                          );
                      setState(() {});
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: getColorBasedOnActiveModuleId(),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.all(12),
                    ),
                    child: Text(
                      "Yes".translate(context),
                      style: plusJakartaSemiBold(context).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
