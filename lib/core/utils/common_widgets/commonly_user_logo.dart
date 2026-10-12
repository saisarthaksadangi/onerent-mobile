import 'package:flutter/material.dart';

Widget commonlyUserLogo() {
  return ClipOval(
      child: Container(
    width: 120,
    height: 120,
    child: Image.asset('assets/images/appLogo.png', fit: BoxFit.fill),
  ));
}
