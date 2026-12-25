# Text field in Retro Desktop

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [Text area](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/retro_desktop.md) for an answer of several lines.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/retro_desktop.md) when the possible answers are known.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/retro_desktop.md) for finding something in a list.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Name a draft

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class NameDraft extends StatefulWidget {
  const NameDraft({super.key});

  @override
  State<NameDraft> createState() => _NameDraftState();
}

class _NameDraftState extends State<NameDraft> {
  String title = '';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopTextField(
            labelText: 'Draft title',
            onChanged: (value) => setState(() => title = value.trim()),
          ),
          const SizedBox(height: 12),
          Text(
            title.isEmpty ? 'Untitled' : title,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: NameDraft()),
  ),
);
```

## Parameters

- `labelText`: Visible name of the editable field.
- `onChanged`: Updates the draft heading after each edit.

API: [RetroDesktopTextField](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field and type. Use the arrows to move the caret and the usual editing shortcuts to select or replace text.
- **Screen readers.** The field is named “Draft title”. Its editable value and the resulting heading can be read separately.
- **Direction and type.** The label and the heading follow reading direction. Try a long title at 200% to see the heading wrap.
