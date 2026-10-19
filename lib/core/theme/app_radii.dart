import 'package:flutter/material.dart';

abstract final class AppRadii {
  static const small = 10.0;
  static const medium = 16.0;
  static const large = 22.0;
  static const pill = 999.0;

  static const card = BorderRadius.all(Radius.circular(large));
  static const compactCard = BorderRadius.all(Radius.circular(medium));
  static const chip = BorderRadius.all(Radius.circular(pill));
}
