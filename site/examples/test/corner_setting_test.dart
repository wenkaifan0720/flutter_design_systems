// The corner radius under Adjust reaches every control of every design system
// that has it, in each of its styles: at its least nothing with corners is as
// round as at the style's own, and at its most nothing is less round. A pill and
// a round button go along. What is round by nature stays as it is (_byNature),
// and so do the few parts of one design system that _kept names.
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:design_system_examples/generated/cornered.dart';
import 'package:design_system_examples/look_settings.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import '../../study/stint_core/test/support/screen.dart' show heard, placeOf;

/// The widgets whose shape says what they are, by the end of their name.
final _byNature = RegExp(
  '(Avatar|Icon|Radio|Steps|Switch|Slider|Progress|ProgressBar|ProgressIndicator|Meter'
  '|Spinner|Chart|Sparkline|PageDots|SoundBars)\$',
);

/// The painter of the photos some examples show.
const _photo = '_Hills';

/// The component whose discs are the knobs on its colours, as a slider's.
const _knobs = 'color-picker';

/// The round parts that stay so in one design system, by the name of the widget
/// they are part of or of the painter that draws them, and why.
const _kept = {
  'cyberdeck': {'CyberdeckTopTrimPainter': 'the trim along the top of a page'},
  'comic': {
    '_DayRules': 'the lines between the days, drawn with a pen',
    'ComicBalloon': 'a speech balloon, an oval',
    'ComicSlideToConfirm': "a slider's knob, larger, in a square track at rest",
  },
  'fluent2': {'_HandlePainter': 'the handle at the caret, for a finger'},
  'frosted': {
    '_GroundPainter': 'the lights in the picture a media part paints itself',
  },
  'neumorphism': {
    '_GlyphArt': 'a dish in the picture a media part makes of a sign',
  },
  'streamline': {
    'LatchFace': 'the light of the lamp in a latch',
    'StreamlineSlideToConfirm': "a slider's knurled knob and its groove",
    '_Lamp': 'a lamp and its light',
  },
  'studio': {'StudioColorPicker': 'the lamp that shows the colour chosen'},
};

/// The least corner a design system draws: Neumorphism's faces are no sharper,
/// and the line of a comic's pen wanders as far as a corner of 7 is cut.
const _least = {'comic': 7.0, 'neumorphism': 6.0};

/// The components of which an example shows more once it is pressed: a list, a
/// menu, a panel.
const _opened = {
  'action-sheet',
  'bottom-sheet',
  'combobox',
  'date-picker',
  'dialog',
  'image-viewer',
  'menu',
  'menu-bar',
  'popover',
  'select',
  'side-sheet',
  'split-button',
  'time-picker',
  'toast',
  'tour',
};

void main() {
  for (final MapEntry(key: id, value: look) in corneredExamples.entries) {
    final settings = lookSettings[id]!;
    final setting = settings.settings.all.firstWhere(
      (setting) => setting.id == 'corner' || setting.id == 'cut',
    ) as LookSlider<Object?>;
    final least = setting.values.first, most = setting.values.last;
    for (final style in settings.styles) {
      // Without semantics: only a press asks for them, by itself.
      testWidgets('$id, $style: the corner radius reaches every control', (
        tester,
      ) async {
        tester.view
          ..physicalSize = const Size(900, 1000)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        final own = settings.values(style)[setting.id]!;
        // What the setting asks for at its least: this corner, and round ends
        // as far from half of the tallest control as it is from the style's own.
        final asked = double.parse(least);
        final roundEnd = 24 * asked / double.parse(own);
        final wrong = <String>{};
        final shown = <String>{};
        // One app for all of them, as a reader has it: the corners change while it runs.
        final navigator = GlobalKey<NavigatorState>();
        for (final MapEntry(key: route, value: example)
            in look.examples.entries) {
          final component = route.split('/').first;
          // Of a component's examples the default shows all, a preset one.
          if (!shown.add(component) && style != 'default') continue;

          final opens = _opened.contains(component);
          Future<List<_Shape>> at(String value) async {
            // What has opened stands over the page until the app is gone.
            if (opens) await _close(tester);
            await tester.pumpWidget(
              LookAdjustments(
                values: {if (value != own) setting.id: value},
                child: look.wrapTheme(
                  Brightness.light,
                  style,
                  null,
                  navigator,
                  (_, child) => child!,
                  _Example(example, key: ValueKey(route)),
                ),
              ),
            );
            await _rest(tester);
            if (opens) await _press(tester);
            return _drawn(tester);
          }

          bool stays(_Shape shape) =>
              shape.stays(id) || component == _knobs && shape.isKnob;
          final before = await at(own);
          if (own != least) {
            final now = await at(least);
            for (final shape in now) {
              if (shape.radius <= math.max(asked + 1, _least[id] ?? 0) ||
                  shape.isPill && shape.radius <= roundEnd + .6 ||
                  shape.isRound(now, roundEnd)) {
                continue;
              }
              final was = shape.radiiIn(before);
              if (was != null &&
                  shape.reach > was.most - .2 &&
                  !shape.isLight(now) &&
                  !stays(shape)) {
                wrong.add('$route at $least: $shape');
              }
            }
          }
          // A corner a style fixes shows at the least; the default is held to
          // both ends, and so is a tick box, which is no radio.
          final ticks = component.startsWith('checkbox');
          if (own != most && (own == least || style == 'default' || ticks)) {
            for (final shape in await at(most)) {
              final was = shape.radiiIn(before);
              if (ticks &&
                  shape.isPill &&
                  was != null &&
                  was.most < shape.reach - .6) {
                wrong.add('$route at $most: $shape, a tick box');
              }
              if (was != null &&
                  shape.reach < was.least - .6 &&
                  !stays(shape)) {
                wrong.add('$route at $most: $shape, was ${was.least.round()}');
              }
            }
          }
          if (opens) await _close(tester);
        }
        await _close(tester);
        expect(wrong, isEmpty);
      }, semanticsEnabled: false);
    }
  }
}

