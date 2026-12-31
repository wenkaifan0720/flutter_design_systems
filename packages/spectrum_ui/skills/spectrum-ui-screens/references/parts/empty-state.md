# Empty state: `SpectrumIllustratedMessage`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`SpectrumSkeleton`](skeleton.md) while the content is loading.

## How it is made

`SpectrumIllustratedMessage(…)`

- `required Widget title`: The title.
- `Widget? message`: A short text under the title.
- `Widget? illustration`: The picture, usually a `SpectrumIllustration`, which gets its size from the message.
- `List<Widget> actions = const []`: Buttons under the text.
- `SpectrumSize size = SpectrumSize.m`: The size.
- `Axis direction = Axis.vertical`: Whether the picture is above the texts or before them.

## Its pieces

`SpectrumButtonVariant`: `primary`, `secondary`, `accent`, `negative`, `premium`, `genai`

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

Used with it: [`SpectrumButton`](button.md), [`SpectrumIllustration`](page.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class StartList extends StatefulWidget {
  const StartList({super.key});
  @override
  State<StartList> createState() => _StartListState();
}

class _StartListState extends State<StartList> {
  bool added = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: added
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('A Field Guide'),
                const SizedBox(height: 12),
                SpectrumButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : SpectrumIllustratedMessage(
              illustration: const SpectrumIllustration(
                SpectrumIllustrations.document,
              ),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                SpectrumButton(
                  variant: SpectrumButtonVariant.accent,
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
