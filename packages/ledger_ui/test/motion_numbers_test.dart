// The family's motion calls, measured: a plain toast stays 4 s and one with
// an action 10 s; the press and the release of each frequent control settle
// within 150 ms (frames stop being asked for). The numbers print at the end
// for the READY.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

final Map<String, String> _numbers = {};

/// The motion after an event, watched in 1 ms frames for [window]: when
/// the first frame was asked for and when the last, so the motion's own
/// length is `last - first` (Flutter defers a held press's down by
/// kPressTimeout, as every tap does).
Future<({int first, int last})> _motion(
  WidgetTester t, {
  int window = 600,
}) async {
  int? first;
  var last = 0;
  for (var ms = 1; ms <= window; ms++) {
    final asked = t.binding.hasScheduledFrame;
    await t.pump(const Duration(milliseconds: 1));
    if (asked) {
      first ??= ms;
      last = ms;
    }
  }
  return (first: first ?? 0, last: last);
}

Future<void> _mount(WidgetTester t, Widget child) async {
  t.view.physicalSize = const Size(800, 600);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    LedgerApp(
      currency: 'USD',
      home: LedgerScreen(
        body: Center(child: SizedBox(width: 360, child: child)),
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  tearDownAll(() {
    for (final MapEntry(:key, :value) in _numbers.entries) {
      debugPrint('$key: $value');
    }
  });

  final controls = <String, (Widget Function(StateSetter), Finder)>{
    'button': (
      (_) => LedgerButton.filled(const Text('Save'), onPressed: () {}),
      find.text('Save'),
    ),
    'outlined button': (
      (_) => LedgerButton(const Text('Export'), onPressed: () {}),
      find.text('Export'),
    ),
    'icon button': (
      (_) => LedgerIconButton(
        const Icon(LucideIcons.search),
        semanticLabel: 'Search',
        onPressed: () {},
      ),
      find.byType(LedgerIconButton),
    ),
    'switch': (
      (set) => LedgerSwitch(
        value: _on,
        semanticLabel: 'Bills',
        onChanged: (on) => set(() => _on = on),
      ),
      find.byType(LedgerSwitch),
    ),
    'checkbox': (
      (set) => LedgerCheckbox(
        value: _on,
        label: const Text('Email me a receipt'),
        onChanged: (v) => set(() => _on = v ?? false),
      ),
      find.text('Email me a receipt'),
    ),
    'radio': (
      (set) => LedgerRadio<String>(
        value: 'monthly',
        groupValue: _on ? 'monthly' : null,
        label: const Text('Monthly'),
        onChanged: (_) => set(() => _on = true),
      ),
      find.text('Monthly'),
    ),
    'segmented control': (
      (set) => LedgerSegmentedControl(
        options: const ['1M', '1Y'],
        value: _on ? '1Y' : '1M',
        onChanged: (r) => set(() => _on = r == '1Y'),
      ),
      find.text('1Y'),
    ),
    'chip': (
      (set) => LedgerChip(
        const Text('Groceries'),
        selected: _on,
        onTap: () => set(() => _on = !_on),
      ),
      find.text('Groceries'),
    ),
    'row': (
      (_) => LedgerRows(
        children: [LedgerRow(title: const Text('Checking'), onTap: () {})],
      ),
      find.text('Checking'),
    ),
    'toggle row': (
      (set) => LedgerToggleRow(
        icon: const Icon(LucideIcons.receipt),
        title: const Text('Bills'),
        value: _on,
        onChanged: (on) => set(() => _on = on),
      ),
      find.text('Bills'),
    ),
  };

  for (final MapEntry(key: name, value: (build, target)) in controls.entries) {
    testWidgets('$name: press and release settle within 150 ms', (t) async {
      _on = false;
      await _mount(t, StatefulBuilder(builder: (context, set) => build(set)));
      final at = t.getCenter(target);
      // A first touch tells the app it is under a finger (Ledger's density
      // follows the input); the press measured is the next one.
      await t.tapAt(at, kind: PointerDeviceKind.touch);
      await t.pumpAndSettle();
      final finger = await t.startGesture(at, kind: PointerDeviceKind.touch);
      final press = await _motion(t);
      await finger.up();
      final release = await _motion(t);
      _numbers['settle $name'] =
          'press frames ${press.first}-${press.last} ms, '
          'release frames ${release.first}-${release.last} ms';
      expect(
        press.last - press.first,
        lessThanOrEqualTo(150),
        reason: '$name press',
      );
      expect(
        release.last - release.first,
        lessThanOrEqualTo(150),
        reason: '$name release',
      );
    });
  }

  for (final (name, action, dwell) in const [
    ('plain', false, Duration(seconds: 4)),
    ('with an action', true, Duration(seconds: 10)),
  ]) {
    testWidgets('a toast $name stays ${dwell.inSeconds} s', (t) async {
      await _mount(
        t,
        Builder(
          builder: (context) => LedgerButton(
            const Text('Save'),
            onPressed: () => LedgerToast.show(
              context,
              'Saved',
              actionLabel: action ? 'Undo' : null,
              onActionPressed: action ? () {} : null,
            ),
          ),
        ),
      );
      await t.tap(find.text('Save'));
      await t.pump();
      var shown = Duration.zero;
      const step = Duration(milliseconds: 100);
      // In its place (its rise done), then until it starts to leave.
      while (find.text('Saved').evaluate().isNotEmpty &&
          shown < const Duration(seconds: 30)) {
        await t.pump(step);
        shown += step;
      }
      _numbers['toast $name'] = 'on screen ${shown.inMilliseconds} ms';
      expect(shown, greaterThanOrEqualTo(dwell));
      await t.pumpAndSettle();
    });
  }
}

/// The one control's state, flipped by each press.
bool _on = false;
