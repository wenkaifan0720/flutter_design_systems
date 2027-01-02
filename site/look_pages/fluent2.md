The main button is blue, and people are shown by their faces. It suits an app for work with others, such as mail, a calendar, tasks or files.

## Build an app

`Fluent2App` takes the place of `MaterialApp`; for a router there is `Fluent2App.router`. To keep your `MaterialApp`, put a `Fluent2Host` in its `builder:`.

`Fluent2AppShell` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 640 logical pixels wide and in a pane at the side from 1024. With `Fluent2AppShell.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `Fluent2Scaffold`: a top bar, the content, at most 1120 wide, and a `footer` for its buttons. Its body scrolls by itself.

In a `Fluent2Form`, `Fluent2Form.submit(context)` checks every `Fluent2TextFormField`, shows each error under its field and moves the focus to the first.

## Change the colours

`brand` takes the place of Fluent's blue, in all the shades that Fluent uses:

```dart
Fluent2App(
  light: Fluent2ThemeData.from(
    brand: const Color(0xFF038387),
  ),
  dark: Fluent2ThemeData.from(
    brand: const Color(0xFF038387),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Web, Windows or phone

Fluent looks different on the web, in Windows and on phones. The components have the web's look. With
`Fluent2Device.adaptive` they get the phone's on phones and tablets, that of Windows in an app on Windows, and the web's
elsewhere, also in a browser on a computer:

```dart
Fluent2App(
  device: Fluent2Device.adaptive(context),
  home: const HomePage(),
)
```

`Fluent2Device.web`, `windows` or `mobile` sets one of them for every device. Above every preview on these pages are all
three, and Stint, our example app, shows them in full: [on the web](../../stint/?look=fluent2),
[on Windows](../../stint/?look=fluent2&adjust=device-windows) and [on a phone](../../stint/?look=fluent2&width=390).

On a phone the text is larger and in the phone's own font, and a text field is a line under its text. The sizes are those
of Microsoft's Fluent UI Apple on iOS and of its Fluent UI Android on Android. In Microsoft's pictures of Android the
floating button is a square with round corners and the large button is rounder; its code draws them as here.

If your app uses `fluent_ui` today, [Coming from fluent_ui](coming-from-fluent-ui/) says which of its components is which
here.

### A title bar

An app that draws its own title bar has [`Fluent2TitleBar`](../../app-bar/fluent2/#window-title-bar) for it. Flutter can't
move or close a window, so take a plugin such as [`window_manager`](https://pub.dev/packages/window_manager) for that:

```dart
Fluent2App(
  device: Fluent2Device.windows,
  builder: (context, pages) => Overlay.wrap(
    child: Column(
      children: [
        Fluent2TitleBar(
          title: const Text('Northwind Mail'),
          onMove: windowManager.startDragging,
          onMinimize: windowManager.minimize,
          onClose: windowManager.close,
        ),
        Expanded(child: pages!),
      ],
    ),
  ),
  home: const HomePage(),
)
```

### Documents in tabs

[`Fluent2TabView`](../../tabs/fluent2/#document-tabs) shows the documents that are open as tabs, in the sizes and colours
of Windows 11. Microsoft has such tabs only there: on the web and on a phone they have the same shape in Fluent's own
colours. Without a `child` they go into the title bar, as in Notepad:

```dart
Fluent2TitleBar(
  tabs: Fluent2TabView<String>(
    tabs: [for (final file in files) Fluent2TabViewItem(file.id, file.name)],
    selected: shown,
    onChanged: show,
    onClose: close,
    onAdd: create,
  ),
  onMove: windowManager.startDragging,
  onClose: windowManager.close,
)
```

Put a `RawDragArea` round two of them and give both an `onAccept`, and a tab can be dragged from one to the other.

### Menus

[`Fluent2MenuBar`](../../menu-bar/fluent2/) has the sizes and colours of Windows 11. Microsoft has a menu bar only
there: on the web it is drawn like its buttons without a background, and its menus like the other menus. Give a menu an
`accessKey`, and Alt with that letter opens it in an app on Windows. The letters are shown while you hold Alt, as in
Windows, and then those of the menu that is open.

### Trees

[`Fluent2Tree`](../../tree-view/fluent2/#check-several-items) has the rows of Windows 11: a line at the start of the
selected one, and check boxes before the arrows. On the web they stand after them. Microsoft's tree has no sign for a
folder that loads on Windows, so that is Fluent's spinner there too.

## Change the rest

`customize` changes the light and the dark theme at once:

```dart
Fluent2App(
  customize: (theme) => theme.copyWith(
    motion: Fluent2MotionTokens.none,
  ),
  home: const HomePage(),
)
```

| Value | What it changes |
| --- | --- |
| `shapeScheme` | How round the corners are. |
| `strokes` | How thick lines, borders and the focus ring are. |
| `shadows`, `brandShadows` | The shadows. `Fluent2Shadows.flat` has none. |
| `typeface`, `monoTypeface` | Your own typefaces. |
| `motion` | The animations. `Fluent2MotionTokens.none` turns them off. |
| `components` | A style for every component of one kind. |

`density` on `Fluent2App` makes controls lower, and a component's own `style` changes that one.

To change more, copy a component's source into your app. What it is drawn with is in `package:fluent2_design_ui/fluent2_design_parts.dart`.

## Make a component of your own

`Fluent2Pressable` makes any widget a button with Fluent's focus ring, and gives your builder its states: `states.press.pick` chooses the colour for them. The theme has the colours and corners of the box. For what else moves, `theme.motion` has the durations and curves.

A seat to choose:

```dart
class SeatTile extends StatelessWidget {
  const SeatTile({
    super.key,
    required this.seat,
    required this.chosen,
    this.onPressed,
  });

  final String seat;
  final bool chosen;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Fluent2Theme.of(context), c = theme.colors;
    final on = chosen && onPressed != null;
    return Fluent2Pressable(
      onPressed: onPressed,
      selected: chosen,
      builder: (context, states) => DecoratedBox(
        decoration: BoxDecoration(
          color: states.press.pick(
            c.neutralBackground1,
            c.neutralBackground1Hover,
            c.neutralBackground1Pressed,
          ),
          border: Border.all(
            color: on ? c.compoundBrandStroke : c.neutralStroke1,
            width: on ? 2 : 1,
            strokeAlign: BorderSide.strokeAlignCenter,
          ),
          borderRadius: BorderRadius.circular(theme.radiusMedium),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            seat,
            style: theme.body1Strong.copyWith(
              color: states.enabled
                  ? c.neutralForeground1
                  : c.neutralForegroundDisabled,
            ),
          ),
        ),
      ),
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `Fluent2LocalizationsEn` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<Fluent2Localizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A double ring shows the focus, on light and dark backgrounds.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(fluent2LoadFonts)`.