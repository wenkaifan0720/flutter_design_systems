// A disabled group or field is drawn off once, as one thing
// (FrostedChromeMetrics.disabledOpacity, FrostedDim): its label, its option
// words and its control together, nothing in it dimmed twice and none of its
// words at full ink. Live, all of it stands at full strength.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/face.dart';

const double _off = FrostedChromeMetrics.disabledOpacity;

Widget _app(Widget child) => FrostedApp(
  theme: FrostedThemeData(),
  home: FrostedScaffold(
    scroll: false,
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(children: [child]),
    ),
  ),
);

/// The opacity [of] is drawn at: every fade over it, multiplied.
double _drawnAt(WidgetTester t, Finder of) {
  var o = 1.0;
  RenderObject? r = t.renderObject(of);
  while (r != null) {
    if (r is RenderOpacity) o *= r.opacity;
    if (r is RenderAnimatedOpacity) o *= r.opacity.value;
    r = r.parent;
  }
  return o;
}

Finder _glassIn(Type part) => find
    .descendant(of: find.byType(part), matching: find.byType(FrostedGlass))
    .first;

void _drop(Object? _) {}

void main() {
  final cases = <String, (Widget, Widget, Type, List<String>)>{
    'text field': (
      const FrostedTextField(labelText: 'Email', enabled: false),
      const FrostedTextField(labelText: 'Email', onChanged: _drop),
      FrostedTextField,
      ['Email'],
    ),
    'select': (
      const FrostedSelect<int>(
        labelText: 'Plan',
        value: 1,
        options: [FrostedSelectOption(1, Text('Starter'))],
      ),
      const FrostedSelect<int>(
        labelText: 'Plan',
        value: 1,
        onChanged: _drop,
        options: [FrostedSelectOption(1, Text('Starter'))],
      ),
      FrostedSelect<int>,
      ['Plan', 'Starter'],
    ),
    'date field': (
      FrostedDateField(
        labelText: 'Due',
        value: DateTime(2026, 12, 10),
        onChanged: null,
      ),
      FrostedDateField(
        labelText: 'Due',
        value: DateTime(2026, 12, 10),
        onChanged: _drop,
      ),
      FrostedDateField,
      ['Due'],
    ),
    'radio group': (
      const FrostedRadioGroup<int>(
        labelText: 'Plan',
        value: 1,
        options: [
          FrostedRadio(1, Text('Starter')),
          FrostedRadio(2, Text('Team')),
        ],
      ),
      const FrostedRadioGroup<int>(
        labelText: 'Plan',
        value: 1,
        onChanged: _drop,
        options: [
          FrostedRadio(1, Text('Starter')),
          FrostedRadio(2, Text('Team')),
        ],
      ),
      FrostedRadioGroup<int>,
      ['Plan', 'Starter', 'Team'],
    ),
    'labelled segmented control': (
      const FrostedSegmentedButton<int>(
        label: 'Range',
        labelled: true,
        value: 1,
        onChanged: null,
        segments: [
          FrostedButtonSegment(1, Text('Day')),
          FrostedButtonSegment(2, Text('Week')),
        ],
      ),
      const FrostedSegmentedButton<int>(
        label: 'Range',
        labelled: true,
        value: 1,
        onChanged: _drop,
        segments: [
          FrostedButtonSegment(1, Text('Day')),
          FrostedButtonSegment(2, Text('Week')),
        ],
      ),
      FrostedSegmentedButton<int>,
      ['Range', 'Day', 'Week'],
    ),
  };
  for (final MapEntry(key: name, value: (off, live, type, words))
      in cases.entries) {
    testWidgets('a disabled $name dims once, its words too', (t) async {
      await t.pumpWidget(_app(off));
      await t.pumpAndSettle();
      for (final w in words) {
        expect(
          _drawnAt(t, find.text(w).first),
          closeTo(_off, .001),
          reason: '"$w" of a disabled $name',
        );
      }
      expect(
        _drawnAt(t, _glassIn(type)),
        closeTo(_off, .001),
        reason: 'its control, once',
      );
    });
    testWidgets('a live $name stands at full strength', (t) async {
      await t.pumpWidget(_app(live));
      await t.pumpAndSettle();
      for (final w in words) {
        expect(_drawnAt(t, find.text(w).first), closeTo(1, .001), reason: w);
      }
      expect(_drawnAt(t, _glassIn(type)), closeTo(1, .001));
    });
  }
}
