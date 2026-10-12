import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/auth/logout_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/profile/profile_cubit.dart';
import 'package:unibooker_classify/presentation/cubits/user/home/general_cubit.dart';
import 'package:unibooker_classify/presentation/screens/seller/wallet/payment_methods_screen.dart';
import '../../../../app/routes.dart';
import '../../../../core/extensions/workspace.dart';
import '../../../../core/services/data_store.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../cubits/auth/otp_cubits.dart';
import '../../../cubits/user/home/bottom_bar_cubit.dart';
import '../../../cubits/seller/auth/check_host_status_cubit.dart';
import '../../../widgets/user/project_bar.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';
import '../../user/bookings/my_booking_screen.dart';
import '../../user/payment_screen/wallet_screen.dart';
import '../../seller/orders/orders_screen.dart';
import '../../seller/request_admin_to_become_host.dart';
import '../../seller/switch_splash_screen.dart';
import 'my_profile_screen.dart';
import 'setting_screen.dart';
import 'static_page_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  String appVersion = "";

  @override
  void initState() {
    super.initState();
    if (token.isEmpty) {
      return;
    }
    getAppVersion();
    context.read<UserCubit>().updateName(
        "${loginModel?.data?.firstName ?? ''} ${loginModel?.data?.lastName ?? ''}"
            .trim());
    context.read<UserCubit>().updateImage("$myImage");
    context.read<SetCountryCubit>().setCountry(
        dialCode: loginModel?.data?.phoneCountry ?? "+91",
        countryCode: loginModel?.data?.defaultCountry?.toString() ?? "IN");
  }

  Future<void> getAppVersion() async {
    final info = await PackageInfo.fromPlatform();

    setState(() {
      appVersion = info.version;
    });
  }

  @override
  Widget build(BuildContext context) {
    final notifires = Provider.of<ColorNotifires>(context);

    if (showerrorWhenloginwithOtherDevice == "The selected token is invalid." ||
        showerrorWhenloginwithOtherDevice == "token not match") {
      return Scaffold(body: Center(child: showTokenExpirePlease(context)));
    }

    if (token.isEmpty) {
      return Scaffold(
          backgroundColor: notifires.getbgcolor,
          body: Center(child: notLoginWidget(context)));
    }

    return Scaffold(
      appBar: CustomAppBars(
        title: "My Account",
        backgroundColor: getColorBasedOnActiveModuleId(),
        titleColor: whiteColor,
        onBackButtonPressed: () =>
            context.read<BottomBarCubit>().changeTabIndex(0),
      ),
      backgroundColor: notifires.getbgcolor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 5),
              _buildProfileSection(context, notifires),
              const SizedBox(height: 16),
              _buildSectionCard(
                context,
                notifires,
                title: "Bookings".translate(context),
                icon: Icons.event_note_outlined,
                children: [
                  _buildBookingTile(context),
                ],
              ),
              _buildSectionCard(
                context,
                notifires,
                title: "Account Setting".translate(context),
                icon: Icons.tune_rounded,
                children: [
                  _buildAccountSettings(context),
                ],
              ),
              _buildSectionCard(
                context,
                notifires,
                title: "Support".translate(context),
                icon: Icons.support_agent_outlined,
                children: [
                  _buildSupportSection(context),
                ],
              ),
              _buildLogoutSection(context, notifires),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  "${"Version".translate(context)} $appVersion",
                  style: plusJakartaRegular(context),
                ),
              ),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSection(BuildContext context, ColorNotifires notifires) {
    return BlocBuilder<OtpCubits, OtpVerifyState>(builder: (context, state) {
      return BlocBuilder<UserCubit, UserState>(builder: (context, state) {
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .08),
                blurRadius: 20,
                offset: const Offset(0, 8),
                spreadRadius: -4,
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => goTo(MyProfile()),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      getColorBasedOnActiveModuleId().withValues(alpha: .12),
                      getColorBasedOnActiveModuleId().withValues(alpha: .06),
                      Colors.white.withValues(alpha: .02),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .15),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Section

                    // Main Profile Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildProfileAvatar(context, state),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildProfileInfo(context, state, notifires),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Mode Action Section
                    _buildProfileActions(context),
                  ],
                ),
              ),
            ),
          ),
        );
      });
    });
  }

  Widget _buildProfileAvatar(BuildContext context, UserState state) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: getColorBasedOnActiveModuleId().withValues(alpha: .25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  getColorBasedOnActiveModuleId(),
                  getColorBasedOnActiveModuleId().withValues(alpha: .6),
                ],
              ),
            ),
            child: ClipOval(
              child: SizedBox(
                height: 80,
                width: 80,
                child: myNetworkImageFitWidth(
                  state.myImage,
                  BoxFit.cover,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: getColorBasedOnActiveModuleId(),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 2,
                ),
              ),
              child: const Icon(
                Icons.edit,
                size: 12,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileInfo(
      BuildContext context, UserState state, ColorNotifires notifires) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                state.name,
                style: robotoBold(context).copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: notifires.getPureBlackWhiteColor,
                  letterSpacing: -0.3,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: getColorBasedOnActiveModuleId().withValues(alpha: .12),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: getColorBasedOnActiveModuleId().withValues(alpha: .3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.verified,
                    size: 14,
                    color: getColorBasedOnActiveModuleId(),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    "Verified".translate(context),
                    style: robotoMedium(context).copyWith(
                      fontSize: 11,
                      color: getColorBasedOnActiveModuleId(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        // const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              Icons.email_outlined,
              size: 14,
              color: notifires.getPureBlackWhiteColor.withValues(alpha: .6),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                loginModel?.data?.email ?? "",
                style: robotoRegular(context).copyWith(
                  fontSize: 12,
                  color: notifires.getPureBlackWhiteColor.withValues(alpha: .7),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        SizedBox(height: 6),
        (loginModel?.data?.phone == null || loginModel?.data?.phone == "")
            ? SizedBox()
            : Row(
                children: [
                  Icon(
                    Icons.call,
                    size: 14,
                    color:
                        notifires.getPureBlackWhiteColor.withValues(alpha: .6),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      "${loginModel?.data?.phoneCountry ?? ""} ${loginModel?.data?.phone ?? ""}",
                      style: robotoRegular(context).copyWith(
                        fontSize: 12,
                        color: notifires.getPureBlackWhiteColor
                            .withValues(alpha: .7),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              )
      ],
    );
  }

  Widget _buildProfileActions(BuildContext context) {
    return BlocListener<CheckHostStatusCubit, CheckHostStatusState>(
      listener: (context, state) async {
        if (state is CheckHostStatusLoading) Widgets.showLoader(context);
        if (state is CheckHostStatusSuccess) {
          Widgets.hideLoder(context);
          _handleHostStatus(context, state);
        }
        if (state is CheckHostStatusFailure) Widgets.hideLoder(context);
      },
      child: context.read<BeacomeHostActive>().state.value == "Active"
          ? Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: getColorBasedOnActiveModuleId().withValues(alpha: .15),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: getColorBasedOnActiveModuleId()
                              .withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          context.read<IsHostModeCubit>().state
                              ? Icons.workspace_premium_outlined
                              : Icons.person_outline,
                          size: 18,
                          color: getColorBasedOnActiveModuleId(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.read<IsHostModeCubit>().state
                                ? "Host Mode".translate(context)
                                : "User Mode".translate(context),
                            style: robotoSemiBold(context).copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.read<IsHostModeCubit>().state
                                ? "Access host features".translate(context)
                                : "Switch to host mode".translate(context),
                            style: robotoRegular(context).copyWith(
                              fontSize: 11,
                              color: notifires.getGrey2whiteColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Switch(
                    value: context.read<IsHostModeCubit>().state,
                    onChanged: (value) => _onHostSwitchChanged(context, value),
                    activeColor: getColorBasedOnActiveModuleId(),
                    activeTrackColor:
                        getColorBasedOnActiveModuleId().withValues(alpha: .3),
                    inactiveThumbColor: notifires.getGrey1whiteColor,
                    inactiveTrackColor:
                        notifires.getGrey1whiteColor.withValues(alpha: .2),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ],
              ),
            )
          : SizedBox.shrink(),
    );
  }

// Optional: Add this quick action widget if you need it elsewhere

  Widget _buildBookingTile(BuildContext context) {
    return CustomProfileOptionTile(
      iconPath: "assets/images/calender_svg.svg",
      title: context.read<IsHostModeCubit>().state
          ? "My Order".translate(context)
          : "My Booking".translate(context),
      onTap: () {
        context.read<IsHostModeCubit>().state
            ? goTo(OrdersScreen(fromPropBooking: true))
            : goTo(MyBooking(fromPropBooking: true));
      },
    );
  }

  Widget _buildAccountSettings(BuildContext context) {
    final isHost = context.read<IsHostModeCubit>().state;
    return Column(
      children: [
        if (!isHost)
          CustomProfileOptionTile(
              iconPath: "assets/images/wallet_svg.svg",
              title: "Wallet".translate(context),
              onTap: () => goTo(WalletScreen())),
        if (isHost)
          CustomProfileOptionTile(
              iconPath: "assets/images/wallet_svg.svg",
              title: "Payment Method".translate(context),
              onTap: () => goTo(PaymentMethodsScreen())),
        CustomProfileOptionTile(
            iconPath: "assets/images/setting_svg.svg",
            title: "Settings".translate(context),
            onTap: () {
              goTo(SettingScreen());
            }),
      ],
    );
  }

  Widget _buildSupportSection(BuildContext context) {
    return Column(
      children: [
        CustomProfileOptionTile(
            iconPath: "assets/images/about_svg.svg",
            title: "About".translate(context),
            onTap: () {
              goTo(StaticPageScreen(data: "About Us"));
            }),
        CustomProfileOptionTile(
            iconPath: "assets/images/help_svg.svg",
            title: "Help Support".translate(context),
            onTap: () {
              // "Get Help"
              goTo(StaticPageScreen(data: "Get Help"));
            }),
        Padding(
          padding: const EdgeInsets.only(left: 5, right: 5, top: 10),
          child: GestureDetector(
            onTap: () {
              showDialog(
                  context: context,
                  builder: (context) {
                    return DeleteConfirmationDialogs();
                  });
            },
            child: Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                      color: notifires.getBoxColor,
                      border: Border.all(color: notifires.getBoxColor),
                      shape: BoxShape.circle),
                  child: Center(
                    child: Icon(
                      Icons.delete_outline,
                      color: getColorBasedOnActiveModuleId(),
                    ),
                  ),
                ),
                SizedBox(
                  width: 10,
                ),
                Text(
                  "Delete Account".translate(context),
                  style: robotoRegular(context).copyWith(
                      fontSize: 14, color: notifires.getDarkGreyWhiteColor),
                ),
                Spacer(),
                Icon(
                  Icons.arrow_forward_ios_sharp,
                  color: neutralGrey,
                  size: 15,
                )
              ],
            ),
          ),
        )
      ],
    );
  }

  Widget _buildLogoutSection(BuildContext context, ColorNotifires notifires) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: getColorBasedOnActiveModuleId().withValues(alpha: .08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: getColorBasedOnActiveModuleId().withValues(alpha: .18),
        ),
      ),
      child: CustomProfileOptionTile(
        iconPath: "assets/images/logout_svg.svg",
        title: "Log out".translate(context),
        onTap: () => showDynamicBottomSheets(
          context,
          title: "Logout".translate(context),
          description: "Are you sure You Want to Logout? ".translate(context),
          firstButtontxt: "Cancel".translate(context),
          secondButtontxt: "Yes".translate(context),
          onpressed: () => Navigator.pop(context),
          onpressed1: () async {
            context.read<LogoutCubit>().logout(context);
            currency = "";
          },
        ),
      ),
    );
  }

  void _onHostSwitchChanged(BuildContext context, bool value) {
    if (!value) {
      goToWithClear(SwitchSplashScreen(
          isHostMode: context.read<IsHostModeCubit>().state));
      return;
    }
    context.read<CheckHostStatusCubit>().checkHostStatus(context);
  }

  void _handleHostStatus(
      BuildContext context, CheckHostStatusSuccess state) async {
    if (state.code == "2") {
      showErrorToastMessage(
          "Your request to become a Lend is under review. Please wait for the admin to approve.");
    } else if (state.code == "0") {
      if (context.read<IsHostModeCubit>().state) {
        goTo(SwitchSplashScreen(isHostMode: true));
      } else {
        goTo(RequestTobecomeHopst());
      }
    } else if (state.code == "1") {
      await box.put('Remember', true);
      await box.put('Firstuser', true);
      goToWithClear(SwitchSplashScreen(
          isHostMode: context.read<IsHostModeCubit>().state));
    }
    context.read<CheckHostStatusCubit>().clear();
  }

  Widget _buildSectionCard(
    BuildContext context,
    ColorNotifires notifires, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: notifires.getBoxColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: getColorBasedOnActiveModuleId().withValues(alpha: .12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: getColorBasedOnActiveModuleId().withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        getColorBasedOnActiveModuleId().withValues(alpha: .25),
                  ),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: getColorBasedOnActiveModuleId(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: robotoSemiBold(context)
                          .copyWith(fontSize: 16, letterSpacing: .2),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class DashedDivider extends StatelessWidget {
  final double height;
  final double dashWidth;
  final double dashSpace;
  final Color color;

  const DashedDivider({
    super.key,
    this.height = .5,
    this.dashWidth = 6,
    this.dashSpace = 4,
    this.color = Colors.grey,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        final dashCount = (boxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: .5,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color),
              ),
            );
          }),
        );
      },
    );
  }
}
