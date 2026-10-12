import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../core/utils/theme/theme_style.dart';
import '../../../../domain/entities/cancellation_policies_model.dart';

showBottomSheetDescription(
    BuildContext context, CancellationPolicies cancellationPolicies) async {
  showModalBottomSheet(
    showDragHandle: true,
    backgroundColor: notifires.getboxcolor,
    //  isScrollControlled: true,
    useSafeArea: true,
    context: context,
    builder: (BuildContext context) {
      return Padding(
        padding: const EdgeInsets.only(left: 16, right: 16),
        child: ListView(
          children: [
            Text(
              textAlign: TextAlign.justify,
              "${cancellationPolicies.name}".translate(context),
              style: heading2Grey1(context),
            ),
            const SizedBox(
              height: 16,
            ),
            Text(
              // textAlign: TextAlign.justify,
              "${cancellationPolicies.description}",
              style: regular2(context),
            ),
            const SizedBox(
              height: 50,
            ),
          ],
        ),
      );
    },
  );
}
