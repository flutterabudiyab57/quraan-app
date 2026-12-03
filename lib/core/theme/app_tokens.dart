/// Spacing, radius and stroke tokens from the Figma file "Holy Quran Radio"
/// (variables `gap/*`, `corner-radius/*`, `stroke/*`).
///
/// Values are design pixels. Scale them at the call site with
/// flutter_screenutil (`AppGap.l.w`, `AppRadius.xl.r`) so widgets never
/// hardcode raw numbers.
library;

abstract final class AppGap {
  static const double s = 6;
  static const double m = 9;
  static const double l = 12;
  static const double x1 = 15; // Figma "gap/1x"
  static const double xl = 18;
  static const double xxl = 21; // "gap/2xl"
  static const double xxxl = 24; // "gap/3xl"
  static const double xxxxl = 27; // "gap/4xl"
}

abstract final class AppRadius {
  static const double s = 12;
  static const double m = 15;
  static const double l = 18;
  static const double xl = 21;
  static const double xxxl = 27; // "corner-radius/3xl"
  static const double xxxxl = 30; // "corner-radius/4xl"
  static const double pill = 999;
}

abstract final class AppStroke {
  static const double s = 0.9;
  static const double l = 1.2;
  static const double m = 1.6;
  static const double xl = 2.1;
  static const double xxl = 2.7;
}
