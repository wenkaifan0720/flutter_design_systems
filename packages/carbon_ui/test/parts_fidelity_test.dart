// Parts paired against Carbon's Storybook in 0.1.0's fidelity round: each
// keeps the measure Carbon's own component has.
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_parts.dart';

import 'support/host.dart';

CarbonColors _colors(WidgetTester tester, Finder of) =>
    CarbonTheme.of(tester.element(of)).colors;

Color? _ink(WidgetTester tester, Finder words) {
  final paragraph = tester.renderObject<RenderParagraph>(words);
  Color? found = paragraph.text.style?.color;
  paragraph.text.visitChildren((span) {
    found ??= span.style?.color;
    return found == null;
  });
  return found;
}

// Paints a fill of [color], by whatever call the frame draws it with.
PaintPattern _fills(Color color) => paints
  ..something(
    (method, arguments) => arguments.whereType<Paint>().any(
      (p) =>
          p.color.toARGB32() == color.toARGB32() &&
          p.style == PaintingStyle.fill,
    ),
  );

Widget _still(Widget child) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: child,
  ),
);

void main() {
  testWidgets("a compact password field is Carbon's 40 high, its key flush "
      'at the end', (tester) async {
    await pumpCarbon(
      tester,
      const SizedBox(
        width: 300,
        child: CarbonPasswordField(labelText: 'Password'),
      ),
      theme: CarbonThemeData.white(density: RawDensity.compact),
    );
    final key = tester.getRect(find.byType(CarbonIconButton));
    final field = tester.getRect(find.byType(CarbonPasswordField));
    expect(key.size, const Size(40, 40));
    expect(key.right, field.right);
    expect(key.bottom, field.bottom);
  });

  Widget banner() => CarbonBanner(
    title: const Text('Paused'),
    message: const Text('Sync'),
    tone: CarbonTone.danger,
    actions: [
      CarbonButton.text(
        small: true,
        onPressed: () {},
        child: const Text('Undo'),
      ),
    ],
    onClose: () {},
  );

  testWidgets('on a phone a banner puts its actions under its words, 43 in, '
      'as Carbon below md', (tester) async {
    await pumpCarbon(tester, banner());
    final title = tester.getRect(find.text('Paused'));
    final key = tester.getRect(find.byType(CarbonButton));
    final box = tester.getRect(find.byType(CarbonBanner));
    expect(key.top, greaterThanOrEqualTo(title.bottom));
    expect(key.left - box.left, 43);
    expect(box.bottom - key.bottom, 8);
  });

  testWidgets('from md a banner keeps its actions in its row', (tester) async {
    await pumpCarbon(tester, banner(), width: 1000);
    final title = tester.getRect(find.text('Paused'));
    final key = tester.getRect(find.byType(CarbonButton));
    expect(key.top, lessThan(title.bottom));
  });

  testWidgets("a primary split key is Carbon's combo button: its action at "
      'least 111, a 1 px gap, a 48 toggle', (tester) async {
    await pumpCarbon(
      tester,
      Center(
        child: CarbonSplitButton.primary(
          label: const Text('A'),
          onPressed: () {},
          actions: [CarbonSplitAction(label: 'Later', onPressed: () {})],
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(CarbonSplitButton)),
      const Size(111 + 1 + 48, 48),
    );
  });

  testWidgets("with motion off a skeleton rests in Carbon's skeleton-element "
      'over its skeleton-background', (tester) async {
    await pumpCarbon(tester, _still(const CarbonSkeleton(width: 120)));
    final part = find.byType(CarbonSkeleton);
    final c = _colors(tester, part);
    expect(
      part,
      paints
        ..rect(color: c.skeletonBackground)
        ..rect(color: c.skeletonElement),
    );
  });

  testWidgets("a time field is Carbon's narrow input, with no glyph", (
    tester,
  ) async {
    await pumpCarbon(
      tester,
      CarbonTimeField(value: null, onChanged: (_) {}, labelText: 'At'),
    );
    final field = find.byType(CarbonTimeField);
    expect(
      find.descendant(of: field, matching: find.byType(CarbonIcon)),
      findsNothing,
    );
    final box = find.descendant(
      of: field,
      matching: find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == 'RawTimeField',
      ),
    );
    expect(tester.getSize(box).width, lessThan(200));
  });

  testWidgets("a file upload is Carbon's drop container: link words in a "
      '96 high dashed box that is the key', (tester) async {
    var pressed = 0;
    await pumpCarbon(
      tester,
      CarbonFileUpload(
        buttonLabel: const Text('Drop files'),
        onPressed: () => pressed++,
      ),
    );
    final part = find.byType(CarbonFileUpload);
    final c = _colors(tester, part);
    expect(tester.getSize(part).height, 96);
    expect(
      find.descendant(of: part, matching: find.byType(CarbonButton)),
      findsNothing,
    );
    expect(_ink(tester, find.text('Drop files')), c.linkPrimary);
    await tester.tapAt(tester.getRect(part).bottomLeft + const Offset(8, -8));
    expect(pressed, 1);
  });

  testWidgets("a combo button's action holds its words 16 in and 64 from its "
      "end: Carbon's 15 and 63 and the 1 px border", (tester) async {
    await pumpCarbon(
      tester,
      Center(
        child: CarbonSplitButton.primary(
          label: const Text('Send'),
          onPressed: () {},
          actions: [CarbonSplitAction(label: 'Later', onPressed: () {})],
        ),
      ),
    );
    final words = tester.getRect(find.text('Send'));
    final key = tester.getRect(find.byType(CarbonSplitButton));
    expect(words.left - key.left, 16);
    expect(key.width, closeTo(words.width + 16 + 64 + 1 + 48, 0.01));
  });

  testWidgets("a high-contrast banner's ghost actions take link-inverse, a "
      "low-contrast one's link-primary, as Carbon's", (tester) async {
    Widget of({required bool low}) => CarbonBanner(
      title: const Text('Paused'),
      lowContrast: low,
      actions: [
        CarbonButton.text(
          small: true,
          onPressed: () {},
          child: const Text('Undo'),
        ),
      ],
    );
    await pumpCarbon(tester, of(low: false));
    final c = _colors(tester, find.byType(CarbonBanner));
    expect(_ink(tester, find.text('Undo')), c.linkInverse);
    await pumpCarbon(tester, of(low: true));
    expect(_ink(tester, find.text('Undo')), c.linkPrimary);
  });

  testWidgets("a tooltip is Carbon's: body-01 in text-inverse on "
      'background-inverse, 16 round, 12 from its control with the caret '
      'between', (tester) async {
    await pumpCarbon(
      tester,
      const Padding(
        padding: EdgeInsets.only(top: 200),
        child: Center(
          child: CarbonTooltip(message: 'Options', child: Text('Op')),
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Op')));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    final words = find.text('Options');
    final c = _colors(tester, find.text('Op'));
    expect(_ink(tester, words), c.textInverse);
    final note = tester.getRect(
      find.ancestor(of: words, matching: find.byType(Padding)).first,
    );
    final text = tester.getRect(words);
    expect(text.left - note.left, 16);
    expect(text.top - note.top, 16);
    expect(note.bottom - text.bottom, 16);
    expect(
      find.ancestor(of: words, matching: find.byType(CarbonFrame)).first,
      paints..path(color: c.backgroundInverse),
    );
    final anchor = tester.getRect(find.text('Op'));
    expect(anchor.top - note.bottom, 12);
  });

  testWidgets("a group's faces show 85 in 100 of their width, so two "
      'initials stand clear of the face over them', (tester) async {
    await pumpCarbon(
      tester,
      const CarbonAvatarGroup(
        avatars: [
          CarbonAvatar(name: 'Ada Lovelace'),
          CarbonAvatar(name: 'Grace Hopper'),
        ],
      ),
    );
    final faces = find.descendant(
      of: find.byType(CarbonAvatarGroup),
      matching: find.byType(CarbonAvatar),
    );
    final a = tester.getRect(faces.at(0));
    final b = tester.getRect(faces.at(1));
    // The next face's 2 px ring starts 2 before its face.
    expect(b.left - 2 - a.left, greaterThanOrEqualTo(a.width * 0.85));
  });

  testWidgets("a menu stands on layer-01 right under its key, 160 wide; its "
      'rows are 40 high in text-secondary, 16 in, a rule over the first '
      'destructive row', (tester) async {
    await pumpCarbon(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: CarbonMenu(
          items: [
            CarbonMenuItem(label: 'Stop', onPressed: () {}),
            CarbonMenuItem(label: 'Rename', onPressed: () {}),
            CarbonMenuItem(
              label: 'Delete',
              onPressed: () {},
              isDestructiveAction: true,
            ),
          ],
          builder: (context, toggle, open) => CarbonIconButton(
            icon: const CarbonIcon(CarbonIcons.overflowMenuVertical),
            semanticLabel: 'Options',
            onPressed: toggle,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(CarbonIconButton));
    await tester.pumpAndSettle();
    final c = _colors(tester, find.byType(CarbonIconButton));
    final key = tester.getRect(find.byType(CarbonIconButton));
    final panel = tester.getRect(find.byType(CarbonPanel));
    expect(panel.top, key.bottom);
    expect(panel.left, key.left);
    expect(panel.width, 160);
    final rename = find.ancestor(
      of: find.text('Rename'),
      matching: find.byType(CarbonMenuRow),
    );
    expect(tester.getRect(rename).height, 40);
    expect(
      tester.getRect(find.text('Rename')).left - tester.getRect(rename).left,
      16,
    );
    expect(_ink(tester, find.text('Rename')), c.textSecondary);
    expect(_ink(tester, find.text('Delete')), c.textSecondary);
    expect(
      find.descendant(
        of: find.byType(CarbonPanel),
        matching: find.byType(CarbonFrame),
      ),
      _fills(c.layer01),
    );
    final rule = find.byWidgetPredicate(
      (w) => w is ColoredBox && w.color == c.borderSubtle01,
    );
    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text('Delete'),
          matching: find.byType(CarbonMenuRow),
        ),
        matching: rule,
      ),
      findsOneWidget,
    );
    expect(find.descendant(of: rename, matching: rule), findsNothing);
  });

  testWidgets("a popover hugs its words on layer-01, centred 10 under its "
      'key, with a 12 by 6 caret', (tester) async {
    await pumpCarbon(
      tester,
      Center(
        child: CarbonPopover(
          builder: (context, toggle, open) => CarbonIconButton(
            icon: const CarbonIcon(CarbonIcons.checkbox),
            semanticLabel: 'Storage',
            onPressed: toggle,
          ),
          content: (context, close) => const Text('Nine days running'),
        ),
      ),
    );
    await tester.tap(find.byType(CarbonIconButton));
    await tester.pumpAndSettle();
    final c = _colors(tester, find.byType(CarbonIconButton));
    final key = tester.getRect(find.byType(CarbonIconButton));
    final words = tester.getRect(find.text('Nine days running'));
    final frame = find
        .ancestor(
          of: find.text('Nine days running'),
          matching: find.byType(CarbonFrame),
        )
        .first;
    final plane = tester.getRect(frame);
    expect(plane.width, closeTo(words.width + 32, 0.5));
    expect(plane.center.dx, closeTo(key.center.dx, 0.5));
    expect(plane.top - key.bottom, 10);
    expect(frame, _fills(c.layer01));
    expect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.size == const Size(12, 6),
      ),
      findsOneWidget,
    );
  });

  testWidgets("the side nav's places are 32 high, 16 under its top, in "
      'heading-compact-01 and text-secondary on the background; the current '
      'one text-primary on background-selected', (tester) async {
    await pumpCarbon(
      tester,
      SizedBox(
        width: 256,
        height: 400,
        child: CarbonSideNavigation(
          destinations: const [
            CarbonDestination(
              icon: CarbonIcon(CarbonIcons.home),
              label: 'Home',
            ),
            CarbonDestination(
              icon: CarbonIcon(CarbonIcons.book),
              label: 'Books',
            ),
          ],
          selectedIndex: 1,
          onDestinationSelected: (_) {},
        ),
      ),
      theme: CarbonThemeData.white(density: RawDensity.compact),
    );
    final c = _colors(tester, find.byType(CarbonSideNavigation));
    final nav = tester.getRect(find.byType(CarbonSideNavigation));
    final home = find.ancestor(
      of: find.text('Home'),
      matching: find.byType(CarbonFrame),
    );
    final row = tester.getRect(home.first);
    expect(row.height, 32);
    expect(row.top - nav.top, 16);
    final style = tester.widget<Text>(find.text('Home')).style!;
    expect(style.fontWeight, FontWeight.w600);
    expect(style.color, c.textSecondary);
    expect(tester.widget<Text>(find.text('Books')).style!.color, c.textPrimary);
    expect(
      find.descendant(
        of: find.byType(CarbonSideNavigation),
        matching: find.byWidgetPredicate(
          (w) => w is ColoredBox && w.color == c.background,
        ),
      ),
      findsWidgets,
    );
  });

  testWidgets("a tree's rows are 32 high on layer-01, words 40 in and 16 more "
      'a level, with no guides', (tester) async {
    final tree = CarbonTreeController<String>(
      roots: const ['Cloud', 'Data'],
      childrenOf: (s) => s == 'Cloud' ? const ['Containers'] : const [],
      expanded: const {'Cloud'},
    );
    addTearDown(tree.dispose);
    await pumpCarbon(
      tester,
      SizedBox(
        width: 320,
        height: 200,
        child: CarbonTree<String>(controller: tree, labelOf: (s) => s),
      ),
    );
    final c = _colors(tester, find.byType(CarbonTree<String>));
    final box = tester.getRect(find.byType(CarbonTree<String>));
    final cloud = tester.getRect(find.text('Cloud'));
    final containers = tester.getRect(find.text('Containers'));
    final data = tester.getRect(find.text('Data'));
    expect(cloud.left - box.left, 40);
    expect(containers.left - box.left, 56);
    // Carbon's 32 row: 7 above and below body-compact-01's line (32 with
    // Plex; the test face sets its own line).
    final line = tester.getRect(find.text('Data')).height;
    expect(data.center.dy - containers.center.dy, math.max(32, line + 14));
    expect(_ink(tester, find.text('Data')), c.textSecondary);
    expect(
      find.descendant(
        of: find.byType(CarbonTree<String>),
        matching: find.byType(CarbonRule),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(CarbonTree<String>),
        matching: find.byWidgetPredicate(
          (w) => w is ColoredBox && w.color == c.layer01,
        ),
      ),
      findsWidgets,
    );
  });

  testWidgets("a range slider has Carbon's label, an input at each end and "
      "the range's words", (tester) async {
    await pumpCarbon(
      tester,
      SizedBox(
        width: 916,
        child: CarbonRangeSlider(
          labelText: 'Storage allocation range',
          values: const CarbonRangeValues(10, 90),
          max: 100,
          valueText: (v) => '${v.round()} GB',
          onChanged: (_) {},
        ),
      ),
      width: 1000,
    );
    expect(find.text('Storage allocation range'), findsOneWidget);
    expect(find.text('0 GB'), findsOneWidget);
    expect(find.text('100 GB'), findsOneWidget);
    final inputs = find.descendant(
      of: find.byType(CarbonRangeSlider),
      matching: find.byType(EditableText),
    );
    expect(inputs, findsNWidgets(2));
    final lower = tester.getRect(inputs.first);
    final upper = tester.getRect(inputs.last);
    final low = tester.getRect(find.text('0 GB'));
    final high = tester.getRect(find.text('100 GB'));
    expect(lower.right < low.left, isTrue);
    expect(high.right < upper.left, isTrue);
    expect(tester.widget<EditableText>(inputs.first).controller.text, '10');
    expect(tester.widget<EditableText>(inputs.last).controller.text, '90');
  });
  testWidgets("an icon key that opens a menu stands on layer-01 with "
      "Carbon's shadow while the menu is open", (tester) async {
    await pumpCarbon(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: CarbonMenu(
          items: [CarbonMenuItem(label: 'Stop', onPressed: () {})],
          builder: (context, toggle, open) => CarbonIconButton(
            icon: const CarbonIcon(CarbonIcons.overflowMenuVertical),
            semanticLabel: 'Options',
            onPressed: toggle,
          ),
        ),
      ),
    );
    final c = _colors(tester, find.byType(CarbonIconButton));
    Finder plate() => find.ancestor(
      of: find.byType(CarbonIconButton),
      matching: find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).color == c.layer01,
      ),
    );
    expect(plate(), findsNothing);
    await tester.tap(find.byType(CarbonIconButton));
    await tester.pumpAndSettle();
    expect(plate(), findsOneWidget);
    expect(
      (tester.widget<DecoratedBox>(plate()).decoration as BoxDecoration)
          .boxShadow,
      c.dropShadow,
    );
  });
}
