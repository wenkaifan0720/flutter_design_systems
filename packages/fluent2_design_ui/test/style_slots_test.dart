// An app's sizes, shapes and sides reach every control family: a fixed
// size and a shape change the drawing, a small control keeps its tap
// target, right to left holds, an inner face stays concentric with its
// outline, and an error or a disabled state keeps its own colour on an
// app's plain side.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawCornerBorder;
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/components/button/button.dart'
    show Fluent2ButtonBox;
import 'package:fluent2_design_ui/src/fluent2_design/components/input/field_core.dart'
    show Fluent2FieldFrame;

const _shot = ValueKey('shot');
const _plain = Color(0xFF00AA00);

// Fluent 2's theme with no host: ui_core's own tap targets, as an app that
// mounts the theme alone has.
Widget _app(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    WidgetsApp(
      debugShowCheckedModeBanner: false,
      color: const Color(0xFF000000),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, page) => Fluent2Theme(
        data: Fluent2ThemeData.lapis(),
        child: Directionality(textDirection: direction, child: page!),
      ),
      home: Align(
        alignment: AlignmentDirectional.topStart,
        child: RepaintBoundary(
          key: _shot,
          child: Padding(padding: const EdgeInsets.all(10), child: child),
        ),
      ),
    );

Fluent2Style _fixed(Size size) =>
    Fluent2Style(fixedSize: WidgetStatePropertyAll(size));

// A box under [of] laid out exactly [size] (a Container's width and height).
Finder _box(Finder of, Size size) => find.descendant(
  of: of,
  matching: find.byWidgetPredicate(
    (w) =>
        (w is Container && w.constraints == BoxConstraints.tight(size)) ||
        (w is AnimatedContainer && w.constraints == BoxConstraints.tight(size)),
  ),
);

