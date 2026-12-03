import 'package:flutter/material.dart';

class AppRadii {
  const AppRadii._();

  static const double input = 14;
  static const double button = 14;
  static const double card = 20;
  static const double bottomSheet = 24;
  static const double pill = 999;

  static BorderRadius get inputRadius => BorderRadius.circular(input);
  static BorderRadius get buttonRadius => BorderRadius.circular(button);
  static BorderRadius get cardRadius => BorderRadius.circular(card);
  static BorderRadius get bottomSheetRadius =>
      BorderRadius.circular(bottomSheet);
  static BorderRadius get pillRadius => BorderRadius.circular(pill);
}
