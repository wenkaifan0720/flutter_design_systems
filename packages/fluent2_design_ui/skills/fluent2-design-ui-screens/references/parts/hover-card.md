# Hover card: `Fluent2Popover`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`Fluent2Tooltip`](tooltip.md) for a few words about a control.

## How it is made

With the constructors and parameters on the page [Popover](popover.md): it is the same component.

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class PreviewOwner extends StatefulWidget {
  const PreviewOwner({super.key});
  @override
  State<PreviewOwner> createState() => _PreviewOwnerState();
}

class _PreviewOwnerState extends State<PreviewOwner> {
  bool showProfile = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Fluent2Popover(
        semanticLabel: 'Mara Chen',
        openOnHover: true,
        trigger: (_, toggle) => Fluent2Link(
          Text('Mara Chen'),
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
        content: const Text('Design lead in Toronto.'),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}
```
