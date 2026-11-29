# studio_ui

Studio is a design system for Flutter that draws an app as audio hardware: brushed metal panels, keys that light,
glass readouts, faders, meters and transport keys, across a full kit of navigation, forms, lists, overlays and charts,
in six palettes by day and by night.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/studio_ui/screenshots/desktop_light.webp" width="72.7%" alt="Studio on a 1024 × 768 desktop by day: a podcast's episodes on a pane of glass beside the open episode's form, on brushed silver, an amber-lit Save.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/studio_ui/screenshots/phone_light.webp" width="25.2%" alt="Studio on a 375 × 812 phone by day: the episodes list with status tags on brushed silver, above a bank of keys for the destinations.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/studio_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Studio on a 1024 × 768 desktop by night: the same episodes and form on graphite metal, amber lamps lit.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/studio_ui/screenshots/phone_dark.webp" width="25.2%" alt="Studio on a 375 × 812 phone by night: the episodes list and the bank of keys on graphite metal.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=studio) · [API
reference](https://pub.dev/documentation/studio_ui/latest/)

## Install

```sh
flutter pub add studio_ui material_ui
```

## A first app

```dart
import 'package:material_ui/material_ui.dart';
import 'package:studio_ui/studio_ui.dart';

void main() => runApp(
  MaterialApp(
    builder: (context, child) => StudioHost(child: child!),
    home: const StudioScreen(
      topBar: StudioAppBar(title: 'Episodes'),
      body: StudioListGroup(children: [StudioListTile(title: 'Room tone')]),
    ),
  ),
);
```

`example/lib/main.dart` grows this into the app in the pictures, a podcast recorder: three destinations, an episodes
list that opens each episode beside it on a wide window and on its own page on a phone, a form that checks itself and
takes a date, a dialog answered, and settings with the six palettes. `example/lib/gallery.dart` (`flutter run -t
lib/gallery.dart`) sets every part on its page, in each palette, by day and by night, beside Roomtone, a sample
podcast app.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `StudioHost`, `StudioAppShell` (`.branches`), `StudioShellAction`, `StudioScaffold`, `StudioScreen`, `StudioPage`, `StudioAppBar`, `StudioNavigationBar`, `StudioNavigationRail`, `StudioSideNavigation`, `StudioTabBar`, `StudioMenuBar`, `StudioBreadcrumb`, `StudioPagination`, `StudioSectionHeader`, `StudioSplitView`, `StudioStepProgress`, `showStudioCommandPalette` |
| Forms | `StudioButton` (`.lit`), `StudioIconButton`, `StudioTransportKey`, `StudioSplitKey`, `StudioFloatingKey`, `StudioToggleBank`, `StudioKeyRow`, `StudioLink`, `StudioForm`, `StudioFormField`, `StudioTextField`, `StudioTextFormField`, `StudioPasswordField`, `StudioSearchField`, `StudioCodeField`, `StudioInputGroup`, `StudioTagInput`, `StudioTypeAhead`, `StudioSelect`, `StudioCombobox`, `StudioRadioGroup`, `StudioCheckbox`, `StudioCheckRow`, `StudioSwitch`, `StudioSegmentedButton`, `StudioChip`, `StudioRating`, `StudioColorPicker`, `StudioFader`, `StudioRangeFader`, `StudioKnob`, `StudioStepper`, `StudioDatePicker`, `StudioDateRangePicker`, `StudioTimePicker`, `StudioCalendar`, `StudioWheelPicker`, `StudioFileDrop` |
| Lists and data | `StudioListGroup`, `StudioListTile`, `StudioSwipeRow`, `StudioReorderableList`, `StudioDescriptionList`, `StudioTable`, `StudioDataTable`, `StudioTree`, `StudioTimeline`, `StudioDisplay`, `StudioReadout`, `StudioMedia`, `StudioCarousel`, `StudioAvatar`, `StudioAvatarGroup`, `StudioKbd`, `StudioSurface`, `StudioFace`, `StudioGroove`, `StudioPanel` |
| Overlays | `StudioDialog`, `showStudioDialog`, `showStudioBottomSheet`, `showStudioSideSheet`, `showStudioActionSheet`, `StudioMenu`, `StudioPopover`, `StudioHoverCard`, `StudioTooltip` |
| Feedback | `showStudioToast`, `StudioTag`, `StudioBadge`, `StudioBanner`, `StudioStatusView`, `StudioErrorState`, `StudioLoadingState`, `StudioSkeleton`, `StudioProgressBar`, `StudioSpinner`, `StudioMeter`, `StudioLamp` |
| Charts | `StudioLineChart`, `StudioAreaChart`, `StudioBarChart`, `StudioPieChart`, `StudioSparkline` |

## Palettes

`StudioThemeData.palettes` holds six palettes, each by day and by night:

- **Anodised** (`anodised`, the default): amber lamps on silver and graphite.
- **Cobalt** (`cobalt`): blue light on blue-anodised metal.
- **Teal** (`teal`): cyan lamps on blue-green steel.
- **Moss** (`moss`): green lamps on olive, a pale olive by day.
- **Violet** (`violet`): violet light on plum.
- **Graphite** (`graphite`): cool white lamps on neutral steel, the one palette with no hue.

Each is a `RawNamedPalette`: an `id` to store, a `label` to show and `swatchesFor(brightness)`, its lamp and its
metal, which a picker draws beside each name (the example's settings put them in a `StudioRadioGroup` whose
`secondaryOf` draws the swatches). Hand the chosen one to `StudioHost(palette:)`; `StudioThemeData.preset(id,
brightness)` builds a stored id's theme again.

## Make it yours

- **Light and dark.** `StudioHost(brightness:)` left null follows the platform; `Brightness.light` or
  `Brightness.dark` pins it. A new palette or brightness eases in.
- **Your own colours.** `StudioThemeData.from(indicator:, brightness:)` sets your own lamp colour and panel finish, a
  theme for each brightness, given to the host as `theme:` and `darkTheme:` in place of a palette. The words on the
  metal, the lit words, the words on glass and the focus ring keep their contrast whatever the colours; the light from
  the top and the depths of the metal stay Studio's. Your own text reads the theme's tokens
  (`context.studioTheme.textTheme` and `.colors`: `legend` for words on the metal, `onDisplay` on glass, `litLegend` a
  lit word), so it follows the palette.
- **Density.** `StudioHost(density:)` (`StudioDensity.compact` and its kin) sets how tight the controls stand, by day
  and by night, at every window width.
- **Corners.** The theme's `shapeScheme`, Studio's milled radii by default, held to bands that still read as milled
  hardware (a key from 4 to 10, round only): `StudioThemeData.defaultShapeScheme.copyWith(corners: ...scaled(1.5))`
  rounds them all. A style's `corners` (`RawCorners`) sets one part's corners by step, start and end as it reads; a
  key row, a toggle bank, a segmented button and a split key take them on their outer corners, and a style's `shape`
  wins as given. Lamps, knobs, switches, faders and tabs keep their own forms.
- **Texture and contrast.** `textureStrength` brushes the metal from 0 (smooth anodised) to 1 (the default grain);
  high-contrast mode takes the grain off.
- **One part, or one subtree.** Set a component style such as `buttonStyle` or `textFieldStyle` on the theme for the
  whole app, or pass a `StudioStyle` to one widget; its properties change with focus, selection or a press.
  `StudioTheme(data:)` restyles a subtree. `StudioSurface`, `StudioFace`, `StudioGroove`, `StudioPanel`, `StudioLamp`
  and `StudioReadout` are public, for controls of your own in the same materials.
- **Pages.** Give `MaterialApp` `theme: ThemeData(pageTransitionsTheme: PageTransitionsTheme(builders:
  studioPageTransitions))` for Studio's push and pop, the iOS back gesture included; with a router such as go_router,
  return a `StudioPage` from a route's `pageBuilder`.

## Good to know

- **Imports.** `package:studio_ui/studio_ui.dart` holds every part, `StudioHost` and the `LucideIcons` glyphs Studio
  draws with, and re-exports Flutter's widgets and ui_core (`RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*`
  parts), so a file of widgets needs no other import. `package:material_ui/material_ui.dart` brings `MaterialApp`;
  import it rather than `package:flutter/material.dart`. A new project on Flutter 3.48 or later already lists
  material_ui, so `flutter pub add studio_ui` is enough there. `package:studio_ui/studio_host.dart` and
  `package:studio_ui/studio_parts.dart` keep to the package's version, as the main library does.
