# Section header: `GlassListSection`

A section header names the part of the page below it.

**Use it** where a page has several parts, such as the days of an agenda.

**Use instead:**

- [`GlassNavigationBar`](app-bar.md) for the title of the whole page.

## How it is made

With the constructors and parameters on the page [Grouped list](grouped-list.md): it is the same component.

## Browse the agenda

Read today’s agenda, then switch to the other day. The heading and the appointment beneath it change together.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class BrowseDays extends StatefulWidget {
  const BrowseDays({super.key});

  @override
  State<BrowseDays> createState() => _BrowseDaysState();
}

class _BrowseDaysState extends State<BrowseDays> {
  bool tomorrow = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 220,
      child: GlassList(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassListSection(
                header: Text(tomorrow ? 'Tomorrow' : 'Today'),
                children: [
                  GlassListRow(
                    title: Text(tomorrow ? '10 am · Walk' : '2 pm · Workshop'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: GlassListSection.marginOf(context),
                child: GlassButton(
                  onPressed: () => setState(() => tomorrow = !tomorrow),
                  child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```

## Keep the header in sight

Scroll the list: the month stays under the bar until the next one pushes it out.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class KeepMonth extends StatelessWidget {
  const KeepMonth({super.key});

  static const birds = {
    'March': ['Blackcap', 'Chiffchaff', 'Crane', 'White stork'],
    'April': ['Cuckoo', 'House martin', 'Nightingale', 'Redstart', 'Swallow'],
    'May': ['Golden oriole', 'Honey buzzard', 'Spotted flycatcher', 'Swift'],
    'June': ['Bee-eater', 'Marsh warbler', 'Quail'],
  };

  // As on a phone. With a Mac's sizes the headers go along with their rows.
  @override
  Widget build(BuildContext context) => GlassDeviceScope(
    device: GlassDevice.mobile,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: SizedBox(
        height: 380,
        child: GlassBarRoom(
          bar: const GlassNavigationBar(title: Text('First seen')),
          builder: (context, top) => GlassList(
            style: GlassListStyle.plain,
            padding: EdgeInsets.only(top: top, bottom: 20),
            children: [
              for (final MapEntry(key: month, value: names) in birds.entries)
                GlassListSection(
                  header: Text(month),
                  children: [
                    for (final name in names) GlassListRow(title: Text(name)),
                  ],
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
```
