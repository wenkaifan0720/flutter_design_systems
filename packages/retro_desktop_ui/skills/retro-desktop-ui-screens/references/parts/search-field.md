# Search field: `RetroDesktopSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`RetroDesktopCombobox`](combobox.md) for one answer in a form, from a long list.
- [`RetroDesktopTextField`](text-field.md) for an answer that is kept.

## How it is made

`RetroDesktopSearchField(…)`

- `required String hintText`: Shown while it is empty.
- `Widget? hint`: A widget in place of `hintText`.
- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ValueChanged<String>? onChanged`: Called with the new value; null disables it.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action button is pressed.
- `String? clearLabel`: The name of the button that empties it, for a screen reader; null takes one in the app's language.
- `String? name`: The name for a screen reader; null reads `hintText`.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `VoidCallback? onEditingComplete`: Called when the keyboard's action button is pressed, before `onSubmitted`.
- `String? errorText`: The error text under it, in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `TextInputType? keyboardType`: The kind of keyboard.
- `TextInputAction textInputAction = TextInputAction.search`: The keyboard's action button.
- `bool enabled = true`: Whether it can be used.

Used with it: [`RetroDesktopSurface`](page.md).

## Find a title

Type “field” to find two titles, then “travel” to find one. Clear the field to see all three again.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class FindTitle extends StatefulWidget {
  const FindTitle({super.key});

  @override
  State<FindTitle> createState() => _FindTitleState();
}

class _FindTitleState extends State<FindTitle> {
  static const titles = ['Field notes', 'Field guide', 'Travel diary'];
  String query = '';

  Iterable<String> get matches =>
      titles.where((title) => title.toLowerCase().contains(query));

  void filter(String value) =>
      setState(() => query = value.trim().toLowerCase());
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopSearchField(hintText: 'Search titles', onChanged: filter),
          const SizedBox(height: 12),
          Text(
            matches.isEmpty ? 'No matching titles' : matches.join('\n'),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
```
