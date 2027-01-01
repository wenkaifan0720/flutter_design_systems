// Fluent 2's chrome metrics: the sizes of its bars, panes, sheets and parts,
// read from Fluent 2's React styles (@fluentui/react-* 9.x, the
// `use*Styles.styles` files) where Fluent's web draws the part, and from
// Fluent 2's mobile guidance where only a phone has it (the tab bar, the
// top bar, the bottom sheet's handle). A constant Fluent 2 derives says so.

/// The sizes and spaces of bars, panes, sheets, menus and dialogs, in logical
/// pixels.
abstract final class Fluent2ChromeMetrics {
  // --- the page ---------------------------------------------------------------

  /// The space at a page's sides on a phone.
  static const double gutter = 16;

  /// The space at a page's sides on the desktop.
  static const double gutterWide = 24;

  /// The space under a page's content on a phone.
  static const double pageBottom = 24;

  /// The space under a page's content on the desktop.
  static const double pageBottomWide = 40;

  /// The largest width of a page's content on the desktop.
  static const double pageMaxWidth = 1120;

  // --- the top bar ------------------------------------------------------------

  /// The height of a top bar on a phone.
  static const double barHeight = 56;

  /// The space between the buttons of a top bar on a phone.
  static const double barGap = 8;

  /// The tap area of a button in a top bar on a phone.
  static const double barControl = 40;

  /// The space above the text of a desktop top bar.
  static const double barTopWide = 28;

  /// The space below the text of a desktop top bar.
  static const double barBottomWide = 16;

  /// The space between a desktop title and the caption above it.
  static const double captionGap = 4;

  /// The size of the icon in the link back above a desktop title.
  static const double crumbGlyph = 16;

  /// The space between that icon and its text, and below them.
  static const double crumbGap = 4;

  // --- the tab bar ------------------------------------------------------------

  /// The height of the tab bar on a phone, without the device's own bottom
  /// inset.
  static const double tabBarHeight = 56;

  /// The size of a tab's icon on a phone.
  static const double tabGlyph = 24;

  /// The space between a tab's icon and its label on a phone.
  static const double tabGap = 2;

  /// The least space at each side of a tab's label on a phone.
  static const double tabLabelSide = 8;

  /// The height of the mark on the selected tab.
  static const double tabMarkHeight = 3;

  /// The width of the mark on the selected tab.
  static const double tabMarkWidth = 20;

  /// The size of a round floating action button.
  static const double fab = 56;

  /// The height of a floating action button with a label.
  static const double fabExtended = 48;

  /// The size of a floating action button's icon.
  static const double fabGlyph = 24;

  /// The space between a floating action button and the edges of the screen.
  static const double fabInset = 16;

  /// The space between the tab bar and what is on top of it.
  static const double accessoryGap = 8;

  // --- the nav pane -----------------------------------------------------------

  /// The width of the desktop navigation pane.
  static const double paneWidth = 260;

  /// The width of the navigation pane when it is collapsed to icons.
  static const double paneRail = 48;

  /// The space around the navigation pane's items.
  static const double paneInset = 4;

  /// The height of a navigation pane item.
  static const double paneItem = 40;

  /// The space at the start of a navigation pane item.
  static const double paneItemStart = 10;

  /// The space at the end of a navigation pane item.
  static const double paneItemEnd = 8;

  /// The space between a navigation pane item's icon and its label.
  static const double paneItemGap = 16;

  /// How far an item in a group of the navigation pane is set in, so that its label stands below the group's.
  static const double paneIndent = 36;

  /// The space above and below a heading in the navigation pane.
  static const double paneHeadingSpace = 8;

  /// The width of the mark on the selected navigation pane item.
  static const double paneIndicatorWidth = 4;

  /// The height of the mark on the selected navigation pane item.
  static const double paneIndicatorHeight = 20;

  /// The height of the navigation pane's header.
  static const double paneHead = 48;

  // --- sheets and dialogs -----------------------------------------------------

  /// The width of a bottom sheet's handle.
  static const double handleWidth = 36;

  /// The height of a bottom sheet's handle.
  static const double handleHeight = 4;

  /// The space above a bottom sheet's handle.
  static const double handleTop = 8;

  /// The space at a bottom sheet's sides.
  static const double sheetSide = 16;

  /// The space at a bottom sheet's top.
  static const double sheetTop = 8;

  /// The space at a bottom sheet's bottom.
  static const double sheetBottom = 16;

  /// The largest share of the screen's height a bottom sheet takes.
  static const double sheetMaxFraction = 0.9;

  /// The least height of a sheet's header.
  static const double sheetHead = 48;

  /// The space between a sheet's header and its content.
  static const double sheetBodyGap = 8;

  /// The space between a sheet's content and its actions.
  static const double sheetFootGap = 16;

  /// The largest width of a dialog.
  static const double dialogWidth = 600;

  /// The space inside a dialog's edges.
  static const double dialogPadding = 24;

  /// The space a centred sheet keeps from the window's edges.
  static const double dialogMargin = 48;

  /// The space between a dialog's title and its content.
  static const double dialogGap = 8;

  /// The space above a dialog's actions.
  static const double dialogActionsGap = 24;

  /// The width of a desktop drawer.
  static const double drawerWidth = 592;

  /// The space inside a desktop drawer's edges.
  static const double drawerPadding = 24;

  // --- toasts and menus -------------------------------------------------------

  /// The space inside a toast's edges.
  static const double toastPadding = 12;

  /// The largest width of a toast on the desktop.
  static const double toastWidth = 292;

  /// The space under a toast.
  static const double toastGap = 16;

  /// The size of a toast's icon.
  static const double toastGlyph = 16;

  /// The space around a menu's items.
  static const double menuPadding = 4;

  /// The least width of a menu.
  static const double menuMinWidth = 138;

  /// The largest width of a menu.
  static const double menuMaxWidth = 300;

  /// The least height of a menu item. Where an app raises the minimum tap
  /// target above it, an item is as tall as that.
  static const double menuItem = 32;

  /// The space inside a menu item's edges.
  static const double menuItemPadding = 6;

  /// The space between a menu item's icon and its text.
  static const double menuItemGap = 4;

  /// The space at each side of a menu item's text.
  static const double menuItemTextInset = 2;

  // --- states -----------------------------------------------------------------

  /// The size of the icon in an empty, error or loading state.
  static const double stateGlyph = 48;

  /// The space between that icon and its title.
  static const double stateGap = 16;

  /// The largest width of the text of an empty, error or loading state.
  static const double stateWidth = 360;

  // --- the focus ring ---------------------------------------------------------

  /// The width of the focus indicator's outer line.
  static const double focusOuter = 2;

  /// The width of the focus indicator's inner line.
  static const double focusInner = 1;

  /// The width of a thin line.
  static const double hairline = 1;
}
