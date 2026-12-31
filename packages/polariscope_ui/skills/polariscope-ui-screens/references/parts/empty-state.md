# Empty state: `PolariscopeStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`PolariscopeSkeleton`](skeleton.md) while the content is loading.

## How it is made

`PolariscopeStatusView(…)`

- `required Widget title`: What happened, in short, usually a `Text`.
- `Widget? message`: More about it, and what to do.
- `Widget? icon`: The icon; that of the `tone` when null.
- `PolariscopeTone? tone`: What the status means, which gives the icon its colour; null uses the soft text colour.
- `List<Widget> actions = const []`: The buttons, in order.
- `bool compact = false`: Whether it is smaller, such as for a card.

## Its pieces

`PolariscopeTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`PolariscopeButton`](button.md), [`PolariscopeIcon`](plastic.md).

## Start a reading list

Add the first book, and it takes the place of the empty state. Remove it, and the empty state is back.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
                PolariscopeButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : PolariscopeStatusView(
              icon: const PolariscopeIcon(PolariscopeIcons.book),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                PolariscopeButton(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
