class Config {
 
  /// Add your Google Maps API Key
  static const String googleKey = "ADD_YOUR_GOOGLE_MAPS_API_KEY";

  /// Add your OneSignal App ID
  static const String oneSiginalAppId = "ADD_YOUR_ONESIGNAL_APP_ID";

  ///  API Base Domain
  static const String baseDomain = 'https://your-domain.com';
  static const String publishableKey = 'ADD_YOUR_PUBLISHABLE_KEY';

  // Do not change any code below this line. ==================================================
  static const String version = '/api/v1/';
  static const String bearerVersion = '/api/';
  static const String baseUrl = '$baseDomain$version';
  static const String baseUrlForBearer = '$baseDomain$bearerVersion';
  static const String generateToken = 'generate-token';
  static const String registerUser = 'user-register';
  static const String socialLogin = 'social-login';
  static const String verifyResetToken = 'verify-reset-token';
  static const String featuredItems = 'featured-items';
  static const String userEmailLogin = 'user-email-login';
  static const String forgotPassword = 'forgot-password';
  static const String resetPassword = 'reset-password';
  static const String userLogin = 'user-login';
  static const String userLogout = 'user-logout';
  static const String otpVerification = 'otp-verification';
  static const String resendOtp = 'resend-otp';
  static const String resendToken = 'resend-token';
  static const String homeDataApi = 'home-data';
  static const String relatedProducts = 'related-products';
  static const String slider = 'sliders';
  static const String getItemRules = 'get-item-rules';
  static const String mostViewedItems = 'most-viewed-items';
  static const String yourLocation = 'your-locations';
  static const String checkBookingAvailability = 'check-booking-availability';
  static const String itemBookingDate = 'item-booking-date';
  static const String addtowishlist = 'add-to-wishlist';
  static const String getWishlist = 'get-wishlist';
  static const String removeToWishlist = 'remove-from-wishlist';
  static const String checkCouponCode = 'check-coupon';
  static const String bookItem = 'book-item';
  static const String getgeneralSettings = 'get-general-settings';
  static const String bookingpaymentsuccess = 'booking-payment-success';
  static const String getItemsByLocation = 'get-items-by-location';
  static const String features = 'features';
  static const String itemsType = 'get-all-categories';
  static const String itemSearch = 'item-search';
  static const String staticPage = 'static-page';
  static const String getmessages = 'get-messages';
  static const String conversations = 'conversations';
  static const String upcommingRecord = 'booking-record';
  static const String vendorbookingRecord = 'vendor-booking-record';
  static const String editProfile = 'edit-profile';
  static const String uploadProfileImage = 'upload-profile-image';
  static const String myItems = 'my-items';
  static const String hostDashBoard = 'get-vendor-dashboard-record';
  static const String insertItem = 'insert-item';
  static const String editItem = 'edit-item';
  static const String getCancellationPolicies = 'get-cancellation-policies';
  static const String deleteItem = 'delete-item';
  static const String getCancelReasons = 'get-cancel-reasons';
  static const String cancelBookingByUser = 'cancel-booking-by-user';
  static const String cancelBookingByHost = 'cancel-booking-by-host';
  static const String confirmBookingByHost = 'confirm-booking-by-host';
  static const String getUserThreads = 'get-user-threads';
  static const String createSupportTicket = 'create-support-ticket';
  static const String replyToSupportTicket = 'reply-to-support-ticket';
  static const String getReplyThreads = 'get-reply-threads';
  static const String giveReviewByUser = 'give-review-by-user';
  static const String giveReviewByHost = 'give-review-by-host';
  static const String checkMobileNumber = 'check-mobile-number';
  static const String changeMobileNumber = 'change-mobile-number';
  static const String getItemPrices = 'get-item-prices';
  static const String getUserWallet = 'get-user-wallet';
  static const String updatePassword = 'update-password';
  static const String fcmUpdate = 'fcm-update';
  static const String getItemReviews = 'get-item-reviews';
  static const String closeSupportTicket = 'close-support-ticket';
  static const String deleteAccount = 'deleteAccount';
  static const String getVendorWallet = 'get-vendor-wallet';
  static const String getVendorWalletTransactions =
      'get-vendor-wallet-transactions';
  static const String getPayoutTransactions = 'get-payout-transactions';
  static const String insertPayout = 'insert-payout';
  static const String getUserWalletTransactions =
      'get-user-wallet-transactions';
  static const String getUserProfile = 'get-user-profile';
  static const String getVendorItemReviews = 'get-vendor-item-reviews';
  static const String getUseritems = 'get-user-items';
  static const String insertBankAccount = 'insert-bank-account';
  static const String getBankAccount = 'get-bank-account';
  static const String checkEmail = 'check-email';
  static const String changeEmail = 'change-email';
  static const String resendTokenEmailChange = 'resend-token-email-change';
  static const String addEditItemImage = 'add-update-item-image';
  static const String addEditCalender = 'add-edit-calender';
  static const String getItemDates = 'get-item-dates';
  static const String getCategories = 'get-categories';
  static const String getItemsByItemType = 'get-items-by-item-type';
  static const String getBookableCategories = 'get-categories-data';
  static const String nearbyItems = 'near-by-items';
  static const String getHostStatus = 'get-host-status';
  static const String putHostRequest = 'put-host-request';
  static const String getCurrencyDetails = 'get-currency-details';
  static const String getHomeData = 'home-data';
  static const String getItemsByCategory = 'get-items-by-category';
  static const String getRentalAgreement = 'get-rental-agreement';
  static const String updateItemDeliveredStatus =
      'update-item-delivered-status';
  static const String updateItemReceivedStatus = 'update-item-received-status';
  static const String updateItemReturnedStatus = 'update-item-returned-status';
  static const String getVendorEarings = 'get-vendor-earings';
  static const String uploadSignature = 'upload-digital-signature';
  static const String getDigitalSingnature = 'get-digital-signature';
  static const String addInteriorImage = 'upload-per-booking-images';
  static const String getPayoutType = 'get-payout-types';
  static const String getPayoutMethod = 'get-payout-methods';
  static const String addPaymentMethod = 'update-payout-method';
}
