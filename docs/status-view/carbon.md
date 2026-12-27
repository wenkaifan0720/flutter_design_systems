# Status view in IBM Carbon

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/carbon.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/carbon.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/carbon.md) for one piece of work among others.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Retry a file list

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        ? CarbonStatusView(
            status: CarbonStatus.error,
            title: Text('Files unavailable'),
            message: Text('The connection was interrupted.'),
            actions: [
              CarbonButton(
                onPressed: () => setState(() => failed = false),
                child: const Text('Retry'),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const SizedBox(height: 12),
              CarbonButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: RetryFileList()),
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

- **Keyboard and focus.** Tab to the retry action and activate it. The recovered list includes a reset action.
- **Screen readers.** Read the failure heading, the reason and the retry action in order. After retrying, read the item that replaced them.
- **Direction and type.** The message follows reading direction and can occupy more lines at larger text sizes.
