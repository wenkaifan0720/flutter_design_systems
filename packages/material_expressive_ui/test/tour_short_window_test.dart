// A tour's card in a short window (a phone on its side, a low browser window):
// a step's long words scroll, and Skip, Back and Next stay whole and in
// reach, at 100% and 200% text and in both reading directions, also for a step
// whose words grow while it is up.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core/ui_core.dart';

const _short = {
  TextDirection.ltr: 'Find any task by its words.',
  TextDirection.rtl: 'ابحث عن أي مهمة بكلماتها.',
};

final _target = GlobalKey(debugLabel: 'target');

class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  int? step = 0;
  var _sentences = 1;

  /// Gives every step [count] sentences.
  void write(int count) => setState(() => _sentences = count);

  void show(int at) => setState(() => step = at);

  @override
  Widget build(BuildContext context) {
    final body = List.filled(
      _sentences,
      _short[Directionality.of(context)]!,
    ).join(' ');
    return ExpressiveTour(
      steps: [
        for (final title in const ['One', 'Two', 'Three'])
          ExpressiveTourStep(
            target: _target,
            title: title,
            description: Text(body),
          ),
      ],
      step: step,
      onStepChanged: (next) => setState(() => step = next),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: SizedBox(key: _target, width: 96, height: 40),
      ),
    );
  }
}

Future<void> _show(
  WidgetTester tester, {
  required Size window,
  required TextDirection direction,
  required double scale,
}) async {
  tester.view.physicalSize = window;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  await tester.pumpWidget(
    ExpressiveApp(
      key: UniqueKey(),
      builder: (context, page) =>
          Directionality(textDirection: direction, child: page!),
      home: const _Host(),
    ),
  );
  await tester.pumpAndSettle();
}

/// The button or the link that says [label].
Finder _button(String label) => find.byWidgetPredicate(
  (w) => w is Text && w.data?.toLowerCase() == label.toLowerCase(),
);

void main() {
  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views;
    view.first.devicePixelRatio = 1;
  });
  tearDown(() {
    final platform = TestWidgetsFlutterBinding.instance.platformDispatcher;
    platform.clearAllTestValues();
    platform.views.first.reset();
  });

  for (final window in const [
    Size(844, 390),
    Size(820, 600),
    Size(1440, 600),
  ]) {
    testWidgets('a long step scrolls, its buttons in reach, at $window', (
      tester,
    ) async {
      await tester.runAsync(expressiveLoadFonts);
      for (final direction in TextDirection.values) {
        for (final scale in const [1.0, 2.0]) {
          final where = '${direction.name} ${scale}x';
          await _show(
            tester,
            window: window,
            direction: direction,
            scale: scale,
          );
          final host = tester.state<_HostState>(find.byType(_Host));
          final words = RawWidgetsLocalizations.of(host.context);
          host.write(60);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: where);

          void inReach(List<String> labels) {
            for (final label in labels) {
              final at = tester.getRect(_button(label));
              final page = Offset.zero & window;
              expect(
                page.expandToInclude(at),
                page,
                reason: '$where: $label at $at',
              );
              expect(
                _button(label).hitTestable(),
                findsOneWidget,
                reason: '$where: $label',
              );
            }
          }

          inReach([words.tourSkipButtonLabel, words.tourNextButtonLabel]);
          // The end of the words comes into view over the buttons.
          final body = find.textContaining(_short[direction]!);
          final scroll = Scrollable.of(tester.element(body)).position;
          expect(scroll.maxScrollExtent, greaterThan(0), reason: where);
          final far = scroll.maxScrollExtent;
          scroll.jumpTo(far);
          await tester.pumpAndSettle();
          expect(
            tester.getRect(body).bottom,
            lessThan(tester.getRect(_button(words.tourNextButtonLabel)).top),
            reason: where,
          );

          // Next, Back, Next and Done work by touch.
          await tester.tap(_button(words.tourNextButtonLabel));
          await tester.pumpAndSettle();
          expect(host.step, 1, reason: where);
          inReach([words.backButtonTooltip, words.tourNextButtonLabel]);
          // A step opens at its top, wherever the last one was left.
          expect(
            Scrollable.of(tester.element(body)).position.pixels,
            0,
            reason: where,
          );
          await tester.tap(_button(words.backButtonTooltip));
          await tester.pumpAndSettle();
          expect(host.step, 0, reason: where);
          await tester.tap(_button(words.tourSkipButtonLabel));
          await tester.pumpAndSettle();
          expect(host.step, isNull, reason: where);
          host.show(2);
          await tester.pumpAndSettle();
          inReach([words.doneButtonLabel]);
          expect(tester.takeException(), isNull, reason: where);

          // Short words again: less to scroll, or nothing.
          host.write(1);
          await tester.pumpAndSettle();
          expect(
            Scrollable.of(tester.element(body)).position.maxScrollExtent,
            lessThan(far),
            reason: where,
          );
        }
      }
    });
  }
}
