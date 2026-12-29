# Button in Comic

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/comic.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/comic.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/comic.md) for an action that comes in a few variants.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Save a draft

```dart
import 'package:comic_ui/comic_ui.dart';

class SaveDraft extends StatefulWidget {
  const SaveDraft({super.key});
  @override
  State<SaveDraft> createState() => _SaveDraftState();
}

class _SaveDraftState extends State<SaveDraft> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 12,
    runSpacing: 12,
    children: [
      ComicButton.filled(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      ComicButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `child`: The widget shown on the control.
- `onPressed`: Runs the action. Pass null to disable it.
- `size`: Selects a small, medium or large button.
- `expand`: Whether the button fills the width it is given.
- `icon`: Adds an icon to the component.
- `leading`: Places a widget before the label.
- `busy`: Suppresses activation while the action is in progress.
- `showBusy`: Overrides whether the busy indicator is visible.
- `focusNode`: Supplies the FocusNode owned by the caller.
- `autofocus`: Requests keyboard focus when the control first appears.
- `style`: Overrides the component’s themed appearance.
- `isDestructiveAction`: Applies the destructive action treatment.

API: [ComicButton](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its words, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
