# fluent2_design_ui

Fluent 2 widgets and themes for Flutter: an app shell, forms, lists, menus, data grids, charts and dialogs, with acrylic surfaces and Fluent's icons. Six palettes, each with a light and a dark appearance. This is an independent implementation of Microsoft's Fluent 2 design system.

![Fluent 2's sample app at 1440 px by day, beside the same app on a 390 px phone by night](https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/hero.png)

**[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2/)** · [Try it in Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2) · [API reference](https://pub.dev/documentation/fluent2_design_ui/latest/) · [All the looks](https://wenkaifan0720.github.io/flutter_design_systems/docs/)

## Install

```sh
flutter pub add fluent2_design_ui material_ui
```

Every snippet on this page compiles after that line. Each file imports the look and the Material it is built on:

- `package:fluent2_design_ui/fluent2_design_ui.dart` holds every part, `Fluent2Host` and `Fluent2Icons` included, and ui_core's `Raw*` parts.
- `package:material_ui/material_ui.dart` brings `MaterialApp` and Flutter's widgets, which `fluent2_design_ui.dart` doesn't export. Import it rather than `package:flutter/material.dart`, which Flutter deprecates after 3.47.

A first app:

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(
  MaterialApp(
    builder: (context, child) => Fluent2Host(child: child!),
    home: const Fluent2Scaffold(
      topBar: Fluent2AppBar(title: 'Books'),
      body: Fluent2ListItem(title: 'Middlemarch', subtitle: 'George Eliot'),
    ),
  ),
);
```

## Mount the host

`Fluent2Host`, in the app's `builder`, is the one mount: it builds the palette's light and dark themes, follows the platform's appearance unless you pin one, eases a change of palette or appearance, holds the toasts, sets Fluent's tap targets and caps the text scale at 200%. Load the bundled Selawik faces and Fluent's icons before `runApp` so the first frame is drawn in them.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await fluent2LoadFonts(); // the bundled faces and icons, before the first frame
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Shelf',
    // Fluent's push and pop for the pages the app pushes.
    theme: ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: fluent2PageTransitions)),
    // brightness: null follows the platform; Brightness.light or Brightness.dark pins it.
    // palette: one of the six, lapis by default.
    builder: (context, child) => Fluent2Host(
      palette: Fluent2ThemeData.palettes.first,
      brightness: null,
      child: child!,
    ),
    home: const Fluent2Scaffold(
      topBar: Fluent2AppBar(title: 'Books'),
      body: Fluent2EmptyState(icon: Fluent2Icons.book, title: 'Nothing here yet'),
    ),
  );
}
```

A `CupertinoApp` (from `cupertino_ui`) or a bare `WidgetsApp` takes the same `builder:`. `Fluent2Host(light:, dark:)` takes themes of your own instead of a palette. `Fluent2Host(density: Fluent2Density.compact)` sets the density of both appearances, at every window width. `Fluent2Host(customize:)` changes the palette's themes further (`(theme) => theme.copyWith(shapeScheme: corners)`), so a palette picker keeps the change. To theme one subtree, wrap it in `Fluent2Theme(data: …)`; `AnimatedFluent2Theme` eases between two. Read the theme with `context.fluent2Theme`.

## Build an app

The example app, `example/lib/main.dart`, is all of this in one file: a reading list with three places, a list with a pushed page, a form, a dialog and settings. Copy it and grow it.

### The shell

`Fluent2AppShell` is the app's frame: its places in a tab bar along a phone's foot, in the navigation pane's rail from 640 wide and in the pane from 1024. With `branches`, each place keeps its own stack of pages: a page pushed in a place keeps the rail or the pane beside it while a phone's tab bar steps away, and back pops it. Toasts keep clear of the tab bar. A `Fluent2ShellAction` is the app's one act: a floating button over a phone's first page, the rail's head, the pane's button.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:material_ui/material_ui.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _place = 0;

  @override
  Widget build(BuildContext context) => Fluent2AppShell.branches(
    header: Text('Shelf', style: context.fluent2Theme.subtitle2),
    destinations: const [
      Fluent2NavItem(Fluent2Icons.book, 'Books'),
      Fluent2NavItem(Fluent2Icons.bookmark, 'Reading'),
      Fluent2NavItem(Fluent2Icons.settings, 'Settings'),
    ],
    selectedIndex: _place,
    onDestinationSelected: (index) => setState(() => _place = index),
    action: Fluent2ShellAction(
      icon: Fluent2Icons.add,
      label: 'Add a book',
      onPressed: (context) {},
    ),
    branches: [
      (context) => const Fluent2Scaffold(topBar: Fluent2AppBar(title: 'Books'), body: SizedBox()),
      (context) => const Fluent2Scaffold(topBar: Fluent2AppBar(title: 'Reading'), body: SizedBox()),
      (context) => const Fluent2Scaffold(topBar: Fluent2AppBar(title: 'Settings'), body: SizedBox()),
    ],
  );
}
```

### A list, and its page

A page is a `Fluent2Scaffold`: its bar, its body and a footer for its acts. A row pushes its record's page in the same place; the pushed page's bar names where back goes (`backLabel`). A row's status is a `Fluent2LabelBadge`, read as part of the row's name.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:material_ui/material_ui.dart';

class Book {
  const Book(this.title, this.author, {this.reading = false});

  final String title;
  final String author;
  final bool reading;
}

class BooksPage extends StatelessWidget {
  const BooksPage({super.key, required this.books});

  final List<Book> books;

  @override
  Widget build(BuildContext context) => Fluent2Scaffold(
    topBar: const Fluent2AppBar(title: 'Books'),
    body: Fluent2ListGroup(
      children: [
        for (final book in books)
          Fluent2ListItem(
            title: book.title,
            subtitle: book.author,
            trailing: book.reading
                ? const Fluent2LabelBadge(
                    label: 'Reading',
                    appearance: Fluent2BadgeAppearance.tint,
                  )
                : null,
            chevron: true,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (context) => BookPage(book: book)),
            ),
          ),
      ],
    ),
  );
}

class BookPage extends StatelessWidget {
  const BookPage({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) => Fluent2Scaffold(
    topBar: Fluent2AppBar(title: book.title, backLabel: 'Books'),
    body: Fluent2DescriptionList(
      properties: [
        Fluent2DescriptionItem('Author', book.author, icon: Fluent2Icons.person),
        Fluent2DescriptionItem('Status', book.reading ? 'Reading' : 'Want to read', icon: Fluent2Icons.circle),
      ],
    ),
    footer: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Fluent2Button('Start reading', appearance: Fluent2ButtonAppearance.primary, onPressed: () {}),
      ],
    ),
  );
}
```

### Forms

`Fluent2Form` is the form: `Fluent2TextFormField`s in it validate, and `Fluent2Form.submit(context)` checks every field, shows each error under its field and moves focus to the first, or saves each field and calls `onSubmit`. A `Fluent2FormSection` is the form's column on a 560 measure, its fields 16 apart; in a form a select, a combobox and a date field take the column's width, as a text field does. Wrap a control that brings no label of its own in a `Fluent2FormField`. `Fluent2Form.reset(context)` puts every field back to its first value. The acts go in the page's footer, as below, on a pushed page or a sheet; a place's first page under a phone's tab bar has no footer (the bar stands on that edge), so a form that is a place ends its column with its buttons.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:material_ui/material_ui.dart';

class NewBookPage extends StatefulWidget {
  const NewBookPage({super.key});

  @override
  State<NewBookPage> createState() => _NewBookPageState();
}

class _NewBookPageState extends State<NewBookPage> {
  String _title = '';
  String _shelf = 'wanted';
  DateTime? _started;
  bool _favourite = false;

  @override
  Widget build(BuildContext context) => Fluent2Form(
    // Called once every field is fine, after each field's onSaved.
    onSubmit: () => Navigator.of(context).pop(_title),
    child: Fluent2Scaffold(
      topBar: const Fluent2AppBar(title: 'New book', backLabel: 'Books'),
      body: Fluent2FormSection(
        children: [
          Fluent2TextFormField(
            labelText: 'Title',
            required: true,
            validator: (value) => (value ?? '').trim().isEmpty ? 'Enter the title' : null,
            onSaved: (value) => _title = value!.trim(),
          ),
          Fluent2FormField(
            labelText: 'Shelf',
            child: Fluent2Select<String>(
              value: _shelf,
              options: const [
                Fluent2Option('wanted', 'Want to read'),
                Fluent2Option('reading', 'Reading'),
              ],
              onChanged: (value) => setState(() => _shelf = value),
            ),
          ),
          Fluent2FormField(
            labelText: 'Started',
            child: Fluent2DatePicker(
              value: _started,
              hintText: 'Not yet',
              onChanged: (value) => setState(() => _started = value),
            ),
          ),
          Fluent2Switch(
            label: 'Favourite',
            value: _favourite,
            onChanged: (value) => setState(() => _favourite = value),
          ),
        ],
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Under the form, so submit finds it.
          Builder(
            builder: (context) => Fluent2Button(
              'Save',
              appearance: Fluent2ButtonAppearance.primary,
              onPressed: () => Fluent2Form.submit(context),
            ),
          ),
        ],
      ),
    ),
  );
}
```

A date field with no value shows its hint; one with a day shows a medium date with its year ("Nov 9, 2026"), as `Fluent2Format.date(day, year: true)` writes it. A field in error draws Fluent's danger stroke and its message under it, read as the field's hint.

A field checks itself when the form submits, and after a failed submit as it is edited; `autovalidateMode: AutovalidateMode.onUserInteraction` makes a field check itself from its first edit.

To clear the form after a save, reset it and then clear the controllers: with a controller, a field's first value is the controller's text when the field was last built, so `reset()` alone puts that text back.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:material_ui/material_ui.dart';

class QuickAdd extends StatefulWidget {
  const QuickAdd({super.key, required this.onAdd});

  final ValueChanged<String> onAdd;

  @override
  State<QuickAdd> createState() => _QuickAddState();
}

class _QuickAddState extends State<QuickAdd> {
  final _title = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Fluent2Form(
    child: Builder(
      builder: (context) => Fluent2FormSection(
        children: [
          Fluent2TextFormField(
            controller: _title,
            labelText: 'Title',
            validator: (value) => (value ?? '').trim().isEmpty ? 'Enter the title' : null,
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Fluent2Button(
              'Add',
              appearance: Fluent2ButtonAppearance.primary,
              onPressed: () {
                if (!Fluent2Form.submit(context)) return;
                widget.onAdd(_title.text.trim());
                // Clear the form after a save: the errors and the values go
                // back, then the controllers empty.
                Fluent2Form.reset(context);
                _title.clear();
              },
            ),
          ),
        ],
      ),
    ),
  );
}
```

