import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/profile/vendor_review_cubit.dart';

import '../../../../../core/utils/common_widgets.dart';
import '../../../../../core/utils/theme/project_colors.dart';
import '../../../../../core/utils/theme/theme_style.dart';
import '../../../../../core/utils/translate.dart';
import '../../../../../domain/entities/get_vendor_items_reviews.dart';
 import '../../../../widgets/user/shimmer_widget.dart';

class PublicProfileReviewScreen extends StatefulWidget {
  final String? userId;
  final String? name;

  const PublicProfileReviewScreen({
    super.key,
    this.userId,
    this.name,
  });

  @override
  State<PublicProfileReviewScreen> createState() =>
      _PublicProfileReviewScreenState();
}

class _PublicProfileReviewScreenState extends State<PublicProfileReviewScreen> {
  final RefreshController _refreshController = RefreshController();
  final List<Reviews> _reviews = [];

  num _offset = 0;
  bool _isInitialLoading = true;
  bool _isRefreshing = false;
  bool _isLoadingMore = false;
  String? _initialError;

  bool get _canLoadMore => _offset != -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchInitialReviews());
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  void _fetchInitialReviews() {
    _offset = 0;
    context.read<VendorReviewCubit>().getVendorReviews(
          userId: widget.userId,
          offset: '0',
        );
  }

  void _onRefresh() {
    if (_isRefreshing || _isLoadingMore) return;
    _isRefreshing = true;
    _initialError = null;
    context.read<VendorReviewCubit>().getVendorReviews(
          userId: widget.userId,
          offset: '0',
        );
  }

  void _onLoading() {
    if (_isInitialLoading || _isRefreshing || _isLoadingMore || !_canLoadMore) {
      _refreshController.loadComplete();
      return;
    }

    _isLoadingMore = true;
    context.read<VendorReviewCubit>().getVendorReviews(
          userId: widget.userId,
          offset: _offset.toString(),
        );
  }

  void _handleSuccess(GetVendorItemsReviews response) {
    final incomingReviews = response.data?.reviews ?? [];

    if (_isRefreshing || _isInitialLoading) {
      _reviews
        ..clear()
        ..addAll(incomingReviews);
    } else {
      for (final review in incomingReviews) {
        if (!_containsReview(review)) _reviews.add(review);
      }
    }

    _offset = response.data?.offset ?? -1;
    _initialError = null;
    _isInitialLoading = false;

    if (_isRefreshing) {
      _refreshController.refreshCompleted();
      _refreshController.resetNoData();
    }
    if (_isLoadingMore) {
      _canLoadMore
          ? _refreshController.loadComplete()
          : _refreshController.loadNoData();
    }

    _isRefreshing = false;
    _isLoadingMore = false;
    if (mounted) setState(() {});
  }

  void _handleFailure(String error) {
    if (_isRefreshing) _refreshController.refreshFailed();
    if (_isLoadingMore) _refreshController.loadFailed();

    _isRefreshing = false;
    _isLoadingMore = false;

    if (_isInitialLoading && _reviews.isEmpty) {
      _initialError = error;
      _isInitialLoading = false;
      if (mounted) setState(() {});
      return;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(error),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  bool _containsReview(Reviews review) {
    return _reviews.any(
      (item) =>
          item.itemId == review.itemId &&
          item.guestResponse?.guestId == review.guestResponse?.guestId &&
          item.createdAt == review.createdAt,
    );
  }

  void _showFullReviewBottomSheet(Reviews review) {
    final guest = review.guestResponse;
    final host = review.hostResponse;
    final hostMessage = host?.hostMessage?.toString().trim() ?? '';
    final accent = getColorBasedOnActiveModuleId();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: .72,
          minChildSize: .46,
          maxChildSize: .94,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: notifires.getbgcolor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Center(
                            child: Container(
                              width: 44,
                              height: 5,
                              decoration: BoxDecoration(
                                color: notifires.getGrey4whiteColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        Material(
                          color: notifires.getBoxColor,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.pop(sheetContext),
                            child: const SizedBox(
                              height: 38,
                              width: 38,
                              child: Icon(Icons.close_rounded, size: 20),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Review details'.translate(context),
                            style: heading2Grey1(context).copyWith(
                              fontSize: 23,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: _cardDecoration(
                              borderColor: accent.withValues(alpha: .16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildPersonHeader(
                                  image: guest?.guestProfile,
                                  name: guest?.guestName?.toString() ?? '',
                                  rating: _parseRating(guest?.guestRating),
                                  date: review.createdAt,
                                  avatarSize: 54,
                                ),
                                if (review.itemName?.trim().isNotEmpty ==
                                    true) ...[
                                  const SizedBox(height: 15),
                                  _buildItemChip(review.itemName!),
                                ],
                                Stack(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        left: 10,
                                        top: 17,
                                      ),
                                      child: Text(
                                        guest?.guestMessage ?? '',
                                        style: plusJakartaRegular(context)
                                            .copyWith(
                                          color: notifires.getGrey2whiteColor,
                                          fontSize: 15,
                                          height: 1.65,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (hostMessage.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                Container(
                                  height: 34,
                                  width: 34,
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: .1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.reply_rounded,
                                    color: accent,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Host Reply'.translate(context),
                                  style: heading3Grey1(context).copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: _cardDecoration(
                                color: accent.withValues(alpha: .06),
                                borderColor: accent.withValues(alpha: .15),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildPersonHeader(
                                    image: host?.hostProfile,
                                    name: host?.hostName?.toString() ?? '',
                                    rating: _parseRating(host?.hostRating),
                                    avatarSize: 46,
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    hostMessage,
                                    style: plusJakartaRegular(context).copyWith(
                                      color: notifires.getGrey2whiteColor,
                                      fontSize: 14.5,
                                      height: 1.55,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: AppBar(
        backgroundColor: notifires.getbgcolor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 58,
        leadingWidth: 56,
        titleSpacing: 2,
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${widget.name ?? ''}'s ${'Reviews'.translate(context)}",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: heading2Grey1(context).copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (_reviews.isNotEmpty)
                Text(
                  '${_reviews.length} ${'Reviews'.translate(context)}',
                  style: regular(context).copyWith(
                    color: notifires.getGrey3whiteColor,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
        ),
        leading: _buildAppBarBackButton(),
      ),
      body: BlocConsumer<VendorReviewCubit, VendorReviewState>(
        listener: (context, state) {
          if (state is VendorReviewSuccessState) {
            _handleSuccess(state.getVendorItemsReviews);
          } else if (state is VendorReviewFailureState) {
            _handleFailure(state.error);
          }
        },
        builder: (context, state) {
          if (_isInitialLoading && _reviews.isEmpty) {
            return _buildInitialShimmer();
          }
          if (_initialError != null && _reviews.isEmpty) {
            return _buildErrorState();
          }

          return SmartRefresher(
            controller: _refreshController,
            enablePullDown: true,
            enablePullUp: _reviews.isNotEmpty && _canLoadMore,
            onRefresh: _onRefresh,
            onLoading: _onLoading,
            header: WaterDropMaterialHeader(
              color: Colors.white,
              backgroundColor: getColorBasedOnActiveModuleId(),
            ),
            footer: CustomFooter(
              builder: (context, mode) => _buildRefreshFooter(mode),
            ),
            child: _isRefreshing
                ? _buildRefreshShimmer()
                : _reviews.isEmpty
                    ? _buildEmptyState()
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                        itemCount: _reviews.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          return _buildReviewCard(_reviews[index]);
                        },
                      ),
          );
        },
      ),
    );
  }

  Widget _buildReviewCard(Reviews review) {
    final guest = review.guestResponse;
    final message = guest?.guestMessage?.trim() ?? '';
    final accent = getColorBasedOnActiveModuleId();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showFullReviewBottomSheet(review),
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: _cardDecoration(
            borderColor: accent.withValues(alpha: .14),
            shadow: true,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPersonHeader(
                image: guest?.guestProfile,
                name: guest?.guestName?.toString() ?? '',
                rating: _parseRating(guest?.guestRating),
                date: review.createdAt,
              ),
              if (review.itemName?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 14),
                _buildItemChip(review.itemName!),
              ],
              const SizedBox(height: 15),
              Text(
                message,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: plusJakartaRegular(context).copyWith(
                  color: notifires.getGrey2whiteColor,
                  fontSize: 14.5,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    'Read full review'.translate(context),
                    style: regular(context).copyWith(
                      color: accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: accent,
                    size: 16,
                  ),
                  const Spacer(),
                  if (review.hostResponse?.hostMessage
                          ?.toString()
                          .trim()
                          .isNotEmpty ==
                      true)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: .09),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.reply_rounded, color: accent, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            'Host replied'.translate(context),
                            style: regular(context).copyWith(
                              color: accent,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPersonHeader({
    required String? image,
    required String name,
    required double rating,
    String? date,
    double avatarSize = 50,
  }) {
    final accent = getColorBasedOnActiveModuleId();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          height: avatarSize,
          width: avatarSize,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: accent.withValues(alpha: .5),
              width: 1.5,
            ),
          ),
          child: ClipOval(child: myNetworkImageFillBox(image)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: heading3Grey1(context).copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  RatingBarIndicator(
                    rating: rating,
                    itemCount: 5,
                    itemSize: 16,
                    itemBuilder: (_, __) =>
                        Icon(Icons.star_rounded, color: appyellow),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    rating.toStringAsFixed(1),
                    style: regular(context).copyWith(
                      color: notifires.getGrey2whiteColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (date?.isNotEmpty == true)
          Container(
            constraints: const BoxConstraints(maxWidth: 105),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              date!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: regular(context).copyWith(
                color: accent,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildItemChip(String itemName) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: notifires.getGrey5whiteColor.withValues(alpha: .35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 15,
            color: notifires.getGrey3whiteColor,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              itemName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: regular(context).copyWith(
                color: notifires.getGrey2whiteColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInitialShimmer() {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
      itemCount: 4,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, __) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: SizedBox(height: 190, child: shimmerContainer()),
        );
      },
    );
  }

  Widget _buildRefreshShimmer() {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
      itemCount: 4,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, __) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: SizedBox(height: 190, child: shimmerContainer()),
        );
      },
    );
  }

  Widget _buildAppBarBackButton() {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 12),
      child: Center(
        child: Material(
          color: notifires.getBoxColor,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.maybePop(context),
            child: SizedBox(
              height: 38,
              width: 38,
              child: Icon(
                Icons.arrow_back_rounded,
                size: 20,
                color: notifires.getwhiteblackColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _buildStateContent(
            icon: Icons.rate_review_outlined,
            title: 'No reviews yet'.translate(context),
            message: 'New reviews will appear here.'.translate(context),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return _buildStateContent(
      icon: Icons.cloud_off_outlined,
      title: 'Unable to load reviews'.translate(context),
      message: _initialError ?? '',
      action: FilledButton.icon(
        onPressed: () {
          setState(() {
            _isInitialLoading = true;
            _initialError = null;
          });
          _fetchInitialReviews();
        },
        style: FilledButton.styleFrom(
          backgroundColor: getColorBasedOnActiveModuleId(),
        ),
        icon: const Icon(Icons.refresh_rounded, size: 19),
        label: Text('Retry'.translate(context)),
      ),
    );
  }

  Widget _buildStateContent({
    required IconData icon,
    required String title,
    required String message,
    Widget? action,
  }) {
    final accent = getColorBasedOnActiveModuleId();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 76,
              width: 76,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: .1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: accent, size: 34),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: heading3Grey1(context).copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              message,
              textAlign: TextAlign.center,
              style: regular2(context).copyWith(
                color: notifires.getGrey3whiteColor,
                height: 1.4,
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: 18),
              action,
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRefreshFooter(LoadStatus? mode) {
    if (mode == LoadStatus.loading) {
      return Center(
        child: SizedBox(
          height: 22,
          width: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            color: getColorBasedOnActiveModuleId(),
          ),
        ),
      );
    }
    if (mode == LoadStatus.failed) {
      return Center(
        child: Text(
          'Tap to retry'.translate(context),
          style: regular(context).copyWith(
            color: notifires.getGrey3whiteColor,
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  BoxDecoration _cardDecoration({
    Color? color,
    Color? borderColor,
    bool shadow = false,
  }) {
    return BoxDecoration(
      color: color ?? notifires.getBoxColor,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(
        color:
            borderColor ?? notifires.getGrey5whiteColor.withValues(alpha: .45),
      ),
      boxShadow: shadow
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: .06),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ]
          : null,
    );
  }

  double _parseRating(String? value) {
    return (double.tryParse(value ?? '') ?? 0).clamp(0, 5).toDouble();
  }
}
