/// Spacing constants for Expressive layouts.
library;

import 'internal/spacing/spacing.g.dart';

/// The 8dp spacing scale, in logical pixels (dp).
abstract final class ExpressiveSpacing {
  /// 0dp (`md.sys.measurement.space0`).
  static const double s0 = ExpressiveSpacingTokens.s0;

  /// 2dp (`md.sys.measurement.space25`).
  static const double s2 = ExpressiveSpacingTokens.s2;

  /// 4dp (`md.sys.measurement.space50`).
  static const double s4 = ExpressiveSpacingTokens.s4;

  /// 6dp (`md.sys.measurement.space75`).
  static const double s6 = ExpressiveSpacingTokens.s6;

  /// 8dp (`md.sys.measurement.space100`).
  static const double s8 = ExpressiveSpacingTokens.s8;

  /// 10dp (`md.sys.measurement.space125`).
  static const double s10 = ExpressiveSpacingTokens.s10;

  /// 12dp (`md.sys.measurement.space150`).
  static const double s12 = ExpressiveSpacingTokens.s12;

  /// 14dp (`md.sys.measurement.space175`).
  static const double s14 = ExpressiveSpacingTokens.s14;

  /// 16dp (`md.sys.measurement.space200`).
  static const double s16 = ExpressiveSpacingTokens.s16;

  /// 20dp (`md.sys.measurement.space250`).
  static const double s20 = ExpressiveSpacingTokens.s20;

  /// 24dp (`md.sys.measurement.space300`).
  static const double s24 = ExpressiveSpacingTokens.s24;

  /// 32dp (`md.sys.measurement.space400`).
  static const double s32 = ExpressiveSpacingTokens.s32;

  /// 36dp (`md.sys.measurement.space450`).
  static const double s36 = ExpressiveSpacingTokens.s36;

  /// 40dp (`md.sys.measurement.space500`).
  static const double s40 = ExpressiveSpacingTokens.s40;

  /// 48dp (`md.sys.measurement.space600`).
  static const double s48 = ExpressiveSpacingTokens.s48;

  /// 56dp (`md.sys.measurement.space700`).
  static const double s56 = ExpressiveSpacingTokens.s56;

  /// 64dp (`md.sys.measurement.space800`).
  static const double s64 = ExpressiveSpacingTokens.s64;

  /// 72dp (`md.sys.measurement.space900`).
  static const double s72 = ExpressiveSpacingTokens.s72;

  /// Every step, smallest first.
  static const List<double> scale = ExpressiveSpacingTokens.scale;
}
