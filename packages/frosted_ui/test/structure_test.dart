import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'palette_fixtures.dart';

import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/components/structure/structure.dart'
    show FrostedCardVariant, FrostedVariantCard;
import 'package:lucide_icons_flutter/lucide_icons.dart';

const _phone = Size(390, 844);
const _narrow = Size(320, 844);
const _desktop = Size(1280, 900);

/// The width a stretched child takes on the phone: the view less the 20
/// of room each side the host leaves.
const _phoneRoom = 350.0;

Widget _host(
  Widget child, {
  Brightness brightness = Brightness.light,
  String preset = 'opal',
  double textScale = 1,
}) => FrostedApp(
  debugShowCheckedModeBanner: false,
  builder: (BuildContext context, Widget? page) => FrostedHost(
    theme: testTheme(preset, Brightness.light),
    darkTheme: testTheme(preset, Brightness.dark),
    brightness: brightness,
    child: MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: page!,
    ),
  ),
  home: child,
);

/// Pumps [child] stretched across a page 20 in from each side, at [size],
/// and fails on any exception the build raised (an overflow).
Future<void> _pump(
  WidgetTester t,
  Widget child, {
  Size size = _phone,
  Brightness brightness = Brightness.light,
  String preset = 'opal',
  double textScale = 1,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    _host(
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [child],
        ),
      ),
      brightness: brightness,
      preset: preset,
      textScale: textScale,
    ),
  );
  expect(t.takeException(), isNull);
}

/// Pumps a tall column of [children] in a scroll, for a build of everything.
Future<void> _pumpAll(
  WidgetTester t,
  List<Widget> children, {
  Brightness brightness = Brightness.light,
  String preset = 'opal',
  Size size = _phone,
}) => _pump(
  t,
  Expanded(
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: children,
      ),
    ),
  ),
  brightness: brightness,
  preset: preset,
  size: size,
);

SemanticsNode _node(WidgetTester t, Finder finder) => t.getSemantics(finder);

/// A widget test with semantics on for its whole body, the handle let go
/// before the end-of-test checks.
void _test(String name, Future<void> Function(WidgetTester t) body) =>
    testWidgets(name, (t) async {
      final handle = t.ensureSemantics();
      try {
        await body(t);
      } finally {
        handle.dispose();
      }
    });

FrostedThemeData get _light => testTheme('opal', Brightness.light);

void _open() {}

/// A row as the transactions list draws one.
Widget _row({
  String title = 'Blue Fern Café',
  String sub = 'Dining out · 8:12 AM',
  num amount = -6.75,
  VoidCallback? onTap = _open,
  bool current = false,
}) => Builder(
  builder: (context) => FrostedListTile(
    leading: FrostedMonogram(title, hue: context.frostedTheme.hues.coral),
    title: Text(title),
    meta: Text(sub),
    trailing: FrostedAmount(amount),
    onPressed: onTap,
    selected: current,
  ),
);

List<FrostedKeyValue> _facts({VoidCallback? onTap}) => [
  const FrostedKeyValue(label: Text('Target'), value: Text(r'$1,800')),
  const FrostedKeyValue(label: Text('Date'), value: Text('Oct 1, 2027')),
  FrostedKeyValue(
    label: const Text('Held in'),
    value: const Text('Savings ·· 9015'),
    onPressed: onTap,
  ),
  const FrostedKeyValue(
    label: Text('Auto-save'),
    value: Text(r'$100 on the 1st'),
  ),
  FrostedKeyValue(
    label: const Text('From'),
    value: const Text('Everyday'),
    onPressed: onTap,
  ),
  const FrostedKeyValue(label: Text('Started'), value: Text('May 1, 2026')),
];

Widget _note({VoidCallback? onTap = _open, bool unread = false}) => FrostedNote(
  lead: const FrostedMonogram('Northwind Studio'),
  title: const Text('Paycheck landed'),
  body: const Text(r'+$3,412.50 from Northwind Studio.'),
  when: const Text('Fri, Oct 23 · 6:31 AM'),
  unread: unread,
  onPressed: onTap,
);

