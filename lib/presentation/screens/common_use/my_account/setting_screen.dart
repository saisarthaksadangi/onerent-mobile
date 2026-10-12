import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/translate.dart';

import '../../../../core/extensions/change_language.dart';
import '../../../../core/services/data_store.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../widgets/user/project_bar.dart';
import 'change_password_screen.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  bool isdark = box.get("getDarkValue") ?? false;

  bool darkMode = true;
  @override
  void initState() {
    super.initState();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);

    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: CustomAppBars(
        title: "Setting".translate(context),
        backgroundColor: getColorBasedOnActiveModuleId(),
        titleColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: _buildSectionCard(
              context,
              notifires,
              title: "Setting".translate(context),
              icon: Icons.tune_rounded,
              children: [
                CustomSettingTile(
                  title: "Dark Mode".translate(context),
                  icon: Icons.dark_mode_outlined,
                  trailing: Transform.scale(
                    scale: .8,
                    child: Switch(
                      value: isdark,
                      inactiveTrackColor: grey4,
                      activeTrackColor: acentColor,
                      inactiveThumbColor: Colors.white,
                      trackOutlineColor:
                          WidgetStateProperty.resolveWith<Color?>(
                        (states) => notifires.getBoxColor,
                      ),
                      onChanged: (value) {
                        setState(() {
                          isdark = value;
                          notifires.setIsDark = value;
                          box.put("getDarkValue", value);
                        });
                      },
                    ),
                  ),
                ),
                CustomSettingTile(
                  title: "Change Password".translate(context),
                  icon: Icons.password_sharp,
                  onTap: () {
                    goTo(const ChangePasswordScreen());
                  },
                ),
                CustomSettingTile(
                  title: "Change Language".translate(context),
                  icon: Icons.language,
                  onTap: () {
                    goTo(ChangeLanguages());
                  },
                ),
              ],
            ),
          ),
        ]),
      ),
    );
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

class CustomSettingTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onTap;
  final Widget? trailing;

  const CustomSettingTile({
    super.key,
    required this.title,
    required this.icon,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 5),
          decoration: BoxDecoration(
            // color: notifires.getBaseColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: notifires.getbgcolor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: getColorBasedOnActiveModuleId(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: robotoRegular(context).copyWith(
                    fontSize: 14,
                    color: notifires.getDarkGreyWhiteColor,
                  ),
                ),
              ),
              trailing ??
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 15,
                    color: Colors.grey.shade500,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
