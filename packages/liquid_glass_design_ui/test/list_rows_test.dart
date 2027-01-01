import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// Rows that come and go in a GlassListSection, against Apple's: an inset grouped List of rows 52 points high on the iPhone 17 Pro Max
// simulator, iOS 27.2, recorded at 60 frames a second. Each list is the share of the way the rows
// after the change have still to go, frame by frame from the last frame before anything moved.
const _tapOut = [
  1.0,
  0.9874,
  0.9158,
  0.7889,
  0.6586,
  0.5499,
  0.4334,
  0.351,
  0.2754,
  0.2133,
  0.1622,
  0.1248,
  0.0918,
  0.07,
  0.0517,
  0.0388,
  0.0281,
  0.0218,
  0.0161,
  0.0124,
  0.0088,
  0.0066,
  0.0052,
  0.0037,
]; // a row in the middle deleted by a tap, withAnimation
const _tapIn = [
  1.0,
  0.9809,
  0.8943,
  0.7658,
  0.6417,
  0.5253,
  0.4207,
  0.3327,
  0.259,
  0.2002,
  0.152,
  0.1159,
  0.0891,
  0.0668,
  0.0522,
  0.038,
  0.0281,
  0.021,
  0.0154,
  0.0116,
  0.0084,
  0.0063,
  0.0047,
  0.0034,
]; // a row put in the middle
const _swiped = [
  1.0,
  0.979,
  0.8681,
  0.7359,
  0.6008,
  0.4762,
  0.3699,
  0.2823,
  0.2133,
  0.162,
  0.1178,
  0.0871,
  0.064,
  0.0464,
  0.0336,
  0.0251,
  0.018,
  0.0127,
  0.0087,
  0.0062,
  0.0046,
  0.0033,
  0.0023,
  0.0019,
]; // a full swipe, the system's own delete
const _tapped = [
  0.9955,
  0.9909,
  0.9281,
  0.7696,
  0.6566,
  0.5263,
  0.4125,
  0.3079,
  0.2403,
  0.1727,
  0.1288,
  0.0991,
  0.0705,
  0.0513,
  0.0379,
  0.027,
  0.0194,
  0.014,
  0.0104,
  0.0071,
  0.0059,
  0.0041,
  0.0027,
  0.0019,
]; // the Delete capsule tapped

const _frame = Duration(microseconds: 16667);

