import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/single_child_widget.dart';

import 'package:unibooker_classify/data/repositories/auth/auth_repository.dart';

import 'package:unibooker_classify/data/repositories/common_use/static_pages_repository.dart';
import 'package:unibooker_classify/data/repositories/user/user_profile_repository.dart';
import 'package:unibooker_classify/data/repositories/common_use/wallet_repository.dart';
import 'package:unibooker_classify/data/repositories/user/wishlist_repository.dart';
import 'package:unibooker_classify/data/repositories/seller/payment_repositories.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/localizations_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/profile/change_email_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/profile/change_phone_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/profile/profile_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/profile/review_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/profile/user_profile_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/profile/vendor_review_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/staticPage/static_pages_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/booking/add_booking_image_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/booking/book_item_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/booking/booking_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/booking/booking_payment_success_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/booking/get_booking_data_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/check_availability/check_availability_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/items/related_items_cubit.dart';

import '../data/repositories/common_use/edit_profile_repository.dart';
import '../data/repositories/user/booking_repository.dart';
import '../data/repositories/user/category_repository.dart';
import '../data/repositories/user/check_availability_repository.dart';
import '../data/repositories/user/home_repository.dart';
import '../data/repositories/user/item_repository.dart';
import '../data/repositories/user/search_repository.dart';
import '../data/repositories/seller/home_repositories.dart';
import '../data/repositories/seller/items_repositories.dart';
import '../data/repositories/seller/my_account_repositories.dart';
import '../data/repositories/seller/order_repositories.dart';
import '../data/repositories/seller/search_repositories.dart';
import '../presentation/cubits/auth/apple_login_cubit.dart';
import '../presentation/cubits/auth/change_password_cubit.dart';
import '../presentation/cubits/auth/delete_account_cubit.dart';
import '../presentation/cubits/auth/forget_password_cubit.dart';
import '../presentation/cubits/auth/google_login_cubit.dart';
import '../presentation/cubits/auth/login_cubits.dart';
import '../presentation/cubits/auth/logout_cubit.dart';
import '../presentation/cubits/auth/otp_cubits.dart';
import '../presentation/cubits/auth/resend_otp_cubits.dart';
import '../presentation/cubits/auth/reset_password_cubits.dart';
import '../presentation/cubits/auth/signup_cubits.dart';

import '../presentation/cubits/user/home/bottom_bar_cubit.dart';
import '../presentation/cubits/user/home/category_cubit.dart';
import '../presentation/cubits/user/home/currency_detail_cubit.dart';
import '../presentation/cubits/user/home/general_cubit.dart';
import '../presentation/cubits/user/home/home_cubit.dart';
import '../presentation/cubits/user/home/location_cubit.dart';
import '../presentation/cubits/user/items/items_cubit.dart';
import '../presentation/cubits/user/items/wishlist_cubit.dart';
import '../presentation/cubits/user/search/search_cubit.dart';
import '../presentation/cubits/user/search/search_variable_cubit.dart';
import '../presentation/cubits/user/wallet/wallet_cubit.dart';
import '../presentation/cubits/user/wishlist/add_to_wishlist_cubit.dart';
import '../presentation/cubits/seller/add_items/add_items_cubit.dart';
import '../presentation/cubits/seller/add_items/amenities_cubit.dart';
import '../presentation/cubits/seller/add_items/edit_items_cubit.dart';
import '../presentation/cubits/seller/add_items/upload_image_cubit.dart';
import '../presentation/cubits/seller/auth/check_host_status_cubit.dart';
import '../presentation/cubits/seller/auth/request_to_become_host_cubit.dart';
import '../presentation/cubits/seller/calendar/calendar_cubit.dart';
import '../presentation/cubits/seller/home/dash_board_cubit.dart';
import '../presentation/cubits/seller/host_search/host_search_cubit.dart';
import '../presentation/cubits/seller/my_account/add_bank_cubit.dart';
import '../presentation/cubits/seller/my_account/host_wallet_cubit.dart';
import '../presentation/cubits/seller/my_account/payment_methods_cubit.dart';
import '../presentation/cubits/seller/orders/orders_cubit.dart';
import '../presentation/cubits/seller/orders/signature_cubit.dart';
import '../presentation/cubits/seller/wallet/earning_cubit.dart';
import '../presentation/cubits/seller/wallet/payout_cubit.dart';
import '../presentation/cubits/seller/wallet/wallet_cubit.dart';

