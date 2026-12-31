# Pull to refresh: `LedgerPullToRefresh`

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [`LedgerButton`](button.md) on a desktop, where nobody pulls a page.

## How it is made

`LedgerPullToRefresh(…)`

- `required Future<void> Function() onRefresh`: Loads the list; the indicator is shown until it is done.
- `required Widget child`: The scroll view.

Used with it: [`LedgerButton`](button.md), [`LedgerRow`](list-row.md).

## Update the board

Pull down from the top of the board, or press Refresh. After each update the number of the issue is one higher.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
          child: LedgerPullToRefresh(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [LedgerRow(title: Text('Issue $issue'))],
            ),
          ),
        ),
        const SizedBox(height: 12),
        LedgerButton(
          Text(loading ? 'Updating' : 'Refresh'),
          onPressed: loading ? null : refresh,
        ),
      ],
    ),
  );
}
```
