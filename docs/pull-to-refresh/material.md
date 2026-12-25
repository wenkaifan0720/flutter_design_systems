# Pull to refresh in Material (Flutter)

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/material.md) on a desktop, where nobody pulls a page.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Update the board

```dart
import 'package:material_ui/material_ui.dart';

class UpdateBoard extends StatefulWidget {
  const UpdateBoard({super.key});
  @override
  State<UpdateBoard> createState() => _UpdateBoardState();
}

class _UpdateBoardState extends State<UpdateBoard> {
  final indicator = GlobalKey<RefreshIndicatorState>();
  int issue = 1;

  Future<void> refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (mounted) setState(() => issue++);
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
          child: RefreshIndicator(
            key: indicator,
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [ListTile(title: Text('Issue $issue'))],
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => indicator.currentState?.show(),
          child: const Text('Refresh'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: UpdateBoard())),
  ),
);
```

## Parameters

- `onRefresh`: Called when the user pulls far enough; the spinner stays until its Future completes.
- `child`: The scrolling content; it must scroll even when it fits.
- `displacement`: How far below the top the spinner settles.
- `edgeOffset`: Where the spinner starts, below any bar over the content.
- `triggerMode`: Whether a pull must start at the top of the content.

API: [RefreshIndicator](https://pub.dev/documentation/material_ui/latest/material_ui/RefreshIndicator-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Refresh and activate it to request the same update as a pull. The button is unavailable while that update runs.
- **Screen readers.** Look for the refresh action on the list. After either trigger, read the new issue number in the first row.
- **Direction and type.** Try the gesture in RTL. It still starts at the top, and the issue label uses the selected text size.
