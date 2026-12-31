# Pull to refresh in Civic

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/civic.md) on a desktop, where nobody pulls a page.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Update the board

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

void main() => runApp(
  const CivicApp(
    home: Center(child: UpdateBoard()),
  ),
);
```

## Parameters

- `onRefresh`: Loads the content.
- `child`: The scroll view.
- `refreshLabel`: The text when the finger can let go, also the name of the action for a screen reader; "Refresh" in the app's language when null.
- `refreshingMessage`: The text while it loads; "Refreshing" in the app's language when null.
- `doneMessage`: The text when it is done; "Refreshed" in the app's language when null.

API: [CivicPullToRefresh](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicPullToRefresh-class.html)

## Shared behaviour

- **Keyboard and focus.** A pull needs a finger or a mouse. Give the page a button that does the same.
- **Screen readers.** The list offers an action named Refresh, and the start and the end of it are read out.
- **Direction and type.** The pull starts at the top in both reading directions.
