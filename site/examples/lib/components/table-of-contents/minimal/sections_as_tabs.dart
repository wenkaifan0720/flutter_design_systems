import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart';

class SectionsAsTabs extends StatelessWidget {
  const SectionsAsTabs({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 560),
    child: RawContents(
      topBuilder: (context, contents) => MinimalTabBar(
        tabs: [for (final entry in contents.entries) Text(entry.label)],
        selectedIndex: contents.currentIndex,
        onChanged: (index) => contents.show(contents.entries[index]),
      ),
      child: const SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 24,
          children: [
            MinimalSection(
              title: 'Room',
              child: Text(
                'Twenty people sit round one table, or forty in rows. The '
                'windows look to the harbour and open. Blinds and a screen '
                'come down at the press of one button, and the floor is level '
                'from the street to the last seat.',
              ),
            ),
            MinimalSection(
              title: 'Prices',
              child: Text(
                'A morning is €120, a whole day €200. Evenings and weekends '
                'are €160. Clubs of the quarter pay half. The price has the '
                'cleaning in it, and no deposit is asked.',
              ),
            ),
            MinimalSection(
              title: 'Food',
              child: Text(
                'The bakery next door brings bread, soup and coffee for €14 a '
                'person. You can also bring your own, or cook: the kitchen has '
                'four plates, an oven and dishes for forty.',
              ),
            ),
            MinimalSection(
              title: 'Getting here',
              child: Text(
                'Tram 4 stops at the door. Two parking places are free for '
                'people who need them; the next garage is at the station, five '
                'minutes on foot.',
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
