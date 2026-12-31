// Frosted's chrome metrics: the sizes of its bars, slabs, sheets and parts as
// the source stylesheet sets them (a phone 390 wide, the sidebar from 1024),
// and the few the system derives where the source draws no instance. Each
// derived constant says so.

import 'package:flutter/widgets.dart' show Color, EdgeInsets, Size;

import 'knobs.dart' show FrostedControlHeights;

/// The sizes and distances in Frosted's components.
abstract final class FrostedChromeMetrics {
  /// The light line round a card: white at 85%.
  static const Color litEdge = Color(0xD9FFFFFF);

  /// The margin at the sides of a page on a phone.
  static const double gutter = 16;

  /// The margin at the sides of a page on a desktop.
  static const double gutterWide = 32;

  /// The space below the last card of a page on a phone.
  static const double pageBottom = 20;

  /// The space below the last card of a page on a desktop.
  static const double pageBottomWide = 40;

  /// The gap between cards in a column on a phone.
  static const double columnGap = 10;

  /// The gap between cards in a column on a desktop.
  static const double columnGapWide = 16;

  // --- top bars ---------------------------------------------------------------

  /// The space above and below the content of a top bar on a phone.
  static const double barInset = 10;

  /// The gap between the two sides of a top bar on a phone.
  static const double barGap = 12;

  /// The gap between the buttons at the end of a top bar on a phone.
  static const double barEndGap = 8;

  /// The size of a button in a top bar on a phone, and the smallest height of
  /// the bar.
  static const double barControl = 40;

  /// The space above the title of a top bar on a desktop.
  static const double barTopWide = 32;

  /// The space below the title of a top bar on a desktop.
  static const double barBottomWide = 8;

  /// The gap between a caption and the title below it on a phone.
  static const double captionGap = 2;

  /// The gap between a caption and the title below it on a desktop.
  static const double captionGapWide = 6;

  /// The blur behind the top bar of a phone.
  static const double topFrostBlur = 20;

  /// How far the blur continues below the top bar of a phone.
  static const double topFrostReach = 16;

  /// Where the blur behind the top bar of a phone starts to fade: at 60% of its
  /// height.
  static const double topFrostSolid = 0.6;

  /// The width of the back button in a page's bar on a phone, and of the empty
  /// space at the other side that keeps the title in the middle.
  static const double detailColumn = 40;

  /// The arrow before the link back to a list, above a title on a desktop.
  static const double crumbGlyph = 14;

  /// The gap between that arrow and its label.
  static const double crumbGap = 2;

  /// How far that link is moved into the margin of the page.
  static const double crumbPull = 3;

  /// The gap between that link and the title below it.
  static const double crumbTitleGap = 6;

  /// The width of the round buttons of a composer. An icon button has a height
  /// of the theme's [FrostedControlHeights] instead ([FrostedIconButtonSize]).
  static const double roundButton = 40;

  /// The width of a small round button.
  static const double roundButtonSmall = 32;

  /// The icon of a round button.
  static const double roundGlyph = 18;

  /// The icon of a small round button.
  static const double roundGlyphSmall = 16;

  /// The width of the dot for unread notifications on the bell.
  static const double bellDot = 7;

  /// The distance of that dot from the top of the bell.
  static const double bellDotTop = 9;

  /// The distance of that dot from the right of the bell.
  static const double bellDotRight = 10;

  /// The ring round that dot.
  static const double bellDotRing = 2;

  /// The width of an avatar in a bar.
  static const double avatar = 40;

  /// The width of an avatar in a row and at the bottom of the sidebar.
  static const double avatarSmall = 36;

  /// The width of an avatar in a row of people.
  static const double avatarLarge = 52;

  /// The width of the avatar on a profile.
  static const double avatarProfile = 80;

  /// The letters of an avatar in a bar.
  static const double avatarType = 14;

  /// The letters of an avatar in a row and at the bottom of the sidebar.
  static const double avatarTypeSmall = 13;

  /// The letters of an avatar in a row of people.
  static const double avatarTypeLarge = 16;

  /// The letters of the avatar on a profile.
  static const double avatarTypeProfile = 28;

  // --- the phone tab bar ----------------------------------------------------

  /// The distance of the bar at the bottom from the sides of the window, also
  /// for a floating action bar.
  static const double tabBarSide = gutter;

  /// The distance of the bar at the bottom from the edge of the window, or the
  /// safe area of the system where that is more.
  static const double tabBarBottom = 12;

  /// The width of a tab from [FrostedBreakpoints.medium] on, where the bar is
  /// only as wide as its tabs.
  static const double tabBarTabMedium = 120;

  /// The smallest width of the bar there when it has an accessory.
  static const double tabBarAccessoryMedium = 480;

  /// The height over which the page fades out below the bar.
  static const double tabBarFade = 104;

  /// Where that fade reaches [tabBarFadeMidAlpha].
  static const double tabBarFadeMid = 0.48;

  /// Where that fade reaches the full colour of the page.
  static const double tabBarFadeLow = 0.8;

  /// The opacity of that fade at [tabBarFadeMid].
  static const double tabBarFadeMidAlpha = 0.88;

  /// The height of the bar.
  static const double slabHeight = 64;

  /// How long the selected background takes to move to another tab or segment.
  static const Duration selectionSlide = Duration(milliseconds: 280);

  /// The distance of the selected tab's background from the edge of the bar,
  /// the same on every side, so that their corners run parallel.
  static const double selectionInset = 4;

  /// The bar's own padding at its ends: none, so that [selectionInset] is the
  /// distance on every side.
  static const double slabInset = 0;

  /// The corner radius of the bar.
  static const double slabRadius = 22;

  /// The distance of the buttons in a floating footer from its edge. With a
  /// button of 44 it is as high as the bar ([slabHeight]).
  static const double footSlabInset = 10;

  /// The blur behind the bar.
  static const double slabBlur = 24;

  /// The saturation of the colours behind the bar.
  static const double slabSaturation = 1.4;

  /// The icon of a tab.
  static const double tabGlyph = 20;

  /// The gap between the icon and the label of a tab.
  static const double tabGap = 4;

  /// The height of the round button in the middle of the bar.
  static const double movePill = 40;

  /// The padding of that button at its start.
  static const double movePillInsetStart = 12;

  /// The padding of that button at its end.
  static const double movePillInsetEnd = 12;

  /// The gap between the icon and the label of that button.
  static const double movePillGap = 4;

  /// The icon of that button.
  static const double movePillGlyph = 16;

  /// The space on each side of that button.
  static const double movePillPadding = 6;

  /// The white ring round that button while its page is open.
  static const double movePillRingInner = 2;

  /// The outer ring round that button, beyond the white one.
  static const double movePillRingOuter = 3.5;

  /// The gap between the bar and an accessory above it.
  static const double accessoryGap = 8;

  /// The blur behind a card.
  static const double frostBlur = 24;

  /// The saturation of the colours behind a card.
  static const double frostSaturation = 1.3;

  // --- the desktop sidebar ----------------------------------------------------

  /// The sidebar's width.
  static const double sideWidth = 240;

  /// The space above the name of the app in the sidebar.
  static const double sideTop = 28;

  /// The padding of the sidebar at its start.
  static const double sideStart = 20;

  /// The padding of the sidebar at its end.
  static const double sideEnd = 16;

  /// The padding of the sidebar at the bottom.
  static const double sideBottom = 24;

  /// The gap between the groups in the sidebar.
  static const double sideGap = 24;

  /// The height of the name of the app.
  static const double brandHeight = 40;

  /// The distance of the app's logo from the start, so that it lines up with
  /// the icons of the links ([navLinkInset] and 3 more).
  static const double brandInset = navLinkInset + 3;

