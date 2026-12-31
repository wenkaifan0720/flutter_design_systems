# Select: `RetroDesktopSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`RetroDesktopRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`RetroDesktopCombobox`](combobox.md) for a list long enough to search.

## How it is made

`RetroDesktopSelect<T>(…)`

- `required List<RetroDesktopOption<T>> options`: The options.
- `T? value`: The value of the chosen option; null shows `prompt`.
- `ValueChanged<T>? onChanged`: Called with the new value; null disables it.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? prompt`: Shown while nothing is chosen.
- `Widget? hint`: A widget in place of `prompt`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it, in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`RetroDesktopOption<T>(value, label, …)`: An option of a `RetroDesktopSelect`.

- `T value`: Its value.
- `String label`: Its label.
- `Widget? icon`: The icon before its label.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`RetroDesktopSurface`](page.md).

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ChoosePaper extends StatefulWidget {
  const ChoosePaper({super.key});

  @override
  State<ChoosePaper> createState() => _ChoosePaperState();
}

class _ChoosePaperState extends State<ChoosePaper> {
  String paper = 'A4';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopSelect<String>(
            labelText: 'Paper size',
            value: paper,
            options: const [
              RetroDesktopOption('A4', 'A4'),
              RetroDesktopOption('A5', 'A5'),
              RetroDesktopOption('Letter', 'Letter'),
            ],
            onChanged: (value) => setState(() => paper = value),
          ),
          const SizedBox(height: 12),
          Text('Print on $paper'),
        ],
      ),
    ),
  );
}
```
