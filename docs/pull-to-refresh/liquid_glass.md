# Pull to refresh in Liquid Glass

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/liquid_glass.md) on a desktop, where nobody pulls a page.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Update the board

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class UpdateBoard extends StatefulWidget {
  const UpdateBoard({super.key});

  @override
  State<UpdateBoard> createState() => _UpdateBoardState();
}

class _UpdateBoardState extends State<UpdateBoard> {
  int issue = 1;
  bool loading = false;

  Future<void> refresh() async {
    if (loading) return;
    setState(() => loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    setState(() {
      issue++;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 120,
          child: GlassRefreshControl(
            onRefresh: refresh,
            edgeOffset: 0,
            child: ListView(
              physics: const GlassBouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              children: [GlassListRow(title: Text('Issue $issue'))],
            ),
          ),
        ),
        const SizedBox(height: 12),
        GlassButton(
          onPressed: loading ? null : refresh,
          child: Text(loading ? 'Updating' : 'Refresh'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: UpdateBoard()),
  ),
);
```

## Parameters

- `onRefresh`: Refreshes; the list stays down until it completes.
- `child`: The scroll view, vertical and bouncing.
- `edgeOffset`: How far under the top of `child` the gap above the list opens: the safe area's top when null.
- `semanticLabel`: The screen reader's action; the words of `RawWidgetsLocalizations` when null.

API: [GlassRefreshControl](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassRefreshControl-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Refresh and activate it to request the same update as a pull. The button is unavailable while that update runs.
- **Screen readers.** Look for the refresh action on the list. After either trigger, read the new issue number in the first row.
- **Direction and type.** Try the gesture in RTL. It still starts at the top, and the issue label uses the selected text size.
