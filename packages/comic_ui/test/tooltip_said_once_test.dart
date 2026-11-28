// A ComicTooltip that says its control's own label again leaves the semantics, so a screen reader hears the label
// once: a top bar's back key with the tooltip "Back" is "Back", not "Back, Back" (as Material's IconButton says its
// tooltip once). A tooltip with words of its own stays the control's tooltip.
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';
import 'package:material_ui/material_ui.dart'
    show IconButton, Icons, MaterialApp, Scaffold;

void _none() {}

Future<SemanticsData> _node(WidgetTester tester, Widget part, Finder at) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, app) => ComicHost(child: app!),
      home: Center(child: part),
    ),
  );
  return tester.getSemantics(at).getSemanticsData();
}

void main() {
  testWidgets('a tooltip that repeats the label is heard once', (tester) async {
    final handle = tester.ensureSemantics();
    final data = await _node(
      tester,
      const ComicTooltip(
        message: 'Back',
        child: ComicIconButton(
          ComicGlyphs.back,
          semanticLabel: 'Back',
          onPressed: _none,
        ),
      ),
      find.byType(ComicIconButton),
    );
    expect(data.label, 'Back');
    expect(data.tooltip, isEmpty);
    expect(data.flagsCollection.isButton, isTrue);
    handle.dispose();
  });

  testWidgets("a tooltip's words of its own stay its tooltip", (tester) async {
    final handle = tester.ensureSemantics();
    final data = await _node(
      tester,
      const ComicTooltip(
        message: 'Copy the link',
        child: ComicIconButton(
          ComicGlyphs.share,
          semanticLabel: 'Share',
          onPressed: _none,
        ),
      ),
      find.byType(ComicIconButton),
    );
    expect(data.label, 'Share');
    expect(data.tooltip, 'Copy the link');
    handle.dispose();
  });

  testWidgets("a top bar's Back with its tooltip is heard once", (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, app) => ComicHost(child: app!),
        home: const ComicScaffold(
          topBar: ComicAppBar(
            title: 'Dune',
            leading: ComicTooltip(
              message: 'Back',
              child: ComicIconButton(
                ComicGlyphs.back,
                semanticLabel: 'Back',
                onPressed: _none,
              ),
            ),
          ),
          body: Text('A book'),
        ),
      ),
    );
    final data = tester
        .getSemantics(find.byType(ComicIconButton))
        .getSemanticsData();
    expect(data.label, 'Back');
    expect(data.tooltip, isEmpty);
    handle.dispose();
  });

  testWidgets("Material's IconButton says its tooltip once", (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back),
              onPressed: () {},
            ),
          ),
        ),
      ),
    );
    final data = tester
        .getSemantics(find.byType(IconButton))
        .getSemanticsData();
    // Once: the words stand in the label or the tooltip, never both.
    expect('${data.label}|${data.tooltip}', anyOf('Back|', '|Back'));
    handle.dispose();
  });
}
