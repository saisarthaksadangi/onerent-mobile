import 'package:flutter/material.dart';
import '../theme/project_colors.dart';

Widget backButton(context) {
  return GestureDetector(
      onTap: () {
        try {
          Navigator.pop(context);
        } catch (e) {
          //
        }
      },
      child: Padding(
        padding: const EdgeInsets.only(left: 20, top: 8, bottom: 8, right: 20),
        child: PhysicalModel(
          color: Colors.transparent,
          shadowColor: notifires.getGrey4whiteColor,
          elevation: 1.0, // Adjust the elevation value as needed
          borderRadius: BorderRadius.circular(8),
          child: Container(
            alignment: Alignment.center,
            height: 40,
            width: 40,
            decoration: BoxDecoration(
                color: notifires.getBoxColor,
                borderRadius: BorderRadius.circular(8)),
            child: Icon(Icons.arrow_back, color: notifires.getGrey3whiteColor),
          ),
        ),
      ));
}