void main() {
  late List<int> ids, taps;
  late StateSetter change;
  var built = 0;
  setUp(() {
    ids = [1, 2, 3, 4, 5, 6];
    taps = [];
    built = 0;
  });

  Widget plain(int id) => GlassListRow(
    key: ValueKey(id),
    title: Text('Row $id'),
    onTap: () => taps.add(id),
  );

  Future<void> show(
    WidgetTester t, {
    Widget Function(int id)? row,
    bool calm = false,
    bool still = false,
    bool keyed = true,
  }) async {
    t.view
      ..physicalSize = const Size(440, 956)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      RawMotionScope(
        mode: calm ? RawMotionMode.reduced : RawMotionMode.full,
        child: MediaQuery(
          data: MediaQueryData(
            size: const Size(440, 956),
            padding: const EdgeInsets.only(top: 62, bottom: 34),
            disableAnimations: still,
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: GlassScope(
              child: StatefulBuilder(
                builder: (context, set) {
                  change = set;
                  return GlassList(
                    children: [
                      GlassListSection(
                        children: [
                          for (final id in ids)
                            if (keyed)
                              (row ?? plain)(id)
                            else
                              GlassListRow(
                                title: Text('Row $id'),
                                onTap: () => taps.add(id),
                              ),
                        ],
                      ),
                      const GlassListSection(children: [Text('After')]),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  double top(WidgetTester t, int id) => t.getRect(find.text('Row $id')).top;
  Iterable<int> alphas(WidgetTester t) =>
      t.layers.whereType<OpacityLayer>().map((l) => l.alpha!);
  // The opacity the card gives a row that comes or goes.
  Iterable<int> faded(WidgetTester t, int id) {
    final at = t.getRect(find.byKey(ValueKey(id))).topLeft;
    Offset global(Layer? layer) {
      var offset = Offset.zero;
      for (; layer != null; layer = layer.parent) {
        if (layer is OffsetLayer) offset += layer.offset;
      }
      return offset;
    }

    return t.layers
        .whereType<OpacityLayer>()
        .where((l) => (global(l) - at).distance < .5)
        .map((l) => l.alpha!);
  }

  Finder card() => find
      .byElementPredicate((e) => e.widget.runtimeType.toString() == '_CardBody')
      .first;

  // The slices of card the first section paints, in order: (outline, colour).
  List<(RSuperellipse, Color)> slices(WidgetTester t) {
    final out = <(RSuperellipse, Color)>[];
    expect(
      t.renderObject(card()),
      paints..everything((method, args) {
        if (method == #drawRSuperellipse) {
          out.add((args[0] as RSuperellipse, (args[1] as Paint).color));
        }
        return true;
      }),
    );
    return out;
  }

  // How strong the separator under a row is drawn, 0 when there is none and 1 at rest.
  double rule(WidgetTester t, int id) {
    var alpha = 0.0;
    expect(
      t.renderObject(find.byKey(ValueKey(id))),
      paints..everything((method, args) {
        if (method == #drawRect && (args[0] as Rect).height == 1) {
          alpha = (args[1] as Paint).color.a;
        }
        return true;
      }),
    );
    return alpha * 0xFF / 0x1E;
  }

  // What a screen reader can reach.
  List<String> heard(WidgetTester t) {
    final out = <String>[];
    bool visit(SemanticsNode node) {
      if (node.label.isNotEmpty) out.add(node.label);
      node.visitChildren(visit);
      return true;
    }

    visit(
      t
          .renderObject(find.byType(GlassList))
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!,
    );
    return out;
  }

  // The share of the way still to go, at frame k after the change, lies between Apple's a frame before and a frame after.
  void within(List<double> apple, int k, double share) {
    expect(
      share,
      inInclusiveRange(apple[k + 1] - .01, apple[k - 1] + .01),
      reason:
          'frame $k: ${share.toStringAsFixed(3)}, Apple ${apple.sublist(k - 1, k + 2)}',
    );
  }

  testWidgets(
    'a row taken out stays and fades while the rows after it slide up over it, within a frame of Apple\'s',
    (t) async {
      await show(t);
      final y3 = top(t, 3), h = top(t, 4) - y3, after = top(t, 5) - top(t, 4);
      expect(h, closeTo(52, .5));
      change(() => ids.remove(3));
      await t.pump();
      for (var k = 1; k <= 20; k++) {
        await t.pump(_frame);
        final share = (top(t, 4) - y3) / h;
        within(_tapOut, k, share);
        expect(top(t, 3), y3, reason: 'the row taken out stays where it was');
        expect(
          top(t, 5) - top(t, 4),
          closeTo(after, 1e-6),
          reason: 'the rows after it move as one',
        );
        // Its opacity is the share still to go.
        if (share > .01) expect(faded(t, 3).single, closeTo(share * 255, 1));
      }
      await t.pumpAndSettle();
      expect(find.text('Row 3'), findsNothing);
      expect(top(t, 4), y3);
      expect(alphas(t), isEmpty);
    },
  );

  testWidgets(
    'a row put in fades in under the rows after it as they slide down, within a frame of Apple\'s',
    (t) async {
      await show(t);
      final y3 = top(t, 3), h = top(t, 4) - y3;
      change(() => ids.insert(2, 7));
      await t.pump();
      expect(top(t, 7), y3, reason: 'in its place at once');
      for (var k = 1; k <= 20; k++) {
        await t.pump(_frame);
        final share = 1 - (top(t, 3) - y3) / h;
        within(_tapIn, k, share);
        if (share < .99) {
          expect(faded(t, 7).single, closeTo((1 - share) * 255, 1));
        }
      }
      await t.pumpAndSettle();
      expect(top(t, 3), y3 + h);
    },
  );

  testWidgets(
    'the last row going: the corners of the row over it grow round and its separator fades as it goes',
    (t) async {
      ids = [1, 2, 3];
      await show(t);
      final before = slices(t);
      expect(before, hasLength(1));
      expect(before.single.$1.blRadiusX, 26);
      expect(rule(t, 2), closeTo(1, 1e-4));
      change(() => ids.remove(3));
      await t.pump();
      for (var k = 1; k <= 16; k++) {
        await t.pump(_frame);
        final shown = alphas(t).isEmpty ? 0.0 : alphas(t).first / 255,
            cut = slices(t);
        if (shown == 0) continue;
        // Its own slice first, as strong as it shows, round below; then the rows that stay, round below as much as it has gone.
        expect(cut, hasLength(2));
        expect(cut[0].$1.tlRadiusX, 0);
        expect(cut[0].$1.blRadiusX, 26);
        expect(cut[0].$2.a, closeTo(shown, .01));
        expect(cut[1].$1.tlRadiusX, 26);
        expect(cut[1].$1.blRadiusX, closeTo(26 * (1 - shown), .15));
        expect(rule(t, 2), closeTo(shown, .01));
      }
      await t.pumpAndSettle();
      expect(slices(t).single.$1.blRadiusX, 26);
      expect(rule(t, 2), 0);
    },
  );

  testWidgets(
    'a row put in last: the corners over it square off and a separator comes in with it',
    (t) async {
      ids = [1, 2];
      await show(t);
      expect(rule(t, 2), 0);
      change(() => ids.add(3));
      await t.pump();
      for (var k = 1; k <= 16; k++) {
        await t.pump(_frame);
        final shown = alphas(t).isEmpty ? 1.0 : alphas(t).first / 255,
            cut = slices(t);
        if (shown == 1) continue;
        expect(cut, hasLength(2));
        expect(cut[0].$1.blRadiusX, 26, reason: 'the new row, round below');
        expect(cut[0].$2.a, closeTo(shown, .01));
        expect(cut[1].$1.blRadiusX, closeTo(26 * (1 - shown), .15));
        expect(rule(t, 2), closeTo(shown, .01));
      }
      await t.pumpAndSettle();
      expect(slices(t).single.$1.blRadiusX, 26);
      expect(rule(t, 2), closeTo(1, 1e-4));
    },
  );

  Widget swipeable(int id) => GlassSwipeRow(
    key: ValueKey(id),
    endActions: [
      GlassSwipeAction(
        label: 'Delete',
        icon: const Icon(IconData(0xe000)),
        isDestructiveAction: true,
        onPressed: () => change(() => ids.remove(id)),
      ),
    ],
    child: SizedBox(
      height: 70.33,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 20),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text('Row $id'),
        ),
      ),
    ),
  );

  // After a destructive swipe action the row is covered as it stands: its slice of card whole, nothing of it faded.
  Future<void> covered(
    WidgetTester t,
    List<double> apple,
    double y3,
    double h,
  ) async {
    await t.pump();
    for (var k = 1; k <= 20; k++) {
      await t.pump(_frame);
      final share = (top(t, 4) - y3) / h;
      within(apple, k, share);
      if (share > .02) {
        expect(
          slices(t).first.$2.a,
          1,
          reason: 'its slice of card stays whole',
        );
        expect(faded(t, 3), isEmpty, reason: 'it is not faded');
      }
    }
    await t.pumpAndSettle();
    expect(top(t, 4), y3);
  }

  testWidgets(
    'a row deleted by a full swipe is covered without fading, on Apple\'s quicker spring',
    (t) async {
      await show(t, row: swipeable);
      final y3 = top(t, 3),
          h = top(t, 4) - y3,
          y = t.getCenter(find.text('Row 3')).dy;
      final g = await t.startGesture(Offset(405, y));
      var at = Duration.zero;
      await t.pump(const Duration(milliseconds: 50));
      for (var i = 1; i <= 19; i++) {
        at += _frame;
        await g.moveTo(Offset(405 - 25.0 * i, y), timeStamp: at);
        await t.pump(_frame);
      }
      await g.up();
      var frames = 0;
      while (ids.contains(3) && frames++ < 20) {
        await t.pump(_frame);
      }
      expect(ids, isNot(contains(3)));
      await covered(t, _swiped, y3, h);
    },
  );

  testWidgets('a row whose Delete is tapped is covered the same way', (
    t,
  ) async {
    await show(t, row: swipeable);
    final y3 = top(t, 3),
        h = top(t, 4) - y3,
        y = t.getCenter(find.text('Row 3')).dy;
    final g = await t.startGesture(Offset(300, y));
    for (var i = 0; i < 20; i++) {
      await g.moveBy(const Offset(-8.5, 0));
      await t.pump(const Duration(milliseconds: 16));
    }
    await t.pump(const Duration(milliseconds: 300));
    await g.up();
    await t.pumpAndSettle();
    await t.tap(
      find.bySemanticsLabel('Delete').evaluate().isEmpty
          ? find.byIcon(const IconData(0xe000))
          : find.bySemanticsLabel('Delete'),
    );
    expect(ids, isNot(contains(3)));
    await covered(t, _tapped, y3, h);
  });

  testWidgets(
    'with Reduce Motion the rows still move, as Apple\'s do; when nothing may move, or without keys, at once',
    (t) async {
      await show(t, calm: true);
      final y3 = top(t, 3);
      change(() => ids.remove(3));
      await t.pump();
      await t.pump(_frame);
      await t.pump(_frame);
      expect(
        top(t, 4),
        greaterThan(y3 + 20),
        reason: 'Reduce Motion: on its way',
      );
      await t.pumpAndSettle();

      ids = [1, 2, 3, 4, 5, 6];
      await show(t, still: true);
      change(() => ids.remove(3));
      await t.pump();
      expect(top(t, 4), y3, reason: 'nothing may move');
      expect(find.text('Row 3'), findsNothing);

      ids = [1, 2, 3, 4, 5, 6];
      await show(t, keyed: false);
      // The rows with keys from before go as they do; the new ones without come at once.
      await t.pumpAndSettle();
      change(() => ids.remove(3));
      await t.pump();
      expect(top(t, 4), y3, reason: 'no keys');
    },
  );

  testWidgets('the rows after one that goes keep their state', (t) async {
    await show(
      t,
      row: (id) =>
          GlassListRow(key: ValueKey(id), title: _Kept(id, () => built++)),
    );
    expect(built, 6);
    change(() => ids.remove(1));
    await t.pumpAndSettle();
    expect(built, 6, reason: 'none was built anew');
    change(() => ids.insert(0, 1));
    await t.pumpAndSettle();
    expect(built, 7);
  });

  testWidgets('a row put back before it is gone comes back from where it is', (
    t,
  ) async {
    await show(t);
    final y3 = top(t, 3), y4 = top(t, 4);
    change(() => ids.remove(3));
    await t.pump();
    for (var k = 0; k < 4; k++) {
      await t.pump(_frame);
    }
    final at = top(t, 4);
    change(() => ids.insert(2, 3));
    await t.pump();
    // It carries on a little the way it went, as a spring does, then turns.
    for (var k = 0; k < 6; k++) {
      await t.pump(_frame);
    }
    expect(top(t, 3), y3);
    expect(top(t, 4), greaterThan(at), reason: 'on its way back down');
    await t.pumpAndSettle();
    expect(top(t, 4), y4);
    expect(alphas(t), isEmpty);
    expect(t.takeException(), isNull);
  });

  // One row without a key, as a "Bring them back" row, made every row change at once.
  Widget mixed(int id) => id == 99
      ? GlassListRow(title: const Text('Row 99'), onTap: () => taps.add(99))
      : plain(id);

  testWidgets(
    'a row without a key beside rows with keys: they still move, and it comes and goes at once',
    (t) async {
      ids = [1, 2, 99, 3, 4, 5, 6];
      await show(t, row: mixed);
      final y3 = top(t, 3), h = top(t, 4) - y3, y99 = top(t, 99);
      change(() => ids.remove(3));
      await t.pump();
      for (var k = 1; k <= 20; k++) {
        await t.pump(_frame);
        within(_tapOut, k, (top(t, 4) - y3) / h);
        expect(top(t, 99), y99, reason: 'the row without a key stays');
      }
      await t.pumpAndSettle();
      expect(top(t, 4), y3);

      // The keyed row right after the one without a key: it stays after that one as it goes.
      final y4 = top(t, 4), y5 = top(t, 5);
      change(() => ids.remove(4));
      await t.pump();
      await t.pump(_frame);
      await t.pump(_frame);
      expect(top(t, 4), y4, reason: 'stays in its place');
      expect(top(t, 5), inExclusiveRange(y4, y5), reason: 'on its way up');
      await t.pumpAndSettle();

      // The row without a key goes at once, and so the rows after it move up at once.
      final y1 = top(t, 1), y2 = top(t, 2), at5 = top(t, 5);
      change(() => ids.remove(99));
      await t.pump();
      expect(find.text('Row 99'), findsNothing);
      expect(top(t, 5), closeTo(at5 - h, .01));
      expect([top(t, 1), top(t, 2)], [y1, y2]);

      // And comes at once.
      change(() => ids.insert(2, 99));
      await t.pump();
      expect(top(t, 99), y99);
      expect(top(t, 5), closeTo(at5, .01));
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'rows with keys beside one without keep their state as rows come and go',
    (t) async {
      ids = [1, 99, 2, 3];
      await show(
        t,
        row: (id) => id == 99
            ? const GlassListRow(title: Text('Row 99'))
            : GlassListRow(key: ValueKey(id), title: _Kept(id, () => built++)),
      );
      expect(built, 3);
      change(() => ids.remove(1));
      await t.pumpAndSettle();
      change(() => ids.insert(0, 4));
      await t.pumpAndSettle();
      expect(built, 4, reason: 'only the new one was built');
    },
  );

  testWidgets('a row that goes is not read or touched, and the keyboard passes '
      'it', (t) async {
    final s = t.ensureSemantics();
    await show(t);
    final at = t.getCenter(find.text('Row 3'));
    expect(heard(t), contains('Row 3'));
    FocusNode of(int id) =>
        Focus.of(t.element(find.text('Row $id')), createDependency: false);
    final keys = of(3)..requestFocus();
    await t.pump();
    expect(keys.hasPrimaryFocus, isTrue);
    change(() => ids.remove(3));
    await t.pump();
    await t.pump(_frame);
    expect(heard(t), isNot(contains('Row 3')));
    expect(heard(t), contains('Row 4'));
    expect(keys.hasFocus, isFalse);
    expect(keys.canRequestFocus, isFalse);
    expect(of(4).canRequestFocus, isTrue);
    await t.tapAt(at - const Offset(0, 20));
    expect(taps, isEmpty);
    await t.pumpAndSettle();
    s.dispose();
  });
}

class _Kept extends StatefulWidget {
  const _Kept(this.id, this.built);

  final int id;
  final VoidCallback built;

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> {
  @override
  void initState() {
    super.initState();
    widget.built();
  }

  @override
  Widget build(BuildContext context) => Text('Row ${widget.id}');
}
