# Empty state in IBM Carbon

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/carbon.md) when something went wrong.
- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/carbon.md) while the content is loading.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Start a reading list

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
                CarbonButton(
                  onPressed: () => setState(() => added = false),
                  child: Text('Remove book'),
                ),
              ],
            )
          : CarbonStatusView(
              status: CarbonStatus.empty,
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              actions: [
                CarbonButton(
                  onPressed: () => setState(() => added = true),
                  child: Text('Add book'),
                ),
              ],
            ),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: StartList()),
  ),
);
```

## Parameters

- `status`: What it says.
- `title`: Its title (a `Text` takes the title style).
- `message`: More text under it.
- `icon`: Its icon; null: the status's own (an `Icon` is redrawn with square caps).
- `actions`: Buttons under it.
- `style`: Overrides, over `CarbonThemeData.statusViewStyle`: the circle round its icon (its fill `RawStyle.backgroundColor`, its line `RawStyle.side` or `RawStyle.sideColor`, its outline `RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`, `RawStyle.shadows` and its size), the icon (`RawStyle.iconColor`, `RawStyle.iconSize`), the title's text (`RawStyle.foregroundColor`, `RawStyle.textStyle`) and the padding round it all (`RawStyle.padding`).

API: [CarbonStatusView](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add book and activate it. In the populated view, use Remove book to return to the empty list.
- **Screen readers.** Read the empty heading and its action. After adding the book, read the title that replaces the invitation.
- **Direction and type.** The heading, explanation and action follow the reading direction. Try them at phone width and 200% text.
