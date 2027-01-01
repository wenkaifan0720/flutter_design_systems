// MinimalContents: where it finds the headings, what it shows in which room, and
// that the button opens a list that goes there and closes.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

Widget _rows(double height) => SizedBox(height: height);

final _sections = SingleChildScrollView(
  padding: const EdgeInsets.symmetric(horizontal: MinimalChromeMetrics.gutter),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      MinimalSection(title: 'Account', child: _rows(700)),
      MinimalSection(title: 'Display', child: _rows(700)),
      MinimalFormSection(title: 'Billing', children: [_rows(700)]),
      const RawContentsHeading(label: 'Old', level: 2, child: Text('Old')),
      _rows(700),
    ],
  ),
);

Future<void> _pump(
  WidgetTester tester, {
  Size size = const Size(1100, 700),
  double scale = 1,
  Locale? locale,
  Widget? child,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MinimalApp(
      light: MinimalThemeData.standard(Brightness.light),
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: RawWidgetsLocalizations.delegates,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: app!,
      ),
      home: MinimalScaffold(
        scroll: false,
        fullBleed: true,
        body: MinimalContents(child: child ?? _sections),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _inList(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => '${widget.runtimeType}' == 'RawContentsList',
  ),
  matching: find.text(label),
);

final _button = find.byWidgetPredicate(
  (widget) => '${widget.runtimeType}' == '_Top',
);

double _topOf(WidgetTester tester, String title) =>
    tester.getTopLeft(find.bySemanticsLabel(title).last).dy;

void main() {
  testWidgets('finds the titles of sections and of a form', (tester) async {
    await _pump(tester);
    expect(_button, findsNothing);
    for (final label in ['Account', 'Display', 'Billing', 'Old']) {
      expect(_inList(label), findsOne, reason: label);
    }
    expect(
      tester.getTopLeft(_inList('Old')).dx -
          tester.getTopLeft(_inList('Billing')).dx,
      12,
    );
    await tester.tap(_inList('Billing'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(_inList('Billing')).style!.fontWeight,
      FontWeight.w500,
    );
    expect(
      tester.widget<Text>(_inList('Account')).style!.fontWeight,
      FontWeight.w400,
    );
  });

  testWidgets('has a button on a phone, whose list goes there and closes', (
    tester,
  ) async {
    await _pump(tester, size: const Size(390, 700));
    expect(_button, findsOne);
    expect(tester.getSize(_button).width, 390);
    expect(
      tester
          .getTopRight(
            find.descendant(of: _button, matching: find.byType(MinimalGlyph)),
          )
          .dx,
      390 - MinimalChromeMetrics.gutter,
    );
    expect(
      find.descendant(of: _button, matching: find.text('Account')),
      findsOne,
    );
    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(_inList('Display'), findsOne);
    await tester.tap(_inList('Display'));
    await tester.pumpAndSettle();
    expect(_inList('Display'), findsNothing);
    expect(
      find.descendant(of: _button, matching: find.text('Display')),
      findsOne,
    );
  });

  testWidgets('the list has the edges of the page', (tester) async {
    for (final (width, locale, left, right) in const [
      (402.0, Locale('en'), 18.0, 384.0),
      (402.0, Locale('ar'), 18.0, 384.0),
      (800.0, Locale('en'), 58.0, 418.0),
      (800.0, Locale('ar'), 382.0, 742.0),
    ]) {
      await _pump(tester, size: Size(width, 700), locale: locale);
      await tester.tap(_button);
      await tester.pumpAndSettle();
      final panel = tester.getRect(
        find.byWidgetPredicate(
          (widget) => '${widget.runtimeType}' == 'MinimalKitPanel',
        ),
      );
      expect(
        (panel.left, panel.right),
        (left, right),
        reason: '$width $locale',
      );
      final name = tester.getRect(
        find.descendant(of: _button, matching: find.byType(MinimalGlyph)),
      );
      expect(
        locale.languageCode == 'ar' ? name.left : name.right,
        locale.languageCode == 'ar'
            ? (width == 402 ? 18 : 58)
            : (width == 402 ? 384 : 742),
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('goes to the section with the keys, and closes', (tester) async {
    await _pump(tester, size: const Size(390, 700));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_inList('Display'), findsOne);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_inList('Display'), findsNothing);
    expect(
      find.descendant(of: _button, matching: find.text('Account')),
      findsNothing,
    );
  });

  testWidgets('says that the button opens, and what it lists', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, size: const Size(390, 700));
    final node = find.semantics.byPredicate(
      (node) => node.label.startsWith('On this page'),
    );
    expect(
      node.evaluate().single,
      isSemantics(
        isButton: true,
        hasExpandedState: true,
        isExpanded: false,
        label: 'On this page\nAccount',
      ),
    );
    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(_inList('Account')),
      isSemantics(isLink: true, isSelected: true),
    );
    expect(
      find.semantics
          .byPredicate((node) => node.role == SemanticsRole.navigation)
          .evaluate(),
      isNotEmpty,
    );
    semantics.dispose();
  });

  testWidgets('has room for large text, or the button', (tester) async {
    await _pump(tester, size: const Size(1100, 700), scale: 2);
    expect(_button, findsNothing);
    expect(tester.getSize(_inList('Account')).width, lessThan(300));
    await _pump(tester, size: const Size(930, 700), scale: 2);
    expect(_button, findsOne);
    expect(tester.getSize(_button).height, greaterThanOrEqualTo(40));
    expect(tester.takeException(), isNull);
  });

  testWidgets('stands in the middle of a wide window', (tester) async {
    await _pump(tester, size: const Size(1920, 700));
    final page = tester.getRect(find.byType(SingleChildScrollView).first),
        list = tester.getRect(_inList('Account'));
    expect(page.width, 720);
    expect(page.left, 500);
    expect(list.left, inInclusiveRange(page.right, page.right + 40));
  });

  testWidgets('has the list at the left in Arabic', (tester) async {
    await _pump(tester, locale: const Locale('ar'));
    expect(tester.getTopRight(_inList('Account')).dx, lessThan(300));
    expect(tester.getTopLeft(_inList('Account')).dx, greaterThan(90));
    expect(find.text('في هذه الصفحة'), findsOne);
    expect(_topOf(tester, 'Account'), lessThan(100));
  });

  testWidgets('a section without contents has no more in the tree', (
    tester,
  ) async {
    await tester.pumpWidget(
      MinimalApp(
        light: MinimalThemeData.standard(Brightness.light),
        home: MinimalSection(title: 'Account', child: _rows(10)),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(MinimalSectionHeader),
        matching: find.byType(Focus),
      ),
      findsNothing,
    );
  });
}
