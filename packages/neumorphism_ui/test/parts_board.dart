// A board of the look's everyday parts on one ground: keys, choices, selectors, fields, a slider, marks and steps,
// with one key holding keyboard focus. The presets, options and app-style sheets draw it under each theme.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

void _none() {}

const _gap = SizedBox(width: 12, height: 12);

/// The board, [width] wide; [focus] holds keyboard focus on the Save key once [WidgetTester.pumpAndSettle] has run, and
/// [error] puts the field in error.
Widget neumorphicPartsBoard({
  FocusNode? focus,
  double width = 390,
  bool error = false,
}) => Builder(
  builder: (context) => ColoredBox(
    color: NeumorphicTheme.of(context).colors.background,
    child: SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const NeumorphicButton(onPressed: _none, child: Text('Cancel')),
                _gap,
                NeumorphicButton.filled(
                  focusNode: focus,
                  onPressed: _none,
                  child: const Text('Save'),
                ),
                _gap,
                const NeumorphicIconButton(
                  Icon(NeumorphicGlyphs.plus),
                  semanticLabel: 'Add',
                  onPressed: _none,
                ),
              ],
            ),
            _gap,
            Row(
              children: [
                NeumorphicCheckbox(
                  value: true,
                  semanticLabel: 'Lamps',
                  onChanged: (_) {},
                ),
                _gap,
                NeumorphicCheckbox(
                  value: false,
                  semanticLabel: 'Fans',
                  onChanged: (_) {},
                ),
                _gap,
                NeumorphicSwitch(
                  value: true,
                  semanticLabel: 'Lights',
                  onChanged: (_) {},
                ),
                _gap,
                NeumorphicSwitch(
                  value: false,
                  semanticLabel: 'Heating',
                  onChanged: (_) {},
                ),
              ],
            ),
            _gap,
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, word) in const [
                  'Warm',
                  'Cool',
                  'Daylight',
                ].indexed)
                  NeumorphicChip(
                    label: Text(word),
                    selected: i == 1,
                    onPressed: _none,
                  ),
              ],
            ),
            _gap,
            NeumorphicSegmentedButton<String>(
              semanticLabel: 'Period',
              segments: const [
                NeumorphicButtonSegment('day', label: Text('Day')),
                NeumorphicButtonSegment('week', label: Text('Week')),
                NeumorphicButtonSegment('month', label: Text('Month')),
              ],
              value: 'week',
              onChanged: (_) {},
            ),
            _gap,
            NeumorphicTabBar(
              tabs: const [Text('Rooms'), Text('Devices'), Text('Scenes')],
              selectedIndex: 0,
              onChanged: (_) {},
            ),
            _gap,
            NeumorphicTextField(
              hintText: 'Name the device',
              errorText: error ? 'A device needs a name' : null,
            ),
            _gap,
            NeumorphicSelect<String>(
              labelText: 'Room',
              options: const [
                NeumorphicMenuItem('living', label: Text('Living room')),
                NeumorphicMenuItem('study', label: Text('Study')),
              ],
              value: 'living',
              onChanged: (_) {},
            ),
            _gap,
            NeumorphicSlider(
              semanticLabel: 'Brightness',
              value: .6,
              onChanged: (_) {},
            ),
            _gap,
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const NeumorphicAvatar('NW', name: 'Nia Walker'),
                const NeumorphicBadge(
                  3,
                  semanticLabel: '3 alerts',
                  child: Icon(NeumorphicGlyphs.bell),
                ),
                const NeumorphicTag(label: Text('New')),
                NeumorphicRating(
                  semanticLabel: 'Your rating',
                  value: 4,
                  onChanged: (_) {},
                ),
              ],
            ),
            _gap,
            const NeumorphicStepProgress(
              count: 4,
              currentStep: 1,
              name: Text('Choose a room'),
            ),
          ],
        ),
      ),
    ),
  ),
);

/// Pumps [board] in [theme] by [brightness] at twice the pixels, [width] wide and as tall as it stands, keyboard focus
/// on [focus] when given.
Future<void> pumpBoard(
  WidgetTester tester,
  NeumorphicThemeData theme,
  Brightness brightness,
  Widget board, {
  FocusNode? focus,
  double width = 390,
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = Size(width, 1200) * 2;
  addTearDown(tester.view.reset);
  final previous = FocusManager.instance.highlightStrategy;
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(() => FocusManager.instance.highlightStrategy = previous);
  await tester.pumpWidget(
    NeumorphicApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: theme,
      brightness: brightness,
      home: Align(
        alignment: AlignmentDirectional.topStart,
        child: RepaintBoundary(key: boardKey, child: board),
      ),
    ),
  );
  focus?.requestFocus();
  await tester.pumpAndSettle();
  final height = tester.getSize(find.byKey(boardKey)).height;
  tester.view.physicalSize = Size(width, height) * 2;
  await tester.pumpAndSettle();
}

/// The board's boundary. A golden of the board itself would be drawn at one pixel a point: a board's golden is the
/// view's (`find.byType(WidgetsApp)`), which the view is sized to, at twice the pixels.
const boardKey = ValueKey('parts-board');
