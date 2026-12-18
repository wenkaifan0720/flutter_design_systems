// Every part that takes a press, worked with a mouse, by day and by night:
// over it the pointer turns to the hand (the text cursor over a line, a
// grab or a resize where the part is dragged), and its paint changes under
// the pointer by at least [_floor] levels of 255, the change the lamp's
// reflection makes on the large keys. A line to type in keeps its quiet
// glass. A part that takes no input shows the arrow and keeps its paint.
import 'dart:math' as math;
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/src/material/part.dart';
import 'package:streamline_ui/streamline_ui.dart';

/// The least change, in levels of 255, a mouse over a live part makes to
/// some pixel of it: a little under the large keys' 17 by day.
const int _floor = 14;

// What a key, a knob or a grip shows: never the text cursor.
final _pointers = {
  SystemMouseCursors.click,
  SystemMouseCursors.grab,
  SystemMouseCursors.resizeLeftRight,
  SystemMouseCursors.resizeUpDown,
  SystemMouseCursors.precise,
};

enum _Fare { economy, first }

class _Row {
  const _Row(this.number, this.to);
  final String number;
  final String to;
}

/// One of each part that takes a press; with [on] false, each as it shows
/// when it takes none.
class _Parts extends StatefulWidget {
  const _Parts({required this.on});

  final bool on;

  @override
  State<_Parts> createState() => _PartsState();
}

const _places = [
  StreamlineDestination(
    icon: StreamlineIcon(StreamlineIcons.search),
    label: 'Find',
  ),
  StreamlineDestination(
    icon: StreamlineIcon(StreamlineIcons.calendar),
    label: 'Trips',
  ),
];

class _PartsState extends State<_Parts> {
  late final _table = StreamlineDataTableController<_Row>(
    rows: const [_Row('IC 121', 'Porto'), _Row('AP 184', 'Faro')],
    rowKey: (r) => r.number,
    columns: [
      const StreamlineDataColumn(id: 'number', label: 'Train'),
      StreamlineDataColumn(id: 'to', label: 'To', sortKey: (r) => r.to),
    ],
  );

  late final _tree = StreamlineTreeController<String>(
    roots: const ['Tickets', 'Maps'],
    childrenOf: (n) => n == 'Tickets' ? const ['Porto'] : const [],
  );

