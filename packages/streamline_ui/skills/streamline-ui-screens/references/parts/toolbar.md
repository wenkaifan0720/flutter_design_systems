# Toolbar: `StreamlineToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`StreamlineButtonGroup`](button-group.md) for two to four buttons.
- [`StreamlineMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`StreamlineAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`StreamlineToolbar(…)`

- `required List<Widget> children`: The buttons, with a `StreamlineToolbarDivider` between groups.
- `String? semanticLabel`: The name for a screen reader.
- `Axis direction = Axis.horizontal`: Whether it is a row or a column.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds the button that holds what doesn't fit.
- `bool framed = true`: Whether the toolbar has a surface of its own.

## Its pieces

`StreamlineToolbarDivider(…)`: A line between groups of buttons in a `StreamlineToolbar`.

- `Axis direction = Axis.horizontal`: The toolbar's direction.

Used with it: [`StreamlineButton`](button.md), [`StreamlineIcon`](instruments.md), [`StreamlineIconButton`](icon-button.md), [`StreamlineMenu`](menu.md), [`StreamlineMenuEntry`](menu-bar.md), [`StreamlineToggleGroup`](toggle-group.md), [`StreamlineToggleOption`](toggle-group.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class FormatNote extends StatefulWidget {
  const FormatNote({super.key});

  @override
  State<FormatNote> createState() => _FormatNoteState();
}

class _FormatNoteState extends State<FormatNote> {
  static const _styles = [
    ('bold', 'Bold'),
    ('italic', 'Italic'),
    ('underline', 'Underline'),
  ];

  Set<String> styles = {};

  void toggle(String style) => setState(
    () => styles = styles.contains(style)
        ? ({...styles}..remove(style))
        : {...styles, style},
  );

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      StreamlineToolbar(
        semanticLabel: 'Text formatting',
        // Where the keys do not fit (a phone, large text), the last fold
        // into a More key's menu.
        overflowBuilder: (context, hidden) => StreamlineMenu(
          semanticLabel: 'More formatting',
          entries: [
            if (hidden.contains(0))
              for (final (style, label) in _styles)
                StreamlineMenuEntry(
                  label: label,
                  icon: styles.contains(style)
                      ? const StreamlineIcon(StreamlineIcons.success)
                      : null,
                  onPressed: () => toggle(style),
                ),
            if (hidden.contains(2))
              StreamlineMenuEntry(
                label: 'Clear formatting',
                onPressed: styles.isEmpty ? null : () => setState(styles.clear),
              ),
          ],
          builder: (context, anchor) => StreamlineIconButton(
            icon: const StreamlineIcon(StreamlineIcons.more),
            semanticLabel: 'More formatting',
            flat: true,
            onPressed: anchor.toggle,
          ),
        ),
        children: [
          StreamlineToggleGroup<String>(
            semanticLabel: 'Style',
            options: [
              for (final (style, label) in _styles)
                StreamlineToggleOption(value: style, label: label),
            ],
            selected: styles,
            onSelectionChanged: (next) => setState(() => styles = next),
          ),
          const StreamlineToolbarDivider(),
          StreamlineButton(
            small: true,
            onPressed: styles.isEmpty ? null : () => setState(styles.clear),
            child: const Text('Clear formatting'),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        'Pack the tent before Friday.',
        style: TextStyle(
          fontWeight: styles.contains('bold') ? FontWeight.w700 : null,
          fontStyle: styles.contains('italic') ? FontStyle.italic : null,
          decoration: styles.contains('underline')
              ? TextDecoration.underline
              : null,
        ),
      ),
    ],
  );
}
```
