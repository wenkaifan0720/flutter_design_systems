// A dialog's and a sheet's acts stand side by side wherever they fit and stack
// where they don't, at every width alike: whether the window came to it from
// narrower or from wider. Stacked, an act's word is set larger, and a bar that
// read its room from that kept its stack in widths where the row fits.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

const _keep = 'Keep';
const _delete = 'Delete';

Widget _dialog() => FrostedDialog(
  title: const Text('Delete this rule?'),
  confirmLabel: const Text(_delete),
  cancelLabel: const Text(_keep),
  isDestructiveAction: true,
  onConfirm: () {},
  onCancel: () {},
);

Widget _sheet() => FrostedSheetShell(
  title: const Text('Delete this rule?'),
  foot: [
    FrostedButton.glass(onPressed: () {}, child: const Text(_keep)),
    FrostedButton(onPressed: () {}, child: const Text(_delete)),
  ],
  children: const [Text('It stops tonight.')],
);

// A label that is not a Text, and an act of the app's own beside Frosted's.
Widget _own() => FrostedSheetShell(
  title: const Text('Delete this rule?'),
  foot: [
    const SizedBox(width: 90, height: 40, child: Text(_keep)),
    FrostedButton(
      onPressed: () {},
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(_delete)),
          SizedBox(width: 6),
          Text('3'),
        ],
      ),
    ),
  ],
  children: const [Text('It stops tonight.')],
);

// The part at [width], in a screen that does not change: only its own room
// does, as a resized pane's.
Widget _at(
  double width,
  Widget part, {
  required TextDirection direction,
  required double scale,
}) => FrostedApp(
  debugShowCheckedModeBanner: false,
  builder: (context, page) => Directionality(
    textDirection: direction,
    child: MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: page!,
    ),
  ),
  home: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: width, child: part),
  ),
);

bool _stacked(WidgetTester t) {
  final keep = t.getRect(find.text(_keep));
  final delete = t.getRect(find.text(_delete));
  final stacked = delete.bottom <= keep.top;
  if (!stacked) {
    expect(
      keep.center.dy,
      moreOrLessEquals(delete.center.dy, epsilon: 3),
      reason: 'side by side, on one line',
    );
  }
  return stacked;
}

// Every box's size: the two ways to a width end in one layout.
List<Size> _sizes(WidgetTester t) => [
  for (final box in t.allRenderObjects.whereType<RenderBox>()) box.size,
];