  @override
  void dispose() {
    _table.dispose();
    _tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.on;
    void tap() {}
    void pick<T>(T _) {}
    Widget w(double width, Widget child) =>
        SizedBox(width: width, child: child);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Wrap(
        spacing: 24,
        runSpacing: 24,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          StreamlineButton.primary(
            onPressed: on ? tap : null,
            child: const Text('Book seat'),
          ),
          StreamlineButton(
            onPressed: on ? tap : null,
            child: const Text('Later'),
          ),
          StreamlineIconButton(
            icon: const StreamlineIcon(StreamlineIcons.search),
            semanticLabel: 'Search',
            onPressed: on ? tap : null,
          ),
          StreamlineIconButton(
            icon: const StreamlineIcon(StreamlineIcons.close),
            semanticLabel: 'Close',
            flat: true,
            small: true,
            onPressed: on ? tap : null,
          ),
          StreamlineCheckbox(
            value: true,
            onChanged: on ? pick : null,
            label: const Text('Insurance'),
          ),
          RadioGroup<_Fare>(
            groupValue: _Fare.economy,
            onChanged: pick,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StreamlineRadio(
                  value: _Fare.economy,
                  enabled: on,
                  label: const Text('Economy'),
                ),
                StreamlineRadio(
                  value: _Fare.first,
                  enabled: on,
                  label: const Text('First'),
                ),
              ],
            ),
          ),
          StreamlineSwitch(
            value: false,
            onChanged: on ? pick : null,
            label: const Text('Quiet car'),
          ),
          w(
            240,
            StreamlineSlider(
              value: 0.3,
              onChanged: on ? pick : null,
              semanticLabel: 'Highest fare',
            ),
          ),
          w(
            240,
            StreamlineRangeSlider(
              values: const StreamlineRangeValues(0.2, 0.7),
              onChanged: on ? pick : null,
              startLabel: 'Earliest',
              endLabel: 'Latest',
            ),
          ),
          w(
            220,
            StreamlineNumberField(
              label: 'Bags',
              value: 2,
              min: 0,
              max: 6,
              onChanged: on ? pick : null,
            ),
          ),
          w(260, StreamlinePasswordField(label: 'Password', enabled: on)),
          StreamlineOtpField(label: 'Code', enabled: on),
          w(
            240,
            StreamlineSelect<String>(
              label: 'To',
              items: const [
                StreamlineSelectItem(value: 'Lisbon', label: 'Lisbon'),
                StreamlineSelectItem(value: 'Porto', label: 'Porto'),
              ],
              value: 'Lisbon',
              onChanged: on ? pick : null,
            ),
          ),
          w(
            240,
            StreamlineCombobox<String>(
              label: 'Station',
              options: const ['Lisbon', 'Porto'],
              value: 'Porto',
              displayStringForOption: (s) => s,
              enabled: on,
              onSelected: pick,
            ),
          ),
          w(
            240,
            StreamlineDatePicker(
              label: 'Departs',
              value: DateTime(2026, 11, 12),
              firstDate: DateTime(2026),
              lastDate: DateTime(2027),
              onChanged: on ? pick : null,
            ),
          ),
          StreamlineChip(
            label: 'Lounge',
            selected: false,
            onSelected: on ? pick : null,
          ),
          StreamlineChip(label: 'Lisbon', onDeleted: on ? tap : null),
          StreamlineTag(label: 'Window seat', onDeleted: on ? tap : null),
          w(
            320,
            StreamlineTagInput<String>(
              label: 'Extras',
              values: const ['Bike'],
              options: const ['Bike', 'Pet'],
              onCreate: (s) => s,
              enabled: on,
              onChanged: pick,
            ),
          ),
          StreamlineSegmentedButton<_Fare>(
            options: const [
              StreamlineToggleOption(value: _Fare.economy, label: 'Economy'),
              StreamlineToggleOption(value: _Fare.first, label: 'First'),
            ],
            value: _Fare.economy,
            onChanged: on ? pick : null,
          ),
          if (on)
            w(
              360,
              StreamlineTabBar(
                tabs: const [
                  StreamlineTab(label: 'Outbound'),
                  StreamlineTab(label: 'Return'),
                ],
                selectedIndex: 0,
                onChanged: pick,
              ),
            ),
          StreamlinePagination(page: 2, count: 5, onChanged: on ? pick : null),
          StreamlinePageDots(
            pageCount: 3,
            page: 0,
            onPageChanged: on ? pick : null,
          ),
          StreamlineRating(
            value: 3,
            semanticLabel: 'Your rating',
            onChanged: on ? pick : null,
          ),
          w(
            300,
            StreamlineListTile(
              title: const Text('Lisbon'),
              onTap: on ? tap : null,
            ),
          ),
          if (on)
            w(
              420,
              StreamlineDataTable<_Row>(
                controller: _table,
                cellBuilder: (context, r, c) =>
                    Text(c.id == 'to' ? r.to : r.number),
              ),
            ),
          w(
            280,
            StreamlineRulerPicker(
              value: 72,
              min: 30,
              max: 200,
              semanticLabel: 'Trunk weight',
              onChanged: on ? pick : null,
            ),
          ),
          StreamlineDialPicker(
            value: 21,
            min: 16,
            max: 28,
            semanticLabel: 'Cabin temperature',
            onChanged: on ? pick : null,
          ),
          if (on) ...[
            w(
              160,
              StreamlineWheelPicker(
                semanticLabel: 'Departure time',
                columns: [
                  StreamlineWheelColumn(
                    itemCount: 24,
                    itemLabel: (i) => '$i',
                    semanticLabel: 'Hour',
                  ),
                ],
                selection: const [9],
                onChanged: pick,
              ),
            ),
            StreamlineSplitButton.primary(
              label: 'Book',
              menuLabel: 'More ways to book',
              onPressed: tap,
              actions: [StreamlineSplitAction(label: 'Hold', onPressed: tap)],
            ),
            StreamlineFloatingActionButton(
              icon: const StreamlineIcon(StreamlineIcons.plus),
              semanticLabel: 'New trip',
              onPressed: tap,
            ),
            StreamlineToggleGroup<_Fare>(
              semanticLabel: 'Classes',
              options: const [
                StreamlineToggleOption(value: _Fare.economy, label: 'Second'),
                StreamlineToggleOption(value: _Fare.first, label: 'Saloon'),
              ],
              selected: const {_Fare.first},
              onSelectionChanged: pick,
            ),
            StreamlineButtonGroup(
              semanticLabel: 'Seats',
              items: [
                StreamlineButtonGroupItem(label: 'Window', onPressed: tap),
                StreamlineButtonGroupItem(label: 'Aisle', onPressed: tap),
              ],
            ),
            w(
              360,
              const StreamlineAccordion<String>(
                children: [
                  StreamlineDisclosure(
                    value: 'bags',
                    title: Text('Luggage'),
                    child: Text('Two cases.'),
                  ),
                  StreamlineDisclosure(
                    value: 'pets',
                    title: Text('Pets'),
                    child: Text('In a carrier.'),
                  ),
                ],
              ),
            ),
            w(
              280,
              StreamlineTree<String>(
                controller: _tree,
                labelOf: (n) => n,
                semanticLabel: 'Files',
              ),
            ),
            w(
              360,
              StreamlineBanner(
                title: const Text('Line closed'),
                message: const Text('Coaches run until Sunday.'),
                onDismiss: tap,
              ),
            ),
            w(
              360,
              StreamlineFileUpload(
                label: 'Tickets',
                buttonLabel: 'Choose file',
                files: const ['receipt.pdf'],
                onPressed: tap,
                onRemoved: pick,
              ),
            ),
            w(
              360,
              StreamlineNavigationBar(
                destinations: _places,
                selectedIndex: 0,
                onDestinationSelected: pick,
              ),
            ),
            SizedBox(
              height: 240,
              child: StreamlineNavigationRail(
                destinations: _places,
                selectedIndex: 0,
                onDestinationSelected: pick,
              ),
            ),
          ],
          StreamlineCalendar(
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
            currentDate: DateTime(2026, 11, 12),
            selectedDate: DateTime(2026, 11, 12),
            onDateChanged: on ? pick : null,
          ),
          if (on)
            w(
              300,
              StreamlineColorPicker(
                value: const Color(0xFF2F6B5E),
                onChanged: pick,
              ),
            ),
          if (on)
            const SizedBox(
              width: 320,
              height: 120,
              child: StreamlineSplitView(
                semanticLabel: 'Resize the panes',
                first: SizedBox.expand(),
                second: SizedBox.expand(),
              ),
            ),
        ],
      ),
    );
  }
}

