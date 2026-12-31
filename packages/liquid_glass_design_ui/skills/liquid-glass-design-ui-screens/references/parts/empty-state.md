# Empty state: `GlassEmptyState`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`GlassRedacted`](skeleton.md) while the content is loading.

## How it is made

`GlassEmptyState(…)`

- `Widget? icon`: A picture over the title, drawn 48 points large in grey: an `Icon`, mostly.
- `required Widget title`: What is missing, in bold.
- `Widget? description`: More about it, or what to do, in grey.
- `List<Widget> actions = const []`: What the user can do, under the text: usually `GlassEmptyStateAction`s.
- `Brightness? brightness`: Light or dark; null follows the platform.

`GlassEmptyState.search(…)`: Apple's for a search that found nothing: a magnifying glass, "No Results for “`text`”" (or "No Results" when `text` is empty) and "Check the spelling or try a new search." in smaller words, in the app's language, as ContentUnavailableView.search. Also takes `String text = ''`, `GlassEmptyStateWords words = const GlassEmptyStateWords()`. Without `icon`, `title`, `description`.

## Its pieces

`GlassEmptyStateAction(…)`: Words that run `onPressed` when tapped, in the accent colour and without glass, as the actions of Apple's ContentUnavailableView: fainter while held, grey when `onPressed` is null.

- `required String label`: The words.
- `required VoidCallback? onPressed`: What a tap, Enter or Space does; null: it can't be used.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.

`GlassEmptyStateWords(…)`: The words of `GlassEmptyState.search`, where they aren't the ones it has in the app's language.

- `String? noResults`: The title when nothing was searched for.
- `String Function(String)? noResultsFor`: The title for what was searched for.
- `String? checkSpelling`: The description under the title.

Used with it: [`GlassButton`](button.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
                GlassButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : GlassEmptyState(
              icon: const Icon(CupertinoIcons.book),
              title: const Text('No books yet'),
              description: const Text('Books you save will appear here.'),
              actions: [
                GlassEmptyStateAction(
                  label: 'Add book',
                  onPressed: () => setState(() => added = true),
                ),
              ],
            ),
    ),
  );
}
```