  /// The gap between the logo and the name.
  static const double brandGap = 10;

  /// The width of the logo.
  static const double brandMark = 28;

  /// The corner radius of the logo.
  static const double brandMarkRadius = 9;

  /// The icon in the logo.
  static const double brandMarkGlyph = 18;

  /// The height of the main button in the sidebar.
  static const double sideAct = 40;

  /// The gap between the icon and the label of that button.
  static const double sideActGap = 8;

  /// The icon of that button.
  static const double sideActGlyph = 18;

  /// The height of a link in the sidebar.
  static const double navLink = 40;

  /// The padding of a link in the sidebar at its sides.
  static const double navLinkInset = 14;

  /// The gap between the icon and the label of a link in the sidebar.
  static const double navLinkGap = 12;

  /// The icon of a link in the sidebar.
  static const double navGlyph = 18;

  /// The gap between the links in the sidebar.
  static const double navGap = 2;

  /// The padding at the start of the account at the bottom of the sidebar, so
  /// that the avatar lines up with the icons of the links.
  static const double footInsetStart = navLinkInset + 2;

  /// The padding at the end of the account.
  static const double footInsetEnd = 8;

  /// The padding above and below the account.
  static const double footInsetVertical = 8;

  /// The gap between the avatar and the name.
  static const double footGap = 12;

  /// The gap between the name and the line below it.
  static const double footLineGap = 4;

  // --- buttons ------------------------------------------------------------------

  /// The height of a button at standard density:
  /// [FrostedControlHeights.medium].
  static const double buttonHeight = 44;

  /// The padding of a button at its sides.
  static const double buttonInset = 20;

  /// The gap between the icon and the label of a button.
  static const double buttonGap = 8;

  /// The icon of a button.
  static const double buttonGlyph = 18;

  /// The height of a small button at standard density:
  /// [FrostedControlHeights.small].
  static const double buttonSmallHeight = 32;

  /// The padding of a small button at its sides.
  static const double buttonSmallInset = 14;

  /// The gap between the icon and the label of a small button.
  static const double buttonSmallGap = 6;

  /// The icon of a small button.
  static const double buttonSmallGlyph = 14;

  /// The text size of a small button.
  static const double buttonSmallFontSize = 12;

  /// The height of a wide button at standard density:
  /// [FrostedControlHeights.large].
  static const double buttonWideHeight = 48;

  /// The text size of a wide button.
  static const double buttonWideFontSize = 16;

  /// How much of the text colour is mixed into a glass button on another glass
  /// in light mode, so that it can be told from it.
  static const double glassStepLight = .07;

  /// How much of the text colour is in an empty radio button, an empty checkbox
  /// and a switch that is off, in light mode: 16%.
  static const double openingStepLight = .16;

  /// The same when they are disabled: 8%, before [disabledOpacity], so that
  /// they are paler than those that can be used.
  static const double openingStepOffLight = .08;

  /// [glassStepLight] for dark mode, where the text colour is light.
  static const double glassStepDark = .12;

  /// The old name of [glassStepLight].
  @Deprecated('Use glassStepLight. This was deprecated after frosted_ui 5.6.0.')
  static const double glassStepDay = glassStepLight;

  /// The old name of [glassStepDark].
  @Deprecated('Use glassStepDark. This was deprecated after frosted_ui 5.6.0.')
  static const double glassStepNight = glassStepDark;

  /// The old name of [openingStepLight].
  @Deprecated(
    'Use openingStepLight. This was deprecated after frosted_ui 5.6.0.',
  )
  static const double openingStepDay = openingStepLight;

  /// The old name of [openingStepOffLight].
  @Deprecated(
    'Use openingStepOffLight. This was deprecated after frosted_ui 5.6.0.',
  )
  static const double openingStepOffDay = openingStepOffLight;

  /// The opacity of what is disabled. A row that is disabled has it once, with
  /// its control inside.
  static const double disabledOpacity = 0.45;

  // --- money --------------------------------------------------------------------

  /// The largest number on a desktop.
  static const double moneyGiant = 96;

  /// A very large number.
  static const double moneyDisplay = 64;

  /// A large number.
  static const double moneyFigure = 40;

  /// A smaller large number.
  static const double moneyFigureSmall = 28;

  /// The size of the dollar sign and the cents beside the largest number.
  static const double moneyCentsGiant = 40;

  /// The size of the dollar sign and the cents beside a very large number.
  static const double moneyCentsDisplay = 28;

  /// The size of the dollar sign and the cents beside a large number.
  static const double moneyCentsFigure = 16;

  /// The size of the dollar sign and the cents beside a smaller large number.
  static const double moneyCentsFigureSmall = 16;

  /// How far the dollar sign and the cents are below the top of the largest
  /// number, in ems.
  static const double moneyDropGiant = 0.12;

  /// How far the dollar sign and the cents are below the top of a very large
  /// number, in ems.
  static const double moneyDropDisplay = 0.1;

  /// How far the dollar sign and the cents are below the top of a large number,
  /// in ems.
  static const double moneyDropFigure = 0.14;

  /// How far the dollar sign and the cents are below the top of a smaller large
  /// number, in ems.
  static const double moneyDropFigureSmall = 0.06;

  /// The space between the dollar sign and the number, in ems.
  static const double moneyCurrencyGap = 0.05;

  /// The space between the number and the cents, in ems.
  static const double moneyCentsGap = 0.03;

  /// The gap between the number on the start page and its header.
  static const double heroFigureTop = 14;

  /// The gap between the number on the start page and its change.
  static const double heroFigureBottom = 10;

  /// The gap between a number and the comparison below it, as "of $2,700".
  static const double figureOfGap = 8;

  // --- the light ------------------------------------------------------------------

  /// The height of the patches of colour at the top of a page on a phone.
  static const double lightField = 560;

  /// The height of the patches of colour at the top of a page on a desktop.
  static const double lightFieldWide = 640;

  /// The blur of a patch of colour on a phone.
  static const double lightBlur = 56;

  /// The blur of a patch of colour on a desktop.
  static const double lightBlurWide = 72;

  // --- sheets, menus, toasts -----------------------------------------------

  /// The space above the handle of a sheet on a phone.
  static const double sheetTop = 8;

  /// The padding of a sheet on a phone at its sides.
  static const double sheetSide = 16;

  /// The padding of a sheet on a phone at the bottom.
  static const double sheetBottom = 24;

  /// The gap between what is in a sheet on a phone.
  static const double sheetGap = 12;

  /// How much of the window's height a sheet on a phone takes at most.
  static const double sheetMaxFraction = 0.88;

  /// The width of a dialog on a desktop.
  static const double sheetWideWidth = 440;

  /// The corner radius of a dialog on a desktop.
  static const double sheetWideRadius = 20;

  /// How much of the window's height a dialog on a desktop leaves free at
  /// least.
  static const double sheetWideMargin = 64;

  /// The padding of a dialog on a desktop at the top.
  static const double sheetWideTop = 20;

  /// The padding of a dialog on a desktop at its sides.
  static const double sheetWideSide = 24;

  /// The padding of a dialog on a desktop at the bottom.
  static const double sheetWideBottom = 24;

  /// The width of a side sheet ([FrostedSheet.showSide]). It leaves at least 56
  /// of the window free.
  static const double sideSheetWidth = 360;

  /// The width of a sheet's handle.
  static const double grabberWidth = 36;

  /// The height of a sheet's handle.
  static const double grabberHeight = 4;

  /// The gap between the handle and the header.
  static const double grabberGap = 12;

  /// The smallest height of a sheet's header.
  static const double sheetHead = 40;

