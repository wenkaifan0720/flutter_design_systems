# Pull to refresh in Civic

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/civic.md) on a desktop, where nobody pulls a page.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Update the board

```dart
import 'package:civic_ui/civic_ui.dart';

class UpdateBoard extends StatefulWidget {
  const UpdateBoard({super.key});
  @override
  State<UpdateBoard> createState() => _UpdateBoardState();
}

class _UpdateBoardState extends State<UpdateBoard> {
  int issue = 1;
  Future<void> refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (mounted) setState(() => issue++);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      SizedBox(
        height: 150,
        child: CivicPullToRefresh(
          onRefresh: refresh,
          child: ListView(
            children: [
              CivicListRow(title: Text('Issue $issue')),
              const CivicListRow(title: Text('Board notes')),
            ],
          ),
        ),
      ),
      Align(
        child: CivicButton.secondary(
          expand: false,
          onPressed: refresh,
          child: const Text('Refresh'),
        ),
      ),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: UpdateBoard()),
  ),
);
```

## Parameters

- `onRefresh`: Fetches anew; the indicator stays until it completes.
- `child`: The list a pull from its top refreshes.
- `refreshLabel`: Says the refresh, as the text once letting go refreshes and as a screen reader’s action.
- `refreshingMessage`: Said while it refreshes.
- `doneMessage`: Said when it is done.

API: [CivicPullToRefresh](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicPullToRefresh-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Refresh and activate it to request the same update as a pull. The button is unavailable while that update runs.
- **Screen readers.** Look for the refresh action on the list. After either trigger, read the new issue number in the first row.
- **Direction and type.** Try the gesture in RTL. It still starts at the top, and the issue label uses the selected text size.
