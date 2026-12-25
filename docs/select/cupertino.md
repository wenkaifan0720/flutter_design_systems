# Select in Cupertino (Flutter)

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/cupertino.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/cupertino.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/cupertino.md) for several answers.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Choose a paper size

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

class ChoosePaper extends StatefulWidget {
  const ChoosePaper({super.key});
  @override
  State<ChoosePaper> createState() => _ChoosePaperState();
}

class _ChoosePaperState extends State<ChoosePaper> {
  static const papers = ['A4', 'A5', 'Letter'];
  String paper = 'A4';

  void showPicker(Widget picker) => showCupertinoModalPopup<void>(
    context: context,
    builder: (context) => Container(
      height: 216,
      padding: const EdgeInsets.only(top: 6),
      color: CupertinoColors.systemBackground.resolveFrom(context),
      child: SafeArea(top: false, child: picker),
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Paper size'),
          CupertinoButton(
            onPressed: () => showPicker(
              CupertinoPicker(
                itemExtent: 32,
                scrollController: FixedExtentScrollController(
                  initialItem: papers.indexOf(paper),
                ),
                onSelectedItemChanged: (index) =>
                    setState(() => paper = papers[index]),
                children: [
                  for (final size in papers) Center(child: Text(size)),
                ],
              ),
            ),
            child: Text(paper),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Print on $paper'),
    ],
  );
}

void main() => runApp(
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: ChoosePaper())),
  ),
);
```

## Parameters

- `children`: The options, one widget per row of the wheel.
- `itemExtent`: The height of each row.
- `onSelectedItemChanged`: Called with the index of the row that settles in the middle.
- `scrollController`: A FixedExtentScrollController that sets the first row shown.
- `useMagnifier`: Whether the middle row is drawn larger.
- `selectionOverlay`: The band drawn over the middle row.

API: [CupertinoPicker](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the select and open its list. Use the arrows and Enter to choose, or Escape to leave the previous value in place.
- **Screen readers.** Listen for the field name and current value. In the list, each paper size has a distinct name.
- **Direction and type.** The menu takes the page’s direction and text scale. Try opening it on a narrow page at 200%.