Widget _everything(BuildContext context) {
  final t = context.frostedTheme;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      for (final face in FrostedCardVariant.values)
        FrostedVariantCard(
          variant: face,
          hue: t.hues.cyan,
          child: Text(face.name, style: t.textTheme.titleMedium),
        ),
      const FrostedCardHeader(
        Text('Transactions'),
        trailing: Text('32 in October'),
      ),
      const FrostedSectionHeader(Text('Accounts'), aside: Text('5 accounts')),
      _row(),
      FrostedRowGroup(
        timeline: true,
        children: [
          FrostedListTile(
            leading: FrostedDateBlock(
              DateTime(2026, 11),
              soon: true,
              hue: t.hues.periwinkle,
            ),
            title: const Text('Rent'),
            meta: const Text('Everyday ·· 4821 · In 4 days'),
            trailing: const FrostedAmount(1150, signed: false),
            onPressed: _open,
          ),
          FrostedListTile(
            leading: FrostedDateBlock(DateTime(2026, 11, 3)),
            title: const Text('Kite Mobile'),
            meta: const Text('Tide Card ·· 7730 · In 6 days'),
            trailing: const FrostedAmount(35, signed: false),
            onPressed: _open,
          ),
        ],
      ),
      const FrostedMonthDivider(Text('September 2026')),
      FrostedDescriptionList(children: _facts(onTap: _open)),
      FrostedSuggestion(
        icon: const Icon(LucideIcons.sparkles),
        title: const Text(r'Suggested $275'),
        subtitle: const Text('Your September and October average'),
        hue: t.hues.coral,
      ),
      _note(unread: true),
      FrostedNoteHero(
        mark: FrostedIconMark(
          const Icon(LucideIcons.receipt),
          hue: t.hues.periwinkle,
          size: FrostedMarkSize.large,
        ),
        when: const Text('New · Today · 9:00 AM'),
        title: const Text('Rent is due in 4 days'),
        body: const Text(r'$1,150.00 to Linden Court Apartments on Nov 1.'),
        action: const Text('See your bills'),
        hue: t.hues.periwinkle,
        onPressed: _open,
      ),
      const FrostedNudge(Text(r'Add $110 to stay on track.')),
      const FrostedNudge(
        Text(r'On track for next October at $100 a month.'),
        ok: true,
      ),
      const FrostedBanner(
        icon: Icon(LucideIcons.snowflake),
        title: Text('Your Tide Card is frozen'),
        body: Text('New purchases and cash withdrawals are declined.'),
      ),
    ],
  );
}