  /// The gap between the title and the close button of a sheet.
  static const double sheetHeadGap = 12;

  /// The gap between the header and the content of a sheet.
  static const double sheetBodyGap = 12;

  /// The gap between the content and the footer of a sheet.
  static const double sheetFootGap = 12;

  /// The gap between the content and the buttons of a sheet, as between the
  /// fields of a form.
  static const double sheetFormFootGap = 16;

  /// How long a sheet takes to open.
  static const Duration sheetIn = Duration(milliseconds: 320);

  /// How long a sheet takes to close.
  static const Duration sheetOut = Duration(milliseconds: 220);

  /// The smallest height of an option. There is a thin line between two.
  static const double option = 52;

  /// The padding of an option above and below.
  static const double optionInset = 6;

  /// The padding of an option at its end.
  static const double optionInsetEnd = 4;

  /// The gap between what is in an option.
  static const double optionGap = 12;

  /// The width of the check mark's circle in an option.
  static const double optionCheck = 24;

  /// The check mark in an option.
  static const double optionCheckGlyph = 14;

  /// The greatest width of a menu that has only labels, and the width of one
  /// with more in its rows or a caption.
  static const double menuWidth = 288;

  /// The smallest width of a menu that has only labels.
  static const double menuLeast = 180;

  /// The padding of a menu.
  static const double menuInset = 6;

  /// The corner radius of a menu.
  static const double menuRadius = 16;

  /// The gap between a menu and what opens it.
  static const double menuGap = 8;

  /// The gap between a select and its list, small enough that the list covers
  /// the help text below the field.
  static const double listGap = 4;

  /// The gap between the items of a menu.
  static const double menuItemsGap = 2;

  /// The space above the header of a menu.
  static const double menuHeadTop = 8;

  /// The padding of a menu's header at its sides.
  static const double menuHeadSide = 10;

  /// The space below the header of a menu.
  static const double menuHeadBottom = 6;

  /// The smallest height of a menu's row. With a larger
  /// [FrostedControlHeights.medium] it has that.
  static const double menuItem = 40;

  /// The padding of a menu's item at its sides.
  static const double menuItemInset = 10;

  /// The corner radius of a menu's item.
  static const double menuItemRadius = 10;

  /// The gap between the columns of a menu's item.
  static const double menuItemGap = 10;

  /// The check mark of a menu's item.
  static const double menuItemGlyph = 16;

  /// The smallest height of a toast.
  static const double toastHeight = 52;

  /// The padding of a toast.
  static const double toastInset = 8;

  /// The padding of a toast at its start.
  static const double toastInsetStart = 12;

  /// The corner radius of a toast.
  static const double toastRadius = 16;

  /// The gap between what is in a toast.
  static const double toastGap = 12;

  /// The width of the circle round a toast's icon.
  static const double toastMark = 28;

  /// The icon of a toast.
  static const double toastMarkGlyph = 16;

  /// The height of a toast's button.
  static const double toastAct = 36;

  /// The padding of a toast's button at its sides.
  static const double toastActInset = 14;

  /// The distance of a toast from the sides of the window.
  static const double toastSide = 16;

  /// The distance of a toast from the bar at the bottom, the footer of a page
  /// or the safe area.
  static const double toastOverBar = 12;

  /// The distance of a toast from the bottom of the window on a desktop.
  static const double toastWideEdge = 32;

  /// The greatest width of a toast. With a shorter text it is as wide as that.
  static const double toastWideWidth = 440;

  /// How far a toast moves up while it appears.
  static const double toastRise = 16;

  /// How long a toast stays: 4 seconds.
  static const Duration toastDwell = Duration(seconds: 4);

  /// How long a toast with a button stays: 10 seconds. The time stops while the
  /// pointer is over it or it has the focus.
  static const Duration toastDwellAction = Duration(seconds: 10);

  // --- marks ---------------------------------------------------------------------

  /// The width of a monogram or an icon mark.
  static const double mark = 36;

  /// The corner radius of a monogram or an icon mark.
  static const double markRadius = 11;

  /// The icon of an icon mark.
  static const double markGlyph = 18;

  /// The letters of a monogram.
  static const double markType = 13;

  /// The width of a large monogram or icon mark.
  static const double markLarge = 56;

  /// The corner radius of a large monogram or icon mark.
  static const double markLargeRadius = 17;

  /// The icon of a large icon mark.
  static const double markLargeGlyph = 24;

  /// The letters of a large monogram.
  static const double markLargeType = 20;

  /// The width of a small monogram or icon mark.
  static const double markSmall = 32;

  /// The corner radius of a small monogram.
  static const double markSmallRadius = 10;

  /// The icon of a small icon mark.
  static const double markSmallGlyph = 16;

  /// The letters of a small monogram.
  static const double markSmallType = 12;

  /// The width of a dark mark.
  static const double inkMark = 28;

  /// The corner radius of a dark mark.
  static const double inkMarkRadius = 9;

  /// The icon of a dark mark.
  static const double inkMarkGlyph = 18;

  /// The size of a date block.
  static const Size dateBlock = Size(40, 44);

  /// The corner radius of a date block.
  static const double dateBlockRadius = 11;

  /// The gap between the month and the day in a date block.
  static const double dateGap = 4;

  /// The height of a chip.
  static const double chipHeight = 24;

  /// The padding of a chip at its sides.
  static const double chipInset = 10;

  /// The gap between the icon and the label of a chip.
  static const double chipGap = 4;

  /// The icon of a chip.
  static const double chipGlyph = 14;

  /// The height of a label on a bank card.
  static const double glassPillHeight = 24;

  /// The padding of a label on a bank card at its sides.
  static const double glassPillInset = 10;

  /// The icon of a label on a bank card.
  static const double glassPillGlyph = 14;

  /// The blur behind a label on a bank card.
  static const double glassPillBlur = 8;

  /// The padding of a segmented control.
  static const double segmentsInset = 2;

  /// The gap between the segments of a segmented control.
  static const double segmentsGap = 2;

  /// Not used any more: a segmented control has the height
  /// [FrostedControlHeights.medium].
  @Deprecated(
    'A segmented control stands at FrostedThemeData.controlHeights.medium, '
    'each segment segmentsInset less on either side. '
    'This feature was deprecated after frosted_ui 5.1.0.',
  )
  static const double segmentHeight = 28;

  /// The smallest width of a segment.
  static const double segmentMinWidth = 36;

  /// The padding of a segment at its sides.
  static const double segmentInset = 10;

  /// Not used any more: a segmented control has the height
  /// [FrostedControlHeights.medium].
  @Deprecated(
    'A filled segmented control stands at FrostedThemeData.controlHeights.medium, '
    'each segment segmentsInset less on either side. '
    'This feature was deprecated after frosted_ui 5.1.0.',
  )
  static const double segmentFillHeight = 38;

  /// The width of a colour's circle.
  static const double swatch = 8;

  /// The width of the dot for a visit.
  static const double visitDot = 10;

  /// The width of the dot for something unread.
  static const double unreadDot = 8;

  /// The ring that is cut out round the dot for something unread.
  static const double unreadDotRing = 2;

  // --- structure -------------------------------------------------------------------

  /// The padding of a card on a phone.
  static const double tileInset = 16;

  /// The padding of a card on a desktop.
  static const double tileInsetWide = 20;

  /// The smallest height of a card's header.
  static const double tileHead = 24;

  /// The gap between the header and the content of a card.
  static const double tileHeadGap = 12;

  /// The gap between the two sides of a card's header.
  static const double tileHeadRowGap = 12;

  /// The space above the title of a section.
  static const double sectionHeadTop = 10;

  /// The padding of a section's title at its sides.
  static const double sectionHeadInset = 2;

