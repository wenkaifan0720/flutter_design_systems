# Status view in Civic

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/civic.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/civic.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/civic.md) for one piece of work among others.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Retry a file list

```dart
import 'package:civic_ui/civic_ui.dart';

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
        ? CivicEmptyState(
            title: Text('Files unavailable'),
            actions: [
              CivicButton(
                onPressed: () => setState(() => failed = false),
                child: const Text('Retry'),
              ),
            ],
            announce: true,
            children: const [Text('The connection was interrupted.')],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const SizedBox(height: 12),
              CivicButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: RetryFileList()),
  ),
);
```

## Parameters

- `title`: The message, in a sentence.
- `children`: What it means and what to try.
- `actions`: Buttons and links for what the user can do.
- `announce`: Whether a screen reader says `title` when it appears, such as when a search finds nothing.

API: [CivicEmptyState](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicEmptyState-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action, such as Try again, is a Tab stop.
- **Screen readers.** The heading is read first, then the reason and the action. Say in words what went wrong: an icon alone doesn’t.
- **Direction and type.** The words follow the reading direction and wrap.