void main() {
  setUp(
    () =>
        TestWidgetsFlutterBinding
            .instance
            .platformDispatcher
            .accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
          disableAnimations: true,
        ),
  );
  tearDown(
    () => TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearAccessibilityFeaturesTestValue(),
  );

  group('structure', () {
    _test('every face builds in both presets, light and dark', (t) async {
      for (final preset in [for (final p in testPalettes) p.id]) {
        for (final brightness in Brightness.values) {
          await _pumpAll(
            t,
            [const Builder(builder: _everything)],
            preset: preset,
            brightness: brightness,
          );
          expect(find.byType(FrostedCard), findsWidgets);
        }
      }
    });

    _test('everything builds on the desktop', (t) async {
      await _pumpAll(t, [const Builder(builder: _everything)], size: _desktop);
      expect(find.byType(FrostedCard), findsWidgets);
    });

    _test('a tile with a tap is one link saying its label', (t) async {
      var opened = 0;
      await _pump(
        t,
        FrostedCard(
          semanticLabel: 'October so far',
          onPressed: () => opened++,
          child: const Text('words'),
        ),
      );
      final node = _node(t, find.bySemanticsLabel('October so far'));
      expect(node, isSemantics(isLink: true, hasTapAction: true));
      await t.tap(find.byType(FrostedCard));
      expect(opened, 1);
    });

    _test('a tile without a tap names its group', (t) async {
      await _pump(
        t,
        const FrostedCard(semanticLabel: 'Budget', child: Text('On pace')),
      );
      final node = _node(t, find.bySemanticsLabel(RegExp('^Budget')));
      expect(node, isSemantics(isLink: false, hasTapAction: false));
      expect(find.text('On pace'), findsOneWidget);
    });

    _test('a tile pads its child and takes the page width', (t) async {
      await _pump(t, const FrostedCard(child: Text('words')));
      expect(t.getSize(find.byType(FrostedCard)).width, _phoneRoom);
      final tile = t.getTopLeft(find.byType(FrostedCard));
      final words = t.getTopLeft(find.text('words'));
      expect(words.dx - tile.dx, 16);
      expect(words.dy - tile.dy, 16);
    });

    _test('the tile header is a header with its end at the far end', (t) async {
      await _pump(
        t,
        const FrostedCardHeader(
          Text('Transactions'),
          trailing: Text('32 in October'),
        ),
      );
      expect(
        _node(t, find.bySemanticsLabel('Transactions')),
        isSemantics(isHeader: true),
      );
      expect(t.getTopRight(find.text('32 in October')).dx, closeTo(370, 1));
      expect(
        t.getSize(find.byType(FrostedCardHeader)).height,
        greaterThanOrEqualTo(36),
      );
    });

    _test('a section shows on a phone and hides on the desktop', (t) async {
      await _pump(
        t,
        const FrostedSectionHeader(Text('Accounts'), aside: Text('5 accounts')),
      );
      expect(
        _node(t, find.bySemanticsLabel('Accounts')),
        isSemantics(isHeader: true),
      );
      expect(find.text('5 accounts'), findsOneWidget);
      await _pump(
        t,
        const FrostedSectionHeader(Text('Accounts'), aside: Text('5 accounts')),
        size: _desktop,
      );
      expect(find.text('Accounts'), findsNothing);
    });

    _test('a row is one link saying its title, sub and amount', (t) async {
      await _pump(t, _row());
      final node = _node(t, find.byType(FrostedListTile));
      expect(node, isSemantics(isLink: true, hasTapAction: true));
      expect(node.getSemanticsData().label, contains('Blue Fern Café'));
      expect(node.getSemanticsData().label, contains('Dining out · 8:12 AM'));
      expect(node.getSemanticsData().label, contains('6.75'));
      expect(
        t.getSize(find.byType(FrostedListTile)).height,
        greaterThanOrEqualTo(52),
      );
    });

    _test('a row without a tap still reads as one', (t) async {
      await _pump(t, _row(onTap: null));
      final node = _node(t, find.byType(FrostedListTile));
      expect(node, isSemantics(isLink: false));
      expect(node.getSemanticsData().label, contains('Blue Fern Café'));
    });

    _test('the current row keeps its width while its mark bleeds', (t) async {
      await _pump(t, _row(current: true));
      expect(t.getSize(find.byType(FrostedListTile)).width, _phoneRoom);
      expect(
        t.getTopLeft(find.text('Blue Fern Café')).dx,
        t.getTopLeft(find.byType(FrostedListTile)).dx + 36 + 12,
      );
    });

    _test('a long title keeps to its lines at 320 and text scale 1.3', (
      t,
    ) async {
      await _pump(
        t,
        _row(
          title: 'Linden Court Apartments monthly rent and parking',
          sub: 'Rent & home · Everyday ·· 4821 · Mon, Nov 1',
        ),
        size: _narrow,
        textScale: 1.3,
      );
      expect(find.byType(FrostedListTile), findsOneWidget);
    });

    _test("a row end puts the note under the amount in its tone", (t) async {
      await _pump(
        t,
        const Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FrostedRowEnd(
            amount: Text('amount'),
            note: Text('Pending'),
            noteIcon: Icon(LucideIcons.clock),
            noteTone: FrostedTone.warning,
          ),
        ),
      );
      expect(
        t.getTopLeft(find.text('Pending')).dy,
        greaterThan(t.getBottomLeft(find.text('amount')).dy),
      );
      expect(
        t.widget<Text>(find.text('Pending')).style!.color,
        _light.colorScheme.warning,
      );
      expect(find.byIcon(LucideIcons.clock), findsOneWidget);
    });

    _test('a month divider is a header under its hairline', (t) async {
      await _pump(t, const FrostedMonthDivider(Text('September 2026')));
      expect(
        _node(t, find.bySemanticsLabel('September 2026')),
        isSemantics(isHeader: true),
      );
      expect(
        t.getTopLeft(find.text('September 2026')).dy -
            t.getTopLeft(find.byType(FrostedMonthDivider)).dy,
        27,
      );
    });

    _test(
      'key values rule a hairline between lines, a tappable fact is a link',
      (t) async {
        var opened = 0;
        await _pump(
          t,
          FrostedDescriptionList(children: _facts(onTap: () => opened++)),
          // Every fact on one line, in the test font's wide letters too.
          size: const Size(600, 844),
        );
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                w.decoration is BoxDecoration &&
                (w.decoration as BoxDecoration).border != null,
          ),
          findsNWidgets(5),
        );
        final held = _node(t, find.byType(FrostedKeyValue).at(2));
        expect(held, isSemantics(isLink: true, hasTapAction: true));
        expect(held.getSemanticsData().label, contains('Held in'));
        expect(held.getSemanticsData().label, contains('Savings ·· 9015'));
        expect(
          _node(t, find.byType(FrostedKeyValue).first),
          isSemantics(isLink: false),
        );
        expect(t.getTopRight(find.text('Oct 1, 2027')).dx, closeTo(580, 1));
        expect(find.byIcon(FrostedGlyphs.forward), findsNWidgets(2));
        // a.kv-r: the chevron is the line's own part, 12 after the value.
        expect(
          t.getTopLeft(find.byIcon(FrostedGlyphs.forward).first).dx -
              t.getTopRight(find.text('Savings ·· 9015')).dx,
          closeTo(12, 0.01),
        );
        await t.tap(find.text('Held in'));
        expect(opened, 1);
        // One-line facts: the first and the ruled ones alike stand 52, the
        // hairline inside the 52 as the source's border-box rows keep it.
        for (final kv in find.byType(FrostedKeyValue).evaluate()) {
          expect(kv.size!.height, closeTo(52, 0.01));
        }
      },
    );

    _test('a fact holds a widget value and a sub', (t) async {
      await _pump(
        t,
        const FrostedDescriptionList(
          children: [
            FrostedKeyValue(
              label: Text('Amount'),
              valueWidget: FrostedAmount(500, signed: false),
              subtitle: Text('arrives today'),
            ),
          ],
        ),
      );
      expect(find.byType(FrostedAmount), findsOneWidget);
      expect(
        t.getTopLeft(find.text('arrives today')).dy,
        greaterThan(t.getBottomLeft(find.byType(FrostedAmount)).dy),
      );
    });

    _test(
      'key values in a grid stand three across on the desktop, lines on a phone',
      (t) async {
        await _pump(
          t,
          FrostedDescriptionList(grid: true, children: _facts(onTap: _open)),
          size: _desktop,
        );
        final target = t.getTopLeft(find.text('Target'));
        final date = t.getTopLeft(find.text('Date'));
        final held = t.getTopLeft(find.text('Held in'));
        final auto = t.getTopLeft(find.text('Auto-save'));
        expect(date.dy, target.dy);
        expect(held.dy, target.dy);
        expect(date.dx, greaterThan(target.dx));
        expect(held.dx, greaterThan(date.dx));
        expect(auto.dy, greaterThan(target.dy));
        expect(auto.dx, target.dx);
        expect(t.getTopLeft(find.text(r'$1,800')).dy, greaterThan(target.dy));
        expect(t.getTopLeft(find.text(r'$1,800')).dx, target.dx);
        // Every fact as tall as its row (`align-items: stretch`): beside a
        // fact with a line under its value, a linked one's press reaches the
        // row's floor.
        await _pump(
          t,
          const FrostedDescriptionList(
            grid: true,
            children: [
              FrostedKeyValue(label: Text('Target'), value: Text(r'$24,000')),
              FrostedKeyValue(
                label: Text('Date'),
                value: Text('None set'),
                subtitle: Text('Reaches May 2027'),
              ),
              FrostedKeyValue(
                label: Text('Held in'),
                value: Text('Savings ·· 9015'),
                onPressed: _open,
              ),
            ],
          ),
          size: _desktop,
        );
        final press = t.getRect(
          find.descendant(
            of: find.byType(FrostedDescriptionList),
            matching: find.byType(FrostedPressable),
          ),
        );
        expect(press.top, t.getRect(find.byType(FrostedDescriptionList)).top);
        expect(
          press.bottom,
          t.getRect(find.byType(FrostedDescriptionList)).bottom,
        );
        expect(
          press.bottom,
          greaterThan(t.getRect(find.text('Reaches May 2027')).bottom),
        );
        await _pump(t, FrostedDescriptionList(grid: true, children: _facts()));
        expect(
          t.getTopLeft(find.text('Date')).dx,
          t.getTopLeft(find.text('Target')).dx,
        );
        expect(
          t.getTopLeft(find.text('Date')).dy,
          greaterThan(t.getTopLeft(find.text('Target')).dy),
        );
      },
    );

    _test('a suggestion is a statement, or a button with a tap', (t) async {
      Widget suggest({VoidCallback? onTap}) => Builder(
        builder: (context) => FrostedSuggestion(
          icon: const Icon(LucideIcons.sparkles),
          title: const Text(r'Suggested $275'),
          subtitle: const Text('Your September and October average'),
          hue: context.frostedTheme.hues.coral,
          onPressed: onTap,
        ),
      );
      await _pump(t, suggest());
      expect(
        _node(t, find.byType(FrostedSuggestion)),
        isSemantics(isButton: false),
      );
      await _pump(t, suggest(onTap: _open));
      final node = _node(t, find.byType(FrostedSuggestion));
      expect(node, isSemantics(isButton: true, hasTapAction: true));
      expect(node.getSemanticsData().label, contains(r'Suggested $275'));
    });

    _test('a note is one link with its words, its dot and its chevron', (
      t,
    ) async {
      await _pump(t, _note(unread: true));
      final node = _node(t, find.byType(FrostedNote));
      expect(node, isSemantics(isLink: true, hasTapAction: true));
      expect(node.getSemanticsData().label, contains('Paycheck landed'));
      expect(node.getSemanticsData().label, contains('Fri, Oct 23 · 6:31 AM'));
      expect(node.getSemanticsData().label, contains('Unread'));
      expect(find.byIcon(FrostedGlyphs.forward), findsOneWidget);
      // The when on .cap's 15.6 line (the engine lays it on a whole pixel),
      // 5 under the words (its 4 and their 1).
      final when = t.getRect(find.text('Fri, Oct 23 · 6:31 AM'));
      final body = t.getRect(find.text(r'+$3,412.50 from Northwind Studio.'));
      expect(when.top - body.bottom, closeTo(5, 0.01));
      final whenStyle = t.widget<Text>(find.text('Fri, Oct 23 · 6:31 AM'));
      expect(
        whenStyle.style!.fontSize! * whenStyle.style!.height!,
        closeTo(15.6, 0.01),
      );
      await _pump(t, _note(onTap: null));
      expect(find.byIcon(FrostedGlyphs.forward), findsNothing);
      expect(
        _node(t, find.byType(FrostedNote)).getSemanticsData().label,
        isNot(contains('Unread')),
      );
    });

    _test('a note wraps its body at 320 and text scale 1.3', (t) async {
      await _pump(t, _note(), size: _narrow, textScale: 1.3);
      expect(find.byType(FrostedNote), findsOneWidget);
    });

    _test('a note hero is a link with its header and its action', (t) async {
      await _pump(
        t,
        const FrostedNoteHero(
          mark: FrostedIconMark(
            Icon(LucideIcons.receipt),
            size: FrostedMarkSize.large,
          ),
          when: Text('New · Today · 9:00 AM'),
          title: Text('Rent is due in 4 days'),
          body: Text(r'$1,150.00 to Linden Court Apartments on Nov 1.'),
          action: Text('See your bills'),
          onPressed: _open,
        ),
      );
      expect(_node(t, find.byType(FrostedNoteHero)), isSemantics(isLink: true));
      final words = _node(
        t,
        find.byType(FrostedNoteHero),
      ).getSemanticsData().label;
      expect(words, contains('Rent is due in 4 days'));
      expect(words, contains('New · Today · 9:00 AM'));
      expect(find.text('See your bills'), findsOneWidget);
      expect(words, contains('Unread'));
    });

    _test('a nudge is warm, or green when ok, its action at the end', (
      t,
    ) async {
      await _pump(
        t,
        const FrostedNudge(
          Text(r'Add $110 to stay on track.'),
          action: FrostedButton(
            size: FrostedButtonSize.small,
            onPressed: _open,
            child: Text(r'Add $110'),
          ),
        ),
      );
      expect(find.byIcon(LucideIcons.clock), findsOneWidget);
      expect(
        _drawnIcon(t, find.byIcon(LucideIcons.clock)).color,
        _light.colorScheme.warning,
      );
      expect(t.getTopRight(find.byType(FrostedButton)).dx, closeTo(360, 1));
      await _pump(t, const FrostedNudge(Text('On track.'), ok: true));
      expect(find.byIcon(LucideIcons.check), findsOneWidget);
      expect(
        _drawnIcon(t, find.byIcon(LucideIcons.check)).color,
        _light.colorScheme.moneyIn,
      );
    });

    _test('a banner is cold and wraps its body', (t) async {
      const banner = FrostedBanner(
        icon: Icon(LucideIcons.snowflake),
        title: Text('Your Tide Card is frozen'),
        body: Text(
          'New purchases and cash withdrawals are declined. Autopay, refunds and payments still go through.',
        ),
      );
      await _pump(t, banner, size: _narrow, textScale: 1.3);
      expect(
        t.widget<Text>(find.text('Your Tide Card is frozen')).style!.color,
        _light.colorScheme.cold,
      );
      expect(
        t.widget<Text>(find.text('Your Tide Card is frozen')).style!.fontWeight,
        FontWeight.w600,
      );
      expect(t.getSize(find.byType(FrostedBanner)).height, greaterThan(80));
    });

    _test('a banner takes the inset a page hands it', (t) async {
      Future<double> wordsIn(EdgeInsets? padding) async {
        await _pump(
          t,
          FrostedBanner(
            icon: const Icon(LucideIcons.snowflake),
            title: const Text('Frozen'),
            body: const Text('Declined.'),
            padding: padding,
          ),
        );
        return t.getTopLeft(find.text('Frozen')).dx -
            t.getTopLeft(find.byType(FrostedBanner)).dx;
      }

      // 16 + the 36 mark + 12; the Cards page's desktop 20 stands it 4 on.
      expect(await wordsIn(null), 64);
      expect(
        await wordsIn(const EdgeInsets.symmetric(vertical: 14, horizontal: 20)),
        68,
      );
    });
  });
}

// The glyph as it is drawn: its own ink and size, else its IconTheme's (a
// part hands its glyph a size and an ink through IconTheme).
Icon _drawnIcon(WidgetTester t, Finder glyph) {
  final icon = t.widget<Icon>(glyph);
  final theme = IconTheme.of(t.element(glyph));
  return Icon(
    icon.icon,
    color: icon.color ?? theme.color,
    size: icon.size ?? theme.size,
  );
}
