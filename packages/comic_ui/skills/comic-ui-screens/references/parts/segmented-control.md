# Segmented control: `ComicSegmentedButton`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`ComicTabBar`](tabs.md) for sections with content of their own.
- [`ComicRadioGroup`](radio-group.md) for an answer in a form.
- [`ComicToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`ComicSegmentedButton<T>(…)`

- `String? semanticLabel`: The name for a screen reader.
- `required List<ComicButtonSegment<T>> segments`: The buttons, in order.
- `T? value`: The chosen value.
- `ValueChanged<T>? onChanged`: Called with the value the user chose; null disables it.
- `double rowSegmentWidth = 104`: The width of a button in a row, where there is no width to fill.
- `EdgeInsetsGeometry? expandedInsets`: The space at the sides when it fills its row, often `EdgeInsets.zero`; when null, it is as wide as its labels.

## Its pieces

`ComicButtonSegment<T>(value, label, …)`: An option of a `ComicSegmentedButton`.

- `T value`: Its value.
- `String label`: The label.
- `Widget? labelWidget`: The label as a widget, shown in place of `label`.
- `Widget? icon`: An icon before the label.
- `String? name`: The name for a screen reader; `label` when null.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:comic_ui/comic_ui.dart';

class ChoosePeriod extends StatefulWidget {
  const ChoosePeriod({super.key});
  @override
  State<ChoosePeriod> createState() => _ChoosePeriodState();
}

class _ChoosePeriodState extends State<ChoosePeriod> {
  String period = 'Week';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ComicSegmentedButton<String>(
          segments: const [
            ComicButtonSegment('Week', 'Week'),
            ComicButtonSegment('Month', 'Month'),
          ],
          semanticLabel: 'Reporting period',
          value: period,
          onChanged: (next) => setState(() => period = next),
        ),
        const SizedBox(height: 12),
        Text('Report period: $period'),
      ],
    ),
  );
}
```
