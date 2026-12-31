import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawTagInput;

import 'support/sizes.dart';

/// A key in a place [box] high that is drawn [face] high, [at] from the left.
DrawnKey _key(
  String label,
  double at, {
  required double box,
  double? face,
  bool isField = false,
}) => DrawnKey(
  label,
  'Button',
  Rect.fromCenter(center: Offset(at, 100), width: 90, height: box),
  (100 - (face ?? box) / 2, 100 + (face ?? box) / 2),
  null,
  choice: false,
  grows: false,
  floats: false,
  isField: isField,
);

List<String> _faults(List<DrawnKey> keys) => [
  ...heightFaults(DrawnPage(const [], keys, const [], const [])),
];

/// A choice in a place 40 high, its words in one line; [ring] is how high the
/// ring round it is drawn.
class RowField extends StatelessWidget {
  const RowField(this.label, {this.ring, super.key});

  final String label;
  final double? ring;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    onTap: () {},
    label: label,
    excludeSemantics: true,
    child: SizedBox(
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (ring case final height?)
            Positioned(
              left: 0,
              right: 0,
              height: height,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(width: 2, color: const Color(0xFF0000FF)),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                height: 20 / 16,
                color: Color(0xFF000000),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A round key 30 high on a square foot of 2.
class FootKey extends StatelessWidget {
  const FootKey(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    onTap: () {},
    label: label,
    excludeSemantics: true,
    child: const SizedBox(
      width: 60,
      height: 32,
      // The foot shows under the face, and beside its lower corners.
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFFFFFFF),
              Color(0xFF808080),
              Color(0xFF808080),
            ],
            stops: [0, .5, .5, 1],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: 2),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xFFDDDDDD),
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<List<String>> _drawnFaults(
  WidgetTester tester,
  List<Widget> rows,
) async {
  // A pixel of the picture is one of the page.
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(400, 300);
  addTearDown(tester.view.reset);
  final heard = tester.ensureSemantics();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: rows),
        ),
      ),
    ),
  );
  final faults = [...heightFaults(await DrawnPage.of(tester))];
  heard.dispose();
  return faults;
}

/// A field in a frame [height] high.
class FramedField extends StatelessWidget {
  const FramedField(this.child, {required this.height, super.key});

  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    width: 300,
    alignment: Alignment.topLeft,
    decoration: BoxDecoration(
      border: Border.all(width: 2, color: const Color(0xFF0000FF)),
    ),
    child: child,
  );
}

Widget _entry(TextEditingController controller, FocusNode node) => EditableText(
  controller: controller,
  focusNode: node,
  style: const TextStyle(fontSize: 14, color: Color(0xFF000000)),
  cursorColor: const Color(0xFF000000),
  backgroundCursorColor: const Color(0xFF000000),
);

/// Two fields for [tags], 40 and [height] high.
Widget _tagFields(List<String> tags, {required double height}) => SizedBox(
  width: 300,
  height: 200,
  child: Overlay.wrap(
    child: Column(
      spacing: 20,
      children: [
        for (final high in [40.0, height])
          FramedField(
            RawTagInput<String>(
              values: tags,
              onChanged: (_) {},
              fieldBuilder: (context, field) =>
                  _entry(field.controller, field.focusNode),
              optionBuilder: (context, option, states) => Text(option),
              tagBuilder: (context, value, tag) =>
                  SizedBox(width: 80, height: 12, child: Text(value)),
              layoutBuilder: (context, tags, entry) => SizedBox(
                height: high - 4,
                child: Wrap(
                  children: [
                    ...tags,
                    SizedBox(width: 120, child: entry),
                  ],
                ),
              ),
            ),
            height: high,
          ),
      ],
    ),
  ),
);

