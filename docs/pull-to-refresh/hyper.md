# Pull to refresh in HyperOS

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/hyper.md) on a desktop, where nobody pulls a page.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Update the board

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          child: HyperRefreshIndicator(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                HyperListGroup(
                  children: [HyperListTile(title: Text('Issue $issue'))],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        HyperButton(
          onPressed: loading ? null : refresh,
          child: Text(loading ? 'Updating' : 'Refresh'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: UpdateBoard()),
  ),
);
```

## Parameters

- `onRefresh`: Called when the list is pulled down far enough and let go. The ring turns until the returned `Future` completes.
- `child`: The list to pull down.
- `refreshLabel`: The name of the refresh action, for a screen reader.
- `style`: `iconColor` is the colour of the ring and `iconSize` its size.

API: [HyperRefreshIndicator](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperRefreshIndicator-class.html)

## Shared behaviour

- **Keyboard and focus.** A pull needs a finger or a mouse. Give the page a button that does the same.
- **Screen readers.** The list offers an action named Refresh, and the start and the end of it are read out.
- **Direction and type.** The pull starts at the top in both reading directions.