class _Target {
  _Target(this.name, this.rect, {required this.line, required this.live});

  final String name;
  final Rect rect;

  /// A line of text to type in: the text cursor over its writing.
  final bool line;
  final bool live;
}

/// Every node a screen reader can press or work, and every part painted
/// in the look's material that answers a mouse and has no node of its own.
List<_Target> _targets(WidgetTester tester) {
  final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
  final found = <_Target>[];
  void visit(SemanticsNode node, Matrix4 parent) {
    final m = node.transform == null
        ? parent
        : (parent.clone()..multiply(node.transform!));
    final d = node.getSemanticsData();
    final flags = d.flagsCollection;
    final presses =
        flags.isButton ||
        flags.isTextField ||
        flags.isSlider ||
        flags.isToggled != Tristate.none ||
        flags.isChecked != CheckedState.none ||
        d.hasAction(SemanticsAction.tap) ||
        d.hasAction(SemanticsAction.increase);
    final rect = MatrixUtils.transformRect(m, node.rect);
    if (presses && rect.width > 2 && rect.height > 2) {
      found.add(
        _Target(
          [d.label, d.value].where((s) => s.isNotEmpty).join(' = '),
          rect,
          line: flags.isTextField,
          live: flags.isEnabled != Tristate.isFalse,
        ),
      );
    }
    node.visitChildren((c) {
      visit(c, m);
      return true;
    });
  }

  visit(owner.rootSemanticsNode!, Matrix4.identity());
  double iou(Rect a, Rect b) {
    final i = a.intersect(b);
    if (i.width <= 0 || i.height <= 0) return 0;
    final ia = i.width * i.height;
    return ia / (a.width * a.height + b.width * b.height - ia);
  }

  for (final e in find.byType(MetalPart).evaluate()) {
    final part = e.widget as MetalPart;
    final box = e.renderObject! as RenderBox;
    if (!part.reactive || !box.hasSize) continue;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    if (found.any((t) => iou(t.rect, rect) > 0.6)) continue;
    // Only a part inside a node that presses is a key of its own.
    final round = found.where(
      (t) =>
          t.rect.inflate(1).contains(rect.topLeft) &&
          t.rect.inflate(1).contains(rect.bottomRight),
    );
    if (round.isEmpty) continue;
    // On a line, a part as tall as the line is a window of it; a smaller
    // one is a key.
    final line = round.first.line && rect.height >= round.first.rect.height - 4;
    found.add(
      _Target(
        '${round.first.name} > a part ${box.size}',
        rect,
        line: line,
        live: !part.states.contains(WidgetState.disabled),
      ),
    );
  }
  return found;
}

