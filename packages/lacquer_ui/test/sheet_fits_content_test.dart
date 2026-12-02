// A dialog's or a sheet's content takes the room the title and the actions
// leave (so a long one scrolls inside the panel); a part that is a column of
// rows keeps to its rows there instead of filling the window.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

Widget _choices() => LacquerRadioGroup<String>(
  semanticLabel: 'shelf',
  options: const ['Reading', 'Finished', 'Wishlist'],
  groupValue: 'Reading',
  labelOf: (s) => s,
  onChanged: (_) {},
);

void main() {
  for (final size in const [Size(1440, 900), Size(390, 844)]) {
    testWidgets('a bottom sheet of three choices keeps to them at '
        '${size.width.toInt()}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        LacquerApp(
          debugShowCheckedModeBanner: false,
          home: Builder(
            builder: (context) => Center(
              child: LacquerButton(
                onPressed: () => showLacquerBottomSheet<String>(
                  context: context,
                  title: const Text('Move to shelf'),
                  builder: (context) => _choices(),
                ),
                child: const Text('move'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(LacquerButton));
      await tester.pumpAndSettle();
      final group = find.byType(LacquerRadioGroup<String>);
      // A dialog from 1024 wide, a sheet under it.
      final panel = find.ancestor(
        of: group,
        matching: size.width >= 1024
            ? find.byType(LacquerDialog)
            : find.byType(LacquerSheet),
      );
      expect(tester.getSize(group).height, lessThan(3 * 64));
      expect(tester.getSize(panel).height, lessThan(size.height * 0.5));
    });
  }

  // The dialog's condition: a loose height as tall as the window.
  final parts = <String, Widget Function()>{
    'radio group': _choices,
    'description list': () => const LacquerDescriptionList(
      entries: [
        LacquerDescription(Text('Author'), Text('Virginia Woolf')),
        LacquerDescription(Text('Published'), Text('1928')),
      ],
    ),
    'timeline': () => const LacquerTimeline(
      entries: [
        LacquerTimelineEntry(title: Text('Started'), time: Text('Nov 2')),
        LacquerTimelineEntry(title: Text('Finished'), done: false),
      ],
    ),
    'step progress': () => const LacquerStepProgress(
      steps: [Text('Book'), Text('Shelf'), Text('Reminder')],
      currentStep: 1,
    ),
    'list group': () => const LacquerListGroup(
      children: [
        LacquerListTile(
          title: Text('Mrs Dalloway'),
          subtitle: Text('Virginia Woolf'),
        ),
        LacquerListTile(title: Text('Orlando')),
      ],
    ),
    'disclosure group': () => const LacquerDisclosureGroup(
      children: [
        LacquerDisclosure(
          title: Text('About this edition'),
          initiallyExpanded: true,
          child: Text('First published in 1928.'),
        ),
        LacquerDisclosure(title: Text('Translations'), child: Text('Eleven.')),
      ],
    ),
    'field': () => const LacquerField(
      labelText: 'Note',
      helperText: 'Kept with the book',
      child: LacquerTextField(hintText: 'A line'),
    ),
    'text field': () =>
        const LacquerTextField(labelText: 'Title', hintText: 'As on the cover'),
    'checkbox row': () => LacquerCheckboxListTile(
      title: const Text('Remind me'),
      value: true,
      onChanged: (_) {},
    ),
  };
  for (final MapEntry(key: name, value: build) in parts.entries) {
    testWidgets('a $name keeps to its rows in a dialog\'s room', (
      tester,
    ) async {
      await tester.pumpWidget(
        LacquerApp(
          debugShowCheckedModeBanner: false,
          home: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 400,
              height: 800,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(
                    child: KeyedSubtree(key: const Key('part'), child: build()),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(const Key('part'))).height,
        lessThan(400),
      );
    });
  }
}
