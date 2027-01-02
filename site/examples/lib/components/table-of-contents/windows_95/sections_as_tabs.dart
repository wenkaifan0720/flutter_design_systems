import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:ui_core/ui_core.dart';

class SectionsAsTabs extends StatelessWidget {
  const SectionsAsTabs({super.key});

  static const sections = [
    (
      title: 'Room',
      text:
          'Twenty people sit round one table, or forty in rows. The windows '
          'look to the harbour and open. Blinds and a screen come down at the '
          'press of one button, and the floor is level from the street to the '
          'last seat.',
    ),
    (
      title: 'Prices',
      text:
          'A morning is €120, a whole day €200. Evenings and weekends are '
          '€160. Clubs of the quarter pay half. The price has the cleaning in '
          'it, and no deposit is asked.',
    ),
    (
      title: 'Food',
      text:
          'The bakery next door brings bread, soup and coffee for €14 a '
          'person. You can also bring your own, or cook: the kitchen has four '
          'plates, an oven and dishes for forty.',
    ),
    (
      title: 'Getting here',
      text:
          'Tram 4 stops at the door. Two parking places are free for people '
          'who need them; the next garage is at the station, five minutes on '
          'foot.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final t = Win95Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: RawContents(
        topBuilder: (context, contents) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Win95SegmentedControl<int>(
            segments: [
              for (final (index, entry) in contents.entries.indexed)
                Win95Segment(value: index, label: entry.label),
            ],
            value: contents.currentIndex,
            onChanged: (index) => contents.show(contents.entries[index]),
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 24,
            children: [
              for (final (:title, :text) in sections)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    RawContentsHeading(
                      label: title,
                      child: Text(title, style: t.heading),
                    ),
                    Text(text, style: t.body),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