void main() {
  testWidgets('an empty tag input is measured by its field, and one with tags '
      'not by the room they leave', (tester) async {
    Future<List<String>> faults(List<String> tags, double height) =>
        _drawnFaults(tester, [_tagFields(tags, height: height)]);
    expect(await faults([], 40), isEmpty);
    expect(await faults([], 56), hasLength(1));
    expect(await faults(['Leo'], 56), isEmpty);
  });

  testWidgets('a ring that ends where the next row begins is no face of that '
      'row', (tester) async {
    // From the ring's edge to the end of the next row's letters is 24 or 25
    // pixels, as the system draws them.
    expect(
      await _drawnFaults(tester, const [
        RowField('Open studio', ring: 40),
        RowField('Fieldwork'),
      ]),
      isEmpty,
    );
  });

  testWidgets('what the key beside it ends with is a part of a key, not of the '
      'row', (tester) async {
    // Six pixels from the second one is the first one's end, round above and
    // with the same foot below.
    expect(
      await _drawnFaults(tester, const [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FootKey('Delete one'),
            SizedBox(width: 4),
            FootKey('Delete two'),
          ],
        ),
      ]),
      isEmpty,
    );
  });

  testWidgets("a key's edge on a line of the page's ground is its own", (
    tester,
  ) async {
    expect(
      await _drawnFaults(tester, const [
        RowField('Open studio', ring: 40),
        SizedBox(height: 8),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -20,
              right: -20,
              bottom: -1,
              height: 1,
              child: ColoredBox(color: Color(0xFFCCCCCC)),
            ),
            RowField('Fieldwork', ring: 40),
          ],
        ),
      ]),
      isEmpty,
    );
  });

  testWidgets('two faces of two heights are told as drawn', (tester) async {
    expect(
      await _drawnFaults(tester, const [
        RowField('Open studio', ring: 40),
        SizedBox(height: 8),
        RowField('Fieldwork', ring: 32),
      ]),
      ['kind: RowField is 32 ("Fieldwork") and 40 ("Open studio") high'],
    );
  });

  test('a pale edge that the picture shows one pixel farther is no height of '
      'its own', () {
    expect(
      _faults([
        _key('Cancel', 100, box: 46, face: 44),
        _key('Save', 200, box: 46, face: 45),
      ]),
      isEmpty,
    );
    expect(
      _faults([
        _key('Assignee', 100, box: 44, face: 42),
        _key('Project', 400, box: 44, face: 43),
      ]),
      isEmpty,
    );
  });

  test('keys of two heights are told, in a row and of one kind', () {
    for (final (one, other) in [
      (_key('Cancel', 100, box: 44), _key('Save', 200, box: 46)),
      // In places of one height, too.
      (_key('Cancel', 100, box: 48, face: 44), _key('Save', 200, box: 48)),
      (
        _key('Cancel', 100, box: 48, face: 40),
        _key('Save', 200, box: 48, face: 44),
      ),
      // One pixel apart as drawn, but not in places of one height.
      (
        _key('Cancel', 100, box: 44, face: 44),
        _key('Save', 200, box: 46, face: 45),
      ),
    ]) {
      final faults = _faults([one, other]);
      expect(faults, hasLength(2), reason: '$faults');
      expect(faults.first, startsWith('row: "Cancel" is '));
      expect(faults.last, startsWith('kind: Button with a sign is '));
    }
  });

  test('an empty field is measured beside another, not beside the key inside '
      'one', () {
    final cross = _key('Delete Leo Silva', 100, box: 30);
    final budget = _key('Budget', 400, box: 40, isField: true);
    expect(_faults([cross, budget]), isEmpty);
    expect(
      _faults([cross, budget, _key('Rate', 700, box: 32, isField: true)]),
      ['kind: Button with nothing in it is 32 ("Rate") and 40 ("Budget") high'],
    );
  });

  test('a third key of the other height is found behind one that agrees', () {
    expect(
      _faults([
        _key('One', 100, box: 46, face: 45),
        _key('Two', 400, box: 46, face: 44),
        _key('Three', 700, box: 46, face: 46),
      ]),
      hasLength(1),
    );
  });
}
