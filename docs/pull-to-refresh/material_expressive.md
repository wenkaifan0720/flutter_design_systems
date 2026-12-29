# Pull to refresh in Material 3 Expressive

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/material_expressive.md) on a desktop, where nobody pulls a page.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Update the board

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          child: ExpressiveRefreshIndicator(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [ExpressiveListTile(title: Text('Issue $issue'))],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExpressiveOutlinedButton(
          onPressed: loading ? null : refresh,
          child: Text(loading ? 'Updating' : 'Refresh'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: UpdateBoard()),
  ),
);
```

## Parameters

- `onRefresh`: Returns a future that completes when the list has finished updating.
- `child`: The scrollable content.
- `semanticLabel`: What a screen reader announces while refreshing (the strings' refreshing when null).
- `style`: Visual overrides for both phases of the loading indicator.

API: [ExpressiveRefreshIndicator](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveRefreshIndicator-class.html)

## Shared behaviour

- **Keyboard and focus.** A pull needs a finger or a mouse. Give the page a button that does the same.
- **Screen readers.** The list offers an action named Refresh, and the start and the end of it are read out.
- **Direction and type.** The pull starts at the top in both reading directions.
