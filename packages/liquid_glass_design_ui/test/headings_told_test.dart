import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

/// A screen reader outlines a heading where its words are, not the whole page or section under it.
void main() {
  Rect told(WidgetTester t, String heading) {
    final node = find.semantics.byPredicate((it) {
      final data = it.getSemanticsData();
      return data.label == heading &&
          data.flagsCollection.isHeader &&
          !it.isMergedIntoParent;
    });
    expect(node, findsOne, reason: heading);
    var rect = node.evaluate().single.rect;
    for (
      SemanticsNode? at = node.evaluate().single;
      at != null;
      at = at.parent
    ) {
      if (at.transform case final to?) {
        rect = MatrixUtils.transformRect(to, rect);
      }
    }
    final ratio = t.view.devicePixelRatio;
    return Rect.fromLTRB(
      rect.left / ratio,
      rect.top / ratio,
      rect.right / ratio,
      rect.bottom / ratio,
    );
  }

  void onTheWords(WidgetTester t, String heading) {
    final drawn = t.getRect(find.text(heading)), heard = told(t, heading);
    expect(heard.top, closeTo(drawn.top, 14), reason: heading);
    expect(heard.bottom, closeTo(drawn.bottom, 14), reason: heading);
  }

  testWidgets("of a board's column and of a confirmation dialog", (t) async {
    final reader = t.ensureSemantics();
    var open = false;
    await t.pumpWidget(
      GlassApp(
        home: StatefulBuilder(
          builder: (context, set) => Column(
            children: [
              GlassConfirmationDialog(
                open: open,
                onOpenChanged: (on) => set(() => open = on),
                title: 'Delete it?',
                message: 'It is gone for good.',
                actions: [GlassAlertAction(label: 'Delete', onPressed: () {})],
                child: GlassButton(
                  onPressed: () => set(() => open = true),
                  child: const Text('Ask'),
                ),
              ),
              Expanded(
                child: GlassBoard<String>(
                  columns: const [
                    RawBoardColumn(id: 1, label: 'To do', items: ['Read']),
                    RawBoardColumn(id: 2, label: 'Done', items: ['Written']),
                  ],
                  labelOf: (item) => item,
                  itemBuilder: (context, item) => Text(item),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    onTheWords(t, 'To do');
    onTheWords(t, 'Done');
    await t.tap(find.text('Ask'));
    await t.pumpAndSettle();
    onTheWords(t, 'Delete it?');
    reader.dispose();
  });

  testWidgets("of a page and of a list's sections", (t) async {
    final reader = t.ensureSemantics();
    t.view
      ..physicalSize = const Size(402, 874)
      ..padding = const FakeViewPadding(top: 62, bottom: 34)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        home: GlassBarRoom(
          bar: const GlassNavigationBar(title: Text('A page')),
          builder: (_, top) => GlassList(
            padding: EdgeInsets.only(top: top),
            children: [
              for (final heading in ['First', 'Second'])
                GlassListSection(
                  header: Text(heading),
                  children: [
                    for (var i = 0; i < 3; i++)
                      GlassListRow(title: Text('$heading $i'), onTap: () {}),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    ['A page', 'First', 'Second'].forEach((it) => onTheWords(t, it));
    reader.dispose();
  });
}
