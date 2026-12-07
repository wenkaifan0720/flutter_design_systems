import 'dart:ui' as ui;

import 'package:cyberdeck_ui/cyberdeck_parts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    as material
    show DefaultMaterialLocalizations;

import 'palettes.dart';

const _square = RawCorners.all(RawCorner.none);
const _diagonal = RawCorners(
  topEnd: RawCorner.none,
  bottomStart: RawCorner.none,
);
const _tabSquares = {CyberdeckCorner.bottomStart, CyberdeckCorner.bottomEnd};

enum _Part {
  field(14, RawCorner.medium),
  button(14, RawCorner.medium),
  iconButton(14, RawCorner.medium),
  chip(10, RawCorner.small),
  checkbox(8, RawCorner.extraSmall),
  radio(8, RawCorner.small),
  toggle(11, RawCorner.small),
  tab(9, RawCorner.small),
  segment(9, RawCorner.small),
  row(14, RawCorner.small),
  card(20, RawCorner.large),
  sideNav(12, RawCorner.small),
  barNav(10, RawCorner.small);

  const _Part(this.legs, this.step);

  final double legs;
  final RawCorner step;

  Set<CyberdeckCorner> get defaultSquares => switch (this) {
    tab => _tabSquares,
    row => cyberdeckAllCorners,
    _ => const {},
  };

  Offset get gap => switch (this) {
    radio => Offset.zero,
    tab || segment => const Offset(4, 1),
    row => const Offset(-1, -1),
    _ => const Offset(3, 3),
  };

  List<CyberdeckCorner> get pipCorners => this == checkbox
      ? const [CyberdeckCorner.topStart, CyberdeckCorner.bottomEnd]
      : CyberdeckCorner.values;

  (double, double) get armWidths => switch (this) {
    tab || segment => (2, 1),
    row => (3, 3),
    _ => (2, 2),
  };

  Widget control(CyberdeckStyle? style) => switch (this) {
    field => CyberdeckTextField(labelText: 'Title', style: style),
    button => CyberdeckButton(
      onPressed: _tap,
      style: style,
      child: const Text('Save'),
    ),
    iconButton => CyberdeckIconButton(
      icon: const Icon(Icons.save),
      semanticLabel: 'Save',
      onPressed: _tap,
      style: style,
    ),
    chip => CyberdeckChip(
      label: const Text('Fiction'),
      onSelected: _change,
      style: style,
    ),
    checkbox => CyberdeckCheckbox(
      value: false,
      onChanged: _change,
      style: style,
    ),
    radio => CyberdeckRadio<int>(
      value: 1,
      groupValue: 1,
      onChanged: _change,
      style: style,
    ),
    toggle => CyberdeckSwitch(value: true, onChanged: _change, style: style),
    tab => CyberdeckTabSurface(
      label: const Text('Notes'),
      states: const {WidgetState.focused},
      selected: true,
      style: style,
    ),
    segment => CyberdeckSegmentedButton<int>(
      segments: const [
        CyberdeckSegment(value: 1, label: Text('All')),
        CyberdeckSegment(value: 2, label: Text('Unread')),
      ],
      value: 1,
      onChanged: _change,
      style: style,
    ),
    row => CyberdeckListTile(
      title: const Text('Piranesi'),
      onTap: _tap,
      style: style,
    ),
    card => CyberdeckCard(
      onTap: _tap,
      style: style,
      child: const Text('Piranesi'),
    ),
    sideNav || barNav => CyberdeckScaffold(
      destinations: [
        CyberdeckDestination(
          icon: const Icon(Icons.book),
          label: const Text('Books'),
          style: style,
        ),
      ],
      selectedIndex: 0,
      onDestinationSelected: _change,
      modeForWidth: (_) =>
          this == sideNav ? RawNavigationMode.sidebar : RawNavigationMode.bar,
      body: const SizedBox.expand(),
    ),
  };
}

void _tap() {}
void _change(Object? _) {}

Widget _host(Widget child, TextDirection direction) => MaterialApp(
  localizationsDelegates: const [
    RawWidgetsLocalizations.delegate,
    material.DefaultMaterialLocalizations.delegate,
  ],
  home: Directionality(
    textDirection: direction,
    child: Align(
      alignment: Alignment.center,
      child: SizedBox(width: 360, height: 240, child: Center(child: child)),
    ),
  ),
);

