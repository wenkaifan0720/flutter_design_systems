/// The sizes and spaces of Ledger's components. For your own pages, use
/// [LedgerSpacing].
library;

import 'dart:math' as math;

import 'theme.dart';

/// The sizes and spaces of Ledger's components. They can't be changed; set a
/// component's `style` instead.
abstract final class LedgerChromeMetrics {
  /// The circle of the selected day in a calendar.
  static double calendarDayDiameter(double cellWidth, double digitSize) => math
      .max(0.0, math.min(cellWidth - 2, math.max(36.0, digitSize * 1.5 + 6)));

  // ---- the page ------------------------------------------------------------

  /// The margin at the sides of a page on a phone.
  static const double gutter = 24;

  /// The margin at the sides of a page from 1024 wide.
  static const double gutterWide = 56;

  /// The space below the last section of a page with a tab bar.
  @Deprecated(
    'No component uses it. '
    'This was deprecated in ledger_ui 5.10.0 and goes in 6.0.',
  )
  static const double pageFoot = 40;

  /// The space below the last section of a page without a tab bar.
  @Deprecated(
    'No component uses it. '
    'This was deprecated in ledger_ui 5.10.0 and goes in 6.0.',
  )
  static const double pageFootPushed = 48;

  /// The space below the last section from 1024 wide.
  @Deprecated(
    'No component uses it. '
    'This was deprecated in ledger_ui 5.10.0 and goes in 6.0.',
  )
  static const double pageFootWide = 72;

  /// The space above the page header from 1024 wide.
  @Deprecated(
    'No component uses it. '
    'This was deprecated in ledger_ui 5.10.0 and goes in 6.0.',
  )
  static const double pageTopWide = 40;

  /// The space between two sections on a phone.
  @Deprecated(
    'No component uses it. '
    'This was deprecated in ledger_ui 5.10.0 and goes in 6.0.',
  )
  static const double sectionGap = 48;

  /// The space between two sections from 1024 wide.
  @Deprecated(
    'No component uses it. '
    'This was deprecated in ledger_ui 5.10.0 and goes in 6.0.',
  )
  static const double sectionGapWide = 56;

  /// The space between the page header and the first section.
  static const double firstSectionGap = 28;

  /// The space above the buttons at the bottom of a page.
  static const double footerTop = 16;

  /// The space below the buttons at the bottom of a page.
  static const double footerFoot = 24;

  // ---- the masthead ----------------------------------------------------------

  /// The space above the page header on a phone.
  static const double mastTop = 24;

  /// The space below the page header from 1024 wide.
  static const double mastFootWide = 36;

  /// The space between the title and the buttons of the page header.
  static const double mastToolsGap = 24;

  /// The space between a page's title and the line above it on a phone.
  static const double titleGap = 6;

  /// The space between a page's title and the line above it from 1024 wide.
  static const double titleGapWide = 8;

  /// The text size of a page's title from 1024 wide.
  static const double titleWide = 40;

  /// The space between the back link and the dot after it, from 1024 wide.
  static const double crumbToMeta = 6;

  /// The chevron of the back link.
  static const double crumbGlyph = 15;

  /// The space between the back link's chevron and its label.
  static const double crumbGap = 4;

  /// How far the back link reaches into the page's margin.
  static const double crumbHang = 4;

  /// The space between the buttons of the page header from 1024 wide.
  static const double deskToolsGap = 12;

  /// The width of the search field in the page header from 1024 wide.
  static const double deskSearchWidth = 264;

  /// The height of the search field in the page header from 1024 wide.
  static const double deskSearchHeight = 40;

  /// The text size of the search field in the page header from 1024 wide.
  static const double deskSearchText = 14;

  /// The space between the buttons of the page header on a phone.
  static const double toolsGap = 4;

  /// The height of a search field.
  static const double searchHeight = 46;

  /// The padding at the sides of a search field.
  static const double searchPad = 16;

  /// The icon of a search field.
  static const double searchGlyph = 18;

  /// The space between a search field's icon and its text.
  static const double searchGap = 10;

