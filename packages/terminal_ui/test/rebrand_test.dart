// An app makes Terminal its own through the theme and the styles alone, past Terminal's laws where it chooses: its
// palette, a monospace face of its own on a smaller grid, round outlines and lines on parts Terminal draws in brackets
// and cells (buttons, fields, chips, toggle bands, panes), a shade under a pane, smaller tap floors, glyphs of its own,
// a quicker screen change and a token of its own; one button takes a style's fixed size and alignment. Each is read
// back where it draws, and the rebranded page is shot at a phone's width and a desk's, by day and by night, for the
// rebrand sheet (test/goldens/rebrand).
// ignore_for_file: avoid_relative_lib_imports
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_parts.dart';

import '../example/lib/presets/preset_page.dart';
import 'faces.dart';

// A token of the app's own, carried on the theme.
@immutable
class _Brand extends RawThemeExtension<_Brand> {
  const _Brand(this.stamp);

  final Color stamp;

  @override
  _Brand copyWith({Color? stamp}) => _Brand(stamp ?? this.stamp);

  @override
  _Brand lerp(_Brand? other, double t) =>
      other == null ? this : _Brand(Color.lerp(stamp, other.stamp, t)!);
}

const _colours = RawNamedPalette(
  id: 'lighthouse',
  label: 'Lighthouse',
  swatches: [Color(0xFFB4442A), Color(0xFFFFF7F0)],
  darkSwatches: [Color(0xFFFF9A7A), Color(0xFF1A1210)],
);

// The app's own monospace face (here Liberation Mono, which the test loads).
// Terminal's face stands in for a glyph it lacks.
const _face = TermFace(
  family: 'LiberationMono',
  advance: 0.6,
  package: 'terminal_ui',
  fallback: ['JetBrainsMono'],
);

const OutlinedBorder _round = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(8)),
);

const _shade = [
  BoxShadow(color: Color(0x33000000), offset: Offset(0, 6), blurRadius: 16),
];

// Lighthouse: the app's brick red, its own face on 14 by 22, round outlines on
// the parts, a shaded pane, smaller floors and its own check.
TermThemeData lighthouse(Brightness brightness) {
  final base = TermThemeData.fromPalette(_colours, brightness);
  final side = BorderSide(color: base.rule, width: 1.5);
  return base.copyWith(
    face: _face,
    grid: const TermGrid(fontSize: 14, lineHeight: 22),
    tapTargets: const RawTapTargets(
      touch: Size.square(32),
      pointer: Size.square(20),
    ),
    glyphs: TermGlyphs.standard.copyWith(check: '•', chevronEnd: '»'),
    motion: TermMotion.standard.copyWith(
      screen: const Duration(milliseconds: 60),
    ),
    extensions: RawThemeExtensions([const _Brand(Color(0xFFB4442A))]),
    buttonStyle: TermStyle.from(
      shape: _round,
      side: side,
      minimumSize: const Size(0, 36),
    ),
    filledButtonStyle: TermStyle.from(
      shape: _round,
      minimumSize: const Size(0, 36),
    ),
    textFieldStyle: TermStyle.from(shape: _round, side: side),
    chipStyle: TermStyle.from(shape: const StadiumBorder(), side: side),
    toggleGroupStyle: TermStyle.from(shape: _round, side: side),
    paneStyle: TermStyle.from(shape: _round, side: side, shadows: _shade),
    tagStyle: TermStyle.from(shape: const StadiumBorder()),
  );
}

Widget _app(Widget home, {Brightness brightness = Brightness.light}) => TermApp(
  debugShowCheckedModeBanner: false,
  theme: lighthouse(Brightness.light),
  darkTheme: lighthouse(Brightness.dark),
  brightness: brightness,
  home: home,
);

// One button wearing a style's fixed size and alignment.
final _slotted = TermStyle.from(
  fixedSize: const Size(220, 44),
  alignment: AlignmentDirectional.centerStart,
);

const _shot = Key('shot');

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens/rebrand').existsSync();

