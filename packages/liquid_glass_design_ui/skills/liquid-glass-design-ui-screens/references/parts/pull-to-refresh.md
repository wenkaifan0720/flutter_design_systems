# Pull to refresh: `GlassRefreshControl`

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [`GlassButton`](button.md) on a desktop, where nobody pulls a page.

## How it is made

`GlassRefreshControl(…)`

- `required Future<void> Function() onRefresh`: Refreshes; the list stays down until it completes.
- `required Widget child`: The scroll view, vertical and bouncing.
- `double? edgeOffset`: How far under the top of `child` the gap above the list opens: the safe area's top when null.
- `Brightness? brightness`: Light or dark, for the spinner; the platform's when null.
- `String? semanticLabel`: The screen reader's action; the words of `RawWidgetsLocalizations` when null.

## Its pieces

`GlassBouncingScrollPhysics(…)`: The give of a list pulled past its edge, as Apple's lists measure on an iPhone and an iPad, upright and on its side.

- `ScrollDecelerationRate decelerationRate = ScrollDecelerationRate.normal`: How quickly a thrown list slows down.
- `ScrollPhysics? parent`: If non-null, determines the default behavior for each method.
- `bool largeTitle = false`: Whether the list lies under a large title, and gives more.

Used with it: [`GlassButton`](button.md), [`GlassListRow`](list-row.md).

## Update the board

Pull down from the top of the board, or press Refresh. After each update the number of the issue is one higher.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
      children: [
        SizedBox(
          height: 120,
          child: GlassRefreshControl(
            onRefresh: refresh,
            edgeOffset: 0,
            child: ListView(
              physics: const GlassBouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              children: [GlassListRow(title: Text('Issue $issue'))],
            ),
          ),
        ),
        const SizedBox(height: 12),
        GlassButton(
          onPressed: loading ? null : refresh,
          child: Text(loading ? 'Updating' : 'Refresh'),
        ),
      ],
    ),
  );
}
```
