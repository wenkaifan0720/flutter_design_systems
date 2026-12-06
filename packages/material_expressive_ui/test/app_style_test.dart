// One app style on every part, through the theme alone, as an app makes
// Expressive its own (12-01): keys, fields and selectors 40 high, choices 28
// (their targets stay 40), every face cornered 12 with a 2 px side, by day
// and by night at twice the pixels (goldens/app_style), beside Expressive's
// own. Recording also writes where the parts with nested fills stand
// (rects_<style>_<brightness>.json), for the sheet's corner zooms. The last
// rows set each part disabled beside its enabled neighbour: under the app's
// plain side the disabled one draws that side faded as Expressive fades the
// part's own edge (12-01 21:50).
@Tags(['goldens'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'gallery_support.dart' show loadExpressiveFonts;

/// Compare reference images when they are available in the test bundle.
final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

/// The app's one style: 12 corners, a 2 px side, and a size where given.
ExpressiveComponentThemeData _app(ExpressiveThemeData t, {Size? size}) =>
    ExpressiveComponentThemeData(
      corners: const WidgetStatePropertyAll(RawCorners.all(RawCorner.medium)),
      side: WidgetStatePropertyAll(
        BorderSide(color: t.colors.outline, width: 2),
      ),
      fixedSize: size == null ? null : WidgetStatePropertyAll(size),
    );

const _control = Size.fromHeight(40);
const _choice = Size.square(28);
const _switch = Size(48, 28);

ExpressiveThemeData _styled(ExpressiveThemeData t) {
  final control = _app(t, size: _control);
  final face = _app(t);
  return t.copyWith(
    buttonTheme: control,
    iconButtonTheme: _app(t, size: const Size.square(40)),
    textFieldTheme: control,
    segmentedButtonTheme: control,
    toggleGroupTheme: control,
    buttonGroupTheme: face,
    chipTheme: _app(t, size: const Size.fromHeight(28)),
    checkboxTheme: _app(t, size: _choice),
    radioTheme: _app(t, size: _choice),
    switchTheme: _app(t, size: _switch),
    avatarTheme: _app(t, size: const Size.square(40)),
    // The handle is a 4dp bar: an edge would hide its colour.
    sliderTheme: const ExpressiveComponentThemeData(
      corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.medium)),
    ),
    cardTheme: face,
    listSectionTheme: face,
    badgeTheme: face,
  );
}

const _gap = SizedBox(width: 12, height: 12);

void _noop(Object? _) {}

Widget _board() => Builder(
  builder: (context) => ColoredBox(
    color: context.expressiveTheme.colors.surface,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        key: const ValueKey('board'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ExpressiveFilledButton(
                onPressed: () {},
                child: const Text('Save'),
              ),
              _gap,
              ExpressiveOutlinedButton(
                onPressed: () {},
                child: const Text('Cancel'),
              ),
              _gap,
              ExpressiveIconButton(
                const Icon(ExpressiveSymbols.add),
                semanticLabel: 'Add',
                onPressed: () {},
              ),
            ],
          ),
          _gap,
          const Row(
            children: [
              ExpressiveCheckbox(
                key: ValueKey('checkbox'),
                value: true,
                semanticLabel: 'Email',
                onChanged: _noop,
              ),
              _gap,
              ExpressiveCheckbox(
                value: false,
                semanticLabel: 'Post',
                onChanged: _noop,
              ),
              _gap,
              ExpressiveSwitch(
                key: ValueKey('switch-on'),
                value: true,
                semanticLabel: 'Sync',
                onChanged: _noop,
              ),
              _gap,
              ExpressiveSwitch(
                value: false,
                semanticLabel: 'Quiet',
                onChanged: _noop,
              ),
              _gap,
              ExpressiveAvatar(name: 'Ada Lovelace'),
              _gap,
              ExpressiveBadge.count(3),
            ],
          ),
          _gap,
          const ExpressiveRadioGroup<int>(
            options: [
              ExpressiveRadioOption(value: 0, label: Text('Daily')),
              ExpressiveRadioOption(value: 1, label: Text('Weekly')),
            ],
            value: 0,
            onChanged: _noop,
          ),
          _gap,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, word) in const ['Open', 'Mine', 'Done'].indexed)
                ExpressiveChip(Text(word), selected: i == 1, onPressed: () {}),
            ],
          ),
          _gap,
          const ExpressiveSegmentedButton<int>(
            segments: [
              ExpressiveButtonSegment(0, Text('List')),
              ExpressiveButtonSegment(1, Text('Board')),
              ExpressiveButtonSegment(2, Text('Calendar')),
            ],
            value: 0,
            onChanged: _noop,
          ),
          _gap,
          Row(
            children: [
              const ExpressiveToggleGroup<int>(
                segments: [
                  ExpressiveButtonSegment(0, Text('Bold')),
                  ExpressiveButtonSegment(1, Text('Italic')),
                ],
                value: 0,
                onChanged: _noop,
              ),
              _gap,
              ExpressiveButtonGroup(
                children: [
                  ExpressiveFilledButton.tonal(
                    onPressed: () {},
                    child: const Text('Prev'),
                  ),
                  ExpressiveFilledButton.tonal(
                    onPressed: () {},
                    child: const Text('Next'),
                  ),
                ],
              ),
            ],
          ),
          _gap,
          const ExpressiveTextField(hintText: 'example.com'),
          _gap,
          const ExpressiveSlider(value: .6, onChanged: _noop),
          _gap,
          ExpressiveListSection(
            children: [
              ExpressiveListTile.selectable(
                title: const Text('Inbox'),
                selected: true,
                onTap: () {},
              ),
              ExpressiveListTile.selectable(
                title: const Text('Archive'),
                selected: false,
                onTap: () {},
              ),
            ],
          ),
          _gap,
          _disabled(),
        ],
      ),
    ),
  ),
);

