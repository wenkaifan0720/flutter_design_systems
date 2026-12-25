# Pull to refresh in Ledger

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/ledger.md) on a desktop, where nobody pulls a page.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Update the board

Pull down until the fetch prompt appears, or activate Refresh to update the issue.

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

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: UpdateBoard()),
  ),
);
```

## Parameters

- `onRefresh`: Returns a future that completes when the list has finished updating.
- `child`: The scroll view.

API: [LedgerPullToRefresh](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerPullToRefresh-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Refresh and activate it to request the same update as a pull. The button is unavailable while that update runs.
- **Screen readers.** Look for the refresh action on the list. After either trigger, read the new issue number in the first row.
- **Direction and type.** Try the gesture in RTL. It still starts at the top, and the issue label uses the selected text size.