  // ---- the top bar (phone) -----------------------------------------------------

  /// The height of the app bar on a phone.
  static const double topBarHeight = 60;

  /// The padding at the sides of the app bar.
  static const double topBarSide = 24;

  /// The empty space at the end of the app bar, as wide as the back button.
  @Deprecated(
    'No component uses it. '
    'This was deprecated in ledger_ui 5.10.0 and goes in 6.0.',
  )
  static const double topBarSlot = 36;

  /// The logo.
  static const double brandMark = 24;

  /// The space between the logo and the app's name.
  static const double brandGap = 10;

  /// The text size of the app's name in the sidebar.
  static const double wordmarkWide = 30;

  /// The size of an icon button.
  static const double iconButton = 40;

  /// The icon in an icon button.
  static const double iconGlyph = 20;

  /// The size of an icon button with a border.
  static const double ringButton = 36;

  /// The icon in an icon button with a border.
  static const double ringGlyph = 18;

  /// The dot on an icon button that has something new.
  static const double dot = 9;

  /// From the top of an icon button to its dot.
  static const double dotTop = 8;

  /// From the end of an icon button to its dot.
  static const double dotEnd = 9;

  /// The border around an icon button's dot.
  static const double dotRing = 2;

  /// The size of an avatar.
  static const double avatar = 36;

  // ---- the tab bar (phone) -------------------------------------------------------

  /// The height of the tab bar.
  static const double tabBarHeight = 84;

  /// The padding at the sides of the tab bar.
  static const double tabBarSide = 8;

  /// The space below the tabs, for a phone's home indicator.
  static const double tabBarFoot = 22;

  /// The icon of a tab.
  static const double tabGlyph = 22;

  /// The space between a tab's icon and its label.
  static const double tabGap = 6;

  /// The dot that marks the selected tab.
  static const double tick = 4;

  /// How far the selected tab's dot is moved up.
  static const double tickLift = 2;

  /// The round button in the middle of the tab bar.
  static const double disc = 52;

  /// The border around the tab bar's round button.
  static const double discRing = 5;

  /// How far the tab bar's round button is moved down.
  static const double discSink = 2;

  /// The space between the tab bar and what floats above it.
  static const double accessoryGap = 8;

  // ---- the sidebar (desktop) -----------------------------------------------------

  /// The width of the sidebar.
  static const double sideWidth = 248;

  /// The space at the top of the sidebar.
  static const double sideTop = 30;

  /// The space at the sides and at the bottom of the sidebar.
  static const double sidePad = 20;

  /// The space between the groups of the sidebar.
  static const double sideGap = 28;

  /// How far the logo of the sidebar is moved in.
  static const double sideBrandInset = navPad;

  /// The height of the sidebar's button.
  static const double sideAction = 44;

  /// The text size of the sidebar's button.
  static const double sideActionText = 14;

  /// The gap between the sidebar's button and its ring, when its page is open.
  static const double sideActionRingGap = 2;

  /// The ring around the sidebar's button, when its page is open.
  static const double sideActionRing = 1;

  /// The space between two destinations of the sidebar.
  static const double navGap = 2;

  /// The height of a destination in the sidebar.
  static const double navLink = 40;

  /// The padding at the sides of a destination in the sidebar.
  static const double navPad = 12;

  /// The icon of a destination in the sidebar.
  static const double navGlyph = 18;

  /// The space between a destination's icon and its label in the sidebar.
  static const double navGlyphGap = 12;

  /// The space above the profile in the sidebar.
  static const double profileTop = 16;

  /// The padding at the sides of the profile in the sidebar.
  static const double profileSide = navPad;

  /// The space between the avatar, the name and the chevron of the profile.
  static const double profileGap = 12;

  /// The chevron of the profile in the sidebar.
  static const double profileChevron = 16;

  // ---- sheets --------------------------------------------------------------------

  /// The greatest height of a sheet on a phone, as a share of the window.
  static const double sheetMaxShare = 0.9;

  /// The space at the bottom of a sheet.
  static const double sheetFoot = 32;