void main() {
  setUpAll(frostedLoadFonts);

  final widths = [for (var w = 150.0; w <= 560; w += 10) w];

  for (final (name, part) in [
    ('a dialog', _dialog),
    ('a sheet', _sheet),
    ("a sheet with an app's own act and label", _own),
  ]) {
    for (final direction in TextDirection.values) {
      for (final scale in [1.0, 2.0]) {
        final where = '$name, ${direction.name}, ${scale}x';

        Future<void> at(WidgetTester t, double width) => t.pumpWidget(
          _at(width, part(), direction: direction, scale: scale),
        );

        void view(WidgetTester t) {
          t.view
            ..physicalSize = const Size(590, 1200)
            ..devicePixelRatio = 1;
          addTearDown(t.view.reset);
        }

        testWidgets('widened after it was narrow, the acts stand as they do '
            'at that width from the start: $where', (t) async {
          view(t);
          final alone = <double, (bool, List<Size>)>{};
          for (final width in widths) {
            await t.pumpWidget(const SizedBox());
            await at(t, width);
            await t.pumpAndSettle();
            alone[width] = (_stacked(t), _sizes(t));
          }
          expect(
            {for (final (stacked, _) in alone.values) stacked},
            {true, false},
            reason: 'the widths hold both a stack and a row',
          );

          await t.pumpWidget(const SizedBox());
          for (final (way, path) in [
            ('widening', widths),
            ('narrowing', widths.reversed),
          ]) {
            for (final width in path) {
              await at(t, width);
              await t.pumpAndSettle();
              expect(_stacked(t), alone[width]!.$1, reason: '$width, $way');
              expect(_sizes(t), alone[width]!.$2, reason: '$width, $way');
            }
          }
          expect(t.takeException(), isNull);
        });

        testWidgets('as the width changes, no frame shows one form with the '
            "other's words: $where", (t) async {
          view(t);
          await at(t, widths.first);
          await t.pumpAndSettle();
          for (final width in [...widths, ...widths.reversed]) {
            await at(t, width);
            final first = _sizes(t);
            await t.pumpAndSettle();
            expect(first, _sizes(t), reason: '$width');
          }
          expect(t.takeException(), isNull);
        });
      }
    }
  }

  group('at one width, a stack becomes a row again', () {
    Future<void> sheet(
      WidgetTester t, {
      double scale = 1,
      String delete = _delete,
      FrostedThemeData? theme,
      FocusNode? node,
      double width = 300,
    }) => t.pumpWidget(
      _at(
        width,
        FrostedTheme(
          data: theme ?? FrostedThemeData.opal(),
          child: FrostedSheetShell(
            title: const Text('Delete this rule?'),
            foot: [
              FrostedButton.glass(onPressed: () {}, child: const Text(_keep)),
              FrostedButton(
                focusNode: node,
                onPressed: () {},
                child: Text(delete, key: const ValueKey(_delete)),
              ),
            ],
            children: const [Text('It stops tonight.')],
          ),
        ),
        direction: TextDirection.ltr,
        scale: scale,
      ),
    );

    bool stacked(WidgetTester t) =>
        t.getRect(find.byKey(const ValueKey(_delete))).bottom <=
        t.getRect(find.text(_keep)).top;

    // The row as a sheet that never stacked lays it out.
    Future<List<Size>> row(WidgetTester t) async {
      await t.pumpWidget(const SizedBox());
      await sheet(t);
      await t.pumpAndSettle();
      expect(stacked(t), isFalse);
      return _sizes(t);
    }

    testWidgets('as the text comes back from twice its size', (t) async {
      await sheet(t, scale: 2.4);
      await t.pumpAndSettle();
      expect(stacked(t), isTrue);
      await sheet(t);
      await t.pumpAndSettle();
      expect(_sizes(t), await row(t));
    });

    testWidgets('as a word gets shorter, the act keeping its focus both '
        'ways', (t) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await sheet(t, node: node);
      node.requestFocus();
      await t.pumpAndSettle();
      await sheet(t, node: node, delete: 'Delete it from every device');
      await t.pumpAndSettle();
      expect(stacked(t), isTrue);
      expect(node.hasPrimaryFocus, isTrue);
      await sheet(t, node: node);
      await t.pumpAndSettle();
      expect(stacked(t), isFalse);
      expect(node.hasPrimaryFocus, isTrue);
    });

    testWidgets("as a theme's words get smaller, a stacked act's own size "
        'staying', (t) async {
      final opal = FrostedThemeData.opal();
      final large = opal.copyWith(
        textTheme: opal.textTheme.copyWith(
          labelLarge: opal.textTheme.labelLarge.copyWith(
            fontSize: FrostedChromeMetrics.buttonWideFontSize,
          ),
        ),
      );
      final turned = <double>[];
      for (var width = 180.0; width <= 240; width += 4) {
        await t.pumpWidget(const SizedBox());
        await sheet(t, theme: large, width: width);
        await t.pumpAndSettle();
        final before = stacked(t);
        await sheet(t, theme: opal, width: width);
        await t.pumpAndSettle();
        final after = _sizes(t);
        if (before && !stacked(t)) turned.add(width);
        await t.pumpWidget(const SizedBox());
        await sheet(t, theme: opal, width: width);
        await t.pumpAndSettle();
        expect(after, _sizes(t), reason: '$width');
      }
      expect(turned, isNotEmpty, reason: 'widths only the smaller words fit');
    });
  });
}
