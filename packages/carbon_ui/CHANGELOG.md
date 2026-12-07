## 0.2.2

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).

## 0.2.1

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated): `CarbonInk.wash` is `overlayColor`, `CarbonWallFrame.ink` is
  `decoration`, `CarbonFrame.ink` is `decoration`, `CarbonInkPainter.ink` is `decoration`, `CarbonInkClipper.ink` is
  `decoration`, `CarbonStateWash.wash` is `color`, `CarbonMetrics.stateWash` is `stateLayerSize`, `CarbonMenuRow.lit`
  is `highlighted`, `CarbonPageTransitionsBuilder.groundShare` is `backgroundShare`, `carbonChoiceWash` is
  `carbonChoiceOverlay`, `carbonFieldInk` is `carbonFieldDecoration`, `carbonNotificationInk` is
  `carbonNotificationColors`, `carbonFaceSize` is `carbonIndicatorSize`, `carbonInk` is `carbonStyledDecoration`,
  `carbonWords` is `carbonText`, `carbonWordsOf` is `carbonTextOf`, `carbonWordsDirection` is `carbonTextDirection`,
  `carbonInkOutline` is `carbonDecorationOutline`, `carbonSurface(wash:)` is `overlayColor:`, `CarbonRadioFace` is
  `CarbonRadioIndicator`, `CarbonSwitchFace` is `CarbonSwitchIndicator`, `CarbonWash` is `CarbonBackground`,
  `CarbonStateWash` is `CarbonStateLayer`, `CarbonInkClipper` is `CarbonDecorationClipper`, `CarbonInkPainter` is
  `CarbonDecorationPainter`, `CarbonInk` is `CarbonDecoration` and `CarbonNotificationInk` is
  `CarbonNotificationColors`.
- **Text fields on ui_core's `RawTextField`**, with Carbon's own selection menu (`CarbonTextSelectionMenu`), handles
  (`CarbonTextSelectionControls`) and lens (`CarbonTextMagnifier`), where 0.2.0 showed Material's and Cupertino's. The
  menu's words are ui_core's, in the app's language.
- **`CarbonTheme` no longer installs a Material `Theme`.** Material widgets of your own under it wear Material's default
  colours and font, and a `MaterialPageRoute` moves Material's way; give your `ThemeData` Carbon's colours and a
  `PageTransitionsTheme(builders: carbonPageTransitions)` if you want them.
- `CarbonApp` and `CarbonTheme` still install Material's and Cupertino's words for your own Material and Cupertino
  widgets; 0.3.0 stops, and an app with them adds flutter_localizations' delegates itself.
- The API docs use plain Flutter words: decoration, overlay, background, text, indicator.

## 0.2.0

Carbon on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await carbonLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 0.1.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** carbon_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing carbon_ui draws or does changes. Take `carbon_ui: ^0.2.0`, and `ui_core: ^3.1.0` if your app names ui_core itself.
- **`carbon_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:carbon_ui/carbon_parts.dart`. Nothing else it carried has a replacement. `carbon_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`CarbonInventory` is gone.** The component checklist has no replacement.

- **IBM Plex Sans JP is no longer bundled**, nor `carbonJapaneseFamily`: Japanese, like Chinese and Korean, is set in
  the platform's font. An app that wants Plex in Japanese bundles IBM Plex Sans JP and names it in
  `RawTypeface(fallback:)`.

## 0.1.2

- The current page takes a click, as its neighbours do.

## 0.1.1

- Drive the carousel from your own pager; a date field's calendar keeps inside its sheet; the example names Carbon's
  own ink Blue; three doc links reach their pages.

## 0.1.0

- First release; Carbon's icons (@carbon/icons) as `CarbonIcons`, drawn by `CarbonIcon` at Carbon's sizes; Carbon's
  spacing scale (`CarbonSpacing`), component sizes, focus border (keyboard only, text fields always) and productive
  motion; no tap floor beyond Carbon's own sizes.
