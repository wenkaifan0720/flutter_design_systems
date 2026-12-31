# Grouped list: `CivicSummaryCard`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`CivicListRow`](list-row.md) for one long list without groups.
- [`CivicSectionHeader`](section-header.md) for a name above anything else.

## How it is made

With the constructors and parameters on the page [Card](card.md): it is the same component.

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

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
```
