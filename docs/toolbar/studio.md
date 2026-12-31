# Toolbar in Studio

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/studio.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/studio.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/studio.md) for the title and the actions of a page.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Format a note

The bold, italic and underline keys are Studio icon keys that latch in while on (`selected`), their lamps lit.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioToolbar(
        semanticLabel: 'Text formatting',
        children: [
          // Letters for icons: they keep an icon's size at every text size.
          StudioIconButton(
            icon: const Text(
              'B',
              style: TextStyle(fontWeight: FontWeight.w700),
              textScaler: TextScaler.noScaling,
            ),
            tooltip: 'Bold',
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          StudioIconButton(
            icon: const Text(
              'I',
              style: TextStyle(fontStyle: FontStyle.italic),
              textScaler: TextScaler.noScaling,
            ),
            tooltip: 'Italic',
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          StudioIconButton(
            icon: const Text(
              'U',
              style: TextStyle(decoration: TextDecoration.underline),
              textScaler: TextScaler.noScaling,
            ),
            tooltip: 'Underline',
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          StudioButton.text(
            const Text('Clear formatting'),
            onPressed: () => setState(() => bold = italic = underline = false),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Builder(
        builder: (context) => Text(
          'Pack the tent before Friday.',
          style: StudioTheme.of(context).textTheme.body.copyWith(
            color: StudioTheme.of(context).colors.legend,
            fontWeight: bold ? FontWeight.w700 : null,
            fontStyle: italic ? FontStyle.italic : null,
            decoration: underline ? TextDecoration.underline : null,
          ),
        ),
      ),
    ],
  );
}

void main() => runApp(
  const StudioApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `semanticLabel`: The name for a screen reader, as "Text formatting".
- `children`: The controls, in order.
- `direction`: Whether the controls stand side by side or one above the other.
- `overflowBuilder`: Builds a control for those that don't fit, as a `StudioMenu`, from the indexes of the hidden `children`.

API: [StudioToolbar](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioToolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop: Tab enters on the first command, or on the one you used last, and the next Tab leaves. Left and Right arrows move between commands and wrap at the ends; Home and End jump to the first and last. Space or Enter runs the focused command.
- **Screen readers.** The strip reads as a group with the name you give it; each command reads its name and, for a toggle, whether it is on.
- **Direction and type.** In right-to-left text the commands run from the right and Left moves to the next one. At 200% text the commands grow and keep their order.
