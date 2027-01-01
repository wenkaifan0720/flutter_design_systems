// What points at something on a screen that folds stands in the same half as
// that, held as a book and half open on a table.
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _panel = Key('panel'), _anchor = Key('anchor');

const _book = Size(951, 669), _table = Size(669, 951);
const _bookFold = Rect.fromLTWH(455.5, 0, 40, 669);
const _tableFold = Rect.fromLTWH(0, 455.5, 669, 40);

Widget _page(
  Widget child, {
  required Size size,
  required Rect fold,
  DisplayFeatureState state = DisplayFeatureState.postureHalfOpened,
  TextDirection direction = TextDirection.ltr,
}) => MediaQuery(
  data: MediaQueryData(
    size: size,
    displayFeatures: [
      DisplayFeature(bounds: fold, type: DisplayFeatureType.fold, state: state),
    ],
  ),
  child: Directionality(textDirection: direction, child: child),
);

Widget _navigator(Widget page) => Navigator(
  onGenerateRoute: (_) =>
      PageRouteBuilder<void>(pageBuilder: (_, _, _) => page),
);

Widget _at(Offset center, Widget child) => Stack(
  children: [
    Positioned.fromRect(
      rect: Rect.fromCenter(center: center, width: 60, height: 40),
      child: child,
    ),
  ],
);

const _here = SizedBox.expand(
  key: _anchor,
  child: ColoredBox(color: Color(0xFFDDDDDD)),
);

Widget _surface(Size size) => SizedBox(
  key: _panel,
  width: size.width,
  height: size.height,
  child: const ColoredBox(color: Color(0xFFEEEEEE)),
);

Widget _popover({
  RawPopoverPlacement placement = const RawPopoverPlacement(
    matchAnchorWidth: false,
  ),
  RawPopoverTrigger trigger = RawPopoverTrigger.press,
}) => RawPopover(
  placement: placement,
  trigger: trigger,
  hoverOpenDelay: Duration.zero,
  anchorBuilder: (context, anchor) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: trigger == RawPopoverTrigger.press ? anchor.toggle : null,
    child: _here,
  ),
  overlayBuilder: (context, info) => _surface(const Size(280, 180)),
);

Future<void> _tap(WidgetTester tester) => tester.tap(find.byKey(_anchor));

Future<void> _hover(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(mouse.removePointer);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(tester.getCenter(find.byKey(_anchor)));
  await tester.pump(const Duration(seconds: 1));
}

final _parts =
    <String, (Widget Function(), Future<void> Function(WidgetTester))>{
      'a popover': (_popover, _tap),
      'a popover beside its button': (
        () => _popover(
          placement: const RawPopoverPlacement(side: RawPopoverSide.end),
        ),
        _tap,
      ),
      'a popover that needs its whole size': (
        () => _popover(
          placement: const RawPopoverPlacement(
            matchAnchorWidth: false,
            fit: RawPopoverFit.whole,
          ),
        ),
        _tap,
      ),
      'a hover card': (
        () => _popover(trigger: RawPopoverTrigger.hover),
        _hover,
      ),
      'a context menu': (
        () => RawContextMenu(
          menuChildren: const [RawMenuEntry(label: 'Share')],
          itemBuilder: (context, entry, level, states) =>
              _surface(const Size(280, 180)),
          surfaceBuilder: (context, info, items) =>
              Column(mainAxisSize: MainAxisSize.min, children: items),
          child: _here,
        ),
        (tester) =>
            tester.tap(find.byKey(_anchor), buttons: kSecondaryMouseButton),
      ),
      'the list of a select': (
        () => RawSelect<String>(
          options: const ['Pear'],
          value: 'Pear',
          onChanged: (_) {},
          fieldBuilder: (context, field) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: field.toggle,
            child: _here,
          ),
          optionBuilder: (context, option, states) =>
              _surface(const Size(280, 180)),
        ),
        _tap,
      ),
      'a tooltip': (
        () => RawTooltipPlacement(
          builder: (context, position) => RawTooltip(
            semanticsTooltip: 'Share',
            positionDelegate: position,
            tooltipBuilder: (context, animation) =>
                _surface(const Size(280, 60)),
            child: _here,
          ),
        ),
        _hover,
      ),
      'the card of a tour': (
        () {
          final target = GlobalKey();
          return RawTour(
            steps: [RawTourStep(target: target)],
            step: 0,
            onStepChanged: (_) {},
            cardBuilder: (context, tour) => _surface(const Size(280, 180)),
            child: SizedBox.expand(key: target),
          );
        },
        (_) async {},
      ),
    };

