import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Whatever lies in a sheet fades in and out with it in its own colours: at no moment is any of it darker or lighter than it is at rest, or
// than the bare sheet is there. A fill that is a step from the glass under it was all but black on a layer with nothing under it.
void main() {
  SceneBinding.instance;
  const key = Key('from'), size = Size(402, 874);
  void none([Object? _]) {}

  // Three columns, all in one sheet: a film of it tells of every part at once.
  final parts = <Map<String, Widget>>[
    {
      'plain words': const Text('Harbour at dusk'),
      'second words': const DefaultGlassTextTone(
        tone: GlassTextTone.secondary,
        child: Text('Taken in December'),
      ),
      'third words': const DefaultGlassTextTone(
        tone: GlassTextTone.tertiary,
        child: Text('Harbour at dusk, by the sea'),
      ),
      'a field': const GlassTextField(hintText: 'Add a note'),
      'a search': const GlassSearchField(hintText: 'Search'),
      'a link': GlassLink(onPressed: none, child: const Text('Open the map')),
    },
    {
      'segments': GlassSegmentedControl<int>(
        value: 0,
        onChanged: none,
        children: const {0: Text('Day'), 1: Text('Week')},
      ),
      'a stepper': GlassStepper(value: 2, onChanged: none),
      'a switch': GlassSwitch(value: true, onChanged: none),
      'a switch that is off': GlassSwitch(value: false, onChanged: none),
      'a slider': GlassSlider(value: .5, onChanged: none),
      'progress': const GlassProgressBar(value: .4),
      'a circle': GlassCheckCircle(value: true, onChanged: none),
    },
    {
      'rows': GlassListSection(
        children: [
          const GlassListRow(title: Text('Taken'), trailing: Text('12')),
          GlassListRow(title: const Text('Size'), onTap: none),
        ],
      ),
      'a button': GlassButton(onPressed: none, child: const Text('Done')),
      'a filled button': GlassButton(
        onPressed: none,
        tint: const Color(0xFF0088FF),
        child: const Text('Send'),
      ),
      'a chip': GlassChip(
        label: const Text('Boats'),
        selected: false,
        onSelected: none,
      ),
      'a chosen chip': GlassChip(
        label: const Text('Boats'),
        selected: true,
        onSelected: none,
      ),
      'a tag': const GlassTag(label: Text('Sea')),
    },
  ];

  late bool open;
  late StateSetter set;

  Widget app(_From by, bool dark, Widget lies) {
    Widget button(Key? key) => GlassButtonGroup(
      key: key,
      items: [
        GlassBarItem(
          icon: const SizedBox.square(dimension: 20),
          semanticLabel: 'New',
          onPressed: none,
        ),
      ],
    );
    return GlassApp(
      debugShowCheckedModeBanner: false,
      brightness: dark ? Brightness.dark : Brightness.light,
      builder: (context, child) => GlassSizes.touch(child: child!),
      home: StatefulBuilder(
        builder: (context, setState) {
          set = setState;
          return GlassSheet(
            open: open,
            onOpenChanged: none,
            from: key,
            heights: by == _From.drop ? const [.6, 1] : const [1],
            content: (context) => Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
                child: lies,
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(
                    color: dark
                        ? const Color(0xFF000000)
                        : const Color(0xFFFFFFFF),
                  ),
                ),
                Positioned(
                  left: 16,
                  top: 300,
                  child: GlassSource(
                    key: by == _From.card ? key : const Key('other'),
                    shape: const GlassShape.rounded(20),
                    child: const SizedBox(
                      width: 177,
                      height: 150,
                      child: ColoredBox(color: Color(0xFF9A9A9A)),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: GlassToolbar(
                    children: [
                      const GlassBarSpacer(),
                      button(by == _From.card ? null : key),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  for (final by in _From.values) {
    // In the light the field alone tells the fault; in the dark all of these pass with it too, as black is hardly a step away there.
    for (final dark in [false, true]) {
      testWidgets('${by.name}${dark ? ', dark' : ''}', (t) async {
        await ready(t, size: size);
        t.view
          ..padding = const FakeViewPadding(top: 62, bottom: 34)
          ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
        final names = [for (final column in parts) ...column.keys];
        final lies = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            for (final column in parts)
              Expanded(
                child: Column(
                  children: [
                    for (final MapEntry(:key, :value) in column.entries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: KeyedSubtree(key: ValueKey(key), child: value),
                      ),
                  ],
                ),
              ),
          ],
        );

        // Each frame of the way out, the settled sheet and the way back, and where each part is by then.
        Future<List<(Seen, Map<String, Rect>)>> film(bool bare) async {
          open = false;
          await t.pumpWidget(
            KeyedSubtree(
              key: ValueKey(bare),
              child: app(
                by,
                dark,
                Visibility.maintain(visible: !bare, child: lies),
              ),
            ),
          );
          await t.pumpAndSettle();
          final frames = <(Seen, Map<String, Rect>)>[];
          Future<void> look(Duration after) async {
            final now = await see(t, after);
            frames.add((
              now,
              {
                for (final name in names)
                  if (find.byKey(ValueKey(name)).evaluate().isNotEmpty)
                    name: t.getRect(find.byKey(ValueKey(name))),
              },
            ));
          }

          set(() => open = true);
          for (var i = 0; i < _out; i++) {
            await look(const Duration(milliseconds: 40));
          }
          await t.pumpAndSettle();
          await look(const Duration(milliseconds: 16));
          set(() => open = false);
          for (var i = 0; i < 5; i++) {
            await look(const Duration(milliseconds: 40));
          }
          await t.pumpAndSettle();
          return frames;
        }

        final with_ = await film(false), bare = await film(true);
        final (rest, places) = with_[_out];
        final (glass, _) = bare[_out];
        final faults = <String>[];
        for (final name in names) {
          final settled = _levels(rest, places[name]!, size),
              under = _levels(glass, places[name]!, size);
          for (var i = 0; i < with_.length; i++) {
            final (now, at) = with_[i];
            if (i == _out || at[name] == null || at[name]!.width < 24) {
              continue;
            }
            final (seen, plain) = (
              _levels(now, at[name]!, size),
              _levels(bare[i].$1, at[name]!, size),
            );
            // Nothing of it is there to see yet.
            if (seen.isEmpty) continue;
            final ends = [
              _mean(plain),
              _mean(settled),
              _mean(plain) + _mean(settled) - _mean(under),
            ];
            final m = _mean(seen),
                low = ends.reduce(math.min) - 10,
                high = ends.reduce(math.max) + 10;
            if (m < low || m > high) {
              faults.add(
                '$name in frame $i: ${m.round()} for ${low.round()} to ${high.round()}',
              );
            }
          }
        }
        expect(faults, isEmpty, reason: faults.join('\n'));
      });
    }
  }
}

enum _From { drop, bar, card }

// Frames of the way out.
const _out = 10;

// How light it is all over [at], as far as that is on the screen.
List<double> _levels(Seen seen, Rect at, Size size) {
  final on = at.intersect(Offset.zero & size);
  return [
    for (var y = on.top + .5; y < on.bottom; y++)
      for (var x = on.left + .5; x < on.right; x++) seen.at(Offset(x, y)),
  ];
}

double _mean(List<double> all) => all.reduce((a, b) => a + b) / all.length;
