# Pull to refresh in Backlit

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/backlit.md) on a desktop, where nobody pulls a page.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Update the board

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
          height: 120,
          child: BacklitRefreshIndicator(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [BacklitListTile(title: Text('Issue $issue'))],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // In line with the rows' words.
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 10),
          child: BacklitButton(
            onPressed: loading ? null : refresh,
            child: Text(loading ? 'Updating' : 'Refresh'),
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: UpdateBoard()),
  ),
);
```

## Parameters

- `onRefresh`: Called when a pull past the mark is let go; a light runs round the mark until it completes.
- `child`: The scrollable to pull.
- `refreshLabel`: What a screen reader calls the refresh action.

API: [BacklitRefreshIndicator](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitRefreshIndicator-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Refresh and activate it to request the same update as a pull. The button is unavailable while that update runs.
- **Screen readers.** Look for the refresh action on the list. After either trigger, read the new issue number in the first row.
- **Direction and type.** Try the gesture in RTL. It still starts at the top, and the issue label uses the selected text size.
