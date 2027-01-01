// A name takes the selected item's colour when the dark background is under the middle of its item, not before: white
// on the light plate it can't be read.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/relief.dart' show ReliefText;
import 'package:polariscope_ui/src/material/selection.dart'
    show PrintPlace, SelectionPrint;

import 'support.dart';

const _names = ['Today', 'Tasks', 'Chats', 'Time'];
const _places = [
  PolariscopeDestination(
    icon: PolariscopeIcon(PolariscopeIcons.home),
    label: 'Today',
  ),
  PolariscopeDestination(
    icon: PolariscopeIcon(PolariscopeIcons.list),
    label: 'Tasks',
  ),
  PolariscopeDestination(
    icon: PolariscopeIcon(PolariscopeIcons.search),
    label: 'Chats',
  ),
  PolariscopeDestination(
    icon: PolariscopeIcon(PolariscopeIcons.timer),
    label: 'Time',
  ),
];

void main() {
  for (final (part, build)
      in <(String, Widget Function(int at, ValueChanged<int> go))>[
        (
          'navigation bar',
          (at, go) => PolariscopeNavigationBar(
            destinations: _places,
            selectedIndex: at,
            onDestinationSelected: go,
          ),
        ),
        (
          'navigation rail',
          (at, go) => PolariscopeNavigationRail(
            destinations: _places,
            selectedIndex: at,
            onDestinationSelected: go,
          ),
        ),
        (
          'segmented button',
          (at, go) => PolariscopeSegmentedButton<int>(
            options: [
              for (final (i, name) in _names.indexed)
                PolariscopeToggleOption(value: i, label: name),
            ],
            value: at,
            onChanged: go,
          ),
        ),
      ]) {
    testWidgets('a $part: a name on the dark background is light', (
      tester,
    ) async {
      var at = 0;
      await tester.pumpWidget(
        host(
          day: true,
          StatefulBuilder(
            builder: (context, setState) =>
                build(at, (i) => setState(() => at = i)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Set<String> light() => {
        for (final name in tester.widgetList<ReliefText>(
          find.byType(ReliefText),
        ))
          if (name.style!.color!.computeLuminance() > .5) name.data,
      };
      Set<String> covered() {
        final print = tester.getRect(find.byType(SelectionPrint));
        return {
          for (final name in _names)
            if (print.contains(
              tester.getCenter(
                find
                    .ancestor(
                      of: find.widgetWithText(ReliefText, name),
                      matching: find.byType(PrintPlace),
                    )
                    .first,
              ),
            ))
              name,
        };
      }

      expect(light(), {'Today'});
      await tester.tap(find.widgetWithText(ReliefText, 'Time'));
      final seen = <String>{};
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(light(), covered(), reason: 'picture $i');
        seen.addAll(light());
      }
      expect(light(), {'Time'});
      expect(seen, containsAll(['Today', 'Time']));
    });
  }
}
