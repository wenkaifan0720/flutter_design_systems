## 0.1.2

- **The current page takes a click, as its neighbours do.** In `CarbonPagination` the page the reader is on stays a key among its neighbours, as Carbon's PaginationNav keeps it (aria-current on an enabled button): a screen reader hears it as the current page, the pointer shows the click its neighbours show (it showed the arrow), and a press on it changes nothing. `CarbonPageDots` keeps the shown page's dot the same way, under `CarbonCarousel` too.

## 0.1.1

- **Drive the carousel from your own pager.** `CarbonCarousel.controller` takes ui_core 2.1.0's `RawCarouselController`, as a `PageView` takes a `PageController`: `nextPage`, `previousPage`, `animateToPage` and `jumpToPage` turn it, and its `page` is the slide in view, which a swipe moves too, so a pager of your own stays in step. The carousel starts on the controller's page, and a turn your app makes is told to a screen reader as a control's is. Needs ui_core 2.1.0.

### Fixes

- **A date field's calendar keeps inside its sheet.** Choosing a day closes the calendar, and while it fades a clearable field already shows its Clear key under it; low on a phone the sheet had less room than the two need and the calendar spilled over its edge (9 px at 390). The calendar now scrolls past its sheet's room, so a short window reaches the Clear key too. `CarbonDatePicker` and `CarbonDateRangePicker`.
- **The example names Carbon's own ink Blue.** Shelf's Settings listed its two inks as Ink and Teal, under a field also called Ink; the first is Carbon's blue, and now says so.
- **Three doc links reach their pages.** `CarbonPaletteSwatch` names its edge `CarbonColors.borderStrong01`, and the app's name over `CarbonSideNavigation` and `CarbonScaffold` names `CarbonTextTheme.headingCompact01`; they named members that don't exist.

## 0.1.0

- First release: a Flutter implementation of IBM's Carbon Design System v11, not made or endorsed by IBM.
- Carbon's White, Gray 10, Gray 90 and Gray 100 themes (`CarbonThemeData.white()`, `.g10()`, `.g90()`, `.g100()`),
  with Carbon's colour tokens under their Carbon names on `CarbonColors` and Carbon's layering model
  (`CarbonLayer`, `layerAt`, `fieldAt`, `borderSubtleAt`). White by day and Gray 100 by night by default.
- IBM Plex Sans, Mono, Sans Arabic and Sans JP bundled, with Carbon's productive type tokens on `CarbonTextTheme`.
- Carbon's icons (@carbon/icons) as `CarbonIcons`, drawn by `CarbonIcon` at Carbon's sizes.
- Carbon's spacing scale (`CarbonSpacing`), component sizes, focus border (keyboard only, text fields always) and
  productive motion.
- Components with Carbon's anatomy, sizes and states, from buttons, fields, checkboxes, toggles, tabs, tags and the
  content switcher to modals, notifications, the UI shell, the data table, pagination, the progress indicator and
  charts on Carbon's categorical palette; phone parts drawn from Carbon's tokens.
- No tap floor beyond Carbon's own sizes; an app raises its targets with ui_core's `RawTapTargetScope`.
