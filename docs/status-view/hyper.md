# Status view in HyperOS

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/hyper.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/hyper.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/hyper.md) for one piece of work among others.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Retry a file list

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        ? HyperStatusView(
            tone: HyperTone.danger,
            title: const Text('Files unavailable'),
            message: const Text('The connection was interrupted.'),
            actions: [
              HyperButton(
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
              HyperButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: RetryFileList()),
  ),
);
```

## Parameters

- `tone`: What kind of message it is.
- `title`: What happened, in a short sentence.
- `message`: More text below the title.
- `actions`: The buttons, the main one first.
- `icon`: The icon above the title; null takes that of the `tone`, which is none for a neutral one.
- `compact`: Whether it is smaller, for a card or a list.
- `style`: Its style, over `HyperThemeData.statusViewStyle`: the colour and the size of the icon, the text of the title and the space inside.

API: [HyperStatusView](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Its action, such as Try again, is a Tab stop.
- **Screen readers.** The heading is read first, then the reason and the action. Say in words what went wrong: an icon alone doesn’t.
- **Direction and type.** The words follow the reading direction and wrap.
