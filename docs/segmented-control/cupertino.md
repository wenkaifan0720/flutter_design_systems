# Segmented control in Cupertino (Flutter)

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/cupertino.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/cupertino.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/cupertino.md) for options that can be on together.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Choose a reporting period

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

class ChoosePeriod extends StatefulWidget {
  const ChoosePeriod({super.key});
  @override
  State<ChoosePeriod> createState() => _ChoosePeriodState();
}

class _ChoosePeriodState extends State<ChoosePeriod> {
  String period = 'Week';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      CupertinoSlidingSegmentedControl<String>(
        groupValue: period,
        onValueChanged: (next) {
          if (next != null) setState(() => period = next);
        },
        children: const {
          'Week': Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Week'),
          ),
          'Month': Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Month'),
          ),
        },
      ),
      const SizedBox(height: 12),
      Text('Report period: $period'),
    ],
  );
}

void main() => runApp(
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: ChoosePeriod())),
  ),
);
```

## Parameters

- `children`: The segments, as a map from each value to its label.
- `groupValue`: The chosen value.
- `onValueChanged`: Called with the value of the chosen segment.
- `thumbColor`: The colour of the sliding thumb.
- `proportionalWidth`: Whether each segment takes the width of its label.

API: [CupertinoSlidingSegmentedControl](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoSlidingSegmentedControl-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the control. In most design systems it is one stop, and the arrow keys choose another option.
- **Screen readers.** Each option is read with its label and whether it is chosen.
- **Direction and type.** The options run from the reading start. They share one width, so keep their words short.
