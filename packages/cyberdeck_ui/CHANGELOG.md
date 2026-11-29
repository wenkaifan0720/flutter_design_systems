## 0.2.0

- Requires ui_core 0.9.0, the API ui_core 1.0 keeps. **Breaking**, through the main library, which re-exports ui_core: its behaviours are named for what they do (`RawRadioGroupTraversal`, which a `CyberdeckRadioGroup`'s arrows go round by, was `RadioGroupKeyboardFix`; `RawTooltipFocusTrigger`, `RawTapTargetPadding`, `RawRoutePresentation` and `RawRoutePresentationScope` the same), and the rest of ui_core 0.9.0's list (its CHANGELOG, "Moving from 0.8").
- The main library exports Flutter's widgets (`package:flutter/widgets.dart`), as material_ui and cupertino_ui do: an app's `Widget`, `Text` and `Column` come with `import 'package:cyberdeck_ui/cyberdeck_ui.dart';`.
- `cyberdeck_parts.dart` (for a part copied out of the package) and `cyberdeck_host.dart` follow semantic versioning with the main library, as ui_core's `host.dart` and `inventory.dart` do from 0.9.0. They export what they exported in 0.1.1: every helper in `cyberdeck_parts.dart` (the cut, the label, the radio group's traversal) is one a copied part needs.
- The README is on the family's template: desktop and phone pictures by night and by day, one install line (with lucide_icons_flutter) and a first app, what material_ui is, reading the theme, and the corner brackets at rest set apart from the keyboard's focus. The example, Shelf, opens the first book beside the list on a wide window.

### Moving from 0.1

1. Raise the constraint to `cyberdeck_ui: ^0.2.0` and run `dart fix --apply`: it renames ui_core's behaviours in every file that imports `cyberdeck_ui.dart`, `cyberdeck_parts.dart` or `cyberdeck_host.dart`.
2. By hand, where `dart analyze` points: ui_core 0.9.0's CHANGELOG lists the rest (a split button's or a scroll area's builder, `RawTreeController.expand`, `RawChartTable.xHeader`, dates without `DisplayFormat`).
3. An import of `package:flutter/widgets.dart` beside `cyberdeck_ui.dart` is now unnecessary (`unnecessary_import`): remove it, and `material_ui`'s too where a file uses none of Material's own names.

## 0.1.1

- The bar chart mirrors in RTL: the first bar stands at the reading start, the value axis at the reading start's side.
- The date picker and the date range picker open above their field, and above its label, when the calendar doesn't fit below it on a phone.
- A tooltip hides while its control is pressed and while the menu or popover it opens is open, so it never covers the menu.
- The combobox's and the tag input's open lists stand off their field and inside the panel's edge, as the select's does.
- The status strip's readouts ellipsize (the key first) in a narrow column, with the full words to the screen reader.
- A dialog's diamond stays on its title's first line when the title wraps.
- `CyberdeckListTile.action`: a control after the row's end with its own press and its own screen-reader node.
- Nothing of the phone bar shows on a pushed page once the bar has stepped away.
- A control in a labelled `CyberdeckFormField` is heard once: the label and the help or error drawn round it are silent and the control's node says them, where a screen reader read the label on its own and again on the control. A slider, a switch, a rating or a segmented button that names itself in the label's words is heard once too. A labelled `CyberdeckSelect`, `CyberdeckDatePicker`, `CyberdeckDateRangePicker`, `CyberdeckTimePicker` or `CyberdeckNumberField` says its label once, on its control.
- The date pickers and the select say their value once, as their value, not in their name too.
- The night HUD grid's lines and reticles are lower, so a line beside a figure never reads as one of its strokes.
- `CyberdeckScaffold.header` takes the title style in capitals, so `Text('Shelf')` reads as the column's title.
- Keyboard focus pips take the words' ink (or the line's ink for words, where the words' ink is near the rest ink too) wherever the focus ink is the ink controls' corner locks carry at rest or near it: by night, and Ice and Amber by day. Focus never reads as rest.
- `CyberdeckSlider.label`: the value over the thumb while it is held, as Material's `Slider.label`.
- `CyberdeckRadioGroup.secondaryOf`: a widget after each option's words, as Material's `RadioListTile.secondary`; the example's palette setting shows each palette's swatches with it.
- Docs: the README's install names `lucide_icons_flutter` and `material_ui` and the release's version, and gains a section on reading the theme; `CyberdeckMeter`, `CyberdeckSegmentedButton`, `CyberdeckScaffold.navigatorKeys` and the switch and checkbox rows say more.

## 0.1.0

- Initial release of `cyberdeck_ui` on `ui_core` `^0.8.8`: flat, boxy cyberpunk controls with 45° bevelled corners sized to each part (`4`, `6`, `10`, `16`, `18`), condensed capitals, inverted fill-ink selection, and keyboard-only corner-pip focus.
- Full component coverage (88 of 89 inventory components, with `FloatingActionButton` deliberately absent in favor of flat bar/footer primary actions): actions, form inputs and locale-aware date/time/color pickers, adaptive navigation (`CyberdeckScaffold` bar/rail/sidebar, breadcrumbs, pagination, steps, command palette, menu bar), ruled data frames, tables, trees, timelines, dialogs, bottom sheets standing on the shell's navigation bar only on phones (covering a page's footer, or standing on the screen's foot when the bar is hidden; centered dialogs on tablet and desktop), side sheets, action sheets, menus, popovers, tooltips, toasts, banners, spinners, skeletons, meters, and five chart types.
- Six night-first palettes, each with a designed day edition: Acid, Ice, Magenta, Toxic, Amber, and Flare (`CyberdeckThemeData.palettes`), plus brand generation via `CyberdeckThemeData.from`.
- `CyberdeckEffects` on `CyberdeckThemeData.effects` and `CyberdeckHost.effects` with three presets (`full`, `quiet`, `plain`) and seven independent layer knobs (`grid`, `frameBrackets`, `connectors`, `hazardStripes`, `rulerTicks`, `sectionIndices`, `readoutCasing`), while keeping the identity core and all contrast, touch-target, and RTL invariants intact.
- Per-part corner customization via `RawStyle.corners` (`RawCorners`) held to `CyberdeckThemeData.shapeLimits` (`cornerFreedom: perCorner`, steps `none` to `extraLarge`), with `style.shape` taking precedence and the diamond radio preserving its fixed geometry.
- Works under `MaterialApp`, `CupertinoApp`, and `WidgetsApp`, across phone, tablet, and wide desk layouts (`1200+` two-column and list-detail views), LTR and Arabic RTL (bundled Noto Kufi Arabic), up to 200% text scale, and Reduce Motion.
