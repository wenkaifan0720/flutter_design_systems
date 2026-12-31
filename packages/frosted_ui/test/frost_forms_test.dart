// A panel's frost forms as it opens and melts as it closes: a menu, a
// select's list, a dialog, a sheet and the command palette grow their backdrop's blur from none to
// their own and lay their tint and words at the same share, never an Opacity
// over a blur (one there reads an empty layer). The grow stays. Under
// FrostedMotion.still the frost stands whole from the first frame.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';

void _drop(Object? _) {}

double? _sigma(ui.ImageFilter? f) {
  if (f == null) return null;
  final m = RegExp(r'blur\(([0-9.]+)').firstMatch(f.toString());
  return m == null ? null : double.parse(m.group(1)!);
}

/// The blur of the first glass under [of] (a backdrop filter that blurs).
double _panelBlur(WidgetTester t, Finder of) {
  for (final f in t.widgetList<BackdropFilter>(
    find.descendant(of: of, matching: find.byType(BackdropFilter)),
  )) {
    final s = _sigma(f.filter);
    if (s != null) return s;
  }
  return -1;
}

/// The share the panel's face (its tint and words) is laid at: the least
/// opacity over [words].
double _faceShare(WidgetTester t, Finder words) {
  var share = 1.0;
  RenderObject? node = t.renderObject(words.first);
  while (node != null) {
    if (node is RenderOpacity) share *= node.opacity;
    if (node is RenderAnimatedOpacity) share *= node.opacity.value;
    node = node.parent;
  }
  return share;
}

/// Every blur on screen with an Opacity under 1 above it. The lighter patch of
/// a highlighted row isn't one: it only changes colours.
List<String> _fadedBlurs(WidgetTester t) {
  final out = <String>[];
  for (final e in t.elementList(find.byType(BackdropFilter))) {
    if (_sigma((e.widget as BackdropFilter).filter) == null) continue;
    final node = e.renderObject;
    var p = node?.parent;
    while (p != null) {
      final o = p is RenderOpacity
          ? p.opacity
          : p is RenderAnimatedOpacity
          ? p.opacity.value
          : 1.0;
      if (o < 1) out.add('$node under $p at $o');
      p = p.parent;
    }
  }
  return out;
}

Future<void> _app(
  WidgetTester t,
  Widget home, {
  FrostedMotion? motion,
  Size size = const Size(390, 844),
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    FrostedApp(
      debugShowCheckedModeBanner: false,
      theme: motion == null ? null : FrostedThemeData(motion: motion),
      home: FrostedScaffold(scroll: false, body: Center(child: home)),
    ),
  );
  await t.pumpAndSettle();
}

Widget _menuButton() => Builder(
  builder: (anchor) => FrostedButton.glass(
    onPressed: () => showFrostedMenu<String>(
      anchor,
      items: const [
        FrostedMenuItem('rename', Text('Rename')),
        FrostedMenuItem('delete', Text('Delete')),
      ],
    ),
    child: const Text('More'),
  ),
);

/// Opens with [open], reads the frost part way in, whole, and part way out
/// (closed by Escape), the panel found by [panel] and its words by [words].
Future<void> _formsAndMelts(
  WidgetTester t, {
  required Future<void> Function() open,
  required Finder Function() panel,
  required Finder Function() words,
  required Duration early,
  Duration? closeEarly,
  Future<void> Function()? close,
}) async {
  await open();
  await t.pump();
  await t.pump(early);
  final midBlur = _panelBlur(t, panel());
  final midShare = _faceShare(t, words());
  expect(_fadedBlurs(t), isEmpty, reason: 'opening');
  await t.pumpAndSettle();
  final whole = _panelBlur(t, panel());
  // ignore: avoid_print
  print(
    'FORMS open: blur ${midBlur.toStringAsFixed(2)} of '
    '${whole.toStringAsFixed(2)}, words at ${midShare.toStringAsFixed(2)}',
  );
  expect(whole, greaterThan(0));
  expect(midBlur, lessThan(whole * .9), reason: 'the frost forms');
  expect(midShare, lessThan(.95), reason: 'the tint and words form');
  expect(midShare, greaterThan(0));
  expect(_faceShare(t, words()), 1);
  if (close != null) {
    await close();
  } else {
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
  }
  await t.pump();
  await t.pump(closeEarly ?? early);
  final outBlur = _panelBlur(t, panel());
  final outShare = _faceShare(t, words());
  // ignore: avoid_print
  print(
    'FORMS close: blur ${outBlur.toStringAsFixed(2)}, words at '
    '${outShare.toStringAsFixed(2)}',
  );
  expect(_fadedBlurs(t), isEmpty, reason: 'closing');
  expect(outBlur, lessThan(whole * .95), reason: 'the frost melts');
  expect(outShare, lessThan(.95), reason: 'the tint and words melt');
  await t.pumpAndSettle();
}

class _Toured extends StatefulWidget {
  const _Toured();

  @override
  State<_Toured> createState() => _TouredState();
}

class _TouredState extends State<_Toured> {
  final _target = GlobalKey();
  int? _step;