void main() {
  setUpAll(loadFaces);

  test('the theme holds every knob the app set, and lerps them', () {
    final day = lighthouse(Brightness.light);
    final night = lighthouse(Brightness.dark);
    expect(day.face, _face);
    expect(day.grid.cellWidth, closeTo(14 * 0.6, 1e-9));
    expect(day.grid.lineHeight, 22);
    expect(day.glyphs.check, '•');
    expect(day.glyphs.close, TermGlyphs.standard.close);
    expect(day.tapTargets?.touch, const Size.square(32));
    expect(day.motion.screen, const Duration(milliseconds: 60));
    expect(day.extension<_Brand>()?.stamp, const Color(0xFFB4442A));
    expect(day.copyWith(), day);
    final half = TermThemeData.lerp(day, night, .5);
    expect(half.extension<_Brand>(), isNotNull);
    expect(half.tapTargets?.touch, const Size.square(32));
    expect(half.face, _face);
  });

  testWidgets("the app's check stands in a chosen chip", (tester) async {
    await tester.pumpWidget(
      _app(
        TermScreen(
          title: const Text('runs'),
          body: TermChip(
            label: const Text('failed'),
            selected: true,
            onSelected: (_) {},
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().contains('• failed'),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("a button wears a style's fixed size and alignment", (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        TermScreen(
          title: const Text('runs'),
          body: Align(
            alignment: AlignmentDirectional.topStart,
            child: TermButton(
              label: const Text('go'),
              onPressed: () {},
              style: _slotted,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    final face = tester.getRect(
      find
          .descendant(
            of: find.byType(TermButton),
            matching: find.byWidgetPredicate(
              (w) => w is CustomPaint && w.painter != null,
            ),
          )
          .first,
    );
    expect(face.size, const Size(220, 44));
    // Its words stand at the start of the face, not in its middle.
    final words = tester.getRect(find.text('go'));
    expect(words.left - face.left, lessThan(face.width / 4));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("a pane casts its style's shade; a check takes the app's floor", (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 300);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        TermScreen(
          title: const Text('runs'),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The pane on the page's ground, with room for its shade.
              RepaintBoundary(
                key: _shot,
                child: ColoredBox(
                  color: lighthouse(Brightness.light).background,
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: SizedBox(
                      height: 90,
                      child: TermPane(child: SizedBox.expand()),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TermCheckbox(
                value: true,
                onChanged: (_) {},
                label: const Text('dry run'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    final shot = tester.getRect(find.byKey(_shot));
    final pane = tester.getRect(find.byType(TermPane)).shift(-shot.topLeft);
    final image = (await tester.runAsync(
      () => captureImage(tester.element(find.byKey(_shot))),
    ))!;
    final bytes = (await tester.runAsync(image.toByteData))!;
    final width = image.width;
    image.dispose();
    Color at(Offset p) {
      final i = (p.dy.round() * width + p.dx.round()) * 4;
      return Color.fromARGB(
        bytes.getUint8(i + 3),
        bytes.getUint8(i),
        bytes.getUint8(i + 1),
        bytes.getUint8(i + 2),
      );
    }

    final ground = lighthouse(Brightness.light).background;
    // Inside the pane: the ground, no shade through it.
    expect(at(pane.center), ground);
    // Just under its line (drawn through the middle of its last line of
    // cells): darker than the ground.
    final line = pane.bottom - lighthouse(Brightness.light).grid.lineHeight / 2;
    final under = at(Offset(pane.center.dx, line + 5));
    expect(under.computeLuminance(), lessThan(ground.computeLuminance()));
    // The box is a line tall; its press is the app's 32, not Terminal's 40.
    expect(tester.getSize(find.byType(TermCheckbox)).height, 32);
    await tester.pumpWidget(const SizedBox());
  });

  for (final b in Brightness.values) {
    final mode = b == Brightness.light ? 'day' : 'night';
    for (final (width, height) in const [(390.0, 1100.0), (1440.0, 600.0)]) {
      testWidgets(
        'Lighthouse by $mode at ${width.toInt()}: the rebrand sheet',
        (tester) async {
          tester.view.devicePixelRatio = 2;
          tester.view.physicalSize = Size(width * 2, height * 2);
          addTearDown(tester.view.reset);
          await tester.pumpWidget(_app(const PresetPage(), brightness: b));
          await tester.pump(const Duration(milliseconds: 800));
          await tester.pump();
          expect(tester.takeException(), isNull);
          if (!_recorded) return;
          await expectLater(
            find.byType(TermApp),
            matchesGoldenFile(
              'goldens/rebrand/lighthouse_${mode}_${width.toInt()}.png',
            ),
          );
        },
        tags: const ['goldens'],
      );
    }
    testWidgets(
      'Lighthouse by $mode: the slotted button, a shaded pane, a field and a notice',
      (tester) async {
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = const Size(780, 900);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _app(
            TermScreen(
              title: const Text('lighthouse'),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 24,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TermButton.filled(
                      label: const Text('book a slot'),
                      onPressed: () {},
                      style: _slotted,
                    ),
                  ),
                  TermPane(
                    title: const Text('berth 14'),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [
                        const TermTextField(
                          labelText: 'boat name',
                          hintText: 'as on the hull',
                        ),
                        Wrap(
                          spacing: 12,
                          children: [
                            TermChip(
                              label: const Text('moored'),
                              selected: true,
                              onSelected: (_) {},
                            ),
                            TermChip(
                              label: const Text('away'),
                              selected: false,
                              onSelected: (_) {},
                            ),
                          ],
                        ),
                        TermToggleGroup<String>(
                          options: const ['day', 'week'],
                          selected: const {'day'},
                          onSelectionChanged: (_) {},
                          labelOf: (v) => v,
                        ),
                      ],
                    ),
                  ),
                  const TermBanner(
                    tone: TermTone.warning,
                    message: Text('the slipway closes at 18:00 on sundays'),
                  ),
                ],
              ),
            ),
            brightness: b,
          ),
        );
        await tester.pump(const Duration(milliseconds: 800));
        await tester.pump();
        expect(tester.takeException(), isNull);
        if (!_recorded) return;
        await expectLater(
          find.byType(TermApp),
          matchesGoldenFile('goldens/rebrand/parts_$mode.png'),
        );
      },
      tags: const ['goldens'],
    );
  }
}