### Dialogs and toasts

`showFluent2Dialog` raises a dialog over the whole app and completes with what the dialog pops with, null when dismissed. A destructive act is a `Fluent2Button` with `danger: true`, in Fluent's danger colour.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:material_ui/material_ui.dart';

Future<void> deleteBook(BuildContext context, String title) async {
  final sure = await showFluent2Dialog<bool>(
    context,
    builder: (context) => Fluent2Dialog(
      title: 'Delete "$title"?',
      message: 'It leaves your shelf. This cannot be undone.',
      actions: [
        Fluent2Button('Keep', onPressed: () => Navigator.of(context).pop(false)),
        Fluent2Button(
          'Delete',
          appearance: Fluent2ButtonAppearance.primary,
          danger: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  if (sure != true || !context.mounted) return;
  showFluent2Toast(context, 'Deleted "$title"', actionLabel: 'Undo', onAction: () {});
}
```

### The palette picker

`Fluent2ThemeData.palettes` are the six palettes, each a `RawNamedPalette`: an `id` to store, a `label` to show, and the swatches to draw it by. Hand the chosen one to the host.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:material_ui/material_ui.dart';

class PalettePicker extends StatelessWidget {
  const PalettePicker({super.key, required this.palette, required this.onChanged});

  final RawNamedPalette palette;
  final ValueChanged<RawNamedPalette> onChanged;

  @override
  Widget build(BuildContext context) => Fluent2RadioGroup<RawNamedPalette>(
    label: 'Palette',
    value: palette,
    onChanged: onChanged,
    options: [
      for (final p in Fluent2ThemeData.palettes)
        Fluent2Radio(p, p.label, secondary: _Swatches(p)),
    ],
  );
}

// Each palette's colours in the brightness on screen, beside its name.
class _Swatches extends StatelessWidget {
  const _Swatches(this.palette);

  final RawNamedPalette palette;

  @override
  Widget build(BuildContext context) {
    final theme = context.fluent2Theme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final color in palette.swatchesFor(theme.brightness))
          Container(
            width: 14,
            height: 14,
            margin: const EdgeInsetsDirectional.only(start: 4),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: theme.colors.neutralStroke1),
            ),
          ),
      ],
    );
  }
}
```

`Fluent2ThemeData.preset(id, brightness)` builds a stored id's theme again.

## Building blocks

| For | Use |
|---|---|
| The app's frame | `Fluent2Host`, `Fluent2AppShell`, `Fluent2ShellAction`, `Fluent2NavigationBar`, `Fluent2NavigationRail`, `Fluent2NavigationDrawer` |
| A page | `Fluent2Scaffold`, `Fluent2AppBar`, `Fluent2TabList`, `Fluent2Breadcrumb`, `Fluent2Pagination`, `Fluent2SectionHeader`, `Fluent2Toolbar` |
| Acts | `Fluent2Button`, `Fluent2IconButton`, `Fluent2ToggleButton`, `Fluent2CompoundButton`, `Fluent2MenuButton`, `Fluent2SplitButton`, `Fluent2Link`, `Fluent2FloatingActionButton` |
| Words in | `Fluent2TextField`, `Fluent2TextFormField`, `Fluent2TextArea`, `Fluent2PasswordField`, `Fluent2SearchBox`, `Fluent2InputGroup`, `Fluent2SpinButton`, `Fluent2Composer` |
| Choices | `Fluent2Select`, `Fluent2Combobox`, `Fluent2MultiSelect`, `Fluent2RadioGroup`, `Fluent2Checkbox`, `Fluent2Switch`, `Fluent2SegmentedButton`, `Fluent2TagGroup`, `Fluent2Slider`, `Fluent2RangeSlider`, `Fluent2Rating`, `Fluent2ColorPicker` |
| Dates and times | `Fluent2DatePicker`, `Fluent2DateRangePicker`, `Fluent2TimePicker`, `Fluent2Calendar`, `Fluent2WeekStrip` |
| Forms | `Fluent2Form`, `Fluent2FormField`, `Fluent2FormSection`, `Fluent2Label`, `Fluent2FileUpload` |
| Lists and tables | `Fluent2ListItem`, `Fluent2ListGroup`, `Fluent2ListSection`, `Fluent2SwipeActions`, `Fluent2DescriptionList`, `Fluent2Table`, `Fluent2DataGrid`, `Fluent2Tree`, `Fluent2Timeline` |
| Over the page | `Fluent2Dialog`, `showFluent2Dialog`, `showFluent2Sheet`, `showFluent2BottomSheet`, `showFluent2ActionSheet`, `Fluent2Menu`, `showFluent2Menu`, `Fluent2Popover`, `Fluent2TeachingPopover`, `Fluent2Tooltip`, `showFluent2Toast` |
| Status | `Fluent2LabelBadge`, `Fluent2Badge`, `Fluent2StatusGlyph`, `Fluent2Tag`, `Fluent2MessageBar`, `Fluent2EmptyState`, `Fluent2ErrorState`, `Fluent2LoadingState`, `Fluent2Skeleton`, `Fluent2ProgressBar`, `Fluent2Spinner`, `Fluent2StepProgress` |
| Cards and people | `Fluent2Card`, `Fluent2Avatar`, `Fluent2AvatarGroup`, `Fluent2Persona`, `Fluent2IconTile`, `Fluent2Image`, `Fluent2Kbd` |
| Figures and charts | `Fluent2Stat`, `Fluent2LineChart`, `Fluent2AreaChart`, `Fluent2BarChart`, `Fluent2PieChart`, `Fluent2Sparkline`, `Fluent2SegmentBar` |

## In pictures

![A request form's Type select open on a 1440 desktop by night, its chosen option marked by Fluent's brand pill and check](https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/select_desktop_dark.png)

| | |
|---|---|
| ![A file list on a 1440 desktop by night](https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/files_desktop_dark.png) | ![A request form on a 1440 desktop by day](https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/request_desktop_light.png) |
| ![Settings on a 390 phone by day](https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/settings_phone_light.png) | ![Buttons on a 390 phone by night](https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/buttons_phone_dark.png) |

## Customization

The palettes are `lapis` (the default), `iris`, `juniper`, `pumpkin`, `berry` and `flint`. To use your own brand colour, call `Fluent2ThemeData.from(brand: color, brightness: Brightness.light)`.

Use `copyWith` to set density (`compact` is two steps tighter than `standard`, `comfortable` one, as Flutter's `VisualDensity` names them; a positive step, `Fluent2Density(horizontal: 1, vertical: 1)`, is roomier), select a typeface from your app's assets, or replace acrylic blur with an opaque surface using `solidAcrylic: true`. You can also override a component theme or pass a `Fluent2Style` to an individual widget. Style properties can resolve different values for hover, focus, selection and press.

**Corners**: `shapeScheme` holds Fluent's radius tokens, `borderRadiusSmall` to `borderRadius2XLarge` (2, 4, 6, 8 and 12), which the parts take as a Fluent theme's components do: a check box and a tag 2, buttons, fields, cards and menus 4, dialogs, toasts and flyouts 8. `Fluent2ThemeData.shapeLimits` holds each to a band where it still reads as Fluent (a control from 2 to 8; the web and Windows 11 both round a control 4 and what floats over the page 8), round only; pills and discs stay round, and the strokes and elevations stay Fluent's. A part of your own reads the theme's corner (`Fluent2Theme.of(context).radiusMedium`), so it follows. Change them in the host's `customize:` so a palette picker keeps them; a change eases across with the theme.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:material_ui/material_ui.dart';

// Rounder controls: every step doubled, within Fluent's bands.
final corners = Fluent2ThemeData.defaultShapeScheme.copyWith(
  corners: Fluent2ThemeData.defaultShapeScheme.corners.scaled(2),
);

Widget host(RawNamedPalette palette, Widget child) => Fluent2Host(
  palette: palette,
  customize: (theme) => theme.copyWith(shapeScheme: corners),
  child: child,
);
```

**Windows 11**: `Fluent2Flavor.windows` draws WinUI 3's Fluent, as Windows 11's own apps show it, in place of the web's (Fluent UI React's). Set it on the host, `Fluent2Host(flavor: Fluent2Flavor.windows)`, or on a theme, `Fluent2ThemeData.preset(id, brightness, flavor: Fluent2Flavor.windows)` or `theme.copyWith(flavor: Fluent2Flavor.windows)`. `Fluent2Flavor.adaptivePlatformFlavor` is the Windows flavour on Windows and the web's elsewhere. Choose the web flavour (the default) for an app that should look the same on every platform or sit beside Microsoft 365 on the web; the Windows one for a desktop app that sits beside Windows 11's own; the adaptive value for one app that does both. The flavour changes the ground to Mica's fallback colour, layers and cards to WinUI's translucent fills in its card stroke, the face to Segoe UI Variable (Selawik where it is missing), controls to 32 tall with WinUI's elevation strokes, a control's corners to 4 and what floats over the page (menus, flyouts, dialogs, teaching tips) to 8 on acrylic, and the controls to WinUI's: the toggle switch, the check box and radio button (20, the dot grows under the pointer), the slider's thumb and its inner dot, the navigation pane's sliding pill, the text box's accent underline, the accent button, the InfoBar, the TeachingTip and the content dialog's button row. A theme's own settings (`copyWith(typeface:)`, `shapeScheme`, `density`, a component theme, a part's `style`) still apply on top, before or after the flavour.

**Mica**: the Windows flavour's ground is Mica's solid fallback (`SolidBackgroundFillColorBase`), which Windows itself shows where Mica is off. For Mica itself, let a window plugin (`flutter_acrylic`, for one) set the window's backdrop and make the ground clear, so the window shows through: `theme.copyWith(background: const Color(0x00000000))` in the host's `customize:`. This package takes no window plugin itself.

**A part's own corners**: a part's `style` takes `corners`, a step per corner (ui_core's `RawCorners`, start and end as the part reads), for a card whose top corners are a step rounder over a square foot, or a capsule button (`RawCorners.all(RawCorner.full)`). Keep the shape the same side to side: the top pair one step, the bottom pair another. Fluent 2 sets its radius tokens corner by corner (a split button's halves, a sheet's top edge), so every corner is free; each step is drawn in the theme's radius and held to its band. A part made of pieces (a split button, an interaction tag, a segmented button) takes the corners on its outside and keeps the joins inside; the focus ring, the press and the clip follow the shape. A `style`'s `shape` wins over its `corners`.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:material_ui/material_ui.dart';

final panel = Fluent2Card(
  style: const Fluent2Style(
    corners: WidgetStatePropertyAll(
      RawCorners(
        topStart: RawCorner.large,
        topEnd: RawCorner.large,
        bottomStart: RawCorner.none,
        bottomEnd: RawCorner.none,
      ),
    ),
  ),
  children: const [Text('Rounder top, square foot')],
);
```

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:material_ui/material_ui.dart';

final juniper = Fluent2ThemeData.preset('juniper', Brightness.dark);

final themed = juniper.copyWith(
  checkboxTheme: Fluent2Style(
    edge: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? null : juniper.colors.neutralForeground1,
    ),
  ),
);
```

## Labels and icons

A control's `label` is drawn: a button's words, a switch's or a checkbox's title, a radio group's heading, a field's `labelText`. A name that is only spoken, for a control that draws no words of its own (an icon button, a slider, a segmented button, a chart), is its `semanticLabel`: `Fluent2IconButton(Fluent2Icons.add, semanticLabel: 'Add a book', onPressed: add)`. A control inside `Fluent2FormField` is heard once, by the field's label. `dart fix --apply` moves code written for 0.7 to these names. `Fluent2Icons` holds a subset of Fluent UI System Icons, regular and filled.

## Accessibility and languages

- **Direction and text size.** Controls follow the reading direction. The gallery (`example/lib/gallery.dart`) opens any page right to left or at 200% text from its link (`/#/<page>?dir=rtl&text=200`); badges, tags and glyphs grow with the text. `Fluent2Host` caps larger scales at 200%. Selawik supplies Latin glyphs; other scripts use the platform's fallback fonts, or the families you name in `Fluent2ThemeData.fontFamilyFallback`.
- **Keyboard and screen readers.** Tab moves between controls; the two-tone focus ring shows on light and dark grounds. Arrow keys move through tabs, menus, lists and grids. Enter activates the focused action. Escape dismisses menus, dialogs and sheets and returns focus to the opener. A row's trailing control is a stop of its own.
- **Touch and motion.** The minimum hit area is ui_core's tap floor: 40 × 40 for touch and 24 × 24 for a pointer. Controls honour the platform's reduced-motion setting.
- **Localization.** English is the default. Register the three in the snippet below: `RawWidgetsLocalizations.delegate` for the shared labels (Cancel, Search, the calendars' month and day names, the time pickers' words) in 30 languages, `Fluent2Localizations.delegate` for Fluent's own (English in any locale; extend `Fluent2LocalizationsEn` for another language), and `GlobalMaterialLocalizations.delegates` for Material's, Cupertino's and the widgets' words. On material_ui an app needs no `flutter_localizations` dependency: material_ui exports `GlobalMaterialLocalizations` and depends on Flutter's localizations itself. The standalone `Fluent2Format` helpers use US English.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:material_ui/material_ui.dart';

final app = MaterialApp(
  localizationsDelegates: const [
    RawWidgetsLocalizations.delegate,
    Fluent2Localizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: RawWidgetsLocalizations.supportedLocales,
  builder: (context, child) => Fluent2Host(child: child!),
  home: const Fluent2Scaffold(body: SizedBox()),
);
```

## The host library

`package:fluent2_design_ui/fluent2_design_host.dart` is for a tool that shows Fluent 2's screens inside a frame of its own (a preview, a design tool); an app doesn't need it. It is outside semver.

## Example

`example/lib/main.dart` is one app to copy: the host by day, by night or as the platform is, the shell with three places, a list with a pushed page, a form that checks itself and takes a date, a dialog answered and settings with the six palettes. `example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`) sets every component on its page, in each palette, by day and by night, beside a sample file-sharing app.

## Requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. The package depends on ui_core ^0.8.0 and re-exports it, so `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with the one import.

## Licences

The package is BSD-3-Clause. It is drawn from Fluent's tokens and component styles under the MIT License:

> @fluentui/tokens, @fluentui/react-components. Copyright (c) Microsoft Corporation. All rights reserved. MIT License.
> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated
> documentation files (the "Software"), to deal in the Software without restriction, including without limitation the
> rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to
> permit persons to whom the Software is furnished to do so, subject to the following conditions: The above copyright
> notice and this permission notice shall be included in all copies or substantial portions of the Software. THE
> SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE
> WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
> COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR
> OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

Its Windows flavour is drawn from WinUI's theme resources under the MIT License:

> microsoft-ui-xaml. Copyright (c) Microsoft Corporation. All rights reserved. MIT License.
> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated
> documentation files (the "Software"), to deal in the Software without restriction, including without limitation the
> rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to
> permit persons to whom the Software is furnished to do so, subject to the following conditions: The above copyright
> notice and this permission notice shall be included in all copies or substantial portions of the Software. THE
> SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE
> WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
> COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR
> OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

It bundles Selawik under the SIL Open Font License 1.1 and a subset of Fluent UI System Icons under the MIT License.
The full texts are in `LICENSE` and `THIRD_PARTY_NOTICES/`. Fluent and the names of Microsoft products are trademarks of
Microsoft Corporation; this package uses the name only to say which design system it implements.
