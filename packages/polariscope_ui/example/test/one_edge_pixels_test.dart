// One piece of plastic has one stressed edge: ink printed on it has no
// fringed rim of its own. On a filled key, a chosen segment, a chosen rail
// place and a chosen day, at rest, just inside the ink's edge is the ink
// itself, by night and by day.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
// The surface's mould, to find the ink.
// ignore: implementation_imports
import 'package:polariscope_ui/src/material/surface.dart';

// What this file pins is the press, the hover and the marks on their own, as
// they were tuned: the bands every piece holds at rest are off.
final _day = PolariscopeThemeData.day(effects: _noBands);
final _night = PolariscopeThemeData.night(effects: _noBands);
const _noBands = PolariscopeEffects(bands: PolariscopeBands.none);

final _root = GlobalKey();
const _dpr = 2.0;

class _Image {
  _Image(this.origin, this.w, this.h, this.l, this.c);
  final Offset origin;
  final int w;
  final int h;
  final Float64List l;
  final Float64List c;

  int _i(Offset p) {
    final x = ((p.dx - origin.dx) * _dpr).floor().clamp(0, w - 1);
    final y = ((p.dy - origin.dy) * _dpr).floor().clamp(0, h - 1);
    return y * w + x;
  }

  double at(Offset p) => l[_i(p)];
  double chroma(Offset p) => c[_i(p)];
}

Future<_Image> _grab(WidgetTester tester, Rect r) async {
  final layer =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(_root)).debugLayer!
          as OffsetLayer;
  final image = (await tester.runAsync(
    () => layer.toImage(r, pixelRatio: _dpr),
  ))!;
  final data = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final px = data.buffer.asUint8List();
  double lin(int c) => math.pow(c / 255, 2.2).toDouble();
  final l = Float64List(px.length ~/ 4);
  final c = Float64List(px.length ~/ 4);
  for (var i = 0; i < l.length; i++) {
    final r = px[i * 4], g = px[i * 4 + 1], b = px[i * 4 + 2];
    l[i] = 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b);
    c[i] = (math.max(r, math.max(g, b)) - math.min(r, math.min(g, b)))
        .toDouble();
  }
  final out = _Image(r.topLeft, image.width, image.height, l, c);
  image.dispose();
  return out;
}

void main() {
  final cases = <String, Widget>{
    'filled key': PolariscopeButton.primary(
      onPressed: () {},
      child: const Text('Save changes'),
    ),
    'chosen segment': SizedBox(
      width: 420,
      child: PolariscopeSegmentedButton<int>(
        expanded: true,
        options: const [
          PolariscopeToggleOption(value: 0, label: 'Details'),
          PolariscopeToggleOption(value: 1, label: 'Comments'),
        ],
        value: 0,
        onChanged: (_) {},
      ),
    ),
    'chosen rail place': SizedBox(
      width: 260,
      height: 260,
      child: PolariscopeNavigationRail(
        extended: true,
        destinations: const [
          PolariscopeDestination(
            icon: PolariscopeIcon(PolariscopeIcons.clock),
            label: 'Today',
          ),
          PolariscopeDestination(
            icon: PolariscopeIcon(PolariscopeIcons.list),
            label: 'Entries',
          ),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
      ),
    ),
    'chosen day': PolariscopeCalendar(
      firstDate: DateTime(2026, 12, 1),
      lastDate: DateTime(2027, 12, 31),
      currentDate: DateTime(2026, 12, 13),
      selectedDate: DateTime(2026, 12, 17),
      onDateChanged: (_) {},
    ),
  };
  for (final brightness in Brightness.values) {
    final field = brightness == Brightness.dark ? 'night' : 'day';
    for (final MapEntry(key: name, value: widget) in cases.entries) {
      testWidgets('a $name\'s ink has no edge of its own, by $field', (
        tester,
      ) async {
        expect(await tester.runAsync(PolariscopeMaterial.load), isTrue);
        tester.view
          ..physicalSize = const Size(900, 600)
          ..devicePixelRatio = _dpr;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          RepaintBoundary(
            key: _root,
            child: PolariscopeApp(
              theme: _day,
              darkTheme: _night,
              brightness: brightness,
              home: Center(child: widget),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        final printed = [
          for (final e in find.byType(PolariscopeSurface).evaluate())
            if ((e.widget as PolariscopeSurface).mould.print != null)
              e.renderObject! as RenderBox,
        ];
        expect(printed, isNotEmpty, reason: '$name: no print');
        for (final box in printed) {
          final rect = box.localToGlobal(Offset.zero) & box.size;
          final img = await _grab(tester, rect.inflate(4));
          // The ink a little way in from its top edge, clear of the words.
          final x0 = rect.center.dx;
          final inkL = img.at(Offset(x0, rect.top + 5));
          final inkC = img.chroma(Offset(x0, rect.top + 5));
          for (var dx = -0.1; dx <= 0.1; dx += 0.05) {
            final x = x0 + rect.width * dx;
            for (var d = 0.75; d <= 2.5; d += 0.25) {
              final p = Offset(x, rect.top + d);
              expect(
                (img.at(p) - inkL).abs(),
                lessThan(0.03),
                reason: '$name $field: ${d}px inside the ink is not the ink',
              );
              expect(
                img.chroma(p) - inkC,
                lessThan(20),
                reason: '$name $field: colour ${d}px inside the ink',
              );
            }
          }
        }
      });
    }
  }
}
