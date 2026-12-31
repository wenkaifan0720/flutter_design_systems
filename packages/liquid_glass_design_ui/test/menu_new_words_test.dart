import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A button that opens a menu and says what is chosen there, as a filter's: its new words have their room from the first picture in which
// they show, while the menu still goes back into it.
void main() {
  const short = 'All', long = 'On the upper shelf';

  Future<void> choose(
    WidgetTester t, {
    required String from,
    required String to,
    bool bar = false,
    TextDirection way = TextDirection.ltr,
    Duration? later,
  }) async {
    var chosen = from;
    late StateSetter set;
    // The words as they stand on the glass, wherever that is.
    Widget button() => GlassMenu(
      semanticLabel: 'Filter',
      items: [
        for (final it in [from, to])
          GlassMenuItem(
            label: 'Row $it',
            onPressed: () {
              if (later == null) return set(() => chosen = it);
              Future<void>.delayed(later, () => set(() => chosen = it));
            },
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [const SizedBox.square(dimension: 20), Text(chosen)],
        ),
      ),
    );
    await t.pumpWidget(
      GlassApp(
        home: Directionality(
          textDirection: way,
          child: StatefulBuilder(
            builder: (context, setState) {
              set = setState;
              return bar
                  ? Align(
                      alignment: Alignment.topCenter,
                      child: GlassNavigationBar(
                        title: const Text('Tools'),
                        trailing: [button()],
                      ),
                    )
                  : Center(child: button());
            },
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byType(GlassMenu));
    await t.pumpAndSettle();
    await t.tap(find.text('Row $to'));
    final widths = <String, Set<double>>{};
    var both = 0;
    for (var i = 0; i < 90; i++) {
      await t.pump(const Duration(milliseconds: 16));
      expect(t.takeException(), isNull, reason: 'picture $i');
      for (final word in {from, to}) {
        final now = find.text(word, skipOffstage: false).evaluate();
        if (word == to && now.length > 1) both++;
        for (final e in now) {
          final box = e.renderObject! as RenderParagraph;
          (widths[word] ??= {}).add(box.size.width.roundToDouble());
          // On one line, with all of its letters.
          expect(
            box.size.width,
            greaterThanOrEqualTo(
              box.getMaxIntrinsicWidth(double.infinity) - .01,
            ),
            reason: '"$word", picture $i',
          );
        }
      }
    }
    await t.pumpAndSettle();
    expect(find.text(to), findsOne);
    expect(both, isPositive, reason: 'the new words come home with the glass');
    expect(widths[to], hasLength(1), reason: 'they never change their width');
  }

  for (final bar in [false, true]) {
    final where = bar ? 'in a bar' : 'on a page';
    for (final way in TextDirection.values) {
      testWidgets(
        '$where, ${way.name}: longer words',
        (t) => choose(t, from: short, to: long, bar: bar, way: way),
      );
    }
    testWidgets(
      '$where: shorter words',
      (t) => choose(t, from: long, to: short, bar: bar),
    );
    testWidgets(
      '$where: words that come a little after the choice',
      (t) => choose(
        t,
        from: short,
        to: long,
        bar: bar,
        later: const Duration(milliseconds: 120),
      ),
    );
  }
}
