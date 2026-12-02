// The everyday parts hold up on a 390 px phone: each takes the width its row hands it, and a row written by hand beside
// them keeps its words.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
// ignore: unnecessary_import
import 'package:neumorphism_ui/src/neumorphism/helpers/part_layout.dart';

import 'support.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadNeumorphicFonts();
  });

  group('NeumorphicListTile', () {
    check(
      'long',
      () => NeumorphicListTile(
        title: const Text(long),
        subtitle: const Text(longLine),
        leading: const NeumorphicMonogram('AC'),
        trailing: const NeumorphicStatus(label: Text(long)),
        action: NeumorphicButton(onPressed: () {}, child: const Text(long)),
      ),
    );
    check('plain', () => const NeumorphicListTile(title: Text('A row')));
    check(
      'in a list',
      () => NeumorphicList(
        children: [
          for (var i = 0; i < 5; i++)
            NeumorphicListTile(
              isFirst: i == 0,
              title: Text('Row $i'),
              action: NeumorphicButton(
                onPressed: () {},
                child: const Text('Open'),
              ),
            ),
        ],
      ),
    );
    check(
      'picture and action',
      () => NeumorphicListTile(
        title: const Text(longLine),
        leading: const NeumorphicMedia(
          slotId: 'x',
          aspect: 1,
          width: 56,
          semanticLabel: 'x',
        ),
        action: NeumorphicButton(onPressed: () {}, child: const Text('Open')),
      ),
    );
  });

  group('NeumorphicSwitch, NeumorphicSwitchRow', () {
    check('on', () => NeumorphicSwitch(value: true, onChanged: (_) {}));
    check('off, no handler', () => const NeumorphicSwitch(value: false));
    check(
      'row, long',
      () => NeumorphicSwitchRow(
        label: const Text(long),
        subtitle: const Text(longLine),
        value: true,
        onChanged: (_) {},
      ),
    );
  });

  group('NeumorphicPictureCard', () {
    check(
      'plain',
      () => const NeumorphicPictureCard(slotId: 'x', title: Text('A piece')),
    );
    check(
      'long',
      () => NeumorphicPictureCard(
        slotId: 'x',
        title: const Text(long),
        subtitle: const Text(longLine),
        figure: const Text('1,000,000'),
        trailing: const NeumorphicTag(label: Text(long)),
        onPressed: () {},
      ),
    );
    check(
      'in a grid',
      () => NeumorphicGridOf(
        columns: 2,
        gap: 12,
        runGap: 12,
        children: [
          for (var i = 0; i < 3; i++)
            NeumorphicPictureCard(
              slotId: 'p$i',
              title: Text('Piece $i'),
              figure: Text('$i'),
              trailing: const NeumorphicTag(label: Text('New')),
            ),
        ],
      ),
    );
  });

  group('NeumorphicBeside', () {
    check(
      'an object and long words',
      () => NeumorphicBeside(
        object: const NeumorphicMonogram('X'),
        child: const NeumorphicKvRow(
          label: Text(long),
          value: Text(longLine),
          isFirst: true,
        ),
      ),
    );
    check(
      'a vault, wide',
      () => NeumorphicBeside(
        object: const NeumorphicMonogram('X'),
        child: const Text(longLine),
      ),
    );
    check(
      'at the end',
      () => NeumorphicBeside(
        objectAtEnd: true,
        object: const NeumorphicMonogram('X'),
        child: const Text('Short'),
      ),
    );
    check(
      'a hand-written row with a vault keeps its words',
      () => const Row(
        children: [
          NeumorphicMonogram('X'),
          SizedBox(width: 18),
          Expanded(child: Text(longLine)),
        ],
      ),
    );
  });

  group('NeumorphicChoices', () {
    check(
      'words',
      () => NeumorphicChoices(
        options: const [
          NeumorphicChoice(label: Text('All')),
          NeumorphicChoice(label: Text('Behaviour')),
          NeumorphicChoice(label: Text('Feeding')),
          NeumorphicChoice(label: Text('Near Mint')),
        ],
        value: 'All',
        onChanged: (_) {},
      ),
    );
    check(
      'with notes',
      () => const NeumorphicChoices(
        options: [
          NeumorphicChoice(
            label: Text('Near Mint'),
            note: Text('Minimal sleeve lines'),
          ),
          NeumorphicChoice(
            label: Text('Light Marks'),
            note: Text('Sharp corners'),
          ),
          NeumorphicChoice(label: Text('Play Wear'), note: Text('Some')),
        ],
        value: 'Play Wear',
      ),
    );
    check(
      'long',
      () => const NeumorphicChoices(
        options: [
          NeumorphicChoice(label: Text(long)),
          NeumorphicChoice(label: Text('B')),
        ],
      ),
    );
    check(
      'none, one',
      () => const NeumorphicColumn(
        children: [
          NeumorphicChoices(options: []),
          NeumorphicChoices(
            options: [NeumorphicChoice(label: Text('Only'))],
            value: 'Only',
          ),
        ],
      ),
    );
  });

  group('words stay whole', () {
    check(
      'stats',
      () => const NeumorphicStats([
        NeumorphicStat(
          label: Text('Average'),
          value: Text('3,023'),
          unit: Text('six periods'),
        ),
        NeumorphicStat(
          label: Text('This period'),
          value: Text('1,204,000'),
          unit: Text('of 3,000,000'),
        ),
        NeumorphicStat(
          label: Text('Left'),
          value: Text('943'),
          unit: Text('to the 30th'),
        ),
      ]),
    );
    check(
      'stepper',
      () => const NeumorphicNumberField(
        value: 1204,
        onChanged: null,
        unit: Text('people'),
        helperText: longLine,
      ),
    );
    check(
      'chips',
      () => Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final w in const ['All', 'Kind A', long])
            NeumorphicChip(label: Text(w), onPressed: () {}),
        ],
      ),
    );
  });

  Future<void> pump(WidgetTester tester, double width, Widget child) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      neumorphicApp(
        Center(
          child: SizedBox(width: width - 40, child: child),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  testWidgets('a chip is as wide as its word', (tester) async {
    await pump(
      tester,
      390,
      const Wrap(children: [NeumorphicChip(label: Text('Kind A'))]),
    );
    expect(tester.getSize(find.byType(NeumorphicChip)).width, lessThan(120));
  });

  testWidgets('a hand-written row keeps its title beside a line button', (
    tester,
  ) async {
    await pump(
      tester,
      390,
      Row(
        children: [
          const Expanded(
            child: Text('A title worth reading', key: ValueKey('title')),
          ),
          NeumorphicButton(
            onPressed: () {},
            child: const Text('A very long action label here'),
          ),
        ],
      ),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('title'))).width,
      greaterThanOrEqualTo(150),
    );
  });

  testWidgets('a line button hugs, and takes the whole width when wide', (
    tester,
  ) async {
    await pump(
      tester,
      390,
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: NeumorphicButton(onPressed: () {}, child: const Text('Open')),
      ),
    );
    expect(tester.getSize(find.byType(NeumorphicButton)).width, lessThan(120));
    await pump(
      tester,
      390,
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: NeumorphicButton(
          wide: true,
          onPressed: () {},
          child: const Text('Open'),
        ),
      ),
    );
    expect(tester.getSize(find.byType(NeumorphicButton)).width, 350);
  });

  testWidgets(
    'a selected box tells you with no shadow: an LED, not only a press',
    (tester) async {
      await pump(
        tester,
        390,
        const NeumorphicFlatScope(
          child: NeumorphicColumn(
            children: [
              NeumorphicChoiceBox(selected: true, child: Text('selected')),
              NeumorphicChoiceBox(child: Text('not')),
            ],
          ),
        ),
      );
      expect(find.byType(NeumorphicLed), findsOneWidget);
    },
  );

  testWidgets('the icons a page passes keep their glyph set', (tester) async {
    await pump(
      tester,
      390,
      const NeumorphicTextField(
        hintText: 'A name',
        trailing: Icon(NeumorphicGlyphs.search, size: 18),
      ),
    );
    expect(find.byIcon(NeumorphicGlyphs.search), findsOneWidget);
  });
}
