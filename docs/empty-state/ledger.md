# Empty state in Ledger

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/ledger.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/ledger.md) while the content is loading.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Start a reading list

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
                LedgerButton(
                  Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : LedgerEmptyState(
              title: Text('No books yet'),
              body: Text('Books you save will appear here.'),
              actionLabel: Text('Add book'),
              onActionPressed: () => setState(() => added = true),
            ),
    ),
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `title`: What is not there, in the serif.
- `titleItalic`: Text set in the italic after the title, a space between.
- `body`: More of it, in the second colour.
- `seal`: The stamp at the page's top end.
- `actionLabel`: Sets the text of the empty state’s action.
- `actionIcon`: The action's icon.
- `onActionPressed`: Called when the action is pressed.
- `actionKey`: The key set on the action.

API: [LedgerEmptyState](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerEmptyState-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add book and activate it. In the populated view, use Remove book to return to the empty list.
- **Screen readers.** Read the empty heading and its action. After adding the book, read the title that replaces the invitation.
- **Direction and type.** The heading, explanation and action follow the reading direction. Try them at phone width and 200% text.
