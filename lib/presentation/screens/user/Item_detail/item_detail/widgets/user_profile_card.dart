import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/theme/project_colors.dart';
import 'package:unibooker_classify/core/utils/theme/theme_style.dart';
import 'package:unibooker_classify/presentation/screens/common_use/my_account/publicProfile/public_profile_screen.dart';

class UserProfileCard extends StatelessWidget {
  final String? profileUrl;
  final String name;
  final String role;
  final String hostId;
  final bool isVerified;
  final VoidCallback clickPhone;

  const UserProfileCard({
    super.key,
    this.profileUrl,
    required this.name,
    required this.hostId,
    required this.role,
    this.isVerified = false,
    required this.clickPhone,
  });

  @override
  Widget build(BuildContext context) {
    final notifires = Provider.of<ColorNotifires>(context);
    // Compact host identity card with a crisp themed verification marker.
    return InkWell(
      onTap: () {
        goTo(PublicProfile(
          userName: name,
          photo: profileUrl,
          userid: "$hostId",
        ));
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: notifires.getboxcolor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: getColorBasedOnActiveModuleId().withValues(alpha: .12),
            width: .7,
          ),
          boxShadow: [
            BoxShadow(
              color: notifires.getPureBlackWhiteColor.withValues(alpha: .035),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            /// Profile
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 50,
                  width: 50,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: getColorBasedOnActiveModuleId(),
                      width: 1.5,
                    ),
                  ),
                  child: ClipOval(child: myNetworkImageFillBox(profileUrl)),
                ),
                if (isVerified)
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: Container(
                      decoration: BoxDecoration(
                        color: notifires.getboxcolor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.verified,
                        color: getColorBasedOnActiveModuleId(),
                        size: 15,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(width: 10),

            /// User Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: plusJakartaBold(context).copyWith(
                      fontSize: 13,
                      color: notifires.getPureBlackWhiteColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: getColorBasedOnActiveModuleId()
                          .withValues(alpha: .08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      role,
                      style: plusJakartaMedium(context).copyWith(
                        fontSize: 9.5,
                        color: getColorBasedOnActiveModuleId(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: getColorBasedOnActiveModuleId()
                          .withValues(alpha: .08),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: getColorBasedOnActiveModuleId()
                            .withValues(alpha: .20),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.person_outline_rounded,
                          size: 13,
                          color: getColorBasedOnActiveModuleId(),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "View Profile".translate(context),
                          style: plusJakartaSemiBold(context).copyWith(
                            fontSize: 10,
                            color: getColorBasedOnActiveModuleId(),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 10,
                          color: getColorBasedOnActiveModuleId(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            /// Call Button
            // InkWell(
            //   borderRadius: BorderRadius.circular(30),
            //   onTap: clickPhone,
            //   child: Container(
            //     height: 46,
            //     width: 46,
            //     decoration: BoxDecoration(
            //       color: getColorBasedOnActiveModuleId(),
            //       shape: BoxShape.circle,
            //       boxShadow: [
            //         BoxShadow(
            //           color: getColorBasedOnActiveModuleId().withOpacity(.30),
            //           blurRadius: 10,
            //           offset: const Offset(0, 4),
            //         ),
            //       ],
            //     ),
            //     child: const Icon(
            //       Icons.call_rounded,
            //       color: Colors.white,
            //       size: 22,
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
