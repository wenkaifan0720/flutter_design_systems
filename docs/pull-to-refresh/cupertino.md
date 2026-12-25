# Pull to refresh in Cupertino (Flutter)

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/cupertino.md) on a desktop, where nobody pulls a page.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Update the board

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

class UpdateBoard extends StatefulWidget {
  const UpdateBoard({super.key});
  @override
  State<UpdateBoard> createState() => _UpdateBoardState();
}

class _UpdateBoardState extends State<UpdateBoard> {
  int issue = 1;

  Future<void> refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (mounted) setState(() => issue++);
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 110,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              CupertinoSliverRefreshControl(onRefresh: refresh),
              SliverToBoxAdapter(
                child: CupertinoListTile(title: Text('Issue $issue')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        CupertinoButton(onPressed: refresh, child: const Text('Refresh')),
      ],
    ),
  );
}

void main() => runApp(
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: UpdateBoard())),
  ),
);
```

## Parameters

- `onRefresh`: Called when the user pulls far enough; the spinner stays until its Future completes.
- `refreshTriggerPullDistance`: How far the user pulls before a refresh starts.
- `refreshIndicatorExtent`: The space the spinner keeps while it runs.
- `builder`: Draws the control at each stage of the pull.

API: [CupertinoSliverRefreshControl](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoSliverRefreshControl-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Refresh and activate it to request the same update as a pull. The button is unavailable while that update runs.
- **Screen readers.** Look for the refresh action on the list. After either trigger, read the new issue number in the first row.
- **Direction and type.** Try the gesture in RTL. It still starts at the top, and the issue label uses the selected text size.
