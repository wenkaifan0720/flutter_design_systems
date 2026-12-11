// The pickers' windows on short screens: each opens on the side that holds
// it, or the roomier one, and keeps its keys in view, its calendar scrolling.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_parts.dart' show RawButton, RawTimeField;
import 'package:pixel_art_ui/pixel_art_ui.dart';

final _today = DateTime(2026, 12, 11);
final _first = DateTime(2026);
final _last = DateTime(2027, 12, 31);

// [field] 320 wide where [alignment] puts it on a [size] screen at a device
// pixel ratio of 2.
Future<void> _show(
  WidgetTester tester,
  Size size,
  Widget field, {
  Alignment alignment = Alignment.center,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    PixelApp(
      home: Padding(
        padding: const EdgeInsets.all(16),
        child: Align(
          alignment: alignment,
          child: SizedBox(width: 320, child: field),
        ),
      ),
    ),
  );
  await tester.tap(find.byWidget(field));
  await tester.pumpAndSettle();
}

Rect _window(WidgetTester tester) =>
    tester.getRect(find.byType(PixelPopoverWindow));

// Whether [inner] lies wholly in [outer].
bool _within(Rect outer, Rect inner) =>
    inner.left >= outer.left - 1e-6 &&
    inner.top >= outer.top - 1e-6 &&
    inner.right <= outer.right + 1e-6 &&
    inner.bottom <= outer.bottom + 1e-6;

void main() {
  setUpAll(pixelLoadFonts);

  for (final size in const [Size(1280, 800), Size(1280, 640), Size(390, 640)]) {
    testWidgets('a date-time window in the middle of ${size.width.round()} x '
        '${size.height.round()} keeps the time, Cancel and OK in view', (
      tester,
    ) async {
      DateTime? starts;
      await _show(
        tester,
        size,
        PixelDateTimePicker(
          labelText: 'Starts',
          value: DateTime(2026, 12, 14, 9, 30),
          firstDate: _first,
          lastDate: _last,
          currentDate: _today,
          onChanged: (t) => starts = t,
        ),
      );
      final window = _window(tester);
      expect(_within(Offset.zero & size, window), isTrue, reason: '$window');
      for (final key in ['Cancel', 'OK']) {
        final button = tester.getRect(
          find.ancestor(of: find.text(key), matching: find.byType(PixelButton)),
        );
        expect(_within(window, button), isTrue, reason: '$key at $button');
      }
      final time = tester.getRect(find.byType(RawTimeField));
      expect(_within(window, time), isTrue, reason: 'the time at $time');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(starts, DateTime(2026, 12, 14, 9, 30));
    });
  }

  testWidgets('a date-time window short of room scrolls its calendar', (
    tester,
  ) async {
    await _show(
      tester,
      const Size(1280, 640),
      PixelDateTimePicker(
        value: DateTime(2026, 12, 14, 9, 30),
        firstDate: _first,
        lastDate: _last,
        currentDate: _today,
        onChanged: (_) {},
      ),
    );
    final scroll = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(PixelPopoverWindow),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(scroll.position.maxScrollExtent, greaterThan(0));
  });

  testWidgets('a date-time window opens over its field where only that side '
      'holds it, and under it where that side does', (tester) async {
    for (final (alignment, above) in const [
      (Alignment.bottomCenter, true),
      (Alignment.topCenter, false),
    ]) {
      await _show(
        tester,
        const Size(1280, 800),
        PixelDateTimePicker(
          value: DateTime(2026, 12, 14, 9, 30),
          firstDate: _first,
          lastDate: _last,
          currentDate: _today,
          onChanged: (_) {},
        ),
        alignment: alignment,
      );
      // The field's well, under its label.
      final well = tester.getRect(
        find
            .descendant(
              of: find.byType(PixelDateTimePicker),
              matching: find.byType(RawButton),
            )
            .first,
      );
      final window = _window(tester);
      if (above) {
        expect(window.bottom, lessThanOrEqualTo(well.top));
      } else {
        expect(window.top, greaterThanOrEqualTo(well.bottom));
      }
      expect(
        tester
            .state<ScrollableState>(
              find
                  .descendant(
                    of: find.byType(PixelPopoverWindow),
                    matching: find.byType(Scrollable),
                  )
                  .first,
            )
            .position
            .maxScrollExtent,
        0,
        reason: 'the whole window shows',
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    }
  });

  for (final size in const [Size(1280, 640), Size(390, 640)]) {
    testWidgets('a date window with Clear and a range window low on '
        '${size.width.round()} x ${size.height.round()} show whole', (
      tester,
    ) async {
      await _show(
        tester,
        size,
        PixelDatePicker(
          value: DateTime(2026, 12, 14),
          firstDate: _first,
          lastDate: _last,
          currentDate: _today,
          clearable: true,
          onChanged: (_) {},
        ),
        alignment: Alignment.bottomCenter,
      );
      final screen = Offset.zero & size;
      expect(_within(screen, _window(tester)), isTrue);
      expect(
        _within(_window(tester), tester.getRect(find.text('Clear'))),
        isTrue,
      );
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();

      await _show(
        tester,
        size,
        PixelDateRangePicker(
          value: PixelDateRange(
            start: DateTime(2026, 12, 14),
            end: DateTime(2026, 12, 18),
          ),
          firstDate: _first,
          lastDate: _last,
          currentDate: _today,
          onChanged: (_) {},
        ),
        alignment: Alignment.bottomCenter,
      );
      expect(_within(screen, _window(tester)), isTrue);
    });
  }
}
