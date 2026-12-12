// A pane stays round its contents when they change their own height: nothing
// tells the pane, as nothing does when a fold in it opens or a field grows.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

/// Contents that change their own size.
class _Grows extends StatefulWidget {
  const _Grows({super.key});

  @override
  State<_Grows> createState() => _GrowsState();
}

class _GrowsState extends State<_Grows> {
  Size _size = const Size(120, 30);

  void to(double height, {double width = 120}) =>
      setState(() => _size = Size(width, height));

  @override
  Widget build(BuildContext context) => SizedBox.fromSize(size: _size);
}

final _grows = GlobalKey<_GrowsState>();

Widget _pane({Widget? child}) => TermPane(
  title: const Text('main'),
  footer: const Text('3 of 12'),
  child: child ?? _Grows(key: _grows),
);

Future<void> _show(
  WidgetTester tester,
  Widget part, {
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
  double width = 390,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, 900);
  addTearDown(tester.view.reset);
  await tester.runAsync(termLoadFonts);
  await tester.pumpWidget(
    TermApp(
      key: UniqueKey(),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: Directionality(
            textDirection: direction,
            child: Align(alignment: AlignmentDirectional.topStart, child: part),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The pane holds [inside], and its frame and the words in its last line are
/// where its edges are.
void _holds(WidgetTester tester, Finder pane, Finder inside, String reason) {
  expect(tester.takeException(), isNull, reason: reason);
  final edge = tester.getRect(pane);
  final line = tester.element(pane).termGrid.lineHeight;
  final frame = tester.getRect(
    find.descendant(of: pane, matching: find.byType(CustomPaint)).first,
  );
  expect(frame, rectMoreOrLessEquals(edge, epsilon: .1), reason: reason);
  final content = tester.getRect(inside);
  expect(content.top, greaterThan(edge.top), reason: reason);
  expect(content.bottom, lessThan(edge.bottom), reason: reason);
  final words = tester.getRect(
    find.descendant(of: pane, matching: find.textContaining('3 of 12')).last,
  );
  expect(words.center.dy, closeTo(edge.bottom - line / 2, 1), reason: reason);
}

void main() {
  for (final width in const [390.0, 1440.0]) {
    for (final scale in const [1.0, 2.0]) {
      for (final direction in TextDirection.values) {
        final at = '${direction.name} at $width, ${scale}x';
        testWidgets('grows and shrinks with its contents, $at', (tester) async {
          await _show(
            tester,
            SingleChildScrollView(child: _pane()),
            direction: direction,
            scale: scale,
            width: width,
          );
          final pane = find.byType(TermPane);
          final inside = find.byType(_Grows);
          _holds(tester, pane, inside, 'at first');
          final first = tester.getSize(pane);

          _grows.currentState!.to(205);
          await tester.pumpAndSettle();
          _holds(tester, pane, inside, 'grown');
          expect(tester.getSize(inside).height, 205);
          expect(tester.getSize(pane).height, greaterThan(first.height + 150));

          _grows.currentState!.to(30);
          await tester.pumpAndSettle();
          _holds(tester, pane, inside, 'small again');
          expect(tester.getSize(pane), first);

          _grows.currentState!.to(30, width: 200);
          await tester.pumpAndSettle();
          _holds(tester, pane, inside, 'wider');
          expect(tester.getSize(inside).width, 200);
        });
      }
    }
  }

  testWidgets('shrinks back in a room it had filled', (tester) async {
    await _show(
      tester,
      ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 300),
        child: _pane(),
      ),
    );
    final pane = find.byType(TermPane);
    final inside = find.byType(_Grows);
    final first = tester.getSize(pane);

    _grows.currentState!.to(900);
    await tester.pumpAndSettle();
    _holds(tester, pane, inside, 'full');
    expect(tester.getSize(pane).height, greaterThan(250));

    _grows.currentState!.to(30);
    await tester.pumpAndSettle();
    _holds(tester, pane, inside, 'small again');
    expect(tester.getSize(pane), first);
  });

  testWidgets('a pane in a pane takes both along', (tester) async {
    await _show(tester, SingleChildScrollView(child: _pane(child: _pane())));
    final outer = find.byType(TermPane).first;
    final inner = find.byType(TermPane).last;
    final inside = find.byType(_Grows);
    for (final height in const [205.0, 30.0, 47.5]) {
      _grows.currentState!.to(height);
      await tester.pumpAndSettle();
      _holds(tester, inner, inside, 'inner, $height');
      _holds(tester, outer, inner, 'outer, $height');
      expect(tester.getSize(inside).height, height);
    }
  });

  testWidgets('a fold in a pane opens and closes', (tester) async {
    await _show(
      tester,
      SingleChildScrollView(
        child: _pane(
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 13),
              TermDisclosure(
                title: Text('Monday'),
                child: SizedBox(height: 175, child: Text('two entries')),
              ),
            ],
          ),
        ),
      ),
    );
    final pane = find.byType(TermPane);
    final fold = find.byType(TermDisclosure);
    final shut = tester.getSize(pane);
    await tester.tap(find.text('Monday'));
    await tester.pumpAndSettle();
    _holds(tester, pane, fold, 'open');
    expect(tester.getSize(pane).height, greaterThan(shut.height + 120));
    await tester.tap(find.text('Monday'));
    await tester.pumpAndSettle();
    _holds(tester, pane, fold, 'shut');
    expect(tester.getSize(pane), shut);
  });
}
