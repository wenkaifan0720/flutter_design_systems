// testLeading passes in an app that says how its texts share their lines, and
// TextLeadings finds a text style that comes with both leading distributions,
// wherever the distribution comes from, and nothing else.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/text_leading.dart';

const _body = TextStyle(fontSize: 16, height: 1.5);
final _even = _body.copyWith(leadingDistribution: TextLeadingDistribution.even);

void main() {
  // Code in which every style with a height says how it shares it.
  final code = Directory.systemTemp.createTempSync('leading');
  tearDownAll(() => code.deleteSync(recursive: true));
  File('${code.path}/style.dart').writeAsStringSync('''
const plain = TextStyle(fontSize: 16);
const even = TextStyle(
  fontSize: 16, // height: 1
  height: 24 / 16,
  leadingDistribution: TextLeadingDistribution.even,
);
const within = Span(height: 2, style: TextStyle(shadows: [Shadow(height: 1)]));
''');
  testLeading(
    lib: code.path,
    app: (home) => WidgetsApp(
      color: const Color(0xFF000000),
      builder: (context, _) => DefaultTextStyle(style: _even, child: home),
    ),
    field: (hint, lines) => SizedBox(height: 20.0 * lines),
  );

  Future<List<String>> mixed(WidgetTester tester, List<Widget> texts) async {
    final leadings = TextLeadings();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: Column(children: texts),
        ),
      ),
    );
    leadings.add(tester, 'a page');
    return leadings.mixed;
  }

  testWidgets('a style with both distributions is found', (tester) async {
    expect(
      await mixed(tester, [
        Text('One', style: _even),
        const Text('Two', style: _body),
      ]),
      [
        'the default font at 16.0, height 1.500: even for "One" in a page, '
            'proportional for "Two" in a page',
      ],
    );
  });

  testWidgets(
    'a span takes the distribution from the one around it, and a text '
    'from the DefaultTextHeightBehavior',
    (tester) async {
      expect(
        await mixed(tester, [
          Text.rich(
            TextSpan(
              style: _even,
              children: const [TextSpan(text: 'One', style: _body)],
            ),
          ),
          const DefaultTextHeightBehavior(
            textHeightBehavior: TextHeightBehavior(
              leadingDistribution: TextLeadingDistribution.even,
            ),
            child: Text('Two', style: _body),
          ),
        ]),
        isEmpty,
      );
    },
  );

  testWidgets('a text field counts too', (tester) async {
    final text = TextEditingController(text: 'Two');
    final focus = FocusNode();
    addTearDown(text.dispose);
    addTearDown(focus.dispose);
    expect(
      await mixed(tester, [
        Text('One', style: _even),
        EditableText(
          controller: text,
          focusNode: focus,
          style: _body,
          cursorColor: const Color(0xFF000000),
          backgroundCursorColor: const Color(0xFF000000),
        ),
      ]),
      hasLength(1),
    );
  });

  testWidgets('another size, or no height, is another style', (tester) async {
    expect(
      await mixed(tester, [
        Text('One', style: _even),
        Text('Two', style: _body.copyWith(fontSize: 17)),
        const Text('Three', style: TextStyle(fontSize: 16)),
      ]),
      isEmpty,
    );
  });
}
