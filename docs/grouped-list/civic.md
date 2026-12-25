# Grouped list in Civic

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/civic.md) for one long list without groups.
- [Card](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/civic.md) for content that isn’t a list.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/civic.md) for a name above anything else.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Choose a delivery channel

```dart
import 'package:civic_ui/civic_ui.dart';

class ChooseChannel extends StatefulWidget {
  const ChooseChannel({super.key});
  @override
  State<ChooseChannel> createState() => _ChooseChannelState();
}

class _ChooseChannelState extends State<ChooseChannel> {
  String channel = 'Email';
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CivicSummaryCard(
            title: Text('Delivery'),
            child: CivicSummaryList(
              rows: [
                for (final name in ['Email', 'Post'])
                  CivicSummaryRow(
                    label: name,
                    value: Text(channel == name ? 'Selected' : 'Available'),
                    actionLabel: 'Choose',
                    actionSemanticLabel: 'Choose $name',
                    onActionPressed: () => setState(() => channel = name),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text('Deliver by $channel'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: ChooseChannel()),
  ),
);
```

## Parameters

- `title`: The title.
- `child`: Supplies the content inside the component.
- `actions`: Links at the title's end.
- `style`: Overrides for this card's look.

API: [CivicSummaryCard](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicSummaryCard-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab through the two actions and activate a channel. The current choice appears below the rows.
- **Screen readers.** Read the two choices in order, then continue to the line that names the chosen channel.
- **Direction and type.** The choices keep their vertical order in RTL. At larger text sizes check that both actions remain readable.
