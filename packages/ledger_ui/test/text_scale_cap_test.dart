// The marks' text-scale cap: 130% by default, opened by maxTextScale.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

Future<Size> _sized(WidgetTester t, Widget child, Finder find_) async {
  await t.pumpWidget(
    MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(2)),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: LedgerTheme(
          data: LedgerThemeData.light(),
          child: Center(child: child),
        ),
      ),
    ),
  );
  return t.getSize(find_);
}

void main() {
  testWidgets(
    'a monogram grows to 130% by default, to the app\'s 200% opened',
    (t) async {
      final capped = await _sized(
        t,
        const LedgerMonogram('Blue Fern'),
        find.byType(LedgerMonogram),
      );
      expect(capped.width, closeTo(40 * 1.3, .01));
      final open = await _sized(
        t,
        const LedgerMonogram('Blue Fern', maxTextScale: null),
        find.byType(LedgerMonogram),
      );
      expect(open.width, closeTo(40 * 2, .01));
    },
  );

  testWidgets('an avatar grows to 130% by default, to the app\'s 200% opened', (
    t,
  ) async {
    final capped = await _sized(
      t,
      const LedgerAvatar(initials: 'MH'),
      find.text('MH'),
    );
    final open = await _sized(
      t,
      const LedgerAvatar(initials: 'MH', maxTextScale: null),
      find.text('MH'),
    );
    expect(open.height, greaterThan(capped.height * 1.4));
  });

  testWidgets(
    'a tag\'s word grows to 130% by default, to the app\'s 200% opened',
    (t) async {
      final capped = await _sized(
        t,
        const LedgerTag(Text('Pending')),
        find.text('PENDING'),
      );
      final open = await _sized(
        t,
        const LedgerTag(Text('Pending'), maxTextScale: null),
        find.text('PENDING'),
      );
      expect(open.height / capped.height, closeTo(2 / 1.3, .08));
    },
  );
}