  /// The padding of a list above and below its rows.
  static const double listInset = 8;

  /// The padding below the rows of a list with a header on a desktop.
  static const double listBottomWide = 12;

  /// The smallest height of a row.
  static const double row = 52;

  /// The padding of a row above and below.
  static const double rowInset = 6;

  /// The gap between what is in a row.
  static const double rowGap = 12;

  /// The gap between the lines of a row.
  static const double rowLineGap = 1;

  /// The gap between the lines at the end of a row.
  static const double rowEndGap = 4;

  /// The icon for a pending payment in a row.
  static const double rowPendingGlyph = 12;

  /// The gap between that icon and its label.
  static const double rowPendingGap = 4;

  /// The width of the column with the account on a desktop.
  static const double rowAccountWide = 148;

  /// The icon in the column with the account.
  static const double rowAccountGlyph = 16;

  /// The gap between the icon and the name in the column with the account.
  static const double rowAccountGap = 8;

  /// The smallest width of a row's amount on a desktop.
  static const double rowAmountWide = 96;

  /// The space above the title of a day in a list.
  static const double dayTop = 14;

  /// The space above the title of a day at the top of a list.
  static const double dayTopFirst = 2;

  /// The space below the title of a day in a list.
  static const double dayBottom = 4;

  /// The space above the line between two months in a list.
  static const double monthDividerTop = 10;

  /// The space below the line between two months in a list.
  static const double monthDividerBottom = 16;

  /// How far the background of a marked row reaches beyond the other rows.
  static const double rowMarkBleed = 10;

  /// The corner radius of that background.
  static const double rowMarkRadius = 12;

  /// The smallest height of a row with a label and a value.
  static const double keyValue = 52;

  /// The padding of a row with a label and a value above and below.
  static const double keyValueInset = 8;

  /// The gap between the label and the value.
  static const double keyValueGap = 12;

  /// The gap between what is in a value.
  static const double keyValuePartsGap = 8;

  /// The gap between the two lines of a value.
  static const double keyValueLineGap = 2;

  /// The arrow of a row with a label and a value.
  static const double keyValueGlyph = 16;

  /// The gap between labels and values in a grid on a desktop.
  static const double keyValueGridGap = 16;

  /// The padding of a label and its value in a grid above and below.
  static const double keyValueGridInset = 12;

  /// The gap between a label and its value in a grid.
  static const double keyValueGridLineGap = 4;

  /// The distance of the arrow from the top in a grid, so that it is beside the
  /// value.
  static const double keyValueGridChevronTop = 35;

  /// How many labels with a value are in a row of the grid.
  static const int keyValueGridColumns = 3;

  /// The padding of a statistic above and below on a phone.
  static const double statInset = 10;

  /// The gap between the label and the number of a statistic on a phone.
  static const double statGap = 12;

  /// The gap on each side of the line between statistics on a desktop.
  static const double statGapWide = 24;

  /// The gap between the label and the number of a statistic on a desktop.
  static const double statLineGapWide = 6;

  /// The space below a row of statistics on a desktop.
  static const double statsBottomWide = 4;

  /// The gap between what is at the top of a detail page.
  static const double recordGap = 16;

  /// The gap between the mark and the text there.
  static const double recordMarkGap = 12;

  /// The gap between the number and its comparison there.
  static const double recordFigureGap = 10;

  /// The gap between the chips there.
  static const double recordChipsGap = 8;

  /// How far the chips there are moved up to the text.
  static const double recordChipsPull = 6;

  /// The space above the mark at the top of a payment's page.
  static const double transactionTop = 28;

  /// The space below the last line there.
  static const double transactionBottom = 24;

  /// The gap between what is there.
  static const double transactionGap = 6;

  /// The space above the amount there.
  static const double transactionFigureTop = 14;

  /// The space below the amount there.
  static const double transactionFigureBottom = 12;

  /// The gap below the mark there.
  static const double transactionMarkGap = 8;

  /// The gap between the facts there.
  static const double transactionMetaGap = 8;

  /// The space above the top of a page to check a payment.
  static const double reviewTop = 24;

  /// The space below it.
  static const double reviewBottom = 24;

  /// The gap between what is there.
  static const double reviewGap = 8;

  /// The space above the amount there.
  static const double reviewFigureTop = 8;

  /// The space below the amount there.
  static const double reviewFigureBottom = 4;

  /// The height of the coloured line along the top of a large card.
  static const double heroRim = 1;

  /// The padding of a notification above and below.
  static const double noteInset = 12;

  /// The gap between what is in a notification.
  static const double noteGap = 12;

  /// The icon of a notification.
  static const double noteGlyph = 16;

  /// The gap between the text of a notification and its time.
  static const double noteWhenGap = 4;

  /// The gap between what is in the newest notification.
  static const double noteNewGap = 14;

  /// The gap between the dot and the label of the newest notification.
  static const double noteNewHeadGap = 8;

  /// The gap between the lines of the newest notification's title.
  static const double noteNewLineGap = 6;

  /// The space above the avatar on a profile.
  static const double profileTop = 28;

  /// The gap between the avatar and the name on a profile.
  static const double profileAvatarGap = 8;

  /// The gap between the lines of a profile.
  static const double profileGap = 6;

  /// The space above the facts of a profile.
  static const double profileFactsGap = 10;

  /// The corner radius of a date in a rent chart.
  static const double ticketRadius = 10;

  /// The padding of a date in a rent chart.
  static const double ticketInset = 8;

  /// The padding of a date in a rent chart at its end.
  static const double ticketInsetEnd = 12;

  /// The gap between what is in a date of a rent chart.
  static const double ticketGap = 10;

  /// The gap between the lines of a date in a rent chart.
  static const double ticketLineGap = 2;

  /// The height of a line with due dates.
  static const double dueLine = 8;

  /// The width of a point on a line with due dates.
  static const double dueBead = 8;

  /// The distance of the points from the ends of that line.
  static const double dueInset = 4;

  /// The gap between the labels of that line.
  static const double dueLabelGap = 8;

  // --- meters and the prism ---------------------------------------------------------

  /// The height of a bar in several colours.
  static const double frostedTrack = 40;

  /// The height of a bar in several colours on the spending page of a desktop.
  static const double frostedTrackWide = 56;

  /// The height of a small bar in several colours.
  static const double frostedTrackSmall = 16;

  /// The smallest height of a bar in several colours.
  static const double frostedTrackLeast = 10;

  /// The gap between the colours of that bar.
  static const double frostedGap = 1;

  /// The width of the mark for the expected value.
  static const double paceTick = 1.5;

  /// How far that mark reaches above and below the bar.
  static const double paceReach = 6;

  /// How far that mark reaches above and below a small bar.
  static const double paceReachSmall = 5;

  /// The ring round that mark.
  static const double paceRing = 1.5;

  /// The gap between the bar and its scale.
  static const double frostedScaleGap = 10;

  /// The smallest height of the bar's scale.
  static const double frostedScaleHeight = 16;

  /// The gap between that mark and its label.
  static const double paceLabelGap = 8;

  /// The distance of a label from the edge of its colour.
  static const double frostedLabelInset = 10;

  /// The distance of a label from the end of the bar.
  static const double frostedLabelInsetEnd = 16;

  /// The gap between the labels in a bar.
  static const double frostedLabelGap = 4;

  /// The height of a meter.
  static const double bar = 6;

  /// The height of a thin meter.
  static const double barThin = 4;

  /// The height of a round meter.
  static const double tube = 8;

  /// The height of a large round meter.
  static const double tubeLarge = 12;

  /// The width of the mark on a round meter.
  static const double tubeTick = 1.5;

