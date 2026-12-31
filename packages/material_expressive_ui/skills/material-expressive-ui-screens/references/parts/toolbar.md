# Toolbar: `ExpressiveFloatingToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`ExpressiveButtonGroup`](button-group.md) for two to four buttons.
- [`ExpressiveMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`ExpressiveAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`ExpressiveFloatingToolbar(…)`

- `required List<Widget> children`: The buttons that are always shown, usually `ExpressiveIconButton`s.
- `bool expanded = true`: Whether all of it is shown.
- `Axis axis = Axis.horizontal`: Whether it goes across or down.
- `ExpressiveToolbarKind kind = ExpressiveToolbarKind.standard`: The colours.
- `List<Widget> leading = const <Widget>[]`: More buttons before `children`, only shown while `expanded`.
- `List<Widget> trailing = const <Widget>[]`: More buttons after `children`, only shown while `expanded`.
- `Widget? floatingActionButton`: The button beside it, an `ExpressiveToolbarFab`.
- `ExpressiveToolbarFabPosition fabPosition = ExpressiveToolbarFabPosition.end`: At which end the button is.
- `ExpressiveToolbarScrollBehavior? scrollBehavior`: Moves it off the screen while the page scrolls down.
- `ExpressiveElevationLevel? expandedElevation`: The shadow while `expanded`.
- `ExpressiveElevationLevel? collapsedElevation`: The shadow while not `expanded`.
- `String? semanticLabel`: The name for a screen reader.
- `String? expandActionLabel`: The name of the action that opens it, for a screen reader.
- `String? collapseActionLabel`: The name of the action that closes it, for a screen reader.

Has to be true: `floatingActionButton == null || (leading.length == 0 && trailing.length == 0)`.

## Its pieces

`ExpressiveElevationLevel`: `level0`, `level1`, `level2`, `level3`, `level4`, `level5`

`ExpressiveIconToggleButton(icon, …)`: An icon button that is on or off.

- `Widget icon`: The icon, such as an `Icon` with one of `ExpressiveSymbols`.
- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `ExpressiveIconButtonSize size = ExpressiveIconButtonSize.small`: The size.
- `ExpressiveIconButtonWidth width = ExpressiveIconButtonWidth.uniform`: How wide it is for its height.
- `ExpressiveIconButtonShape shape = ExpressiveIconButtonShape.round`: The corners while off.
- `bool vibrant = true`: Whether the icon has the theme's colour for icons, and not the colour around it.
- `String? semanticLabel`: The name for a screen reader.
- `String? tooltip`: The text of its tooltip.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`ExpressiveIconToggleButton.filled(…)`: A toggle button in the main colour while on.

`ExpressiveIconToggleButton.filledTonal(…)`: A toggle button in the secondary colour while on.

`ExpressiveIconToggleButton.outlined(…)`: A toggle button with a border.

`ExpressiveToolbarFabPosition`: `start`, `end`

`ExpressiveToolbarKind`: `standard`, `vibrant`

`ExpressiveToolbarScrollBehavior(…)`: Hides a toolbar while its page scrolls down, and shows it again when it scrolls up.

- `AxisDirection exitDirection = AxisDirection.down`: The direction in which a floating toolbar goes.

Used with it: [`ExpressiveTextButton`](buttons.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class FormatNote extends StatefulWidget {
  const FormatNote({super.key});

  @override
  State<FormatNote> createState() => _FormatNoteState();
}

class _FormatNoteState extends State<FormatNote> {
  bool bold = false;
  bool italic = false;
  bool underline = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ExpressiveFloatingToolbar(
        semanticLabel: 'Text formatting',
        children: [
          ExpressiveIconToggleButton(
            ExcludeSemantics(
              child: Text('B', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            semanticLabel: 'Bold',
            value: bold,
            onChanged: (on) => setState(() => bold = on),
          ),
          ExpressiveIconToggleButton(
            ExcludeSemantics(
              child: Text('I', style: TextStyle(fontStyle: FontStyle.italic)),
            ),
            semanticLabel: 'Italic',
            value: italic,
            onChanged: (on) => setState(() => italic = on),
          ),
          ExpressiveIconToggleButton(
            ExcludeSemantics(
              child: Text(
                'U',
                style: TextStyle(decoration: TextDecoration.underline),
              ),
            ),
            semanticLabel: 'Underline',
            value: underline,
            onChanged: (on) => setState(() => underline = on),
          ),
          ExpressiveTextButton(
            onPressed: () => setState(() => bold = italic = underline = false),
            child: const Text('Clear formatting'),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        'Pack the tent before Friday.',
        style: TextStyle(
          fontWeight: bold ? FontWeight.w700 : null,
          fontStyle: italic ? FontStyle.italic : null,
          decoration: underline ? TextDecoration.underline : null,
        ),
      ),
    ],
  );
}
```