void main() {
  for (final night in [false, true]) {
    for (final on in [true, false]) {
      final when =
          '${night ? 'by night' : 'by day'}, '
          '${on ? 'live' : 'taking no input'}';
      testWidgets('a mouse over each part, $when', (tester) async {
        final semantics = tester.ensureSemantics();
        tester.view
          ..physicalSize = const Size(1440, 2600)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: StreamlineApp(
              brightness: night ? Brightness.dark : Brightness.light,
              home: _Parts(on: on),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        Future<ByteData> grab(Rect r) async => (await tester.runAsync(() async {
          final layer = boundary.debugLayer! as OffsetLayer;
          final image = await layer.toImage(r, pixelRatio: 2);
          final bytes = (await image.toByteData())!;
          image.dispose();
          return bytes;
        }))!;
        int most(ByteData a, ByteData b) {
          var m = 0;
          final n = math.min(a.lengthInBytes, b.lengthInBytes);
          for (var i = 0; i < n; i += 4) {
            for (var k = 0; k < 3; k++) {
              m = math.max(m, (a.getUint8(i + k) - b.getUint8(i + k)).abs());
            }
          }
          return m;
        }

        MouseCursor cursor() =>
            RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!;

        final targets = _targets(tester);
        expect(targets.length, greaterThan(on ? 70 : 22));
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        const park = Offset(2, 2);
        await mouse.addPointer(location: park);
        final faults = <String>[];
        for (final t in targets) {
          await mouse.moveTo(park);
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pump(const Duration(milliseconds: 300));
          final rest = await grab(t.rect);
          // A line is worked where it is written; others in their middle.
          final spots = t.line
              ? [Offset(t.rect.left + 40, t.rect.bottom - 22), t.rect.center]
              : [t.rect.center];
          var change = 0;
          MouseCursor? shown;
          for (final s in spots) {
            await mouse.moveTo(s);
            await tester.pump();
            shown ??= cursor();
            await tester.pump(const Duration(milliseconds: 200));
            change = math.max(change, most(rest, await grab(t.rect)));
            await mouse.moveTo(park);
            await tester.pump(const Duration(milliseconds: 300));
            await tester.pump(const Duration(milliseconds: 300));
          }
          final want = t.live
              ? (t.line ? {SystemMouseCursors.text} : _pointers)
              : {SystemMouseCursors.basic};
          if (!want.contains(shown)) {
            faults.add('${t.name}: the cursor is $shown');
          }
          // Over a line the text cursor says it: a bright window would be a bar.
          if (t.live && !t.line && change < _floor) {
            faults.add('${t.name}: a mouse over it changes $change of 255');
          }
          if (!t.live && change > 0) {
            faults.add('${t.name}, taking no input: hover changes $change');
          }
        }
        await mouse.removePointer();
        semantics.dispose();
        expect(faults, isEmpty, reason: faults.join('\n'));
      }, timeout: const Timeout(Duration(minutes: 5)));
    }
  }

  group("one reflection, the mouse's own", () {
    final key = GlobalKey();

    Future<void> field(WidgetTester tester, double start) async {
      var value = start;
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: StreamlineApp(
            home: Center(
              child: SizedBox(
                width: 260,
                child: StatefulBuilder(
                  builder: (context, set) => StreamlineNumberField(
                    label: 'Bags',
                    value: value,
                    min: 0,
                    max: 6,
                    onChanged: (v) => set(() => value = v!.toDouble()),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder step(StreamlineIconData glyph) => find.ancestor(
      of: find.byWidgetPredicate((w) => w is StreamlineIcon && w.icon == glyph),
      matching: find.byType(MetalPart),
    );

    Future<Uint8List> pixels(WidgetTester tester, Rect r) async =>
        (await tester.runAsync(() async {
          final layer =
              key.currentContext!.findRenderObject()!.debugLayer!
                  as OffsetLayer;
          final image = await layer.toImage(r);
          final bytes = (await image.toByteData())!;
          image.dispose();
          return bytes.buffer.asUint8List();
        }))!;

    testWidgets('over a key on a window, the window shows none', (
      tester,
    ) async {
      await field(tester, 2);
      final minus = tester.getRect(step(StreamlineIcons.minus).first);
      // The glass just before the key, within the reach of a streak there.
      final glass = Rect.fromLTRB(
        minus.left - 24,
        minus.top,
        minus.left - 4,
        minus.bottom,
      );
      final rest = await pixels(tester, glass);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: glass.center);
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();
      expect(await pixels(tester, glass), isNot(rest));
      await mouse.moveTo(minus.center);
      await tester.pumpAndSettle();
      expect(await pixels(tester, glass), rest);
    });

    testWidgets('a key that stops under the mouse keeps no light', (
      tester,
    ) async {
      await field(tester, 5);
      final plus = tester.getRect(step(StreamlineIcons.plus).first);
      final minus = tester.getRect(step(StreamlineIcons.minus).first);
      final rest = await pixels(tester, plus);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: plus.center);
      addTearDown(mouse.removePointer);
      // To the most it goes: the key takes no more, the mouse still on it.
      await mouse.down(plus.center);
      await mouse.up();
      await tester.pumpAndSettle();
      // Away, and back down by the other key: it works again, in no light.
      await mouse.moveTo(minus.center);
      await mouse.down(minus.center);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(await pixels(tester, plus), rest);
    });
  });
}
