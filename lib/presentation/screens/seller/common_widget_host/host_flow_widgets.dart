import 'package:flutter/material.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';

class HostFlowBackground extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const HostFlowBackground({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = getColorBasedOnActiveModuleId();
    return Stack(
      children: [
        Positioned(
          top: -40,
          right: -30,
          child: Container(
            height: 170,
            width: 170,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentColor.withValues(alpha: .08),
            ),
          ),
        ),
        Positioned(
          top: 140,
          left: -65,
          child: Container(
            height: 150,
            width: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentColor.withValues(alpha: .05),
            ),
          ),
        ),
        SingleChildScrollView(
          padding: padding ?? const EdgeInsets.fromLTRB(16, 12, 16, 104),
          child: child,
        ),
      ],
    );
  }
}

class HostFlowHeroCard extends StatelessWidget {
  final String badge;
  final String title;
  final String subtitle;
  final IconData icon;

  const HostFlowHeroCard({
    super.key,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = getColorBasedOnActiveModuleId();
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 2, 4, 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: accentColor.withValues(alpha: .10),
            ),
            child: Icon(icon, color: accentColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  badge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: plusJakartaSemiBold(context).copyWith(
                    fontSize: 10,
                    color: accentColor,
                    letterSpacing: .25,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: heading2Grey1(context).copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: regular2(context).copyWith(
                    fontSize: 11,
                    color: notifires.getGrey1whiteColor,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HostFlowSectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const HostFlowSectionCard({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = getColorBasedOnActiveModuleId();
    return Container(
      padding: padding ?? const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: notifires.getboxcolor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accentColor.withValues(alpha: .10)),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: .08),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class HostFlowTile extends StatelessWidget {
  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget trailing;
  final VoidCallback? onTap;
  final bool selected;

  const HostFlowTile({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    required this.trailing,
    this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = getColorBasedOnActiveModuleId();
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: selected
                ? accentColor.withValues(alpha: .08)
                : notifires.getbgcolor.withValues(alpha: .45),
            border: Border.all(
              color: selected
                  ? accentColor.withValues(alpha: .28)
                  : notifires.getGrey4whiteColor.withValues(alpha: .35),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              leading,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: plusJakartaSemiBold(context).copyWith(
                        fontSize: 12,
                        color: notifires.getwhiteblackColor,
                      ),
                    ),
                    if ((subtitle ?? '').isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        subtitle!,
                        style: regular2(context).copyWith(
                          fontSize: 10,
                          height: 1.45,
                          color: notifires.getGrey1whiteColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}
