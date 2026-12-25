# Pull to refresh in Fluent 2

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/fluent2.md) on a desktop, where nobody pulls a page.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Update the board

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 90,
          child: Fluent2RefreshIndicator(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [Fluent2ListItem(title: Text('Issue $issue'))],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Fluent2Button(
          onPressed: loading ? null : refresh,
          child: Text(loading ? 'Updating' : 'Refresh'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: UpdateBoard()),
  ),
);
```

## Parameters

- `onRefresh`: Returns a future that completes when the list has finished updating.
- `child`: The scrolling list.

API: [Fluent2RefreshIndicator](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2RefreshIndicator-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Refresh and activate it to request the same update as a pull. The button is unavailable while that update runs.
- **Screen readers.** Look for the refresh action on the list. After either trigger, read the new issue number in the first row.
- **Direction and type.** Try the gesture in RTL. It still starts at the top, and the issue label uses the selected text size.