Offset _cornerPoint(
  CyberdeckCorner corner,
  Rect bounds,
  TextDirection direction,
  Offset gap,
  double x,
  double y,
) {
  final top =
      corner == CyberdeckCorner.topStart || corner == CyberdeckCorner.topEnd;
  final start =
      corner == CyberdeckCorner.topStart ||
      corner == CyberdeckCorner.bottomStart;
  final left = start == (direction == TextDirection.ltr);
  return Offset(
    left ? bounds.left - gap.dx + x : bounds.right + gap.dx - x,
    top ? bounds.top - gap.dy + y : bounds.bottom + gap.dy - y,
  );
}

Path _legacyTriangle(
  CyberdeckCorner corner,
  Rect bounds,
  TextDirection direction,
  _Part part,
) => Path()
  ..addPolygon([
    _cornerPoint(corner, bounds, direction, part.gap, 0, 0),
    _cornerPoint(corner, bounds, direction, part.gap, part.legs, 0),
    _cornerPoint(corner, bounds, direction, part.gap, 0, part.legs),
  ], true);

// A part's outline as ui_core's corner border, under Cyberdeck's line.
RawCornerBorder _raw(OutlinedBorder border) => switch (border) {
  final CyberdeckCutBorder cut => cut.corner,
  final RawCornerBorder raw => raw,
  _ => throw StateError('not a corner border: $border'),
};

Path _visiblePath(
  CyberdeckPipSpec spec,
  OutlinedBorder border,
  Rect bounds,
  TextDirection direction,
) {
  final path = Path();
  for (final pip in spec.visiblePaths(border, bounds, direction)) {
    path.addPath(pip, Offset.zero);
  }
  return path;
}