void main() {
  void open(WidgetTester tester, Size size) {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
  }

  for (final MapEntry(key: name, value: (part, show)) in _parts.entries) {
    for (final (where, size, fold, at, half) in const [
      (
        'left of the fold of a book',
        _book,
        _bookFold,
        Offset(415, 320),
        Rect.fromLTRB(0, 0, 455.5, 669),
      ),
      (
        'right of it',
        _book,
        _bookFold,
        Offset(535, 320),
        Rect.fromLTRB(495.5, 0, 951, 669),
      ),
      (
        'over the fold on a table',
        _table,
        _tableFold,
        Offset(330, 420),
        Rect.fromLTRB(0, 0, 669, 455.5),
      ),
      (
        'under it',
        _table,
        _tableFold,
        Offset(330, 530),
        Rect.fromLTRB(0, 495.5, 669, 951),
      ),
    ]) {
      testWidgets('$name stands $where', (tester) async {
        open(tester, size);
        await tester.pumpWidget(
          _page(_navigator(_at(at, part())), size: size, fold: fold),
        );
        await show(tester);
        await tester.pumpAndSettle();
        final panel = tester.getRect(find.byKey(_panel));
        expect(half.expandToInclude(panel), half, reason: '$panel');
      });
    }
  }

  for (final (direction, half) in const [
    (TextDirection.ltr, Rect.fromLTRB(0, 0, 455.5, 669)),
    (TextDirection.rtl, Rect.fromLTRB(495.5, 0, 951, 669)),
  ]) {
    testWidgets('of a button in the middle of the fold it stands where '
        'reading starts, ${direction.name}', (tester) async {
      open(tester, _book);
      await tester.pumpWidget(
        _page(
          _navigator(_at(const Offset(475.5, 320), _popover())),
          size: _book,
          fold: _bookFold,
          direction: direction,
        ),
      );
      await _tap(tester);
      await tester.pumpAndSettle();
      final panel = tester.getRect(find.byKey(_panel));
      expect(half.expandToInclude(panel), half, reason: '$panel');
    });
  }

  for (final (where, size, fold, half) in const [
    ('where reading starts', _book, _bookFold, Rect.fromLTRB(0, 0, 455.5, 669)),
    ('in the upper half', _table, _tableFold, Rect.fromLTRB(0, 0, 669, 455.5)),
  ]) {
    testWidgets('the card of a tour that points at nothing stands $where, as a '
        'dialog', (tester) async {
      open(tester, size);
      await tester.pumpWidget(
        _page(
          _navigator(
            RawTour(
              steps: const [RawTourStep()],
              step: 0,
              onStepChanged: (_) {},
              cardBuilder: (context, tour) => _surface(const Size(280, 180)),
              child: const SizedBox.expand(),
            ),
          ),
          size: size,
          fold: fold,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getCenter(find.byKey(_panel)), half.center);
    });
  }

  testWidgets('on a screen that lies flat it goes over the fold', (
    tester,
  ) async {
    open(tester, _book);
    await tester.pumpWidget(
      _page(
        _navigator(_at(const Offset(415, 320), _popover())),
        size: _book,
        fold: const Rect.fromLTWH(475.5, 0, 0, 669),
        state: DisplayFeatureState.postureFlat,
      ),
    );
    await _tap(tester);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(_panel)).left, 385);
  });

  // Such as a sheet that darkens the page beside it, or a menu on glass of its
  // own shape: it is laid out over all of the screen and finds its half itself.
  for (final at in const [Offset(415, 320), Offset(535, 320)]) {
    testWidgets('one that is placed by its caller has both halves, ${at.dx}', (
      tester,
    ) async {
      open(tester, _book);
      Rect? bounds;
      await tester.pumpWidget(
        _page(
          _navigator(
            _at(
              at,
              RawPopover(
                placement: const RawPopoverPlacement(
                  matchAnchorWidth: false,
                  margin: 0,
                ),
                positionDelegate: (place) => (bounds = place.bounds).topLeft,
                anchorBuilder: (context, anchor) => GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: anchor.toggle,
                  child: _here,
                ),
                overlayBuilder: (context, info) =>
                    SizedBox.fromSize(key: _panel, size: info.maxSize),
              ),
            ),
          ),
          size: _book,
          fold: _bookFold,
        ),
      );
      await _tap(tester);
      await tester.pumpAndSettle();
      expect(bounds, Offset.zero & _book);
      expect(tester.getRect(find.byKey(_panel)), Offset.zero & _book);
    });
  }

  // A page beside a side bar has an overlay of its own, and the fold is at
  // another place in it.
  testWidgets('in an overlay that is a part of the screen', (tester) async {
    open(tester, _book);
    await tester.pumpWidget(
      _page(
        Row(
          children: [
            const SizedBox(width: 200),
            Expanded(
              child: _navigator(_at(const Offset(200, 320), _popover())),
            ),
          ],
        ),
        size: _book,
        fold: _bookFold,
      ),
    );
    await _tap(tester);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(_panel)).right, 447.5);
  });

  // A phone in a page, as documentation shows it.
  testWidgets('in an app that is shown in a frame', (tester) async {
    open(tester, const Size(475.5, 600));
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: FittedBox(
            child: SizedBox.fromSize(
              size: _book,
              child: _page(
                _navigator(_at(const Offset(415, 320), _popover())),
                size: _book,
                fold: _bookFold,
              ),
            ),
          ),
        ),
      ),
    );
    await _tap(tester);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(_panel)).right, 447.5 / 2);
  });
}
