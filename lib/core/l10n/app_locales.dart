import 'package:flutter/widgets.dart';

abstract final class AppLocales {
  static const Locale english = Locale('en');
  static const Locale bangla = Locale('bn');

  static const List<Locale> supported = [english, bangla];
  static const Locale fallback = english;
  static const String translationsPath = 'assets/translations';
}
