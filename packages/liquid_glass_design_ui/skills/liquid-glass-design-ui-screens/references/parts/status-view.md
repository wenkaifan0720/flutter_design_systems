# Status view: `GlassEmptyState`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`GlassBanner`](banner.md) when the rest can still be used.
- [`GlassWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`GlassEmptyState(…)`

- `Widget? icon`: A picture over the title, drawn 48 points large in grey: an `Icon`, mostly.
- `required Widget title`: What is missing, in bold.
- `Widget? description`: More about it, or what to do, in grey.
- `List<Widget> actions = const []`: What the user can do, under the text: usually `GlassEmptyStateAction`s.
- `Brightness? brightness`: Light or dark; null follows the platform.

`GlassEmptyState.search(…)`: Apple's for a search that found nothing: a magnifying glass, "No Results for “`text`”" (or "No Results" when `text` is empty) and "Check the spelling or try a new search." in smaller words, in the app's language, as ContentUnavailableView.search. Also takes `String text = ''`, `GlassEmptyStateWords words = const GlassEmptyStateWords()`. Without `icon`, `title`, `description`.

## Its pieces

`GlassEmptyStateAction(…)`

- `required String label`: The words.
- `required VoidCallback? onPressed`: What a tap, Enter or Space does; null: it can't be used.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.

`GlassEmptyStateWords(…)`

- `String? noResults`: The title when nothing was searched for.
- `String Function(String)? noResultsFor`: The title for what was searched for.
- `String? checkSpelling`: The description under the title.

Used with it: [`GlassButton`](icon-button.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class RetryFileList extends StatefulWidget {
  const RetryFileList({super.key});

  @override
  State<RetryFileList> createState() => _RetryFileListState();
}

class _RetryFileListState extends State<RetryFileList> {
  bool failed = true;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 380),
    child: failed
        ? GlassEmptyState(
            icon: const Icon(CupertinoIcons.wifi_exclamationmark),
            title: const Text('Files unavailable'),
            description: const Text('The connection was interrupted.'),
            actions: [
              GlassEmptyStateAction(
                label: 'Retry',
                onPressed: () => setState(() => failed = false),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const SizedBox(height: 12),
              GlassButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}
```