  @override
  Widget build(BuildContext context) => FrostedTour(
    steps: [
      FrostedTourStep(target: _target, title: 'Search', body: 'By its words.'),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Center(
      child: FrostedButton(
        key: _target,
        onPressed: () => setState(() => _step = 0),
        child: const Text('Show me'),
      ),
    ),
  );
}

void main() {
  testWidgets("a tour's card", (t) async {
    await _app(t, const _Toured());
    await _formsAndMelts(
      t,
      open: () async {
        await t.tap(find.text('Show me'));
        // The card is measured before it comes.
        await t.pump();
      },
      panel: () => find.byType(FrostedPanel),
      words: () => find.text('By its words.'),
      early: const Duration(milliseconds: 50),
      close: () async {
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pump();
      },
    );
    expect(find.text('By its words.'), findsNothing);
  });

  testWidgets('a menu', (t) async {
    await _app(t, _menuButton());
    await _formsAndMelts(
      t,
      open: () => t.tap(find.text('More')),
      panel: () => find.byType(FrostedMenu<String>),
      words: () => find.text('Rename'),
      early: const Duration(milliseconds: 50),
    );
    expect(find.text('Rename'), findsNothing);
  });

  testWidgets("a select's list", (t) async {
    await _app(
      t,
      const SizedBox(
        width: 300,
        child: FrostedSelect<int>(
          labelText: 'Plan',
          value: 1,
          onChanged: _drop,
          options: [
            FrostedSelectOption(1, Text('Starter')),
            FrostedSelectOption(2, Text('Team')),
          ],
        ),
      ),
    );
    await _formsAndMelts(
      t,
      open: () => t.tap(find.text('Starter')),
      panel: () => find.byType(FrostedMenu<int>),
      words: () => find.text('Team'),
      early: const Duration(milliseconds: 50),
    );
  });

  testWidgets('a dialog', (t) async {
    await _app(
      t,
      Builder(
        builder: (context) => FrostedButton(
          onPressed: () => showFrostedDialog<void>(
            context,
            builder: (context) => FrostedDialog(
              title: const Text('Delete this note?'),
              confirmLabel: const Text('Delete'),
              cancelLabel: const Text('Keep'),
              onConfirm: () => Navigator.pop(context),
              onCancel: () => Navigator.pop(context),
            ),
          ),
          child: const Text('Open'),
        ),
      ),
    );
    await _formsAndMelts(
      t,
      open: () => t.tap(find.text('Open')),
      panel: () => find.byType(FrostedDialog),
      words: () => find.text('Delete this note?'),
      early: const Duration(milliseconds: 40),
      close: () => t.tap(find.text('Keep')),
    );
  });

  testWidgets('a sheet', (t) async {
    await _app(
      t,
      Builder(
        builder: (context) => FrostedButton(
          onPressed: () => showFrostedBottomSheet<void>(
            context,
            builder: (context) => const FrostedBottomSheet(
              title: Text('Sort by'),
              child: Text('Newest first'),
            ),
          ),
          child: const Text('Open'),
        ),
      ),
    );
    await _formsAndMelts(
      t,
      open: () => t.tap(find.text('Open')),
      panel: () => find.byType(FrostedBottomSheet),
      words: () => find.text('Sort by'),
      early: const Duration(milliseconds: 16),
      closeEarly: const Duration(milliseconds: 150),
    );
  });

  testWidgets('an action sheet in a wide window', (t) async {
    await _app(
      t,
      Builder(
        builder: (context) => FrostedButton(
          onPressed: () => showFrostedActionSheet<String>(
            context,
            builder: (_) => const FrostedActionSheet<String>(
              title: Text('File actions'),
              actions: [FrostedActionSheetAction(Text('Pin'), value: 'pin')],
            ),
          ),
          child: const Text('Open'),
        ),
      ),
      size: const Size(1280, 800),
    );
    await _formsAndMelts(
      t,
      open: () => t.tap(find.text('Open')),
      panel: () => find.byType(FrostedActionSheet<String>),
      words: () => find.text('Pin'),
      early: const Duration(milliseconds: 40),
    );
    expect(find.text('Pin'), findsNothing);
  });

  testWidgets('the command palette', (t) async {
    await _app(
      t,
      Builder(
        builder: (context) => FrostedButton(
          onPressed: () => FrostedCommand.show(
            context,
            commands: const [RawCommand(label: 'Review note')],
          ),
          child: const Text('Open'),
        ),
      ),
      size: const Size(1280, 800),
    );
    await _formsAndMelts(
      t,
      open: () => t.tap(find.text('Open')),
      panel: () => find.byType(FrostedPanel),
      words: () => find.text('Review note'),
      early: const Duration(milliseconds: 40),
    );
    expect(find.text('Review note'), findsNothing);
  });

  testWidgets('a popover', (t) async {
    await _app(
      t,
      FrostedPopover(
        semanticLabel: 'Filter',
        builder: (context, controller, _) => FrostedButton.glass(
          onPressed: () =>
              controller.isOpen ? controller.close() : controller.open(),
          child: const Text('Filter'),
        ),
        content: const Text('Only unread'),
      ),
    );
    await _formsAndMelts(
      t,
      open: () => t.tap(find.text('Filter')),
      panel: () => find.byType(FrostedPanel),
      words: () => find.text('Only unread'),
      early: const Duration(milliseconds: 30),
    );
  });

  testWidgets('under FrostedMotion.still a menu stands whole at once', (
    t,
  ) async {
    await _app(t, _menuButton(), motion: FrostedMotion.still);
    await t.tap(find.text('More'));
    await t.pump();
    await t.pump();
    final whole = _panelBlur(t, find.byType(FrostedMenu<String>));
    expect(whole, greaterThan(0));
    expect(_faceShare(t, find.text('Rename')), 1);
    await t.pumpAndSettle();
    expect(_panelBlur(t, find.byType(FrostedMenu<String>)), whole);
  });
}