  /// The width of a dialog.
  static const double dialogWidth = 480;

  /// The width of a dialog that only asks something.
  static const double dialogNarrow = 440;

  /// The greatest height of a dialog, as a share of the window.
  static const double dialogMaxShare = 0.84;

  /// The padding at the sides and at the bottom of a dialog.
  static const double dialogPad = 32;

  /// The width of the handle at the top of a sheet.
  static const double gripWidth = 36;

  /// The height of a sheet's handle.
  static const double gripHeight = 4;

  /// The space above a sheet's handle.
  static const double gripTop = 8;

  /// The space above the title of a sheet.
  static const double sheetHeadTop = 14;

  /// The space above the title of a dialog.
  static const double sheetHeadTopWide = 26;

  /// The space below the title of a sheet or a dialog.
  static const double sheetHeadFoot = 12;

  /// The space between the title and the close button of a sheet or a dialog.
  static const double sheetHeadGap = 12;

  /// The space above the content of a sheet or a dialog.
  static const double sheetBodyTop = 8;

  /// The space above the buttons of a sheet or a dialog.
  static const double sheetFootTop = 20;

  // ---- the toast -------------------------------------------------------------------

  /// The least space at the sides of a toast.
  static const double toastSide = 16;

  /// The space below a toast.
  static const double toastFoot = 24;

  /// The space below a toast on a page with a tab bar.
  static const double toastOverBar = 96;

  /// The space around a toast from 1024 wide.
  static const double toastEdgeWide = 32;

  /// The greatest width of a toast, except on a phone.
  static const double toastWidth = 380;

  /// The least height of a toast.
  static const double toastMinHeight = 56;

  /// The padding of a toast.
  static const double toastPad = 10;

  /// The padding at the start of a toast.
  static const double toastStart = 14;

  /// The space between the icon, the text and the button of a toast.
  static const double toastGap = 12;

  /// The circle around a toast's icon.
  static const double toastMark = 28;

  /// The icon of a toast.
  static const double toastGlyph = 15;

  /// The height of a toast's button.
  static const double toastAction = 36;

  /// The padding at the sides of a toast's button.
  static const double toastActionPadding = 10;

  /// How long a toast is shown.
  static const Duration toastDwell = Duration(seconds: 4);

  /// How long a toast with a button is shown.
  static const Duration toastDwellAction = Duration(seconds: 10);

  /// How far a toast moves as it appears.
  static const double toastRise = 12;

  // ---- buttons ---------------------------------------------------------------------

  /// The least height of a button at any density.
  static const double minimumControlHeight = 28;

  /// The height of a button.
  static const double button = 48;

  /// The padding at the sides of a button.
  static const double buttonPad = 22;

  /// The icon of a button.
  static const double buttonGlyph = 18;

  /// The space between a button's icon and its label.
  static const double buttonGap = 10;

  /// The height of a small button.
  static const double quietButton = 32;

  /// The padding at the sides of a small button.
  static const double quietPad = 12;

  /// The icon of a small button.
  static const double quietGlyph = 15;

  /// The space between a small button's icon and its label.
  static const double quietGap = 6;

  /// The space between two buttons side by side.
  static const double buttonRowGap = 12;

  /// The opacity of a disabled button.
  static const double disabledOpacity = .38;

  // ---- sections --------------------------------------------------------------------

  /// The space between the line above a section's heading and the heading.
  static const double headTop = 11;

  /// The space between a section's heading and the note at its end.
  static const double headGap = 16;

  /// The space below a section's heading.
  static const double headAfter = 8;

  /// The chevron of a section's link.
  static const double linkGlyph = 14;

  /// The space between a section's link and its chevron.
  static const double linkGap = 2;

  // ---- figures -------------------------------------------------------------------

  /// The size of the currency symbol and the cents, as a share of a large
  /// amount's.
  static const double currencyShare = .34;

  /// How far the currency symbol is moved down, as a share of its own size.
  static const double currencyDrop = .07;

  /// The space after the currency symbol, as a share of its own size.
  static const double currencyGap = .08;

