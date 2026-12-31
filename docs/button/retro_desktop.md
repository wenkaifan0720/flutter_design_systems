# Button in Retro Desktop

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/retro_desktop.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/retro_desktop.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/retro_desktop.md) for an action that comes in a few variants.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Save a draft

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SaveDraft extends StatefulWidget {
  const SaveDraft({super.key});
  @override
  State<SaveDraft> createState() => _SaveDraftState();
}

class _SaveDraftState extends State<SaveDraft> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: [
        RetroDesktopButton(
          Text(saved ? 'Draft saved' : 'Save draft'),
          isDefaultAction: true,
          onPressed: saved ? null : () => setState(() => saved = true),
        ),
        RetroDesktopButton(
          Text('Reset'),
          onPressed: saved ? () => setState(() => saved = false) : null,
        ),
      ],
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `label`: The label.
- `onPressed`: Called when pressed; null disables it.
- `isDefaultAction`: Whether it is the main button of the window, the one that Enter presses.
- `isDestructiveAction`: Whether it deletes something: a stop sign is before the label, unless you give an `icon` or a `mark`.
- `size`: Its size.
- `wide`: Whether it fills the width in a window less than 600 wide.
- `busy`: Whether the action is going on: it shows a loading mark and can't be pressed.
- `showBusy`: Whether to show the loading mark; null follows `busy`.
- `icon`: The icon beside the label.
- `mark`: What is before the icon and the label, such as an avatar.
- `iconOnPhone`: Whether only the `icon` is shown in a window less than 1024 wide.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.
- `style`: Its style, over the theme's for its kind: `RetroDesktopThemeData.buttonTheme`, `RetroDesktopThemeData.defaultButtonTheme` or `RetroDesktopThemeData.textButtonTheme`.

API: [RetroDesktopButton](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its words, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
