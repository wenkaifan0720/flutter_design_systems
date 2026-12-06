/// Shared dimensions for navigation bars, floating action buttons, sheets and
/// screen margins.
library;

import 'internal/tokens/tokens.g.dart';
import 'spacing.dart';

/// Expressive's chrome geometry, in logical pixels (dp).
abstract final class ExpressiveChromeMetrics {
  // Every value is a reference to the generated tokens (pinned Compose
  // material3 1.5.0): a token from the jar (internal/tokens/), a
  // spacing step (spec/spacing.json) or a value Compose sets in component
  // code (behavior.yaml). Nothing here types a dp but the one window
  // breakpoint, which no Compose material3 source states (below);
  // test/tokens_test.dart holds the two corner radii to the shape keys
  // their tokens name.

  /// The flexible navigation bar's height above the system inset
  /// (`ExpressiveNavigationBarTokens.ContainerHeight`, which `ShortNavigationBar`
  /// takes as its height).
  static const double navBarHeight =
      ExpressiveNavigationBarTokens.containerHeight;

  /// A navigation item's icon (`ExpressiveNavigationBarVerticalItemTokens.IconSize`).
  static const double navIconSize =
      ExpressiveNavigationBarVerticalItemTokens.iconSize;

  /// The selected navigation item's indicator width
  /// (`ExpressiveNavigationBarVerticalItemTokens.ActiveIndicatorWidth`).
  static const double navIndicatorWidth =
      ExpressiveNavigationBarVerticalItemTokens.activeIndicatorWidth;

  /// The selected navigation item's indicator height
  /// (`ExpressiveNavigationBarVerticalItemTokens.ActiveIndicatorHeight`).
  static const double navIndicatorHeight =
      ExpressiveNavigationBarVerticalItemTokens.activeIndicatorHeight;

  /// The collapsed navigation rail's width
  /// (`ExpressiveNavigationRailCollapsedTokens.ContainerWidth`).
  static const double railWidth =
      ExpressiveNavigationRailCollapsedTokens.containerWidth;

  /// Smallest window width that uses a navigation rail (600 dp).
  static const double railMinWindowWidth = 600;

  /// Smallest window width that expands the rail to show labels beside its icons (1200 dp).
  static const double expandedRailMinWindowWidth = 1200;

  /// The floating action button's side (`ExpressiveFabBaselineTokens.ContainerHeight`,
  /// `ContainerWidth`).
  static const double fabSize = ExpressiveFabBaselineTokens.containerHeight;

  /// The floating action button's corner: `ExpressiveFabBaselineTokens.ContainerShape`
  /// is `ShapeKeyTokens.CornerLarge`, whose corner is
  /// `ExpressiveShapeTokens.CornerValueLarge`.
  static const double fabCornerRadius = ExpressiveShapeTokens.cornerValueLarge;

  /// Gap between a floating action button and the screen edge or bottom bar.
  static const double fabMargin = ExpressiveScaffoldBehavior.fabSpacing;

  /// What the floating action button takes above the bar on a phone: its
  /// side and its gap to the bar ([fabSize] + [fabMargin]), part of the
  /// shell's allowance.
  static const double fabClearance = fabSize + fabMargin;

  /// The screen's side margin on a compact window (16dp, `space200`).
  static const double margin = ExpressiveSpacing.s16;

  /// A modal bottom sheet's top corners:
  /// `ExpressiveSheetBottomTokens.DockedContainerShape` is
  /// `ShapeKeyTokens.CornerExtraLargeTop`, whose top corners are
  /// `ExpressiveShapeTokens.CornerValueExtraLarge`.
  static const double sheetCornerRadius =
      ExpressiveShapeTokens.cornerValueExtraLarge;

  /// The drag handle's width (`ExpressiveSheetBottomTokens.DockedDragHandleWidth`).
  static const double sheetHandleWidth =
      ExpressiveSheetBottomTokens.dockedDragHandleWidth;

  /// The drag handle's height (`ExpressiveSheetBottomTokens.DockedDragHandleHeight`).
  static const double sheetHandleHeight =
      ExpressiveSheetBottomTokens.dockedDragHandleHeight;

  /// Vertical padding on each side of a bottom sheet’s drag handle.
  static const double sheetHandlePadding =
      ExpressiveSheetDefaultsBehavior.dragHandleVerticalPadding;

  /// Fraction of screen height a sheet uses when partially expanded.
  static const double sheetPartialHeightFraction =
      ExpressiveBottomSheetBehavior.partialHeightFraction;

  /// The scrim's opacity over the page (`ExpressiveScrimTokens.ContainerOpacity`).
  static const double scrimOpacity = ExpressiveScrimTokens.containerOpacity;
}
