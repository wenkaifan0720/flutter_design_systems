# Toolbar in HyperOS

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/hyper.md) for two to four buttons.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/hyper.md) for all the commands of a desktop app.
- [App bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/hyper.md) for the title and the actions of a page.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Format a note

Each toggle is a `HyperIconButton` with `isSelected`. One that is on has the accent.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

// A picture of the app's own: here the colours of an evening sky.
const evening = HyperBackdrop(
  shade: Color(0xFF3C4A80),
  picture: DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2B4380), Color(0xFF8A6A9E), Color(0xFFE3A07E)],
      ),
    ),
  ),
);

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
  Widget build(BuildContext context) => HyperScene(
    backdrop: evening,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HyperToolbar(
            semanticLabel: 'Text formatting',
            children: [
              HyperIconButton.plain(
                icon: const Text('B'),
                semanticLabel: 'Bold',
                isSelected: bold,
                onPressed: () => setState(() => bold = !bold),
              ),
              HyperIconButton.plain(
                icon: const Text('I'),
                semanticLabel: 'Italic',
                isSelected: italic,
                onPressed: () => setState(() => italic = !italic),
              ),
              HyperIconButton.plain(
                icon: const Text(
                  'U',
                  style: TextStyle(decoration: TextDecoration.underline),
                ),
                semanticLabel: 'Underline',
                isSelected: underline,
                onPressed: () => setState(() => underline = !underline),
              ),
              const HyperToolbarDivider(),
              HyperButton.text(
                onPressed: () =>
                    setState(() => bold = italic = underline = false),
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
      ),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: FormatNote()),
  ),
);
```

## Parameters

- `children`: The tools.
- `semanticLabel`: The name for a screen reader.
- `direction`: Whether it is horizontal or vertical.
- `overflowBuilder`: Builds the menu for the tools that don't fit, from their numbers in `children`.
- `framed`: Whether it has a background.
- `isFloating`: Whether it is above the page, as the navigation bar of a phone is, and not on it.
- `style`: Its style, over `HyperThemeData.toolbarStyle`: the background, the corners and the space inside.

API: [HyperToolbar](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperToolbar-class.html)

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop: Tab enters on the first command, or on the one you used last, and the next Tab leaves. Left and Right arrows move between commands and wrap at the ends; Home and End jump to the first and last. Space or Enter runs the focused command.
- **Screen readers.** The strip reads as a group with the name you give it; each command reads its name and, for a toggle, whether it is on.
- **Direction and type.** In right-to-left text the commands run from the right and Left moves to the next one. At 200% text the commands grow and keep their order.
