# Pull to refresh: `Fluent2RefreshIndicator`

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [`Fluent2Button`](button.md) on a desktop, where nobody pulls a page.

## How it is made

`Fluent2RefreshIndicator(…)`

- `required Future<void> Function() onRefresh`: Called when the user has pulled far enough.
- `required Widget child`: The list.

Used with it: [`Fluent2Button`](button.md), [`Fluent2ListItem`](list-row.md).

## Update the board

Pull down from the top of the board, or press Refresh. After each update the number of the issue is one higher.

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
```
