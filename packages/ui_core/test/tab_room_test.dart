// A scrolling bar of tabs opens with the selected one in view, and a row keeps
// it there in every width it is given after; tabs that fill share a least width
// by need.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _widths = [120.0, 260.0, 90.0, 140.0, 180.0];

// A bar of tabs [widths] wide in a box [room] wide.
class _Bar extends StatefulWidget {
  const _Bar({
    super.key,
    required this.widths,
    required this.selected,
    required this.room,
    required this.direction,
    this.axis = Axis.horizontal,
  });

  final List<double> widths;
  final int selected;
  final double room;
  final TextDirection direction;
  final Axis axis;

  @override
  State<_Bar> createState() => _BarState();
}

class _BarState extends State<_Bar> with TickerProviderStateMixin {
  late final RawTabController _controller = RawTabController(
    motion: const RawMotion.spring(dampingRatio: 1, stiffness: 700),
    length: widget.widths.length,
    initialIndex: widget.selected,
    vsync: this,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = widget.axis == Axis.horizontal;
    return Directionality(
      textDirection: widget.direction,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: horizontal ? widget.room : 200,
          height: horizontal ? 48 : widget.room,
          child: RawTabBar(
            controller: _controller,
            isScrollable: true,
            direction: widget.axis,
            tabs: [
              for (var i = 0; i < widget.widths.length; i++)
                RawTab(label: 'Tab $i'),
            ],
            tabBuilder: (context, tab, details) => SizedBox(
              key: ValueKey(details.index),
              width: horizontal ? widget.widths[details.index] : 200,
              height: horizontal ? 48 : widget.widths[details.index],
            ),
          ),
        ),
      ),
    );
  }
}

void main() {
  for (final direction in TextDirection.values) {
    for (final axis in Axis.values) {
      final rooms = axis == Axis.horizontal
          ? const [300.0, 560.0, 280.0, 1000.0]
          : const [300.0];
      testWidgets('a bar opens on its selected tab in ${rooms.length} rooms, '
          '${axis.name}, ${direction.name}', (tester) async {
        for (final selected in const [4, 2, 0]) {
          for (final room in rooms) {
            await tester.pumpWidget(
              _Bar(
                key: ValueKey(selected),
                widths: _widths,
                selected: selected,
                room: room,
                direction: direction,
                axis: axis,
              ),
            );
            await tester.pump();
            final tab = tester.getRect(find.byKey(ValueKey(selected)).last);
            final (from, to) = axis == Axis.horizontal
                ? (tab.left, tab.right)
                : (tab.top, tab.bottom);
            expect(from, greaterThanOrEqualTo(-.5), reason: '$selected, $room');
            expect(
              to,
              lessThanOrEqualTo(room + .5),
              reason: '$selected, $room',
            );
          }
        }
      });
    }

    testWidgets('tabs that fill share a least width by need, '
        '${direction.name}', (tester) async {
      final controller = RawTabController(
        motion: const RawMotion.spring(dampingRatio: 1, stiffness: 700),
        length: 3,
        vsync: const TestVSync(),
      );
      addTearDown(controller.dispose);
      // The tabs' widths in a row at least [room] wide, then the row's.
      Future<List<double>> shared(List<double> widths, double room) async {
        await tester.pumpWidget(
          Directionality(
            textDirection: direction,
            child: Align(
              alignment: Alignment.topLeft,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: room),
                  child: RawTabBar(
                    controller: controller,
                    tabs: const [
                      RawTab(label: 'One'),
                      RawTab(label: 'Two'),
                      RawTab(label: 'Three'),
                    ],
                    tabBuilder: (context, tab, details) => ConstrainedBox(
                      key: ValueKey(details.index),
                      constraints: BoxConstraints(
                        minWidth: widths[details.index],
                        minHeight: 48,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        return [
          for (var i = 0; i < 3; i++)
            tester.getSize(find.byKey(ValueKey(i))).width,
          tester.getSize(find.byType(RawTabBar)).width,
        ];
      }

      // All fit an even share; one does not; two do not; none fit together.
      expect(await shared(const [50, 60, 70], 300), [100, 100, 100, 300]);
      expect(await shared(const [160, 60, 50], 300), [160, 70, 70, 300]);
      expect(await shared(const [140, 110, 20], 300), [140, 110, 50, 300]);
      expect(await shared(const [140, 110, 90], 300), [140, 110, 90, 340]);
    });
  }
}
