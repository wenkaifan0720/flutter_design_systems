// What a key stands on (5.2.0): on a plate (a panel, a dialog, a sheet) it
// sits in a socket milled into it, as a bank's keys do; on the chassis it
// stands as it is, and a page with no scope pays nothing for it. A field in
// error glows from inside its recess, with no rim.
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

final _shot = GlobalKey();

Widget _app(Widget child) => StudioApp(
  brightness: Brightness.light,
  debugShowCheckedModeBanner: false,
  home: Align(
    alignment: Alignment.topLeft,
    child: RepaintBoundary(
      key: _shot,
      child: Padding(padding: const EdgeInsets.all(24), child: child),
    ),
  ),
);

Future<ui.Image> _image(WidgetTester tester, Key key) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final image = (await tester.runAsync(() => boundary.toImage()))!;
  addTearDown(image.dispose);
  return image;
}

Future<List<int>> _at(WidgetTester tester, ui.Image image, Offset at) async {
  final data = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final i = (at.dy.floor() * image.width + at.dx.floor()) * 4;
  return [data.getUint8(i), data.getUint8(i + 1), data.getUint8(i + 2)];
}

int _far(List<int> a, List<int> b) =>
    [for (var k = 0; k < 3; k++) (a[k] - b[k]).abs()]
        .reduce((x, y) => x > y ? x : y);

Widget _key() => StudioButton(const Text('Mark'), onPressed: () {});

void main() {
  setUpAll(studioLoadFonts);

  testWidgets('with no scope a part is on the chassis; a panel and a display '
      'say what theirs stand on', (tester) async {
    final seen = <String, StudioGround>{};
    Widget probe(String name) => Builder(
      builder: (context) {
        seen[name] = StudioGroundScope.of(context);
        return const SizedBox.square(dimension: 8);
      },
    );
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            probe('page'),
            StudioPanel(child: probe('panel')),
            StudioPanel(child: StudioDisplay(child: probe('display'))),
          ],
        ),
      ),
    );
    expect(seen['page'], StudioGround.chassis);
    expect(seen['panel'], StudioGround.plate);
    expect(seen['display'], StudioGround.glass);
  });

  testWidgets('a sheet says its ground: a popover and a side sheet are '
      'plates', (tester) async {
    final seen = <String, StudioGround>{};
    Widget probe(String name) => Builder(
      builder: (context) {
        seen[name] = StudioGroundScope.of(context);
        return const SizedBox.square(dimension: 8);
      },
    );
    await tester.pumpWidget(
      _app(
        StudioPopover(
          builder: (context, toggle, open) =>
              StudioButton(const Text('Speed'), onPressed: toggle),
          content: (context, close) => probe('popover'),
        ),
      ),
    );
    await tester.tap(find.text('Speed'));
    await tester.pumpAndSettle();
    expect(seen['popover'], StudioGround.plate);
    await tester.tap(find.text('Speed'), warnIfMissed: false);
    await tester.pumpAndSettle();

    unawaited(
      showStudioSideSheet<void>(
        context: tester.element(find.text('Speed')),
        title: 'Filters',
        builder: (context) => probe('side sheet'),
      ),
    );
    await tester.pumpAndSettle();
    expect(seen['side sheet'], StudioGround.plate);
  });

  testWidgets('a key on a panel sits in a socket; told it is on the chassis '
      'it stands as it does on the page', (tester) async {
    await tester.pumpWidget(_app(StudioPanel(child: _key())));
    await tester.pumpAndSettle();
    final origin = tester.getTopLeft(find.byKey(_shot));
    final key = tester.getRect(find.byType(StudioButton)).shift(-origin);
    // Just outside the key's top edge: the socket's shaded floor.
    final gap = Offset(key.center.dx, key.top - 1);
    final seated = await _at(tester, await _image(tester, _shot), gap);
    await tester.pumpWidget(
      _app(
        StudioPanel(
          child: StudioGroundScope(ground: StudioGround.chassis, child: _key()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final standing = await _at(tester, await _image(tester, _shot), gap);
    expect(_far(seated, standing), greaterThan(12));
  });

  testWidgets('a page with no scope pays nothing: the same pixels and no '
      'more layers than with the chassis named', (tester) async {
    await tester.pumpWidget(_app(_key()));
    await tester.pumpAndSettle();
    final plain = await _image(tester, _shot);
    final layers = tester.layers.length;
    await tester.pumpWidget(
      _app(StudioGroundScope(ground: StudioGround.chassis, child: _key())),
    );
    await tester.pumpAndSettle();
    final named = await _image(tester, _shot);
    expect(tester.layers.length, layers);
    await expectLater(named, matchesReferenceImage(plain));
  });

  testWidgets('a field in error glows from inside its recess, with no rim', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const SizedBox(
          width: 280,
          child: StudioTextField(
            labelText: 'Project name',
            errorText: 'Use at least two letters.',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final face = tester
        .widget<AnimatedStudioSurface>(
          find
              .descendant(
                of: find.byType(StudioTextField),
                matching: find.byType(AnimatedStudioSurface),
              )
              .first,
        )
        .decoration;
    final danger = StudioTheme.of(tester.element(find.byType(StudioTextField)))
        .colors
        .danger;
    expect(face.edge.a, 0, reason: 'no rim');
    expect(face.recessGlow.a, greaterThan(0));
    expect(face.recessGlow.withValues(alpha: 1), danger);
  });
}