void main() {
  for (final direction in TextDirection.values) {
    for (final part in _Part.values) {
      testWidgets('${part.name} pips in ${direction.name}', (tester) async {
        final only = RawCorners.only(topStart: part.step);
        // A style's corners are drawn as given; a corner it leaves out
        // keeps the part's own.
        final cases = [
          (null, part.defaultSquares),
          (
            only,
            {
              CyberdeckCorner.topEnd,
              CyberdeckCorner.bottomStart,
              CyberdeckCorner.bottomEnd,
            },
          ),
          (
            _diagonal,
            {
              ...part.defaultSquares,
              CyberdeckCorner.topEnd,
              CyberdeckCorner.bottomStart,
            },
          ),
          (_square, cyberdeckAllCorners),
        ];
        for (final (override, resolvedSquares) in cases) {
          final style = override == null
              ? null
              : CyberdeckStyle(corners: WidgetStatePropertyAll(override));
          await tester.pumpWidget(_host(part.control(style), direction));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final pip = tester.widget<CyberdeckPips>(
            find.byType(CyberdeckPips).first,
          );
          final bounds = Offset.zero & tester.getSize(find.byWidget(pip));
          // A radio given corners is cut, its marks outside as a cut part's.
          final cutRadio = part == _Part.radio && override != null;
          final legs = cutRadio ? 10.0 : part.legs;
          final gap = cutRadio ? const Offset(3, 3) : part.gap;
          final path = _visiblePath(pip.spec, pip.border, bounds, direction);
          expect(pip.spec.corners, unorderedEquals(part.pipCorners));
          expect(pip.spec.legs, legs);
          expect(pip.spec.gap, gap);
          final squares = resolvedSquares;
          for (final corner in CyberdeckCorner.values) {
            Offset point(double x, double y) =>
                _cornerPoint(corner, bounds, direction, gap, x, y);
            final triangle = pip.spec.triangle(corner, bounds, direction);
            expect(triangle.getBounds().size, Size.square(legs));
            final left = point(0, 0).dx < bounds.center.dx;
            final top = point(0, 0).dy < bounds.center.dy;
            final raw = _raw(pip.border);
            final radius = raw.borderRadius.resolve(direction);
            // A full cut (the radio's diamond) is half the shorter side.
            final cut = raw.full
                ? bounds.shortestSide / 2
                : switch ((left, top)) {
                    (true, true) => radius.topLeft.x,
                    (true, false) => radius.bottomLeft.x,
                    (false, true) => radius.topRight.x,
                    (false, false) => radius.bottomRight.x,
                  };
            expect(
              cut == 0,
              squares.contains(corner),
              reason: '$override / $corner',
            );
            if (!part.pipCorners.contains(corner)) {
              expect(
                path.contains(point(.5, .5)),
                isFalse,
                reason: '$override / $corner',
              );
              continue;
            }
            if (squares.contains(corner)) {
              final (across, down) = part.armWidths;
              final reach = legs / 2;
              expect(path.contains(point(across - .25, reach)), isTrue);
              expect(path.contains(point(reach, down - .25)), isTrue);
              expect(path.contains(point(across + .25, down + .25)), isFalse);
            } else if (override == null) {
              final missing = Path.combine(
                ui.PathOperation.difference,
                _legacyTriangle(corner, bounds, direction, part),
                path,
              );
              expect(
                missing.computeMetrics(),
                isEmpty,
                reason: '$override / $corner',
              );
            }
          }
          if (part == _Part.tab || part == _Part.segment) {
            final paint = pip.border.getOuterPath(
              bounds,
              textDirection: direction,
            );
            expect(
              Path.combine(
                ui.PathOperation.intersect,
                path,
                paint,
              ).computeMetrics(),
              isEmpty,
            );
            expect(pip.onSurfaceColor, isNull);
          }
        }
      });
    }
  }

  testWidgets('a field shows pips after a key and hides them after a pointer', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const CyberdeckTextField(), TextDirection.ltr),
    );
    final field = find.byType(CyberdeckTextField);
    bool shown() =>
        tester.widget<CyberdeckPips>(find.byType(CyberdeckPips)).shown;
    await tester.tap(field);
    await tester.pump();
    expect(shown(), isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(shown(), isTrue);
    await tester.tap(field);
    await tester.pump();
    expect(shown(), isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a raw shape wins without resizing the pip triangles', (
    tester,
  ) async {
    const style = CyberdeckStyle(
      corners: WidgetStatePropertyAll(_square),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
    );
    await tester.pumpWidget(
      _host(_Part.button.control(style), TextDirection.ltr),
    );
    final pip = tester.widget<CyberdeckPips>(find.byType(CyberdeckPips));
    expect(pip.spec.legs, 14);
    expect(_raw(pip.border).style, RawCornerStyle.round);
    expect(
      _raw(pip.border).borderRadius.resolve(TextDirection.ltr).topLeft.x,
      12,
    );
  });
  test('a smaller bevel leaves a shape between the triangle and the L', () {
    final theme = cyberdeckPreset('acid', Brightness.dark);
    const bounds = Rect.fromLTWH(0, 0, 96, 44);
    const direction = TextDirection.ltr;
    final part = cyberdeckCut(theme, RawCorner.medium);
    final spec = CyberdeckPipSpec.cut(part.defaultCut);
    final square = cyberdeckBorder(theme, RawCorner.none);
    final small = cyberdeckBorder(theme, RawCorner.extraSmall);
    final squarePath = _visiblePath(spec, square, bounds, direction);
    final smallPath = _visiblePath(spec, small, bounds, direction);
    final defaultPath = _visiblePath(spec, part.border, bounds, direction);
    expect(squarePath.contains(const Offset(0, 1)), isFalse);
    expect(smallPath.contains(const Offset(0, 1)), isTrue);
    expect(smallPath.contains(const Offset(2, 2)), isFalse);
    expect(defaultPath.contains(const Offset(2, 2)), isTrue);
  });

  testWidgets('the first tab has room for its Ls in a scrollable strip', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const CyberdeckTabBar(
          tabs: [
            Text('Reading queue'),
            Text('Recently finished'),
            Text('Author index'),
            Text('Yearly goals'),
          ],
          selectedIndex: 0,
          onChanged: _change,
          style: CyberdeckStyle(corners: WidgetStatePropertyAll(_square)),
        ),
        TextDirection.ltr,
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final focused = find.byWidgetPredicate(
      (w) => w is CyberdeckPips && w.shown,
    );
    final pip = tester.widget<CyberdeckPips>(focused);
    final face = tester.getRect(focused);
    final viewport = tester.getRect(find.byType(SingleChildScrollView));
    final path = _visiblePath(
      pip.spec,
      pip.border,
      Offset.zero & face.size,
      TextDirection.ltr,
    );
    final mark = path.getBounds().shift(face.topLeft);
    expect(mark.left, greaterThanOrEqualTo(viewport.left));
    expect(mark.right, lessThanOrEqualTo(viewport.right));
    expect(mark.top, greaterThanOrEqualTo(viewport.top));
    expect(mark.bottom, lessThanOrEqualTo(viewport.bottom));
  });

  testWidgets('slider diamond thumb keeps tight ~2.5 px focus pip clearance', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const CyberdeckSlider(value: 0.4, onChanged: _change),
        TextDirection.ltr,
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final pip = tester.widget<CyberdeckPips>(find.byType(CyberdeckPips));
    expect(pip.shown, isTrue);
    expect(pip.spec.gap, Offset.zero);
    expect(pip.spec.legs, 7.5);
    expect(pip.spec.corners, unorderedEquals(CyberdeckCorner.values));
    final size = tester.getSize(find.byWidget(pip));
    expect(size, const Size.square(22));
    final path = _visiblePath(
      pip.spec,
      pip.border,
      Offset.zero & size,
      TextDirection.ltr,
    );
    final diamond = pip.border.getOuterPath(
      Offset.zero & size,
      textDirection: TextDirection.ltr,
    );
    // Focus triangles stay strictly outside the diamond with ~2.48 px clearance.
    expect(
      Path.combine(ui.PathOperation.intersect, path, diamond).computeMetrics(),
      isEmpty,
    );
  });

  testWidgets('selected list tile uses symmetric 4-corner cut block', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const CyberdeckListTile(
          title: Text('Piranesi'),
          selected: true,
          onTap: _tap,
        ),
        TextDirection.ltr,
      ),
    );
    await tester.pumpAndSettle();
    final pip = tester.widget<CyberdeckPips>(find.byType(CyberdeckPips));
    final r = _raw(pip.border).borderRadius.resolve(TextDirection.ltr);
    expect(r.topLeft.x, 8);
    expect(r.topRight.x, 8);
    expect(r.bottomLeft.x, 8);
    expect(r.bottomRight.x, 8);
  });

  testWidgets(
    'HUD screen frame, telemetry strip, and data frame render in LTR and RTL',
    (tester) async {
      for (final dir in TextDirection.values) {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: const [
              RawWidgetsLocalizations.delegate,
              material.DefaultMaterialLocalizations.delegate,
            ],
            home: Directionality(
              textDirection: dir,
              child: const CyberdeckScreen(
                topBar: CyberdeckAppBar(
                  title: Text('Ledger'),
                  readouts: [
                    CyberdeckReadout(
                      label: Text('Acct'),
                      value: Text('CHK-04'),
                    ),
                    CyberdeckReadout(
                      label: Text('Status'),
                      value: Text('Active'),
                      tone: CyberdeckTagTone.fill,
                    ),
                  ],
                ),
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CyberdeckSectionHeader(
                      index: Text('01'),
                      title: Text('Entries'),
                    ),
                    CyberdeckDataFrame(
                      header: CyberdeckListHeader(
                        indexLabel: Text('No.'),
                        titleLabel: Text('Entry'),
                        trailingLabel: Text('State'),
                      ),
                      children: [
                        CyberdeckListTile(
                          index: Text('01'),
                          title: Text('Transfer'),
                          trailing: CyberdeckTag(
                            label: Text('Cleared'),
                            tone: CyberdeckTagTone.success,
                          ),
                          onTap: _tap,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('bus scope registers no stray bus line on a plain screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [
          RawWidgetsLocalizations.delegate,
          material.DefaultMaterialLocalizations.delegate,
        ],
        home: CyberdeckScreen(body: Text('Plain form content')),
      ),
    );
    await tester.pumpAndSettle();
    final scope = tester.widget<CyberdeckScreenBusScope>(
      find.byType(CyberdeckScreenBusScope),
    );
    expect(scope.registry.hasNodes, isFalse);

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [
          RawWidgetsLocalizations.delegate,
          material.DefaultMaterialLocalizations.delegate,
        ],
        home: CyberdeckScreen(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CyberdeckSectionHeader(index: Text('01'), title: Text('Section')),
              CyberdeckCard(hero: true, child: Text('Connected')),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final withNodes = tester.widget<CyberdeckScreenBusScope>(
      find.byType(CyberdeckScreenBusScope),
    );
    expect(withNodes.registry.hasNodes, isTrue);
  });

  testWidgets('full-width CyberdeckScreen fills 1440 without a forced bay', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [
          RawWidgetsLocalizations.delegate,
          material.DefaultMaterialLocalizations.delegate,
        ],
        home: CyberdeckScreen(
          maxWidth: double.infinity,
          body: CyberdeckDataFrame(
            header: CyberdeckListHeader(
              indexLabel: Text('No.'),
              titleLabel: Text('Shipment'),
              trailingLabel: Text('Status'),
            ),
            children: [
              CyberdeckListTile(
                index: Text('01'),
                title: Text('Container SH-8821'),
                showRule: false,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final frameWidth = tester.getSize(find.byType(CyberdeckDataFrame)).width;
    expect(frameWidth, closeTo(1440 - 2 * CyberdeckSpacing.extraLarge, 0.5));
  });
}