- **The host.** `StudioHost`, in the app's `builder`, is the one mount: it builds the palette's themes by day and by
  night, eases a change, holds the toasts and lays the metal under every page. A `CupertinoApp` takes the same
  `builder:`; a `WidgetsApp` also needs a `pageRouteBuilder` (a `PageRouteBuilder` will do). Call `await
  studioLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is set
  in the bundled faces.
- **The shell.** `StudioAppShell` puts its destinations (`StudioTab`s) in a bank of keys at a phone's foot, in a rail
  from 600 wide and in a side panel from 1024, with the app's `brand`; pass the current one in `selectedIndex` and
  change it in `onSelected`. `StudioAppShell.branches` keeps a stack for each destination: a pushed page keeps the
  rail or the panel while the phone's keys step away, back pops it, and choosing the destination again returns to its
  first page. A `StudioShellAction` is the app's one main action, a lit key over each destination's first page. To
  move to another destination after an action (back to the list after a save), set `selectedIndex`; to start a
  destination's first page fresh, give it a new key. Toasts keep clear of the keys.
- **Pages and rows.** A `StudioScreen` is a bar, a body and a `footer` for the page's actions; on a wide window they
  share one centred column, `maxWidth` wide (1200 by default). A `StudioListGroup` is one pane of glass with its
  rules; a `StudioListTile` pushes its page with Flutter's own route (`showChevron` marks it), `selected: true` marks
  the row whose episode is open beside the list, and a `StudioTag` status is read as part of the row's name.
- **Row actions.** Wrap each row in a `StudioSwipeRow` inside the `StudioListGroup`: a drag toward the start (or the
  arrow keys, or a screen reader's actions) shows its keys in the metal the row leaves. Confirm a delete in a dialog.
  A pointer drags the row open as a finger swipes it, but nothing on screen says it slides, so on a desktop give the
  row a visible action for the same command too: a trailing menu or key (the example's open episode also has Delete in
  its bar).
- **Forms.** `StudioForm` is the form: `StudioForm.submit(context)` checks every `StudioTextFormField`'s `validator`,
  shows each error in its field's help line beside a lit lamp and moves focus to the first, or calls each field's
  `onSaved` and then `onSubmit`; `StudioForm.reset(context)` puts the text fields back. `StudioSelect`,
  `StudioDatePicker`, `StudioCheckRow`, `StudioSwitch`, `StudioSegmentedButton`, `StudioRadioGroup`, `StudioFader` and
  `StudioStepper` keep their own value: they take `value` and `onChanged` from the app's state, the form passes them
  by, and the app puts them back itself after a save. A control with no words of its own (a switch) takes its label
  from a `StudioFormField` round it and keeps its own size at the line's start. With a controller, `reset` puts back
  the controller's text from the field's last build, so clear the controllers after it. `autovalidateMode:
  AutovalidateMode.onUserInteraction` checks a field from its first edit. In a form's column every field takes the
  column's width; a `StudioScreen` with `maxWidth: 600` sets Save under the fields' end.
- **Dates.** `StudioDatePicker` with no value shows its `hintText`; with a day it writes a medium date with its year
  ("Nov 9, 2026"), as `RawWidgetsLocalizations.formatMediumDate` does in the app's language. While it holds a day a
  Clear key under its calendar empties it and `onChanged` gets null; `clearable: false` keeps a day the form must
  have.
- **Dialogs and toasts.** `showStudioDialog` completes with what the dialog pops, null when dismissed; `isAlert: true`
  makes it a question that must be answered, and a `StudioButton.lit` with `isDestructiveAction: true` glows in the
  danger colour. `showStudioToast` says what happened. A glyph that is on (a favourite) takes the lamp's colour,
  `colors.indicator`, since Lucide draws outlines only.
- **Labels and focus.** Every part reads to a screen reader with its role and name; an icon key takes a `tooltip` for
  its name. Keyboard focus lights the part's lamp or edge, for the keyboard only. Tab visits a bank of keys, a tab bar
  or a set of radios once, and the arrows move within it; a dialog keeps focus inside and gives it back to its opener.
- **Touch and motion.** Every target is at least ui_core's floor, `RawTapTargets.of(context).floorOn()`: 40 by 40 for
  a finger, 24 by 24 for a pointer. Motion runs on springs through ui_core's `RawMotionPolicy`, which honours Reduce
  Motion.
- **Text size.** Text scales to 200%: labels wrap and keys grow.
- **Languages and right to left.** Give the app `localizationsDelegates: [RawWidgetsLocalizations.delegate,
  StudioLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]` and `supportedLocales:
  RawWidgetsLocalizations.supportedLocales`: the words the parts say themselves (Cancel, Search, a picker's months) in
  ui_core's 30 languages, Studio's own counts (English; extend `DefaultStudioLocalizations` for another language) and
  Material's from material_ui, so no `flutter_localizations` is needed. In a right-to-left locale every layout
  mirrors, and the charts write Arabic-Indic digits in Arabic.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. studio_ui depends on ui_core
^0.9.0 and re-exports it, so `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with the one
import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Barlow and Noto Sans Arabic (for chart labels in Arabic) use the SIL Open
Font License 1.1. Lucide icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license.
Full notices are in `THIRD_PARTY_NOTICES/`.