/// Each part enabled, then disabled, side by side.
Widget _disabled() {
  Widget pair(Widget Function(bool enabled) make) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [make(true), make(false)],
  );
  return Column(
    key: const ValueKey('disabled'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      const Text('Enabled, then disabled'),
      Wrap(
        spacing: 20,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          pair(
            (on) => ExpressiveCheckbox(
              value: false,
              semanticLabel: 'Post',
              onChanged: on ? _noop : null,
            ),
          ),
          pair(
            (on) => ExpressiveRadio(
              selected: false,
              semanticLabel: 'Weekly',
              onPressed: on ? () {} : null,
            ),
          ),
          pair(
            (on) => ExpressiveSwitch(
              value: false,
              semanticLabel: 'Quiet',
              onChanged: on ? _noop : null,
            ),
          ),
        ],
      ),
      Wrap(
        spacing: 20,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          pair(
            (on) => ExpressiveOutlinedButton(
              onPressed: on ? () {} : null,
              child: const Text('Cancel'),
            ),
          ),
          pair(
            (on) => ExpressiveChip(
              const Text('Open'),
              selected: false,
              enabled: on,
              onPressed: () {},
            ),
          ),
        ],
      ),
      pair(
        (on) => ExpressiveToggleGroup<int>(
          segments: const [
            ExpressiveButtonSegment(0, Text('Bold')),
            ExpressiveButtonSegment(1, Text('Italic')),
          ],
          value: 0,
          onChanged: on ? _noop : null,
        ),
      ),
      Row(
        spacing: 12,
        children: [
          for (final on in const [true, false])
            Expanded(
              child: ExpressiveTextField(hintText: 'example.com', enabled: on),
            ),
        ],
      ),
    ],
  );
}

/// Where the parts with nested fills stand, in logical pixels: a choice's and
/// a switch's face at the app style's size about its target's middle.
Map<String, List<double>> _rects(WidgetTester tester, {required bool app}) {
  List<double> of(Rect r) => [r.left, r.top, r.width, r.height];
  Rect part(Finder f) => tester.getRect(f.first);
  Rect about(Finder f, Size size) => app
      ? Rect.fromCenter(
          center: part(f).center,
          width: size.width,
          height: size.height,
        )
      : part(f);

  return {
    'button': of(part(find.byType(ExpressiveFilledButton))),
    'checkbox': of(about(find.byKey(const ValueKey('checkbox')), _choice)),
    'switch': of(about(find.byKey(const ValueKey('switch-on')), _switch)),
    'segmented': of(part(find.byType(ExpressiveSegmentedButton<int>))),
    'toggleGroup': of(part(find.byType(ExpressiveToggleGroup<int>))),
    // The segmented button and the toggle group stand on button groups too:
    // the board's own is the last.
    'buttonGroup': of(tester.getRect(find.byType(ExpressiveButtonGroup).last)),
    'field': of(
      part(
        find.descendant(
          of: find.byType(ExpressiveTextField),
          // The field's container, its private layout widget.
          matching: find.byWidgetPredicate(
            (w) => '${w.runtimeType}' == '_FieldLayout',
          ),
        ),
      ),
    ),
    'listSection': of(part(find.byType(ExpressiveListSection))),
    'disabled': of(part(find.byKey(const ValueKey('disabled')))),
    'board': of(part(find.byKey(const ValueKey('board')))),
  };
}

void main() {
  setUpAll(loadExpressiveFonts);

  for (final (name, make) in [
    ('own', (ExpressiveThemeData t) => t),
    ('app', _styled),
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('$name style by ${brightness.name} matches its golden', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(820, 2000);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final theme = make(ExpressiveThemeData.baseline(brightness));
        await tester.pumpWidget(
          ExpressiveApp(
            debugShowCheckedModeBanner: false,
            theme: theme,
            darkTheme: theme,
            brightness: brightness,
            home: Align(alignment: Alignment.topCenter, child: _board()),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(ExpressiveApp),
          matchesGoldenFile('goldens/app_style/${name}_${brightness.name}.png'),
        );
        if (autoUpdateGoldenFiles) {
          File(
            'test/goldens/app_style/rects_${name}_${brightness.name}.json',
          ).writeAsStringSync(jsonEncode(_rects(tester, app: name == 'app')));
        }
      }, skip: !_recorded);
    }
  }
}