Future<void> _rest(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Presses the first control on the page.
Future<void> _press(WidgetTester tester) async {
  final hearing = tester.ensureSemantics();
  await tester.pump();
  for (final node in heard(tester)) {
    if (node.getSemanticsData().hasAction(SemanticsAction.tap)) {
      await tester.tapAt(placeOf(node).center);
      break;
    }
  }
  hearing.dispose();
  await _rest(tester);
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

/// One example in the middle of the page.
class _Example extends StatelessWidget {
  const _Example(this.builder, {super.key});

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(width: 560, child: Builder(builder: builder)),
  );
}

/// What is on the page, each shape with its corners.
List<_Shape> _drawn(WidgetTester tester) {
  final canvas = _Corners();
  tester.binding.renderViews.single.visitChildren(
    (child) => _Painting(canvas).paintChild(child, Offset.zero),
  );
  return canvas.shapes;
}

/// A shape with corners that is drawn, and the widget that draws it.
class _Shape {
  const _Shape(this.rect, this.reach, this.creator);

  final Rect rect;

  /// Of its roundest corner, at most half its shorter side.
  double get radius => math.min(reach, rect.shortestSide / 2);

  /// How far that corner goes: a path's straight cut, whose ends meet in a
  /// point, may go further than a round one can.
  final double reach;

  final Element? creator;

  bool get isPill => radius > rect.shortestSide / 2 - .6;

  /// Round, or as good as: a disc in the corner style of its scale.
  bool get isDisc =>
      (rect.width - rect.height).abs() < .6 && radius > rect.width * .44;

  bool get isKnob => isDisc && rect.width < 28;

  /// The radius the same shape has in [others], from the least to the most of
  /// those as large as it in its place. Null where there is none.
  ({double least, double most})? radiiIn(List<_Shape> others) {
    final same = [
      for (final other in others)
        if ((other.rect.width - rect.width).abs() < 3 &&
            (other.rect.height - rect.height).abs() < 3 &&
            (other.rect.center - rect.center).distance < 12)
          other.reach,
    ];
    return same.isEmpty
        ? null
        : (least: same.reduce(math.min), most: same.reduce(math.max));
  }

  /// Whether it is a line that runs round one of [others] that has a round end
  /// of at most [roundEnd], as far outside its corners as outside its sides.
  bool isRound(List<_Shape> others, double roundEnd) => others.any((other) {
    final by = (rect.height - other.rect.height) / 2;
    return by > .4 &&
        by <= 6 &&
        (rect.width - other.rect.width - 2 * by).abs() < .6 &&
        (rect.center - other.rect.center).distance < .6 &&
        other.radius <= roundEnd &&
        radius <= other.radius + by + .6;
  });

  /// Whether it is a light on a face, or its shaded foot: what draws it draws
  /// one of [others] too that is twice as high.
  bool isLight(List<_Shape> others) => others.any(
    (other) =>
        identical(other.creator, creator) &&
        other.rect.height > rect.height * 1.8,
  );

  /// Whether it keeps its corners in the design system [look], or belongs to
  /// none: a picture an example paints.
  bool stays(String look) {
    final names = _names;
    return !names.any(_public.hasMatch) ||
        names.contains(_photo) ||
        names.any(
          (name) =>
              _byNature.hasMatch(name) ||
              (isPill || isDisc) && (_kept[look]?.containsKey(name) ?? false),
        );
  }

  /// The painter that draws it, and the widgets it is part of, itself first, up
  /// to the example.
  List<String> get _names {
    final names = <String>[
      if (creator?.widget case final CustomPaint paint) ...[
        '${paint.painter.runtimeType}',
        '${paint.foregroundPainter.runtimeType}',
      ],
    ];
    void add(Element element) =>
        names.add('${element.widget.runtimeType}'.split('<').first);
    if (creator case final creator?) {
      add(creator);
      creator.visitAncestorElements((element) {
        if (element.widget is _Example) return false;
        add(element);
        return true;
      });
    }
    return names;
  }

  @override
  String toString() =>
      '${rect.width.round()} x ${rect.height.round()} with corners of '
      '${radius.toStringAsFixed(1)} in '
      '${_names.where(_public.hasMatch).take(3).join(', ')}';
}

/// A design system's own widgets, not Flutter's.
final _public = RegExp(
  '^(Ant|Appliance|Brutal|Civic|Clay|Comic|Cyberdeck|Fluent|Frosted|Gloss'
  '|Hologram|Keycap|Lacquer|Minimal|Neumorphic|Polariscope|Streamline|Studio)',
);

class _Painting extends TestRecordingPaintingContext {
  _Painting(this.corners) : super(corners);

  final _Corners corners;

  @override
  void paintChild(RenderObject child, Offset offset) {
    final before = corners.creator;
    if (child.debugCreator case final DebugCreator creator) {
      corners.creator = creator.element;
    }
    child.paint(this, offset);
    corners.creator = before;
  }

  // A part drawn through a colour filter, out of use say, which the recorder of
  // flutter_test leaves out.
  @override
  ColorFilterLayer pushColorFilter(
    Offset offset,
    ColorFilter colorFilter,
    PaintingContextCallback painter, {
    ColorFilterLayer? oldLayer,
  }) {
    painter(this, offset);
    return oldLayer ?? ColorFilterLayer();
  }
}

/// Reads the corners of what is drawn on it. A shape of 12 or less, a sign, a
/// mark or a dot, is left out.
class _Corners implements Canvas {
  final shapes = <_Shape>[];
  Element? creator;

  void _add(Rect rect, double reach) {
    if (!rect.isFinite || rect.shortestSide < 12.5) return;
    shapes.add(_Shape(rect, reach, creator));
  }

  void _rounded(Rect rect, double radius) =>
      _add(rect, math.min(radius, rect.shortestSide / 2));

  void _round(RRect r) => _rounded(
    r.outerRect,
    [r.tlRadiusX, r.trRadiusX, r.blRadiusX, r.brRadiusX].reduce(math.max),
  );

  // How far in along its diagonal a path begins at each corner of its bounds:
  // a quarter circle of radius r leaves (1 - 1 / √2) r of each side free.
  void _path(Path path) {
    final bounds = path.getBounds();
    if (!bounds.isFinite || bounds.shortestSide < 12.5) return;
    // The lines of a table, or one round a shape, which is drawn itself.
    if (!path.contains(bounds.center)) return;
    var most = 0.0;
    for (final (corner, x, y) in [
      (bounds.topLeft, 1.0, 1.0),
      (bounds.topRight, -1.0, 1.0),
      (bounds.bottomLeft, 1.0, -1.0),
      (bounds.bottomRight, -1.0, -1.0),
    ]) {
      var i = .25;
      while (!path.contains(corner + Offset(x, y) * i)) {
        i += .25;
        // A line, a ring or a sign has nothing at one of its corners.
        if (i > bounds.shortestSide / 2) return;
      }
      most = math.max(most, (i - .25) / (1 - math.sqrt1_2));
    }
    // An ellipse has no corners: its long sides are not straight anywhere.
    final long = (bounds.width - bounds.height) / 4;
    final aside = bounds.center + Offset(math.max(0, long), math.max(0, -long));
    final up = long > 0
        ? Offset(0, .75 - bounds.height / 2)
        : Offset(.75 - bounds.width / 2, 0);
    if (long.abs() > 2 && !path.contains(aside + up)) return;
    _add(bounds, most);
  }

  @override
  void drawRRect(RRect rrect, Paint paint) => _round(rrect);

  @override
  void drawDRRect(RRect outer, RRect inner, Paint paint) => _round(outer);

  @override
  void drawRSuperellipse(RSuperellipse shape, Paint paint) =>
      _rounded(shape.outerRect, shape.tlRadiusX);

  @override
  void drawCircle(Offset c, double radius, Paint paint) =>
      _add(Rect.fromCircle(center: c, radius: radius), radius);

  // An ellipse has no corners.
  @override
  void drawOval(Rect rect, Paint paint) {
    if ((rect.width - rect.height).abs() < 1) _add(rect, rect.width / 2);
  }

  @override
  void drawPath(Path path, Paint paint) => _path(path);

  @override
  int getSaveCount() => 1;

  @override
  Float64List getTransform() => Matrix4.identity().storage;

  @override
  Rect getLocalClipBounds() => Rect.largest;

  @override
  Rect getDestinationClipBounds() => Rect.largest;

  @override
  void noSuchMethod(Invocation invocation) {}
}
