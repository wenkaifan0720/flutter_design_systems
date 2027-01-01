# App bar: `Fluent2AppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`Fluent2Toolbar`](toolbar.md) for the tools that work on the content.
- [`Fluent2MenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`Fluent2SectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`Fluent2AppBar(…)`

- `Widget? title`: The title.
- `Widget? caption`: A small line above the title, only on the first page of a destination.
- `Widget? leading`: Replaces the back or close button, which appears by itself.
- `String? backLabel`: The name of the page that back goes to, for the back button.
- `List<Widget> actions = const []`: Buttons at the end, at most three, usually `Fluent2IconButton`s.
- `Key? bellKey`: The key of the notifications button, for tests and tours.
- `Key? avatarKey`: The key of the account's avatar, for tests and tours.

## Its pieces

`Fluent2TitleBar(…)`: The title bar of a window on Windows, for an app that draws its own: its icon and name, what you put beside them, and the window's buttons.

- `Widget? icon`: The app's icon, 16 wide and tall.
- `Widget? title`: The app's name, or that of what is open in the window.
- `Widget? subtitle`: A second, grey text after `title`, such as "Preview".
- `VoidCallback? onBack`: Called when the back button is pressed; null for no such button.
- `bool canGoBack = true`: Whether there is a page to go back to.
- `VoidCallback? onToggle`: Called when the menu button is pressed, to open and close a `Fluent2NavigationDrawer`; null for no such button.
- `Widget? leading`: Shown before `icon`.
- `Widget? content`: Shown in the middle of the window, such as a `Fluent2SearchBox`.
- `Widget? tabs`: The documents that are open in the window, in place of `title` and `content`: a `Fluent2TabView` without a page.
- `List<Widget> actions = const []`: Shown before the window's buttons, such as the `Fluent2Avatar` of the account.
- `VoidCallback? onMove`: Called when a drag begins where the bar is empty or on the title, to move the window.
- `VoidCallback? onMinimize`: Called when the minimize button is pressed; null for no such button.
- `VoidCallback? onMaximize`: Called when the maximize button is pressed, or the bar is double-clicked; null for no such button.
- `bool maximized = false`: Whether the window fills the screen.
- `VoidCallback? onClose`: Called when the close button is pressed; null for no such button.
- `VoidCallback? onWindowMenu`: Called on a right click or a long press on the bar, to open the window's menu.

Has to be true: `tabs == null || (title == null && subtitle == null && content == null)`.

Used with it: [`Fluent2Button`](button.md), [`Fluent2SearchBox`](search-field.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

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
```

## Draw a window's title bar

For an app on Windows that draws its own title bar. Drag the bar, double-click it or press its buttons: the line below says what the window is asked to do. In an app, a plugin such as `window_manager` does it. Put the bar over the app's pages, in the app's `builder`, so that the window can be closed while a dialog is open.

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
```
