# App bar in Fluent

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/fluent2.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/fluent2.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/fluent2.md) for the name of one part of a page.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Save a note from the app bar

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SaveNote extends StatefulWidget {
  const SaveNote({super.key});
  @override
  State<SaveNote> createState() => _SaveNoteState();
}

class _SaveNoteState extends State<SaveNote> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Fluent2AppBar(
        title: Text('Notes'),
        actions: [
          Fluent2Button(
            onPressed: () => setState(() => saved = true),
            child: Text('Save'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: SaveNote()),
  ),
);
```

## Draw a window's title bar

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class WindowTitleBar extends StatefulWidget {
  const WindowTitleBar({super.key});
  @override
  State<WindowTitleBar> createState() => _WindowTitleBarState();
}

class _WindowTitleBarState extends State<WindowTitleBar> {
  bool maximized = false;
  String asked = 'Nothing yet';

  void ask(String what) => setState(() => asked = what);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Fluent2TitleBar(
        icon: const Icon(Fluent2Icons.mail),
        title: const Text('Northwind Mail'),
        content: Fluent2SearchBox(onChanged: (_) {}),
        // In an app: the functions of a plugin, such as window_manager.
        onMove: () => ask('Move the window'),
        onMinimize: () => ask('Minimize the window'),
        onMaximize: () {
          maximized = !maximized;
          ask(maximized ? 'Fill the screen' : 'Give the window its size back');
        },
        maximized: maximized,
        onClose: () => ask('Close the window'),
      ),
      const SizedBox(height: 12),
      Text(asked),
    ],
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: WindowTitleBar()),
  ),
);
```

## Parameters

- `title`: The title.
- `actions`: Buttons at the end, at most three, usually `Fluent2IconButton`s.

API: [Fluent2AppBar](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2AppBar-class.html)

## Parameters of Fluent2TitleBar

- `icon`: The app's icon, 16 wide and tall.
- `title`: The app's name, or that of what is open in the window.
- `subtitle`: A second, grey text after `title`, such as "Preview".
- `onBack`: Called when the back button is pressed; null for no such button.
- `canGoBack`: Whether there is a page to go back to.
- `onToggle`: Called when the menu button is pressed, to open and close a `Fluent2NavigationDrawer`; null for no such button.
- `leading`: Shown before `icon`.
- `content`: Shown in the middle of the window, such as a `Fluent2SearchBox`.
- `tabs`: The documents that are open in the window, in place of `title` and `content`: a `Fluent2TabView` without a page.
- `actions`: Shown before the window's buttons, such as the `Fluent2Avatar` of the account.
- `onMove`: Called when a drag begins where the bar is empty or on the title, to move the window.
- `onMinimize`: Called when the minimize button is pressed; null for no such button.
- `onMaximize`: Called when the maximize button is pressed, or the bar is double-clicked; null for no such button.
- `maximized`: Whether the window fills the screen.
- `onClose`: Called when the close button is pressed; null for no such button.
- `onWindowMenu`: Called on a right click or a long press on the bar, to open the window's menu.

API: [Fluent2TitleBar](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2TitleBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar takes no focus of its own. Its actions are Tab stops, in reading order.
- **Screen readers.** Give every action that only shows an icon a name: the name is what is read.
- **Direction and type.** The actions are at the reading end, so they change sides in right-to-left text. At 200% text they share the width with the title: keep the title short and the actions few.