  /// How far the cents are moved down, as a share of their own size.
  static const double centsDrop = .07;

  /// The space before the cents, as a share of their own size.
  static const double centsGap = .1;

  /// The space between the cents and the line below them, as a share of their
  /// own size.
  static const double centsUnder = .07;

  /// The line below the cents.
  static const double centsRule = 1;

  /// The text size of a page's main amount from 1024 wide.
  static const double heroFigureWide = 152;

  /// The text size of the amount on a receipt from 1024 wide.
  static const double receiptFigureWide = 120;

  /// The text size of the balance on a bank card from 1024 wide.
  static const double cardFigureWide = 72;

  /// The text size of a section's amount from 1024 wide.
  static const double sectionFigureWide = 56;

  /// The text size of the amount to be confirmed on a phone.
  static const double entryFigure = 56;

  /// The text size of the amount to be confirmed from 1024 wide.
  static const double entryFigureWide = 72;

  /// The space above a page's main amount on a phone.
  @Deprecated(
    'No component uses it. '
    'This was deprecated in ledger_ui 5.10.0 and goes in 6.0.',
  )
  static const double heroFigureTop = 26;

  /// The space above a page's main amount from 1024 wide.
  @Deprecated(
    'No component uses it. '
    'This was deprecated in ledger_ui 5.10.0 and goes in 6.0.',
  )
  static const double heroFigureTopWide = 30;

  /// The height of the double line above a total.
  static const double doubleRule = 4;

  /// The space between a total and the double line above it.
  static const double totalTop = 14;

  /// The text size of a total.
  static const double totalAmount = 15;

  /// The least length of the dots between a name and its value.
  static const double leaderMin = 16;

  /// The height of the dots' line.
  static const double leaderHeight = 3;

  /// The space between the dots and the text at each end.
  static const double leaderInset = 8;

  /// From one dot to the next.
  static const double leaderPitch = 5;

  /// From the start of the line to its first dot.
  static const double leaderCentre = 1.5;

  /// The radius in which a dot has its full colour.
  static const double leaderDot = .85;

  /// The radius at which a dot has faded out.
  static const double leaderFade = 1.15;

  // ---- states --------------------------------------------------------------------

  /// The space above the content of an empty state.
  static const double emptyTop = 26;

  /// The space at the end of an empty state.
  static const double emptyEnd = 20;

  /// The space below the content of an empty state.
  static const double emptyFoot = 24;

  /// The space at the start of an empty state.
  static const double emptyStart = 34;

  /// From the start of an empty state to the first line of its margin.
  static const double emptyMarginRule = 18;

  /// From the start of an empty state to the second line of its margin.
  static const double emptyMarginRule2 = 22;

  /// From one line of an empty state to the next.
  static const double emptyLines = 32;

  /// The space between the seal and the title of an empty state.
  static const double emptyTitleTop = 18;

  /// The text size of an empty state's title.
  static const double emptyTitle = 32;

  /// The line height of an empty state's title.
  static const double emptyTitleLine = 34;

  /// The size of a [LedgerSeal].
  static const double seal = 112;

  /// The angle of a seal, in degrees.
  static const double sealTurn = -7;

  /// The angle of a seal that says a limit is passed, in degrees.
  static const double sealTurnOver = 6;

  /// The angle of a plain seal, in degrees.
  static const double plainSealTurn = -5;

  /// The size of a loading ring.
  @Deprecated(
    'No component uses it. '
    'This was deprecated in ledger_ui 5.10.0 and goes in 6.0.',
  )
  static const double loadingRing = 28;

  /// The line of a loading ring.
  @Deprecated(
    'No component uses it. '
    'This was deprecated in ledger_ui 5.10.0 and goes in 6.0.',
  )
  static const double loadingStroke = 1.5;

  /// The thickness of each of the two lines below what has the focus.
  static const double focusRing = 1.5;

  /// The gap between the two lines below what has the focus.
  static const double focusGap = 2;

  /// The length of the dots that show that something is loading.
  static const double loadingLeader = 96;
}
