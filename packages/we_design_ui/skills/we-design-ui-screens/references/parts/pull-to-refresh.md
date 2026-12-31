# Pull to refresh: `WeRefreshIndicator`

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [`WeButton`](button.md) on a desktop, where nobody pulls a page.

## How it is made

`WeRefreshIndicator(…)`

- `required Future<void> Function() onRefresh`: Loads the list again.
- `required Widget child`: The list.
- `String? refreshLabel`: The name of the action for a screen reader; in the app's language when null.

Used with it: [`WeButton`](button.md), [`WeListTile`](list-row.md).

## Update the board

Pull down from the top of the board, or press Refresh. After each update the number of the issue is one higher.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
          child: WeRefreshIndicator(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [WeListTile(title: Text('Issue $issue'))],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // In line with the rows' words.
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 10),
          child: WeButton(
            onPressed: loading ? null : refresh,
            child: Text(loading ? 'Updating' : 'Refresh'),
          ),
        ),
      ],
    ),
  );
}
```