class RegisterCubits {
  List<SingleChildWidget> providers = [
    BlocProvider(create: (context) => AuthLoginCubit(AuthRepository())),
    BlocProvider(create: (context) => AuthSignUpCubit(AuthRepository())),
    BlocProvider(create: (context) => OtpCubits(AuthRepository())),
    BlocProvider(create: (context) => ForgetPasswordCubits(AuthRepository())),
    BlocProvider(create: (context) => ResetPasswordCubits(AuthRepository())),
    BlocProvider(create: (context) => ResendOtpCubits(AuthRepository())),
    BlocProvider(
        create: (context) => HomeDataCubit(
              HomeRepository(),
            )),
    BlocProvider(create: (context) => RelatedItemCubit(HomeRepository())),
    BlocProvider(create: (context) => ItemsCubit(ItemRepository())),
    BlocProvider(create: (context) => HitCubit()),
    BlocProvider(create: (context) => LocationCubit(ItemRepository())),
    BlocProvider(create: (context) => WishlistCubit(WishlistRepository())),
    BlocProvider(create: (context) => CategoryCubit(CategoryRepository())),
    BlocProvider(create: (context) => SearchCubit(SearchRepository())),
    BlocProvider(create: (context) => SearchVariablesCubit()),
    BlocProvider(create: (context) => BookingCubit(BookingRepository())),
    BlocProvider(create: (context) => BookingImageCubit(BookingRepository())),
    BlocProvider(create: (context) => AvailableDatesPriceCubit()),
    BlocProvider(create: (_) => TempWidgetCubit()),
    BlocProvider(
        create: (context) => CheckAvailabilityCubit(
            CheckAvailabilityRepository(),
            AvailableDatesCubit(),
            AvailableDatesPriceCubit())),
    BlocProvider(create: (context) => StartDateCubit()),
    BlocProvider(create: (context) => EndDateCubit()),
    BlocProvider(create: (context) => SelectedStartTimeCubit()),
    BlocProvider(create: (context) => SelectedEndTimeCubit()),
    BlocProvider(create: (context) => AvailableDatesCubit()),
    BlocProvider(
        create: (context) => CheckDateApiCubit(CheckAvailabilityRepository())),
    BlocProvider(
        create: (context) => ChangeEmailCubit(EditProfileRepository())),
    BlocProvider(
        create: (context) => ChangePhoneCubit(EditProfileRepository())),
    BlocProvider(create: (context) => GetBookingDataCubit(BookingRepository())),
    BlocProvider(create: (context) => BookItemCubit(BookingRepository())),
    BlocProvider(
        create: (context) => BookingPaymentSuccessCubit(BookingRepository())),
    BlocProvider(create: (context) => BottomBarCubit()),
    BlocProvider(create: (context) => BookingTapCubit()),
    BlocProvider(create: (context) => AddToWishlistCubit(WishlistRepository())),
    BlocProvider(create: (context) => SetCountryCubit()),
    BlocProvider(create: (_) => UserProfileCubit(UserProfileRepository())),
    BlocProvider(create: (context) => CurrencyDetailCubit(HomeRepository())),
    BlocProvider(
        create: (context) => StaticPagesCubit(StaticPagesRepository())),
    BlocProvider(create: (context) => UserWalletDataCubit(WalletRepository())),
    BlocProvider(
        create: (context) => UserWalletTransactionsCubit(WalletRepository())),
    BlocProvider(create: (context) => ChangePasswordCubit(AuthRepository())),
    BlocProvider(create: (context) => GeneralCubit(HomeRepository())),
    BlocProvider(create: (context) => ReviewCubit(EditProfileRepository())),
    BlocProvider(
        create: (context) => VendorReviewCubit(EditProfileRepository())),
    BlocProvider(create: (context) => CurrentStatusCubit()),
    BlocProvider(create: (context) => NextStartTimeCubit()),
    BlocProvider(create: (context) => AvailableSlotsCubit()),
    BlocProvider(create: (context) => UserCubit()),
    BlocProvider(create: (context) => MyProfileCubit(EditProfileRepository())),
    BlocProvider(create: (context) => DeleteAccountCubit(AuthRepository())),
    BlocProvider(create: (context) => LanguageCubit()),
    BlocProvider(create: (context) => GoogleLoginCubit(AuthRepository())),
    BlocProvider(create: (context) => AppleLoginCubit(AuthRepository())),
    BlocProvider(create: (context) => AuthLoginCubit(AuthRepository())),
    BlocProvider(create: (context) => AuthSignUpCubit(AuthRepository())),
    BlocProvider(create: (context) => ForgetPasswordCubits(AuthRepository())),
    BlocProvider(
        create: (context) => RequestToBecomeHostCubit(AuthRepository())),
    BlocProvider(create: (context) => BottomBarCubit()),
    BlocProvider(create: (context) => DashBoardCubit(HomeRepositories())),
    BlocProvider(create: (context) => HostSearchCubit(SearchRepositories())),
    BlocProvider(create: (context) => HostWalletCubit(MyAccountRepositories())),
    BlocProvider(create: (context) => AddBankCubits(MyAccountRepositories())),
    BlocProvider(
        create: (context) => PaymentMethodCubits(MyAccountRepositories())),
    BlocProvider(
        create: (context) => StaticPagesCubit(StaticPagesRepository())),
    BlocProvider(create: (context) => MyOrderCubit(OrderRepositories())),
    BlocProvider(create: (context) => SignatureCubit(OrderRepositories())),
    BlocProvider(create: (context) => AddItemCubit(ItemsRepositories())),
    BlocProvider(create: (context) => AmenitiesListCubit()),
    BlocProvider(create: (context) => CategoryIdCubit()),
    BlocProvider(create: (context) => SubcategoryIdCubit()),
    BlocProvider(create: (context) => MetaDataMap()),
    BlocProvider(create: (context) => AddItemMap()),
    BlocProvider(create: (context) => CancellationPoliciesCubit()),
    BlocProvider(create: (context) => AddRulesCubit()),
    BlocProvider(create: (context) => HostIdCubit()),
    BlocProvider(create: (context) => AddImageCubit(ItemsRepositories())),
    BlocProvider(create: (context) => AmenitiesDataCubit(ItemsRepositories())),
    BlocProvider(create: (context) => CalendarCubit(ItemsRepositories())),
    BlocProvider(create: (context) => ItemDataMap()),
    BlocProvider(create: (context) => EditItemMap()),
    BlocProvider(create: (context) => EditMetaDataMap()),
    BlocProvider(create: (context) => UpdateCheckCubit()),
    BlocProvider(create: (context) => LogoutCubit()),
    BlocProvider(create: (context) => LocationListCubit()),
    BlocProvider(create: (context) => DateMap()),
    BlocProvider(create: (context) => LanguageCubit()),
    BlocProvider(create: (context) => CheckHostStatusCubit(AuthRepository())),
    BlocProvider(create: (context) => IsHostModeCubit()),
    BlocProvider(create: (context) => MinSearchPriceCubit()),
    BlocProvider(create: (context) => MaxSearchPriceCubit()),
    BlocProvider(create: (context) => ItemTypeActive()),
    BlocProvider(create: (context) => BeacomeHostActive()),
    BlocProvider(create: (context) => PopularLocationActive()),
    BlocProvider(create: (context) => AppUserDigitalSignatureActive()),
    BlocProvider(create: (context) => AppUserKycActive()),
    BlocProvider(create: (context) => AppMostViewedActive()),
    BlocProvider(create: (context) => AppMostSearchedActive()),
    BlocProvider(create: (context) => AppFreshRecommedationActive()),
    BlocProvider(create: (context) => UserTokenCubit()),
    BlocProvider(create: (context) => EarningCubit(PaymentRepository())),
    BlocProvider(
        create: (context) => WalletTransactionsCubit(PaymentRepository())),
    BlocProvider(create: (context) => WalletDataCubit(PaymentRepository())),
    BlocProvider(
        create: (context) => PayoutTransactionCubit(PaymentRepository())),
    BlocProvider(create: (context) => AmountPayoutCubit(PaymentRepository())),
  ];
}
