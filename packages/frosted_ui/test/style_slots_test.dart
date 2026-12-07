// Every part honours its style as Material does (user, 12-01): an app's
// fixedSize, shape and depth, given on the part or through the theme, change
// what is drawn; a small box keeps a 40 target; right to left holds. Each
// test failed on 2.0.0's drawing before the parts read these slots.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';
import 'package:material_ui/material_ui.dart'
    show MaterialApp, Material, MaterialType;

const _part = ValueKey('part');

const _rounded12 = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(12)),
);

void _none() {}

void _ignore(Object? _) {}

Widget _app(
  Widget part, {
  TextDirection direction = TextDirection.ltr,
  FrostedThemeData? theme,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (context, app) => FrostedHost(
    theme: theme,
    brightness: Brightness.light,
    child: Directionality(textDirection: direction, child: app!),
  ),
  home: Material(
    type: MaterialType.transparency,
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: KeyedSubtree(key: _part, child: part),
      ),
    ),
  ),
);

Future<void> _show(
  WidgetTester tester,
  Widget part, {
  TextDirection direction = TextDirection.ltr,
  FrostedThemeData? theme,
}) async {
  tester.view.physicalSize = const Size(800, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(_app(part, direction: direction, theme: theme));
  await tester.pumpAndSettle();
}

// The faces drawn under [of] (the part when null), in tree order.
List<Element> _faces([Finder? of]) => find
    .descendant(
      of: of ?? find.byKey(_part),
      matching: find.byType(FrostedGlass),
    )
    .evaluate()
    .toList();

Size _sizeOf(Element e) => (e.renderObject! as RenderBox).size;

Size _firstFace(WidgetTester tester, [Finder? of]) => _sizeOf(_faces(of).first);

FrostedGlass _face([Finder? of]) => _faces(of).first.widget as FrostedGlass;

FrostedStyle _style({
  Size? fixedSize,
  Size? minimumSize,
  OutlinedBorder? shape,
  double? depth,
  Color? fill,
}) => FrostedStyle.from(
  fixedSize: fixedSize,
  minimumSize: minimumSize,
  shape: shape,
  depth: depth,
  backgroundColor: fill,
);

void main() {
  group(
    'choices: fixedSize and shape change the mark; the target stays 40',
    () {
      testWidgets('checkbox', (tester) async {
        await _show(
          tester,
          FrostedCheckbox(
            value: true,
            semanticLabel: 'Kept',
            onChanged: _ignore,
            style: _style(fixedSize: const Size.square(28), shape: _rounded12),
          ),
        );
        expect(_firstFace(tester), const Size.square(28));
        expect(_face().shape, _rounded12);
        await _show(
          tester,
          FrostedCheckbox(
            value: false,
            semanticLabel: 'Kept',
            onChanged: _ignore,
            style: _style(fixedSize: const Size.square(16)),
          ),
        );
        expect(_firstFace(tester), const Size.square(16));
        final target = tester.getSize(find.byType(FrostedCheckbox));
        expect(target.shortestSide, greaterThanOrEqualTo(40));
      });

      testWidgets('radio', (tester) async {
        await _show(
          tester,
          FrostedRadioGroup<String>(
            labelText: 'Plan',
            value: 'a',
            onChanged: _ignore,
            options: [
              FrostedRadio(
                'a',
                const Text('Free'),
                style: _style(
                  fixedSize: const Size.square(30),
                  shape: _rounded12,
                ),
              ),
            ],
          ),
        );
        final mark = find.byType(FrostedRadio<String>);
        expect(_firstFace(tester, mark), const Size.square(30));
        expect(_face(mark).shape, _rounded12);
      });

      testWidgets('switch', (tester) async {
        await _show(
          tester,
          FrostedSwitch(
            value: true,
            semanticLabel: 'Face ID',
            onChanged: _ignore,
            style: _style(fixedSize: const Size(36, 20)),
          ),
        );
        expect(_firstFace(tester), const Size(36, 20));
        final target = tester.getSize(find.byType(FrostedSwitch));
        expect(target.shortestSide, greaterThanOrEqualTo(40));
      });
    },
  );

  group('controls take a control height', () {
    testWidgets('button', (tester) async {
      await _show(
        tester,
        FrostedButton(
          onPressed: _none,
          style: _style(minimumSize: const Size(0, 40), shape: _rounded12),
          child: const Text('Review'),
        ),
      );
      expect(_firstFace(tester).height, 40);
      expect(_face().shape, _rounded12);
    });

    testWidgets('icon button: a small disc, a 40 target', (tester) async {
      await _show(
        tester,
        FrostedIconButton(
          const Icon(FrostedGlyphs.close),
          semanticLabel: 'Close',
          onPressed: _none,
          style: _style(fixedSize: const Size.square(28)),
        ),
      );
      expect(_firstFace(tester), const Size.square(28));
      final target = tester.getSize(find.byType(FrostedIconButton));
      expect(target.shortestSide, greaterThanOrEqualTo(40));
    });

    testWidgets('text field', (tester) async {
      await _show(
        tester,
        SizedBox(
          width: 320,
          child: FrostedTextField(
            labelText: 'Name',
            style: _style(fixedSize: const Size.fromHeight(44)),
          ),
        ),
      );
      expect(_firstFace(tester).height, 44);
    });

    testWidgets('chip', (tester) async {
      await _show(
        tester,
        FrostedChip(
          const Text('Vegetarian'),
          selected: true,
          onPressed: _none,
          style: _style(minimumSize: const Size(0, 28), shape: _rounded12),
        ),
      );
      expect(_firstFace(tester).height, 28);
      expect(_face().shape, _rounded12);
      final target = tester.getSize(find.byType(FrostedChip));
      expect(target.height, greaterThanOrEqualTo(40));
    });

    testWidgets('slider: the knob', (tester) async {
      await _show(
        tester,
        SizedBox(
          width: 300,
          child: FrostedSlider(
            value: .5,
            semanticLabel: 'Alert at',
            onChanged: _ignore,
            style: _style(fixedSize: const Size.square(30)),
          ),
        ),
      );
      expect(_faces().map(_sizeOf), contains(const Size.square(30)));
    });

    testWidgets('avatar', (tester) async {
      await _show(
        tester,
        FrostedAvatar('MH', style: _style(fixedSize: const Size.square(56))),
      );
      expect(_firstFace(tester), const Size.square(56));
    });
  });

  group('a part drawn on its own face takes the style on that face', () {
    testWidgets('tag: shape and fill on the tag, no plate round it', (
      tester,
    ) async {
      const fill = Color(0xFF2A6F4E);
      await _show(
        tester,
        FrostedTag(
          const Text('On track'),
          style: _style(shape: _rounded12, fill: fill),
        ),
      );
      // The tag's face takes them (the face it is drawn on, re-drawn).
      expect(
        _faces().map((e) => e.widget as FrostedGlass),
        contains(
          isA<FrostedGlass>()
              .having((f) => f.shape, 'shape', _rounded12)
              .having((f) => f.color, 'color', fill),
        ),
      );
      expect(
        find.descendant(
          of: find.byKey(_part),
          matching: find.byWidgetPredicate(
            (w) => w is DecoratedBox && w.decoration is ShapeDecoration,
          ),
        ),
        findsNothing,
      );
    });
  });

  testWidgets('a composition draws its own container in its style', (
    tester,
  ) async {
    const edge = BorderSide(width: 2, color: Color(0xFF2350A8));
    await _show(
      tester,
      SizedBox(
        width: 340,
        child: FrostedActionBar(
          label: const Text('Transfer'),
          onPressed: _none,
          style: FrostedStyle.from(shape: _rounded12, side: edge),
        ),
      ),
    );
    // The bar's own face is cut and edged as asked (the face re-drawn in
    // the style), with no plate round it.
    expect(
      _faces().map((e) => e.widget as FrostedGlass),
      contains(
        isA<FrostedGlass>()
            .having((f) => f.shape, 'shape', _rounded12)
            .having((f) => f.edge, 'edge', edge.color)
            .having((f) => f.edges, 'edges', const EdgeInsets.all(2)),
      ),
    );
    expect(
      find.descendant(
        of: find.byKey(_part),
        matching: find.byWidgetPredicate(
          (w) => w is DecoratedBox && w.decoration is ShapeDecoration,
        ),
      ),
      findsNothing,
    );
  });

  testWidgets('depth: 0 draws the face flat, 1 as designed', (tester) async {
    Future<List<BoxShadow>> shadowsAt(double? depth) async {
      await _show(
        tester,
        FrostedButton(
          onPressed: _none,
          style: depth == null ? null : _style(depth: depth),
          child: const Text('Review'),
        ),
      );
      return _face().shadows;
    }

    final designed = await shadowsAt(null);
    expect(designed, isNotEmpty);
    expect(await shadowsAt(1), designed);
    expect(await shadowsAt(0), isEmpty);
  });

  testWidgets('one app style through the theme reaches every part', (
    tester,
  ) async {
    final choices = _style(fixedSize: const Size.square(28), shape: _rounded12);
    final control = _style(minimumSize: const Size(0, 40), shape: _rounded12);
    final theme = FrostedThemeData.opal().copyWith(
      components: FrostedComponentThemes(
        checkbox: choices,
        radio: choices,
        switchTheme: _style(fixedSize: const Size(44, 24)),
        button: control,
        chip: control,
        textField: _style(fixedSize: const Size.fromHeight(40)),
      ),
    );
    await _show(
      tester,
      const SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            FrostedCheckbox(
              value: true,
              semanticLabel: 'Kept',
              onChanged: _ignore,
            ),
            FrostedRadioGroup<String>(
              labelText: 'Plan',
              value: 'a',
              onChanged: _ignore,
              options: [FrostedRadio('a', Text('Free'))],
            ),
            FrostedSwitch(
              value: true,
              semanticLabel: 'Face ID',
              onChanged: _ignore,
            ),
            FrostedButton(onPressed: _none, child: Text('Review')),
            FrostedChip(Text('Vegetarian'), onPressed: _none),
            FrostedTextField(labelText: 'Name'),
          ],
        ),
      ),
      theme: theme,
    );
    expect(
      _firstFace(tester, find.byType(FrostedCheckbox)),
      const Size.square(28),
    );
    expect(
      _firstFace(tester, find.byType(FrostedRadio<String>)),
      const Size.square(28),
    );
    expect(_firstFace(tester, find.byType(FrostedSwitch)), const Size(44, 24));
    expect(_firstFace(tester, find.byType(FrostedButton)).height, 40);
    expect(_face(find.byType(FrostedButton)).shape, _rounded12);
    expect(_firstFace(tester, find.byType(FrostedChip)).height, 40);
    expect(_firstFace(tester, find.byType(FrostedTextField)).height, 40);
  });

  group('right to left holds', () {
    testWidgets('a styled switch keeps its size, its knob at the start', (
      tester,
    ) async {
      await _show(
        tester,
        FrostedSwitch(
          value: false,
          semanticLabel: 'Face ID',
          onChanged: _ignore,
          style: _style(fixedSize: const Size(60, 30)),
        ),
        direction: TextDirection.rtl,
      );
      final faces = _faces(find.byType(FrostedSwitch));
      final track = faces.first.renderObject! as RenderBox;
      expect(track.size, const Size(60, 30));
      final knob = faces
          .map((e) => e.renderObject! as RenderBox)
          .firstWhere((b) => b.size.width < 30 && b.size.height < 30);
      final trackMid = track.localToGlobal(track.size.center(Offset.zero)).dx;
      final knobMid = knob.localToGlobal(knob.size.center(Offset.zero)).dx;
      // Off, the knob stands at the start: the right, right to left.
      expect(knobMid, greaterThan(trackMid));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a styled checkbox keeps its size', (tester) async {
      await _show(
        tester,
        FrostedCheckbox(
          value: true,
          semanticLabel: 'Kept',
          onChanged: _ignore,
          style: _style(fixedSize: const Size.square(28), shape: _rounded12),
        ),
        direction: TextDirection.rtl,
      );
      expect(_firstFace(tester), const Size.square(28));
      expect(tester.takeException(), isNull);
    });
  });
}
