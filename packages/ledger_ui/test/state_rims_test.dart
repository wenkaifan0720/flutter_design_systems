// A style's plain side or edge sets a rim's width and shape for every
// state, but an error's and a disabled part's rim keep their own colour on
// it, as Material's InputDecorator keeps its error colour under an app's
// plain border; a side the style gives for that state is drawn as given.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'support/plain_page.dart';

const _grey = Color(0xFF8A8A8A);
const _green = Color(0xFF00AA44);

Future<void> _pump(WidgetTester t, LedgerThemeData theme, Widget part) async {
  await t.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: ledgerPages,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => LedgerHost(
        currency: 'USD',
        theme: theme,
        darkTheme: theme,
        brightness: theme.brightness,
        child: child!,
      ),
      home: plainPage(Padding(padding: const EdgeInsets.all(24), child: part)),
    ),
  );
  // A face eases to a new theme from the frame after it changes.
  await t.pump();
  await t.pump(const Duration(seconds: 1));
}

// The rims drawn under [of]: every box border's top side (a Container's
// decoration is drawn by its DecoratedBox).
List<BorderSide> _rims(Finder of) => [
  for (final e
      in find
          .descendant(of: of, matching: find.byType(DecoratedBox))
          .evaluate())
    if ((e.widget as DecoratedBox).decoration case BoxDecoration(
      :final Border border,
    ))
      border.top,
];

LedgerStyle _plain(double width) => LedgerStyle(
  side: WidgetStatePropertyAll(BorderSide(color: _grey, width: width)),
);

void main() {
  for (final b in Brightness.values) {
    final base = LedgerThemeData.fromPalette(LedgerThemeData.defaultPalette, b);
    LedgerThemeData themed(LedgerStyle field, [LedgerStyle? checkbox]) =>
        base.copyWith(
          components: base.components.copyWith(
            textField: field,
            checkbox: checkbox,
          ),
        );

    group('by ${b.name}', () {
      testWidgets('a plain 2 px side: an error field rims in the error colour '
          'at 2 px', (t) async {
        await _pump(
          t,
          themed(_plain(2)),
          const LedgerTextField(labelText: 'Amount', errorText: 'Too much'),
        );
        expect(
          _rims(find.byType(LedgerTextField)),
          contains(BorderSide(color: base.danger, width: 2)),
        );
        expect(
          _rims(find.byType(LedgerTextField)).map((s) => s.color),
          isNot(contains(_grey)),
        );
      });

      testWidgets('a plain 2 px side: a disabled field keeps its own colour', (
        t,
      ) async {
        await _pump(
          t,
          themed(_plain(2)),
          const LedgerTextField(labelText: 'Amount', enabled: false),
        );
        expect(
          _rims(find.byType(LedgerTextField)),
          contains(BorderSide(color: base.border, width: 2)),
        );
      });

      testWidgets('a plain 2 px side at rest is the app\'s own', (t) async {
        await _pump(
          t,
          themed(_plain(2)),
          const LedgerTextField(labelText: 'Amount'),
        );
        expect(
          _rims(find.byType(LedgerTextField)),
          contains(const BorderSide(color: _grey, width: 2)),
        );
      });

      testWidgets('a side given for the error state is drawn as given', (
        t,
      ) async {
        await _pump(
          t,
          themed(
            LedgerStyle(
              side: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.error)
                    ? const BorderSide(color: _green, width: 3)
                    : const BorderSide(color: _grey, width: 2),
              ),
            ),
          ),
          const LedgerTextField(labelText: 'Amount', errorText: 'Too much'),
        );
        expect(
          _rims(find.byType(LedgerTextField)),
          contains(const BorderSide(color: _green, width: 3)),
        );
      });

      testWidgets('a plain 2 px side: an error code field rims each slot in '
          'the error colour', (t) async {
        await _pump(
          t,
          themed(_plain(2)),
          const LedgerCodeField(length: 4, errorText: 'Wrong code'),
        );
        final rims = _rims(find.byType(LedgerCodeField));
        expect(
          rims.where((s) => s == BorderSide(color: base.danger, width: 2)),
          hasLength(4),
        );
      });

      testWidgets('a plain 2 px side: an error checkbox keeps its own colour', (
        t,
      ) async {
        Widget box() => LedgerCheckbox(
          value: false,
          onChanged: (_) {},
          isError: true,
          label: const Text('Agree'),
        );
        await _pump(t, base, box());
        final own = _rims(find.byType(LedgerCheckbox)).first.color;
        await t.pumpWidget(const SizedBox());
        await _pump(t, themed(const LedgerStyle(), _plain(2)), box());
        expect(
          _rims(find.byType(LedgerCheckbox)),
          contains(BorderSide(color: own, width: 2)),
        );
      });
    });
  }
}
