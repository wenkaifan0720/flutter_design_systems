# Pull to refresh: `FrostedRefreshIndicator`

Pull to refresh asks for a new version of an existing list. Keep the last result visible while the update runs so the reader can tell what changed.

## How it is made

`FrostedRefreshIndicator(…)`

- `required Future<void> Function() onRefresh`: Returns a future that finishes when the new content is ready.
- `required Widget child`: Supplies the contents of the component.

Used with it: [`FrostedButton`](button.md), [`FrostedListTile`](list-row.md).

## Update the board

Pull down from the top of the board, or press Refresh. A completed update advances the issue number.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          child: FrostedRefreshIndicator(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [FrostedListTile(title: Text('Issue $issue'))],
            ),
          ),
        ),
        const SizedBox(height: 12),
        FrostedButton(
          onPressed: loading ? null : refresh,
          child: Text(loading ? 'Updating' : 'Refresh'),
        ),
      ],
    ),
  );
}
```