  /// The height of the mark on a round meter.
  static const double tubeTickHeight = 20;

  /// The height of the mark on a round meter in a comparison.
  static const double tubeTickHeightCompare = 16;

  /// The height of a meter that can go over its limit.
  static const double overBar = 6;

  /// The height of a large meter that can go over its limit.
  static const double overBarLarge = 10;

  /// The gap between its two ranges.
  static const double overBarGap = 2;

  /// The height of its scale.
  static const double overBarScale = 14;

  /// The gap between it and its scale.
  static const double overBarScaleGap = 8;

  /// The height of a meter at the bottom of a panel.
  static const double meter = 4;

  /// The height of a meter at the bottom of a small panel.
  static const double meterSmall = 3;

  /// The gap between what is in a meter.
  static const double meterGap = 1;

  /// The width of the bar for how much of a card's credit is used.
  static const double utilWidth = 180;

  /// The height of that bar.
  static const double utilHeight = 4;

  /// The gap between the columns of a legend.
  static const double legendColumnGap = 16;

  /// The gap between the entries of a legend.
  static const double legendRowGap = 12;

  /// The gap between the colour and the text of a legend's entry.
  static const double legendSwatchGap = 8;

  /// The gap between the lines of a legend's entry.
  static const double legendLineGap = 4;

  /// The size of a line in a chart's legend.
  static const Size keyLine = Size(16, 2);

  /// The gap between that line and its label.
  static const double keyGap = 8;

  /// The gap between the entries of a legend below a chart.
  static const double keysGap = 16;

  /// The gap between the entries of a legend in a chart's header.
  static const double keysGapHead = 12;

  /// The padding of a merchant's row above and below.
  static const double merchantInset = 6;

  /// The gap between the columns of a merchant's row.
  static const double merchantGap = 12;

  /// The gap between a merchant's row and its bar.
  static const double merchantBarGap = 6;

  /// The padding of a merchant's card on a desktop.
  static const double merchantCardInset = 16;

  /// The gap between the rows of a merchant's card.
  static const double merchantCardGap = 12;

  /// The gap between the shares below a number.
  static const double partsGap = 8;

  /// The gap between what is in a share.
  static const double partGap = 10;

  /// The space between a number and the shares below it.
  static const double partsTop = 14;

  /// The gap between the labels of the shares.
  static const double partShareGap = 8;

  // --- the mosaic ---------------------------------------------------------------

  /// The height of a group of panels on a phone.
  static const double mosaicHeight = 540;

  /// The height of a group of panels on a desktop.
  static const double mosaicHeightWide = 520;

  /// The gap between the panels.
  static const double mosaicGap = 6;

  /// The padding of a panel on a phone.
  static const double paneInset = 10;

  /// The padding of a panel on a desktop.
  static const double paneInsetWide = 12;

  /// The gap between what is in a panel.
  static const double paneGap = 6;

  /// The gap between what is at the bottom of a panel.
  static const double paneFooterGap = 8;

  /// The padding of a small panel on a phone.
  static const double paneSmallInset = 8;

  /// The padding of a small panel on a desktop.
  static const EdgeInsets paneSmallInsetWide = EdgeInsets.symmetric(
    vertical: 10,
    horizontal: 12,
  );

  /// The gap between what is in a small panel.
  static const double paneSmallGap = 2;

  /// The smallest width of a column of panels before they share the rest.
  static const double mosaicBasis = 24;

  /// The padding of the card round the panels.
  static const double mosaicTileInset = 8;

  /// The distance of its header from the edge on a phone.
  static const double mosaicHeadInset = 8;

  /// The distance of its header from the edge on a desktop.
  static const double mosaicHeadInsetWide = 12;

  /// The smallest height of its header on a phone.
  static const double mosaicHead = 32;

  /// The smallest height of its header on a desktop.
  static const double mosaicHeadWide = 36;

  /// The gap between what is in the middle of a rent chart.
  static const double rentGap = 12;

  /// The width of a date in a rent chart on a desktop.
  static const double rentTicketWide = 340;

  // --- the card ----------------------------------------------------------------

  /// How many times as wide as high a credit card is.
  static const double cardAspect = 1.586;

  /// The corner radius of a credit card on a phone.
  static const double cardRadius = 16;

  /// The corner radius of a credit card on a desktop.
  static const double cardRadiusWide = 18;

  /// How far a credit card is turned on a desktop, in degrees.
  static const double cardTurnWide = -4;

  /// The padding of a credit card on a phone.
  static const double cardInset = 18;

  /// The padding of a credit card on a desktop.
  static const double cardInsetWide = 20;

  /// The blur behind a credit card.
  static const double cardFrostBlur = 16;

  /// The place of the glow below a credit card on a phone, from the edges of
  /// the card.
  static const EdgeInsets cardGlow = EdgeInsets.fromLTRB(28, 24, 28, 8);

  /// The place of the glow below a credit card on a desktop, from the edges of
  /// the card.
  static const EdgeInsets cardGlowWide = EdgeInsets.fromLTRB(60, 44, 60, 16);

  /// The blur of the glow on a phone.
  static const double cardGlowBlur = 36;

  /// The blur of the glow on a desktop.
  static const double cardGlowBlurWide = 44;

  /// The text size of a credit card's brand.
  static const double cardBrandType = 20;

  /// The gap between the logo and the brand of a credit card.
  static const double cardBrandGap = 8;

  /// The gap between the lines in the middle of a credit card.
  static const double cardMidGap = 8;

  /// The space between the digits of a credit card's number, in ems.
  static const double cardNumberTracking = 0.04;

  /// The width of the rings on a credit card.
  static const double cardOrbits = 380;

  /// The distance of the rings from the right edge, beyond it.
  static const double cardOrbitsRight = -120;

  /// The distance of the rings from the top edge, above it.
  static const double cardOrbitsTop = -140;

  /// The space round a credit card on a desktop.
  static const EdgeInsets cardStageWide = EdgeInsets.fromLTRB(28, 16, 28, 4);

  /// The space round a credit card on the page for cards.
  static const EdgeInsets cardStageCards = EdgeInsets.fromLTRB(8, 12, 8, 8);

  /// The width of a credit card on the page for cards.
  static const double cardStageWidth = 300;

  /// The size of a small debit card.
  static const Size debitCard = Size(92, 58);

  /// The corner radius of a small debit card.
  static const double debitCardRadius = 9;

  /// The padding of a small debit card.
  static const double debitCardInset = 8;

  /// The width of the mark on a small debit card.
  static const double debitCardMark = 18;

  /// The corner radius of that mark.
  static const double debitCardMarkRadius = 6;

  /// The icon in that mark.
  static const double debitCardMarkGlyph = 12;

  /// The gap between a small debit card and its text.
  static const double debitCardGap = 14;

  /// The gap on each side of the line between a card's numbers.
  static const double cardFigureGap = 12;

  /// The gap between the lines of a card's number.
  static const double cardFigureLineGap = 4;

  /// The space above and below a card's numbers on a desktop.
  static const double cardFigureInsetWide = 10;

  /// The space above the bar for a card's limit.
  static const double limitTop = 4;

  /// The space below the bar for a card's limit.
  static const double limitBottom = 2;

  /// The gap between that bar and its scale.
  static const double limitScaleGap = 8;

  /// The blur over a frozen card.
  static const double frostBlur5 = 5;

  /// The width of the circle round a frozen card's snowflake.
  static const double frostMark = 48;

  /// A frozen card's snowflake.
  static const double frostMarkGlyph = 24;

  /// The gap between the snowflake and its label.
  static const double frostGap = 8;

  /// The width of the mark in the banner of a frozen card.
  static const double bannerMark = 36;

