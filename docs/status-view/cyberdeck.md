# Status view in Cyberpunk

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/cyberdeck.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/cyberdeck.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/cyberdeck.md) for one piece of work among others.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Retry a file list

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        ? CyberdeckStatusView(
            kind: CyberdeckStatusKind.error,
            title: Text('Files unavailable'),
            message: Text('The connection was interrupted.'),
            action: CyberdeckButton(
              onPressed: () => setState(() => failed = false),
              child: const Text('Retry'),
            ),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const SizedBox(height: 12),
              CyberdeckButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: RetryFileList()),
  ),
);
```

## Parameters

- `kind`: Status variant controlling icon/spinner and accent colour.
- `title`: Headline summarizing the state.
- `message`: Optional detail line.
- `action`: Optional recovery or next-step action.
- `style`: Overrides, over `CyberdeckThemeData.cardStyle`.

API: [CyberdeckStatusView](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the retry action and activate it. The recovered list includes a reset action.
- **Screen readers.** Read the failure heading, the reason and the retry action in order. After retrying, read the item that replaced them.
- **Direction and type.** The message follows reading direction and can occupy more lines at larger text sizes.
