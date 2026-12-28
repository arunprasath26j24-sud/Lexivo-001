import 'package:flutter/material.dart';

/// Consistent spacing tokens based on a 4dp grid.
abstract final class LexivoSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  static const EdgeInsets pageCompact =
      EdgeInsets.fromLTRB(md, sm, md, xl);
  static const EdgeInsets pageWide =
      EdgeInsets.fromLTRB(xl, md, xl, xxl);
}

/// Consistent corner radius tokens.
abstract final class LexivoRadii {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

/// Responsive layout breakpoints and max content widths.
abstract final class LexivoBreakpoints {
  /// Width at or above which the app switches from NavigationBar to NavigationRail.
  static const double medium = 600;

  /// Width at or above which the NavigationRail expands and grids widen.
  static const double expanded = 1024;

  static const double maxContentWidth = 1080;
  static const double maxReadingWidth = 760;

  static bool isCompact(double width) => width < medium;
  static bool isMedium(double width) => width >= medium && width < expanded;
  static bool isExpanded(double width) => width >= expanded;
}
