# Pull to refresh: `SpectrumRefreshIndicator`

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [`SpectrumButton`](button.md) on a desktop, where nobody pulls a page.

## How it is made

`SpectrumRefreshIndicator(…)`

- `required Future<void> Function() onRefresh`: Loads the list again.
- `required Widget child`: The list.
- `String? refreshLabel`: The name of the action for a screen reader; in the app's language when null.

Used with it: [`SpectrumButton`](button.md), [`SpectrumListTile`](list-row.md).

## Update the board

Pull down from the top of the board, or press Refresh. After each update the number of the issue is one higher.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
          child: SpectrumRefreshIndicator(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [SpectrumListTile(title: Text('Issue $issue'))],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Lines up with the text of the rows.
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 10),
          child: SpectrumButton(
            onPressed: loading ? null : refresh,
            child: Text(loading ? 'Updating' : 'Refresh'),
          ),
        ),
      ],
    ),
  );
}
```
