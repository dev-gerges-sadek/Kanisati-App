import 'package:flutter/material.dart';

class ResponsiveHelper {
  static bool isMobile(BuildContext ctx) =>
      MediaQuery.of(ctx).size.width < 600;
  static bool isTablet(BuildContext ctx) =>
      MediaQuery.of(ctx).size.width >= 600;
  static double cardWidth(BuildContext ctx) {
    final w = MediaQuery.of(ctx).size.width;
    return isTablet(ctx) ? w / 2 - 20 : w - 28;
  }
}