  /// The icon in that mark.
  static const double bannerMarkGlyph = 18;

  /// The gap between that mark and its text.
  static const double bannerGap = 12;

  /// The padding of that banner.
  static const EdgeInsets bannerInset = EdgeInsets.symmetric(
    vertical: 14,
    horizontal: 16,
  );

  /// The width of the mark in the dialog to freeze a card.
  static const double freezeMark = 56;

  /// The icon in that mark.
  static const double freezeMarkGlyph = 24;

  /// The height of a statement's line.
  static const double statementLine = 12;

  /// The space above a statement's line.
  static const double statementLineTop = 2;

  /// The distance of a statement's line from the sides.
  static const double statementLineInset = 6;

  /// The distance of the line itself from the top.
  static const double statementRuleTop = 5.5;

  /// The width of a point on a statement's line.
  static const double statementBead = 12;

  /// The height of the labels of a statement's line.
  static const double statementLabels = 42;

  /// The space above and below those labels.
  static const double statementLabelsGap = 10;

  /// The gap between the lines of those labels.
  static const double statementLabelLineGap = 4;

  /// The corner radius of the panel with a card's number.
  static const double numberRadius = 14;

  /// The padding of the panel with a card's number.
  static const EdgeInsets numberInset = EdgeInsets.symmetric(
    vertical: 14,
    horizontal: 16,
  );

  /// The gap between the lines of the panel with a card's number.
  static const double numberGap = 8;

  /// The gap between the facts below a card's number.
  static const double numberFactsGap = 12;

  /// The distance of those facts from the edge.
  static const double numberFactsInset = 4;

  /// The gap between the lines of such a fact.
  static const double numberFactLineGap = 6;

  // --- home pieces ----------------------------------------------------------------

  /// The gap between the quick actions.
  static const double actionGap = 4;

  /// The padding round the quick actions.
  static const EdgeInsets actionsInset = EdgeInsets.symmetric(
    vertical: 14,
    horizontal: 8,
  );

  /// The width of a quick action's circle.
  static const double actionRound = 44;

  /// The icon of a quick action.
  static const double actionGlyph = 18;

  /// The gap between the circle and the label of a quick action.
  static const double actionLabelGap = 8;

  /// The corner radius of a card for a way to move money.
  static const double moveActRadius = 14;

  /// The padding of that card on a phone.
  static const double moveActInset = 10;

  /// The padding of that card on a desktop.
  static const double moveActInsetWide = 16;

  /// The width of its circle on a phone.
  static const double moveActRound = 32;

  /// The width of its circle on a desktop.
  static const double moveActRoundWide = 40;

  /// Its icon on a phone.
  static const double moveActGlyph = 16;

  /// Its icon on a desktop.
  static const double moveActGlyphWide = 18;

  /// The gap between its circle and its text on a phone.
  static const double moveActGap = 10;

  /// The gap between its circle and its text on a desktop.
  static const double moveActGapWide = 14;

  /// The gap between its lines on a phone.
  static const double moveActLineGap = 2;

  /// The gap between its lines on a desktop.
  static const double moveActLineGapWide = 4;

  /// The gap between two of those cards.
  static const double moveActsGap = 8;

  /// The padding of an account's card on a phone.
  static const double accountInset = 14;

  /// The padding of an account's card on a desktop.
  static const EdgeInsets accountInsetWide = EdgeInsets.symmetric(
    vertical: 18,
    horizontal: 20,
  );

  /// The gap between what is in an account's card.
  static const double accountGap = 10;

  /// The gap between an account's card and its note.
  static const double accountNoteGap = 6;

  /// The padding of a goal above and below.
  static const double goalInset = 10;

  /// The gap between what is in a goal.
  static const double goalGap = 10;

  /// The gap between what is in a goal's header.
  static const double goalHeadGap = 12;

  /// The gap between the columns of a goal's card.
  static const double goalCardColumnGap = 12;

  /// The gap between the rows of a goal's card on a phone.
  static const double goalCardRowGap = 10;

  /// The gap between the rows of a goal's card on a desktop.
  static const double goalCardRowGapWide = 14;

  /// The gap between a goal's amount and what follows it.
  static const double goalCardFigureGap = 8;

  /// The gap between a goal's bar and its percentage.
  static const double goalCardBarGap = 12;

  /// The smallest width of a goal's percentage.
  static const double goalCardShare = 40;

  /// The padding of an empty card for something new.
  static const double ghostInset = 16;

  /// The corner radius of an empty card for something new.
  static const double ghostRadius = 14;

  /// The width of the plus on the card for a new goal.
  static const double newGoalPlus = 36;

  /// The corner radius of the plus's background.
  static const double newGoalPlusRadius = 11;

  /// The icon of the plus.
  static const double newGoalPlusGlyph = 18;

  /// The icon of the card for a new goal.
  static const double newGoalGlyph = 16;

  /// The gap between what is in that card on a phone.
  static const double newGoalGap = 12;

  /// The gap between what is in that card on a desktop.
  static const double newGoalGapWide = 16;

  /// The corner radius of a nudge.
  static const double nudgeRadius = 14;

  /// The padding of a nudge.
  static const EdgeInsets nudgeInset = EdgeInsets.fromLTRB(12, 10, 10, 10);

  /// The width of a nudge's mark.
  static const double nudgeMark = 28;

  /// The icon in a nudge's mark.
  static const double nudgeMarkGlyph = 16;

  /// The gap between a nudge's mark and its text.
  static const double nudgeGap = 12;

  /// The gap between quick amounts.
  static const double quickAmountsGap = 8;

  /// The corner radius of a quick amount.
  static const double quickAmountRadius = 12;

  /// The padding of a quick amount.
  static const EdgeInsets quickAmountInset = EdgeInsets.symmetric(
    vertical: 10,
    horizontal: 6,
  );

  /// The gap between the lines of a quick amount.
  static const double quickAmountGap = 4;

  /// The corner radius of a suggestion.
  static const double suggestRadius = 14;

  /// The padding of a suggestion.
  static const double suggestInset = 12;

  /// The width of a suggestion's mark.
  static const double suggestMark = 36;

  /// The corner radius of a suggestion's mark.
  static const double suggestMarkRadius = 11;

  /// The icon in a suggestion's mark.
  static const double suggestMarkGlyph = 18;

  /// The gap between a suggestion's mark and its text.
  static const double suggestGap = 12;

  /// The corner radius of a card to browse.
  static const double browseRadius = 12;

  /// The padding of a card to browse.
  static const double browseInset = 10;

  /// The gap between its mark and its text.
  static const double browseGap = 10;

  /// The gap between two cards to browse.
  static const double browseCardsGap = 8;

  /// The padding of a month switch.
  static const double monthSwitchInset = 2;

  /// The gap between what is in a month switch.
  static const double monthSwitchGap = 4;

  /// The width of a month switch's arrow button.
  static const double monthArrow = 32;

  /// The arrow of a month switch.
  static const double monthArrowGlyph = 16;

  /// The height of the month in a month switch.
  static const double monthHeight = 32;

  /// The arrow beside the month.
  static const double monthGlyph = 14;

  /// The gap between that arrow and the month.
  static const double monthGap = 4;

  /// The distance of the month from the edge on a desktop.
  static const double monthInsetWide = 8;

  /// The distance of the label for the month before from the edge.
  static const double monthPrevInset = 4;

  /// The gap between the lines of the header on a spending page.
  static const double monthHeadGap = 8;

  /// The gap between that header and its bar.
  static const double monthHeadBottom = 16;

  /// The space above the footer on a spending page.
  static const double monthFootTop = 14;

  /// The space below that footer.
  static const double monthFootBottom = 16;

