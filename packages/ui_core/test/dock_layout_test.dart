// Where panels are: opening, moving and closing them, and JSON.
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _layout = RawDockLayout(
  RawDockSplit(
    axis: Axis.vertical,
    children: [
      RawDockSplit(
        children: [
          RawDockGroup(['tasks'], extent: 280),
          RawDockGroup(['one', 'two', 'three'], id: 'middle', selected: 'two'),
          RawDockGroup(['comments'], extent: 300),
        ],
      ),
      RawDockGroup(['time'], extent: 200, expanded: false),
    ],
  ),
  front: 'two',
);

RawDockLayout _row(List<RawDockNode> parts, {String? front}) =>
    RawDockLayout(RawDockSplit(children: parts), front: front);

void main() {
  test('tells what is open, and where', () {
    expect(_layout.panels, [
      'tasks', 'one', 'two', 'three', 'comments', 'time', //
    ]);
    expect(_layout.groupOf('two')?.id, 'middle');
    expect(_layout.groupOf('gone'), isNull);
  });

  test('equal by its content', () {
    final again = RawDockLayout.fromJson(_layout.toJson());
    expect(again, _layout);
    expect(again.hashCode, _layout.hashCode);
    expect(_layout.remove('time'), isNot(_layout));
    // The first is shown unless another one is selected.
    expect(
      const RawDockLayout(RawDockGroup(['a', 'b'], selected: 'a')),
      const RawDockLayout(RawDockGroup(['a', 'b'])),
    );
  });

  group('put', () {
    test('opens a tab at the end of a group, and shows it', () {
      final group = _layout.put('four', near: 'middle').groupOf('four')!;
      expect(group.panels, ['one', 'two', 'three', 'four']);
      expect(group.selected, 'four');
    });

    test('opens a tab behind a panel, or where the index says', () {
      expect(_layout.put('four', near: 'one').groupOf('four')!.panels, [
        'one', 'four', 'two', 'three', //
      ]);
      expect(
        _layout.put('one', near: 'middle', index: 1).groupOf('one')!.panels,
        ['two', 'one', 'three'],
      );
    });

    test('moves a tab into another group, and opens that', () {
      final moved = _layout.put('two', near: 'time');
      expect(moved.groupOf('two')!.panels, ['time', 'two']);
      expect(moved.groupOf('two')!.expanded, isTrue);
      expect(moved.groupOf('two')!.extent, 200);
      // The next one is shown where it was.
      expect(moved.groupOf('one')!.selected, 'three');
    });

    test('a group without an id goes with its last panel', () {
      final moved = _layout.put('comments', near: 'middle');
      expect(
        moved.root,
        const RawDockSplit(
          axis: Axis.vertical,
          children: [
            RawDockSplit(
              children: [
                RawDockGroup(['tasks'], extent: 280),
                RawDockGroup(
                  ['one', 'two', 'three', 'comments'],
                  id: 'middle',
                  selected: 'comments',
                ),
              ],
            ),
            RawDockGroup(['time'], extent: 200, expanded: false),
          ],
        ),
      );
    });

    test('a split shares the room of the group', () {
      final below = _layout.put(
        'two',
        near: 'middle',
        side: RawDockSide.bottom,
      );
      expect(
        ((below.root as RawDockSplit).children.first as RawDockSplit).children,
        const [
          RawDockGroup(['tasks'], extent: 280),
          RawDockSplit(
            axis: Axis.vertical,
            children: [
              RawDockGroup(['one', 'three'], id: 'middle', selected: 'three'),
              RawDockGroup(['two']),
            ],
          ),
          RawDockGroup(['comments'], extent: 300),
        ],
      );
      // The same way as the split round it, it is a part of that.
      final beside = _row(const [
        RawDockGroup(['a', 'b'], extent: 300),
        RawDockGroup(['c'], flex: 2),
      ]).put('b', near: 'a', side: RawDockSide.start);
      expect(
        beside,
        _row(const [
          RawDockGroup(['b'], extent: 150),
          RawDockGroup(['a'], extent: 150),
          RawDockGroup(['c'], flex: 2),
        ], front: 'b'),
      );
      expect(
        beside.put('b', near: 'c', side: RawDockSide.end, extent: 90),
        _row(const [
          RawDockGroup(['a'], extent: 150),
          RawDockGroup(['c'], flex: 2),
          RawDockGroup(['b'], extent: 90),
        ], front: 'b'),
      );
    });

    test('goes to the edge of all of them', () {
      expect(
        _layout.put('time', side: RawDockSide.end, extent: 240).root,
        RawDockSplit(
          children: [
            ...((_layout.root as RawDockSplit).children.first as RawDockSplit)
                .children
                .map(
                  (part) => part.extent == null
                      ? const RawDockGroup(
                          ['one', 'two', 'three'],
                          id: 'middle',
                          selected: 'two',
                          flex: 3,
                        )
                      : part,
                ),
            const RawDockGroup(['time'], extent: 240),
          ],
        ),
      );
      expect(
        _layout.put('two', side: RawDockSide.top).root,
        isA<RawDockSplit>()
            .having((split) => split.axis, 'axis', Axis.vertical)
            .having((split) => split.children.length, 'parts', 3)
            .having(
              (split) => split.children.first,
              'first',
              const RawDockGroup(['two']),
            ),
      );
    });

    test('a panel that is alone there stays', () {
      for (final side in RawDockSide.values) {
        expect(
          _layout.put('comments', near: 'comments', side: side).root,
          _layout.root,
        );
        const alone = RawDockLayout(RawDockGroup(['a']), front: 'a');
        expect(alone.put('a', side: side), same(alone));
      }
      expect(_layout.put('two'), same(_layout));
    });

    test('near something that is gone', () {
      expect(_layout.put('four', near: 'gone').groupOf('four')!.id, 'middle');
      expect(
        const RawDockLayout(RawDockGroup(['a'])).put('b').groupOf('b')!.panels,
        ['a', 'b'],
      );
      expect(
        (_layout.put('four', near: 'gone', side: RawDockSide.top).root
                as RawDockSplit)
            .children
            .first,
        const RawDockGroup(['four']),
      );
    });
  });

  test('remove shows the tab behind, or the one before', () {
    final two = _layout.remove('two');
    expect(two.groupOf('one')!.selected, 'three');
    expect(two.remove('three').groupOf('one')!.selected, 'one');
    expect(_layout.remove('one').groupOf('two')!.selected, 'two');
    expect(_layout.remove('gone'), same(_layout));
  });

  test('a group with an id stays when it is empty', () {
    var layout = _layout;
    for (final panel in _layout.panels) {
      layout = layout.remove(panel);
    }
    expect(layout.root, const RawDockGroup([], id: 'middle'));
    expect(layout.put('one').groupOf('one')!.id, 'middle');
    const none = RawDockLayout(RawDockGroup(['a']));
    expect(none.remove('a').root, const RawDockGroup([]));
    expect(none.remove('a').put('b').panels, {'b'});
  });

  test('the front one is the last that was opened or selected', () {
    expect(_layout.put('four', near: 'time').front, 'four');
    expect(_layout.put('one', side: RawDockSide.end).front, 'one');
    final one = _layout.select('one');
    expect(one.front, 'one');
    // Selected already, but another one is in front.
    expect(one.select('comments'), isNot(one));
    expect(one.select('comments').root, one.root);
    expect(one.remove('comments').front, 'one');
    expect(one.remove('one').front, 'two');
    expect(one.collapse('middle').front, isNull);
    expect(one.collapse('tasks').front, 'one');
  });

  test('a split of one part is that part, as large as the split', () {
    const layout = RawDockLayout(
      RawDockSplit(
        children: [
          RawDockGroup(['a']),
          RawDockSplit(
            axis: Axis.vertical,
            extent: 300,
            children: [
              RawDockGroup(['b'], extent: 90),
              RawDockGroup(['c']),
            ],
          ),
        ],
      ),
    );
    expect(
      layout.remove('b').root,
      const RawDockSplit(
        children: [
          RawDockGroup(['a']),
          RawDockGroup(['c'], extent: 300),
        ],
      ),
    );
  });

  test('closes a group to its tabs and opens it with one of them', () {
    final closed = _layout.collapse('middle');
    expect(closed.groupOf('one')!.expanded, isFalse);
    expect(_layout.collapse('one'), closed);
    final open = closed.select('three').groupOf('three')!;
    expect(open.expanded, isTrue);
    expect(open.selected, 'three');
    expect(_layout.select('two'), same(_layout));
  });

  group('a side with several groups', () {
    const layout = RawDockLayout(
      RawDockSplit(
        children: [
          RawDockSplit(
            axis: Axis.vertical,
            extent: 260,
            children: [
              RawDockGroup(['tasks'], flex: 2),
              RawDockGroup(['outline', 'tags'], selected: 'tags'),
              RawDockGroup(['log'], extent: 80),
            ],
          ),
          RawDockGroup(['one'], id: 'middle'),
        ],
      ),
      front: 'tags',
    );
    RawDockNode side(RawDockLayout layout) =>
        (layout.root as RawDockSplit).children.first;

    test('closes as a whole, and opens as it was', () {
      final closed = layout.collapse('tasks');
      expect(side(closed).expanded, isFalse);
      expect(closed.panels, layout.panels);
      for (final panel in ['tasks', 'tags', 'log']) {
        expect(closed.isExpanded(panel), isFalse, reason: panel);
      }
      expect(closed.isExpanded('one'), isTrue);
      expect(closed.front, isNull);
      expect(RawDockLayout.fromJson(closed.toJson()), closed);
      expect(closed.select('tags'), layout);
      // A tab that comes in opens it too.
      final put = closed.put('one', near: 'outline');
      expect(side(put).expanded, isTrue);
      expect(put.isExpanded('tasks'), isTrue);
    });

    test('a group in it with an extent of its own closes alone', () {
      final closed = layout.collapse('log');
      expect(side(closed).expanded, isTrue);
      expect(closed.isExpanded('log'), isFalse);
      expect(closed.isExpanded('tasks'), isTrue);
      // As the whole side goes and comes, that one stays as it is.
      final again = closed.collapse('tasks').select('tasks');
      expect(again.isExpanded('tags'), isTrue);
      expect(again.isExpanded('log'), isFalse);
    });

    test('stays closed when one group is left of it', () {
      final left = layout.collapse('tasks').remove('tasks').remove('log');
      expect(side(left), isA<RawDockGroup>());
      expect(side(left).extent, 260);
      expect(left.isExpanded('tags'), isFalse);
    });

    test('a panel that is not there is not open', () {
      expect(layout.isExpanded('gone'), isFalse);
      expect(layout.collapse('gone'), same(layout));
    });
  });

  group('JSON', () {
    test('there and back', () {
      for (final layout in [
        _layout,
        _layout.put('two', near: 'comments', side: RawDockSide.bottom),
        _layout.remove('one').remove('two').remove('three'),
        const RawDockLayout(RawDockGroup([])).put('a'),
      ]) {
        final read = jsonDecode(jsonEncode(layout)) as Map<String, Object?>;
        expect(RawDockLayout.fromJson(read), layout);
      }
    });

    test('passes over what it does not know', () {
      final layout = RawDockLayout.fromJson(const {
        'version': 9,
        'front': 'window',
        'root': {
          'axis': 'diagonal',
          'children': [
            {
              'panels': ['a', 7, 'b', 'a'],
              'extent': -3,
              'colour': 'red',
            },
            {'window': 2},
            {
              'panels': ['b'],
            },
            {
              'panels': ['c'],
              'flex': double.infinity,
              'selected': 4,
            },
          ],
        },
      });
      expect(
        layout,
        _row(const [
          RawDockGroup(['a', 'b']),
          RawDockGroup(['c']),
        ]),
      );
    });

    test('throws for something else', () {
      for (final json in const <Map<String, Object?>>[
        {},
        {'root': 'a'},
        {'root': <String, Object?>{}},
      ]) {
        expect(() => RawDockLayout.fromJson(json), throwsFormatException);
      }
    });
  });
}