// The columns, from 2 outside [face]'s start edge to 4 inside it, on its
// middle line, whose colour is [ink]'s hue (each channel within 40).
Future<int> _columns(WidgetTester t, Finder face, Color ink) async {
  final boundary = t.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  final origin = t.getTopLeft(find.byKey(_shot));
  final rect = t.getRect(face).shift(-origin);
  final image = (await t.runAsync(() => boundary.toImage()))!;
  final data = (await t.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final y = rect.center.dy.floor();
  var count = 0;
  for (var x = rect.left.floor() - 2; x < rect.left.floor() + 4; x++) {
    final i = (y * image.width + x) * 4;
    final (r, g, b) = (
      data.getUint8(i),
      data.getUint8(i + 1),
      data.getUint8(i + 2),
    );
    if ((r - (ink.r * 255)).abs() < 40 &&
        (g - (ink.g * 255)).abs() < 40 &&
        (b - (ink.b * 255)).abs() < 40) {
      count++;
    }
  }
  image.dispose();
  return count;
}

void main() {
  group("an app's sizes and shapes draw", () {
    testWidgets('a button stands at its fixed size, its target the floor', (
      t,
    ) async {
      await t.pumpWidget(
        _app(
          Fluent2Button(
            onPressed: () {},
            style: _fixed(const Size(140, 28)),
            child: const Text('Save'),
          ),
        ),
      );
      expect(t.getSize(find.byType(Fluent2ButtonBox)), const Size(140, 28));
      expect(
        t.getSize(find.byType(Fluent2Button)).height,
        greaterThanOrEqualTo(40),
      );
    });

    testWidgets("a check box's box takes the fixed size", (t) async {
      await t.pumpWidget(
        _app(
          Fluent2Checkbox(
            value: true,
            semanticLabel: 'Notify',
            onChanged: (_) {},
            style: _fixed(const Size.square(28)),
          ),
        ),
      );
      expect(
        _box(find.byType(Fluent2Checkbox), const Size.square(28)),
        findsOneWidget,
      );
    });

    testWidgets(
      'a small check box keeps a 40 target; tapTargetSize raises it',
      (t) async {
        await t.pumpWidget(
          _app(
            Fluent2Checkbox(
              value: true,
              semanticLabel: 'Notify',
              onChanged: (_) {},
              style: _fixed(const Size.square(12)),
            ),
          ),
        );
        final small = t.getSize(find.byType(Fluent2Checkbox));
        expect(small.width, greaterThanOrEqualTo(40));
        expect(small.height, greaterThanOrEqualTo(40));
        await t.pumpWidget(
          _app(
            Fluent2Checkbox(
              value: true,
              semanticLabel: 'Notify',
              onChanged: (_) {},
              style: const Fluent2Style(tapTargetSize: Size.square(56)),
            ),
          ),
        );
        final raised = t.getSize(find.byType(Fluent2Checkbox));
        expect(raised.width, greaterThanOrEqualTo(56));
        expect(raised.height, greaterThanOrEqualTo(56));
      },
    );

    testWidgets('right to left, a sized box stands on the start', (t) async {
      Future<(Rect, Rect)> rects(TextDirection direction) async {
        await t.pumpWidget(
          _app(
            Fluent2Checkbox(
              value: true,
              semanticLabel: 'Notify',
              onChanged: (_) {},
              style: _fixed(const Size.square(16)),
            ),
            direction: direction,
          ),
        );
        final face = _box(find.byType(Fluent2Checkbox), const Size.square(16));
        return (t.getRect(face), t.getRect(find.byType(Fluent2Checkbox)));
      }

      final (ltrFace, ltrTarget) = await rects(TextDirection.ltr);
      final (rtlFace, rtlTarget) = await rects(TextDirection.rtl);
      expect(
        rtlTarget.right - rtlFace.right,
        moreOrLessEquals(ltrFace.left - ltrTarget.left),
      );
      expect(rtlFace.size, ltrFace.size);
    });

    testWidgets("a switch's track takes the fixed size, its thumb concentric", (
      t,
    ) async {
      final shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
      );
      await t.pumpWidget(
        _app(
          Fluent2Switch(
            value: true,
            semanticLabel: 'Away',
            onChanged: (_) {},
            style: Fluent2Style(
              fixedSize: const WidgetStatePropertyAll(Size(56, 28)),
              shape: WidgetStatePropertyAll(shape),
            ),
          ),
        ),
      );
      final track = _box(find.byType(Fluent2Switch), const Size(56, 28));
      expect(track, findsWidgets);
      final thumb = find.descendant(
        of: track.first,
        matching: find.byWidgetPredicate(
          (w) => w is Container && w.decoration is ShapeDecoration,
        ),
      );
      final inner = t.getSize(thumb.last).height;
      final drawn =
          (t.widget<Container>(thumb.last).decoration! as ShapeDecoration)
              .shape;
      expect(
        drawn,
        RawCornerBorder.maybeFrom(shape)!
            .inset(EdgeInsets.all((28 - inner) / 2)),
      );
    });

    testWidgets('a tag stands at the fixed height', (t) async {
      await t.pumpWidget(
        _app(
          Fluent2Tag(
            const Text('Launch'),
            style: _fixed(const Size(double.infinity, 28)),
          ),
        ),
      );
      expect(t.getSize(find.byType(Fluent2Tag)).height, 28);
    });

    testWidgets("a tab takes the app's shape", (t) async {
      final shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      );
      await t.pumpWidget(
        _app(
          Fluent2TabList(
            tabs: const [Text('Chat'), Text('Files')],
            selectedIndex: 0,
            onChanged: (_) {},
            style: Fluent2Style(shape: WidgetStatePropertyAll(shape)),
          ),
        ),
      );
      final shapes = t
          .widgetList<Container>(
            find.descendant(
              of: find.byType(Fluent2TabList),
              matching: find.byType(Container),
            ),
          )
          .map((c) => c.decoration)
          .whereType<ShapeDecoration>()
          .map((d) => d.shape);
      expect(shapes, contains(shape.copyWith(side: BorderSide.none)));
    });

    testWidgets("a segmented strip draws the app's side", (t) async {
      await t.pumpWidget(
        _app(
          Fluent2SegmentedButton<String>(
            semanticLabel: 'Calendar view',
            segments: const [
              Fluent2ButtonSegment('day', 'Day'),
              Fluent2ButtonSegment('week', 'Week'),
            ],
            value: 'day',
            onChanged: (_) {},
            style: const Fluent2Style(
              side: WidgetStatePropertyAll(BorderSide(color: _plain, width: 2)),
            ),
          ),
        ),
      );
      final rims = t
          .widgetList<Container>(
            find.descendant(
              of: find.byType(Fluent2SegmentedButton<String>),
              matching: find.byType(Container),
            ),
          )
          .map((c) => c.decoration)
          .whereType<BoxDecoration>()
          .map((d) => d.border)
          .whereType<Border>();
      expect(rims, contains(Border.all(color: _plain, width: 2)));
    });

    testWidgets('a slider, an avatar and a field take the fixed size', (
      t,
    ) async {
      await t.pumpWidget(
        _app(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Fluent2Slider(
                semanticLabel: 'Volume',
                value: 0.5,
                onChanged: (_) {},
                style: _fixed(const Size(200, double.infinity)),
              ),
              Fluent2Avatar(
                name: 'Ines Duarte',
                style: _fixed(const Size.square(28)),
              ),
              Fluent2TextField(
                semanticLabel: 'Project name',
                onChanged: (_) {},
                style: _fixed(const Size(200, double.infinity)),
              ),
            ],
          ),
        ),
      );
      expect(t.getSize(find.byType(Fluent2Slider)).width, 200);
      expect(t.getSize(find.byType(Fluent2Avatar)), const Size.square(28));
      expect(t.getSize(find.byType(Fluent2FieldFrame)).width, 200);
    });
  });

  group('a state keeps its colour on an app side', () {
    const plainSide = Fluent2Style(
      side: WidgetStatePropertyAll(BorderSide(color: _plain, width: 2)),
    );

    testWidgets('an invalid field draws its error colour at 2 px', (t) async {
      await t.pumpWidget(
        _app(
          SizedBox(
            width: 240,
            child: Fluent2TextField(
              semanticLabel: 'Project name',
              invalid: true,
              onChanged: (_) {},
              style: plainSide,
            ),
          ),
        ),
      );
      final frame = find.byType(Fluent2FieldFrame);
      final error = Fluent2ThemeData.lapis().sharedColors.paletteRedBorder2;
      expect(await _columns(t, frame, _plain), 0);
      expect(await _columns(t, frame, error), 2);
    });

    testWidgets('a disabled button keeps its own rim colour at 2 px', (
      t,
    ) async {
      await t.pumpWidget(
        _app(
          const Fluent2Button(
            onPressed: null,
            style: plainSide,
            child: Text('Save'),
          ),
        ),
      );
      final face = find.byType(Fluent2ButtonBox);
      expect(await _columns(t, face, _plain), 0);
    });

    testWidgets("a state the app styles takes the app's colour", (t) async {
      final own = Fluent2Style(
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.error)
              ? const BorderSide(color: _plain, width: 2)
              : const BorderSide(width: 2),
        ),
      );
      await t.pumpWidget(
        _app(
          SizedBox(
            width: 240,
            child: Fluent2TextField(
              semanticLabel: 'Project name',
              invalid: true,
              onChanged: (_) {},
              style: own,
            ),
          ),
        ),
      );
      expect(await _columns(t, find.byType(Fluent2FieldFrame), _plain), 2);
    });
  });
}