  /// The gap between what is in that footer.
  static const double monthFootGap = 8;

  /// The gap between the columns of a spending page on a desktop.
  static const double spentColumnGap = 48;

  /// The gap between the rows of a spending page on a desktop.
  static const double spentRowGap = 24;

  /// The gap between what is in an insight.
  static const double insightGap = 12;

  /// The icon of an insight.
  static const double insightKindGlyph = 16;

  /// The gap between an insight's icon and its label.
  static const double insightKindGap = 6;

  /// The gap between the visits in an insight.
  static const double visitsGap = 6;

  /// The gap between what is in a comparison of money in and out.
  static const double flowGap = 14;

  /// The gap between its two amounts.
  static const double flowFiguresGap = 16;

  /// The gap between the lines of an amount.
  static const double flowFigureGap = 8;

  /// The gap between the comparison and its scale.
  static const double flowScaleGap = 8;

  /// The gap between the two sides of its note.
  static const double flowNoteGap = 12;

  /// The gap between the lines for each account.
  static const double splitGap = 14;

  /// The gap between what is in the line for an account.
  static const double splitLineGap = 8;

  /// The gap between what is in the header above those lines.
  static const double splitHeadGap = 10;

  // --- charts ---------------------------------------------------------------------

  /// The space between a chart and what is above it.
  static const double chartTop = 16;

  /// The gap between a chart and the names of the months.
  static const double chartLabelsGap = 8;

  /// How far before the end of a chart the names of the months stop on a phone.
  static const double chartLabelsEnd = 40;

  /// How far before the end of a chart the names of the months stop on a
  /// desktop.
  static const double chartLabelsEndWide = 48;

  /// The same for a chart with a gap, on a phone.
  static const double chartLabelsEndGap = 36;

  /// The same for a chart with a gap, on a desktop.
  static const double chartLabelsEndGapWide = 40;

  /// The height of the labels at the ends of a chart.
  static const double chartLabels = 16;

  /// The distance of a note from the edge of the chart.
  static const double chartNoteInset = 6;

  /// The gap between a note and what it is about, above or below it.
  static const double chartNoteGap = 4;

  /// The gap between a note and the end of a line.
  static const double chartNoteEndGap = 10;

  /// The gap between a note and a step beside it.
  static const double chartNoteStepInset = 8;

  /// The gap between a bar and its value.
  static const double chartBarValueGap = 6;

  /// The height of a payment's strip of days.
  static const double strip = 40;

  /// The distance of the strip's line from the bottom.
  static const double stripRuleBottom = 4;

  /// The height of the marks for the days.
  static const double stripTick = 5;

  /// The width of a dot on the strip.
  static const double stripDot = 8;

  /// The width of the dot for this payment.
  static const double stripDotThis = 10;

  /// The ring round the dot for this payment.
  static const double stripDotRing = 2.5;

  /// The distance of the dots from the bottom.
  static const double stripDotBottom = 9;

  /// The gap between the dots.
  static const double stripDotGap = 4;

  /// The height of the strip's labels.
  static const double stripLabels = 14;

  /// The gap between the strip and its labels.
  static const double stripLabelsGap = 6;

  /// The gap between numbers in a row.
  static const double figuresGap = 24;

  /// The gap between the lines of such a number.
  static const double figureLineGap = 6;

  /// The gap between what is in the route of a transfer.
  static const double routeGap = 12;

  /// The gap between the route and its text.
  static const double routeBottom = 8;

  /// The gap between what is in the line of a route.
  static const double routeLineGap = 6;

  /// The size of the line of a route.
  static const Size routeBeam = Size(36, 2);

  /// The icon of a route.
  static const double routeGlyph = 16;

  /// The width of the picture for a finished task.
  static const double doneArt = 200;

  /// How far that picture is moved up.
  static const double doneArtPullTop = 12;

  /// How far that picture reaches below its place.
  static const double doneArtPullBottom = 4;

  /// The width of the check mark's circle there.
  static const double doneCheck = 72;

  /// The check mark there.
  static const double doneCheckGlyph = 32;

  /// The ring round that circle.
  static const double doneCheckRing = 6;

  /// The gap between what is in a change.
  static const double changeGap = 10;

  /// The space above a change.
  static const double changeTop = 4;

  /// The space below a change.
  static const double changeBottom = 14;

  /// The gap between what is in a change's header.
  static const double changeHeadGap = 12;

  /// The gap between the values of a change.
  static const double changeValueGap = 4;

  // --- controls ----------------------------------------------------------------------

  /// The height of a search field at standard density:
  /// [FrostedControlHeights.medium].
  static const double search = 44;

  /// The padding of a search field at its sides.
  static const double searchInset = 14;

  /// The gap between the icon and the text of a search field.
  static const double searchGap = 8;

  /// The icon of a search field.
  static const double searchGlyph = 18;

  /// The width of the button that clears a search field.
  static const double searchClear = 28;

  /// The icon of that button.
  static const double searchClearGlyph = 14;

  /// How far that button is moved towards the end of the field.
  static const double searchClearPull = 6;

  /// The height of a filter chip at standard density:
  /// [FrostedControlHeights.small].
  static const double filterChip = 32;

  /// The padding of a filter chip at its sides.
  static const double filterChipInset = 10;

  /// The gap between filter chips.
  static const double filterChipGap = 4;

  /// How far the text beside a goal's amount is moved up, so that both have one
  /// baseline.
  static const double goalCardFigureNudge = 1;

  /// The distance of a timeline's dot from the top of its entry, so that it is
  /// beside the middle of the first line.
  static const double timelineDotTop = 7;

  /// The padding of the number in a badge at its sides.
  static const double badgeInset = 4;

  /// The width of the ring round the knob of a colour picker.
  static const double colorKnobRim = 3;

  /// The height of a week in a date picker: 44, so that the card of a month
  /// with six weeks is as high as any other.
  static const double pickerDayRow = 44;

  /// How much further than its content a row that scrolls can draw, so that it
  /// doesn't cut off a shadow or the ring of the keyboard focus.
  static const double stripReach = 16;

  /// The gap between a field and its label.
  static const double fieldLabelGap = 8;

  /// The height of a field at standard density: [FrostedControlHeights.medium].
  static const double field = 44;

  /// The padding of a field at its sides.
  static const double fieldInset = 14;

  /// The corner radius of a field.
  static const double fieldRadius = 12;

  /// The gap between two fields in a row.
  static const double fieldsGap = 12;

  /// The gap between the fields of a form.
  static const double formGap = 16;

  /// The height of a field for a large amount.
  static const double amountWell = 64;

  /// The space above the amount in it.
  static const double amountWellTop = 12;

  /// The padding of that field at its sides.
  static const double amountWellInset = 16;

  /// The corner radius of that field.
  static const double amountWellRadius = 14;

  /// The dollar sign in that field.
  static const double amountWellCurrency = 16;

  /// How far the dollar sign is moved down.
  static const double amountWellCurrencyDrop = 6;

  /// The gap between the dollar sign and the amount.
  static const double amountWellGap = 2;

  /// The height of the amount.
  static const double amountWellFigure = 40;

  /// The height of a small field for an amount.
  static const double amountWellSmall = 48;

  /// The padding of that small field at its sides.
  static const double amountWellSmallInset = 14;

  /// The corner radius of that small field.
  static const double amountWellSmallRadius = 12;

  /// The smallest height of a picker.
  static const double picker = 60;

  /// The padding of a picker.
  static const EdgeInsets pickerInset = EdgeInsets.fromLTRB(10, 10, 14, 10);

  /// The corner radius of a picker.
  static const double pickerRadius = 14;

