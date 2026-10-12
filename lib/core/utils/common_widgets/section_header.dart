import 'package:flutter/material.dart';
import '../theme/project_colors.dart';
import '../theme/theme_style.dart';
import '../translate.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final String actionText;
  final VoidCallback onTap;

  const SectionHeader({
    super.key,
    required this.title,
    required this.onTap,
    this.actionText = "See All",
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: plusJakartaSemiBold(context),
          ),
          GestureDetector(
            onTap: onTap,
            child: Text(
              actionText.translate(context),
              style: plusJakartaMedium(context).copyWith(
                fontSize: 14,
                color: notifires.getPureBlackWhiteColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
