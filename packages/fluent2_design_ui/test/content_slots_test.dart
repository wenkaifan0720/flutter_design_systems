// A part's words are widgets: a Text draws as the part's own words did, any
// other widget lays out in their place, and the part's style reaches them.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Widget _host(Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (BuildContext context, Widget? page) =>
      Fluent2Host(brightness: Brightness.light, child: page!),
  home: Scaffold(body: Center(child: child)),
);

const _ink = Color(0xFF123456);

TextStyle _drawn(WidgetTester t, String words) =>
    t.renderObject<RenderParagraph>(find.text(words)).text.style!;

void main() {
  testWidgets("a Text in a part's slot takes the part's type and ink", (
    t,
  ) async {
    await t.pumpWidget(
      _host(Fluent2Button(onPressed: () {}, child: const Text('Save'))),
    );
    final theme = Fluent2Theme.of(t.element(find.byType(Fluent2Button)));
    final drawn = _drawn(t, 'Save');
    expect(drawn.fontSize, theme.body1Strong.fontSize);
    expect(drawn.color, theme.colors.neutralForeground1);
  });

  testWidgets("a Text's own style wins over the part's", (t) async {
    await t.pumpWidget(
      _host(
        Fluent2Button(
          onPressed: () {},
          child: const Text('Save', style: TextStyle(color: _ink)),
        ),
      ),
    );
    expect(_drawn(t, 'Save').color, _ink);
  });

  testWidgets('any widget stands in a words slot', (t) async {
    await t.pumpWidget(
      _host(
        Fluent2Button(
          onPressed: () {},
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [Text('Save'), SizedBox(width: 4), Text('(3)')],
          ),
        ),
      ),
    );
    expect(t.takeException(), isNull);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('(3)'), findsOneWidget);
    // The words under it still take the part's type.
    final theme = Fluent2Theme.of(t.element(find.byType(Fluent2Button)));
    expect(_drawn(t, '(3)').fontSize, theme.body1Strong.fontSize);
  });

  testWidgets("a part's style sets its own words' type and ink", (t) async {
    await t.pumpWidget(
      _host(
        Fluent2Button(
          onPressed: () {},
          style: const Fluent2Style(
            foregroundColor: WidgetStatePropertyAll(_ink),
            textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 20)),
          ),
          child: const Text('Save'),
        ),
      ),
    );
    final drawn = _drawn(t, 'Save');
    expect(drawn.fontSize, 20);
    expect(drawn.color, _ink);
  });

  testWidgets("a part's style stops at the parts inside it", (t) async {
    await t.pumpWidget(
      _host(
        Fluent2Card(
          style: const Fluent2Style(
            foregroundColor: WidgetStatePropertyAll(_ink),
          ),
          children: [
            Fluent2Button(onPressed: () {}, child: const Text('Open')),
          ],
        ),
      ),
    );
    expect(_drawn(t, 'Open').color, isNot(_ink));
  });

  testWidgets('a row reads the words of its Text slots', (t) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(
      _host(
        Fluent2ListItem(
          title: const Text('Q3 plan.docx'),
          subtitle: const Text('Kai Tanaka edited'),
          onTap: () {},
        ),
      ),
    );
    expect(
      find.bySemanticsLabel('Q3 plan.docx, Kai Tanaka edited'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  test("a part's diagnostics quote a Text slot's words", () {
    final description = const Fluent2Divider(label: Text('Today'))
        .toDiagnosticsNode()
        .getProperties()
        .where((p) => p.name == 'label')
        .single
        .toDescription();
    expect(description, '"Today"');
  });

  testWidgets("an item's labelWidget is drawn; its label still names it", (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(
      _host(
        Fluent2SegmentedButton<int>(
          semanticLabel: 'View',
          value: 1,
          onChanged: (_) {},
          segments: const [
            Fluent2ButtonSegment(
              1,
              'List',
              labelWidget: Text('List view', style: TextStyle(color: _ink)),
            ),
            Fluent2ButtonSegment(2, 'Grid'),
          ],
        ),
      ),
    );
    expect(find.text('List view'), findsOneWidget);
    expect(_drawn(t, 'List view').color, _ink);
    expect(find.bySemanticsLabel(RegExp('^List')), findsWidgets);
    semantics.dispose();
  });

  testWidgets("an accordion's titleWidget stands in its head", (t) async {
    await t.pumpWidget(
      _host(
        const Fluent2Accordion(
          items: [
            Fluent2AccordionItem(
              value: 'a',
              title: 'Shipping',
              titleWidget: Row(
                mainAxisSize: MainAxisSize.min,
                children: [Text('Shipping'), Text(' (2)')],
              ),
              child: Text('Two parcels'),
            ),
          ],
        ),
      ),
    );
    expect(t.takeException(), isNull);
    expect(find.text(' (2)'), findsOneWidget);
  });

  testWidgets(
    "a field's label, helper and validation widgets are drawn and said",
    (t) async {
      final semantics = t.ensureSemantics();
      await t.pumpWidget(
        _host(
          SizedBox(
            width: 320,
            child: Fluent2FormField(
              label: const Text('Email', style: TextStyle(color: _ink)),
              helper: const Text('We send the invite here.'),
              validation: const Text('Enter an address'),
              child: Fluent2TextField(value: '', onChanged: (_) {}),
            ),
          ),
        ),
      );
      expect(_drawn(t, 'Email').color, _ink);
      expect(find.text('We send the invite here.'), findsOneWidget);
      expect(find.text('Enter an address'), findsOneWidget);
      final theme = Fluent2Theme.of(t.element(find.byType(Fluent2FormField)));
      expect(
        _drawn(t, 'Enter an address').color,
        theme.sharedColors.paletteRedForeground1,
      );
      expect(find.bySemanticsLabel(RegExp('Email')), findsWidgets);
      semantics.dispose();
    },
  );

  testWidgets("an empty field draws its hint widget; a Text's words name it", (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(
      _host(
        SizedBox(
          width: 320,
          child: Fluent2TextField(
            hint: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [Text('Search'), Text(' files')],
            ),
            value: '',
            onChanged: (_) {},
          ),
        ),
      ),
    );
    expect(t.takeException(), isNull);
    expect(find.text(' files'), findsOneWidget);
    await t.pumpWidget(
      _host(
        SizedBox(
          width: 320,
          child: Fluent2TextField(
            hint: const Text('Project name'),
            value: '',
            onChanged: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('Project name'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Project name')), findsWidgets);
    semantics.dispose();
  });

  testWidgets('tabs, a stat and a row take widgets for their words', (t) async {
    await t.pumpWidget(
      _host(
        SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Fluent2TabList(
                tabs: const [
                  Text('Files'),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [Text('Shared'), Text(' 3')],
                  ),
                ],
                selectedIndex: 0,
                onChanged: (_) {},
              ),
              const Fluent2Stat(label: Text('Files'), value: Text('1,204')),
              Fluent2ListItem(
                title: const Text('Storage'),
                value: const Text('82%', style: TextStyle(color: _ink)),
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
    expect(t.takeException(), isNull);
    // A tab lays out its words twice (the chosen weight holds its width).
    expect(find.text(' 3'), findsWidgets);
    expect(find.textContaining('1,204', findRichText: true), findsOneWidget);
    expect(_drawn(t, '82%').color, _ink);
  });
}
