import 'package:flutter/material.dart';
import '../../../../core/services/data_store.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';

class BottomHost extends StatefulWidget {
  final VoidCallback? onTap;
  final double? progress;
  final String? txt;
  final String? backButtontxt;
  final VoidCallback? backOnPressed;
  const BottomHost({
    super.key,
    this.onTap,
    this.txt,
    this.backButtontxt,
    this.backOnPressed,
    this.progress,
  });

  @override
  State<BottomHost> createState() => BottomHostState();
}

class BottomHostState extends State<BottomHost> {
  @override
  Widget build(BuildContext context) {
    final accentColor = getColorBasedOnActiveModuleId();
    final screenWidth = MediaQuery.of(context).size.width;
    final isCompact = screenWidth < 380;
    return BottomAppBar(
      height: isCompact ? 96 : 104,
      padding: const EdgeInsets.all(0),
      shadowColor: const Color.fromARGB(1, 230, 14, 14),
      color: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      child: Container(
        margin: EdgeInsets.fromLTRB(12, isCompact ? 6 : 8, 12, 10),
        padding: EdgeInsets.fromLTRB(12, isCompact ? 10 : 12, 12, 10),
        decoration: BoxDecoration(
          color: notifires.getboxcolor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: accentColor.withValues(alpha: .12)),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: .12),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              height: 3,
              width: 52,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: .18),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            SizedBox(height: isCompact ? 10 : 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: widget.backOnPressed,
                    child: Container(
                      height: isCompact ? 44 : 46,
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: accentColor.withValues(alpha: .22)),
                        borderRadius: BorderRadius.circular(16),
                        color: accentColor.withValues(alpha: .07),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: isCompact ? 10 : 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              box.get("lCode") == "ar"
                                  ? Icons.arrow_forward_rounded
                                  : Icons.arrow_back_rounded,
                              color: accentColor,
                              size: isCompact ? 18 : 20,
                            ),
                            SizedBox(width: isCompact ? 4 : 6),
                            Flexible(
                              child: Text(
                                widget.backButtontxt ?? "",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: plusJakartaBold(context).copyWith(
                                  color: accentColor,
                                  fontSize: isCompact ? 13 : 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: isCompact ? 10 : 12),
                Expanded(
                  child: GestureDetector(
                    onTap: widget.onTap,
                    child: Container(
                      height: isCompact ? 44 : 46,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            accentColor,
                            accentColor.withValues(alpha: .76),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withValues(alpha: .22),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: isCompact ? 10 : 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                widget.txt ?? "",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: plusJakartaBold(context).copyWith(
                                  color: whiteColor,
                                  fontSize: isCompact ? 13 : 14,
                                ),
                              ),
                            ),
                            SizedBox(width: isCompact ? 4 : 6),
                            Icon(
                              box.get("lCode") == "ar"
                                  ? Icons.arrow_back_rounded
                                  : Icons.arrow_forward_rounded,
                              color: whiteColor,
                              size: isCompact ? 18 : 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