  /// The gap between what is in a picker.
  static const double pickerGap = 12;

  /// The arrow of a picker.
  static const double pickerGlyph = 16;

  /// The width of the button that swaps two pickers.
  static const double swap = 32;

  /// The icon of that button.
  static const double swapGlyph = 16;

  /// The height of the line on which that button is.
  static const double swapLine = 12;

  /// How far that button reaches into both pickers.
  static const double swapPull = 14;

  /// The height of an icon in an icon picker.
  static const double iconWell = 44;

  /// The corner radius of its background.
  static const double iconWellRadius = 12;

  /// The gap between the icons of an icon picker.
  static const double iconWellGap = 8;

  /// The size of the icon itself.
  static const double iconWellGlyph = 18;

  /// How many icons an icon picker has in a row.
  static const int iconWellsPerRow = 6;

  /// The width of the minus and plus buttons of a number field.
  static const double stepper = 48;

  /// The gap between those buttons and the field.
  static const double stepperGap = 12;

  /// How far the note below a number field is moved up.
  static const double stepperNotePull = 8;

  /// The smallest height of a settings row.
  static const double settingRow = 52;

  /// The padding of a settings row above and below.
  static const double settingInset = 8;

  /// The gap between what is in a settings row.
  static const double settingGap = 12;

  /// The gap between the lines of a settings row.
  static const double settingLineGap = 2;

  /// The arrow of a settings row.
  static const double settingGlyph = 16;

  /// The gap between the header and the rows of a card with settings.
  static const double settingsHeadGap = 4;

  /// The opacity of a disabled settings row: [disabledOpacity].
  static const double settingOffOpacity = disabledOpacity;

  /// The width of a switch.
  static const double toggleWidth = 44;

  /// The height of a switch.
  static const double toggleHeight = 26;

  /// The gap between the knob and the edge of a switch.
  static const double toggleInset = 2;

  /// The width of a switch's knob.
  static const double toggleKnob = 22;

  /// The opacity of a disabled switch: [disabledOpacity].
  static const double toggleDisabledOpacity = disabledOpacity;

  /// The gap between people in a row.
  static const double peopleGap = 8;

  /// The gap between a person's avatar and the name.
  static const double personGap = 8;

  /// The opacity of the avatar of a person who isn't selected.
  static const double personDimOpacity = 0.55;

  /// The white ring round the avatar of a selected person.
  static const double personRingInner = 2;

  /// The outer ring round that avatar, beyond the white one.
  static const double personRingOuter = 3.5;

  // --- states --------------------------------------------------------------------

  /// The padding of an empty state on a phone.
  static const EdgeInsets emptyInset = EdgeInsets.fromLTRB(20, 24, 20, 24);

  /// The padding of an empty state on a desktop.
  static const EdgeInsets emptyInsetWide = EdgeInsets.fromLTRB(32, 40, 32, 44);

  /// The gap between what is in an empty state on a phone.
  static const double emptyGap = 10;

  /// The gap between what is in an empty state on a desktop.
  static const double emptyGapWide = 12;

  /// The size of an empty state's picture on a phone.
  static const Size emptyArt = Size(220, 120);

  /// The size of an empty state's picture on a desktop.
  static const Size emptyArtWide = Size(330, 180);

  /// The space below an empty state's picture on a phone.
  static const double emptyArtGap = 6;

  /// The space below an empty state's picture on a desktop.
  static const double emptyArtGapWide = 8;

  /// The greatest width of an empty state's text on a phone.
  static const double emptyTextWidth = 300;

  /// The greatest width of an empty state's text on a desktop.
  static const double emptyTextWidthWide = 420;

  /// The space below an empty state's text.
  static const double emptyTextGap = 10;

  /// The width of the loading ring.
  static const double loadingRing = 40;

  /// The line of the loading ring.
  static const double loadingStroke = 2;

  /// The width of an error state's mark.
  static const double stateMark = 56;

  /// The icon in an error state's mark.
  static const double stateMarkGlyph = 24;

  // --- the parts every look carries ----------------------------------------------
  //
  // The sizes of the parts every look carries (a check, a slider, tabs, a
  // form's rows, a composer, a dialog, an action bar, a swipe, a week, a
  // stack of avatars), each derived from Frosted's 4 point steps, its
  // hairlines and its pills.

  /// The width of a task's checkbox.
  static const double check = 24;

  /// The width of that checkbox's border.
  static const double checkRing = 1.5;

  /// The check mark of that checkbox.
  static const double checkGlyph = 14;

  /// The height of a slider's track.
  static const double sliderTrack = 6;

  /// The width of a slider's knob.
  static const double sliderThumb = 22;

  /// The height of a slider that can be pressed.
  static const double sliderHeight = 44;

  /// The width of a dot on a slider with steps.
  static const double sliderBead = 4;

  /// The height of a tab in a row of tabs.
  static const double tabHeight = 40;

  /// The padding of a tab at its sides.
  static const double tabInset = 14;

  /// The smallest height of a form's row.
  static const double formRow = 52;

  /// The padding of a form's row above and below.
  static const double formRowInset = 8;

  /// The gap between what is in a form's row.
  static const double formRowGap = 12;

  /// The gap between the text and the control of a form's row when large text
  /// puts one below the other.
  static const double formRowUnder = 8;

  /// The width of the circle round the icon of a form's row.
  static const double formLeading = 32;

  /// The gap between groups of rows.
  static const double rowGroupGap = 10;

  /// The padding of an action bar at its sides.
  static const double actionBarSide = 16;

  /// The space above the button of an action bar.
  static const double actionBarTop = 12;

  /// The gap between the text and the button of an action bar.
  static const double actionBarGap = 12;

  /// The width below which the text of an action bar is above its button.
  static const double actionBarStackWidth = 320;

  /// The text scale from which the text of an action bar is above its button.
  static const double actionBarStackScale = 1.2;

  /// The line height of a composer.
  static const double composer = 48;

  /// The padding of a composer.
  static const double composerInset = 4;

  /// The padding of the text in a composer above and below.
  static const double composerText = 10;

  /// The greatest width of a dialog on a phone.
  static const double dialogWidth = 320;

  /// The smallest distance of a dialog from the edge of the window.
  static const double dialogEdge = 24;

  /// The gap between the title and the text of a dialog.
  static const double dialogContentGap = 24;

  /// The gap between the text and the buttons of a dialog.
  static const double dialogActsGap = 20;

  /// How long a counter takes to roll to a new value: 700 milliseconds.
  static const Duration counterRoll = Duration(milliseconds: 700);

  /// The width of an avatar in a group.
  static const double avatarStack = 32;

  /// The ring in the page's colour round each avatar in a group.
  static const double avatarStackRing = 2;

  /// How much of an avatar the next one in the group covers.
  static const double avatarStackOverlap = 0.28;

  /// The width of a swipe action.
  static const double swipeBlock = 84;

  /// The gap before a swipe action.
  static const double swipeGap = 8;

  /// How far a row has to be dragged to run its first swipe action, as a share
  /// of its width.
  static const double swipeFull = 0.65;

  /// The width of a day in a week strip.
  static const double weekBead = 36;

  /// The space that a page's header keeps free below the status bar when a
  /// picture is behind it.
  static const double heroHeaderClearance = 56;

  /// The smallest height of a page's header.
  static const double headMinHeight = 40;

  // --- focus ---------------------------------------------------------------------

  /// The gap between a control and the ring of the keyboard focus, in the
  /// page's colour, so that the ring can be seen round a dark button too.
  static const double focusRingGap = 2;

  /// The width of the ring of the keyboard focus.
  static const double focusRingWidth = 2;

  /// The width of an outline.
  static const double outline = 1;
}
