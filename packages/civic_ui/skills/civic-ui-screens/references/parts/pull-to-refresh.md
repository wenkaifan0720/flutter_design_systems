# Pull to refresh: `CivicPullToRefresh`

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [`CivicButton`](button.md) on a desktop, where nobody pulls a page.

## How it is made

`CivicPullToRefresh(…)`

- `required Future<void> Function() onRefresh`: Loads the content.
- `required Widget child`: The scroll view.
- `String? refreshLabel`: The text when the finger can let go, also the name of the action for a screen reader; "Refresh" in the app's language when null.
- `String? refreshingMessage`: The text while it loads; "Refreshing" in the app's language when null.
- `String? doneMessage`: The text when it is done; "Refreshed" in the app's language when null.

Used with it: [`CivicButton`](button.md), [`CivicListRow`](list-row.md).

## Update the board

Pull down from the top of the board, or press Refresh. After each update the number of the issue is one higher.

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
```
