// RawWizard: from step to step, what is checked on the way, the ways back and
// out, and where the focus goes.
import 'dart:async';
import 'dart:ui' show SemanticsAction, SemanticsActionEvent;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

late RawWizardDetails _wizard;

// A field that keeps its text itself, as a form field without a controller.
class _Field extends StatefulWidget {
  const _Field(
    this.name, {
    this.required = false,
    this.error,
    this.check,
    this.onSaved,
    this.onSubmitted,
    this.maxLines = 1,
    this.before,
  });

  /// Stands in the field, before its text.
  final Widget? before;
  final String name;
  final bool required;
  final String? error;
  final FormFieldValidator<String>? check;
  final ValueChanged<String>? onSaved;
  final ValueChanged<String>? onSubmitted;
  final int? maxLines;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  final TextEditingController _text = TextEditingController();
  late final FocusNode _focus = FocusNode(debugLabel: widget.name);

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawFormField<String>(
    focusNode: _focus,
    forceErrorText: widget.error,
    validator: (_) => widget.required && _text.text.isEmpty
        ? '${widget.name}?'
        : widget.check?.call(_text.text),
    onSaved: (_) => widget.onSaved?.call(_text.text),
    builder: (field) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ?widget.before,
        EditableText(
          key: ValueKey(widget.name),
          controller: _text,
          focusNode: _focus,
          maxLines: widget.maxLines,
          onChanged: field.didChange,
          onSubmitted: widget.onSubmitted,
          style: const TextStyle(fontSize: 14, color: Color(0xFF000000)),
          cursorColor: const Color(0xFF000000),
          backgroundCursorColor: const Color(0xFF808080),
        ),
        if (field.errorText case final error?) Text(error),
      ],
    ),
  );
}

Widget _draw(BuildContext context, RawWizardDetails wizard) {
  _wizard = wizard;
  Widget button(String name, VoidCallback? onPressed, [FocusNode? node]) =>
      RawButton(
        onPressed: onPressed,
        focusNode: node,
        builder: (context, states, _) =>
            SizedBox(width: 80, height: 44, child: Text(name)),
      );
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('${wizard.stepLabel}: ${wizard.step.title}'),
      wizard.body,
      if (wizard.errorText case final error?) Text(error),
      Row(
        children: [
          if (!wizard.isFirst) button('Back', wizard.onBack),
          if (wizard.onSkip != null) button('Skip', wizard.onSkip),
          button(
            wizard.isLast ? 'Create' : 'Next',
            wizard.onNext,
            wizard.nextFocusNode,
          ),
        ],
      ),
    ],
  );
}

const _name = RawWizardStep(
  id: 'name',
  title: 'Name',
  child: _Field('Project', required: true),
);
const _client = RawWizardStep(
  id: 'client',
  title: 'Client',
  isOptional: true,
  child: _Field('Client', required: true),
);
const _review = RawWizardStep(
  id: 'review',
  title: 'Review',
  child: SizedBox(height: 10),
);

Widget _plain({
  List<RawWizardStep> steps = const [_name, _client, _review],
  FutureOr<void> Function()? onFinished,
  String? step,
  ValueChanged<String>? onStepChanged,
  String Function(Object error)? errorMessage,
  FutureOr<bool> Function()? confirmLeave,
  RawMotion? motion,
  Key? key,
}) => RawWizard(
  key: key,
  steps: steps,
  onFinished: onFinished ?? () {},
  step: step,
  onStepChanged: onStepChanged,
  errorMessage: errorMessage,
  confirmLeave: confirmLeave,
  motion: motion,
  builder: _draw,
);

Widget _home(Widget wizard) => harness(
  Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: 400, child: wizard),
  ),
);

Future<void> _press(WidgetTester tester, String name) async {
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String field, String text) async {
  await tester.enterText(find.byKey(ValueKey(field)), text);
  await tester.pump();
}

String? get _focused => FocusManager.instance.primaryFocus?.debugLabel;

// The input of a keyboard and a mouse, as on a computer.
void _atDesk() {
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
}

List<RawWizardStepStatus> get _statuses => [
  for (final step in _wizard.steps) step.status,
];

void main() {
  testWidgets('Next checks the step, shows what is wrong and stays', (
    tester,
  ) async {
    _atDesk();
    await tester.pumpWidget(_home(_plain()));
    expect(find.text('Step 1 of 3: Name'), findsOne);
    await _press(tester, 'Next');
    expect(find.text('Project?'), findsOne);
    expect(_wizard.index, 0);
    expect(_focused, 'Project');
    await _type(tester, 'Project', 'Website');
    await _press(tester, 'Next');
    expect(find.text('Step 2 of 3: Client'), findsOne);
    expect(_statuses, [
      RawWizardStepStatus.done,
      RawWizardStepStatus.current,
      RawWizardStepStatus.upcoming,
    ]);
  });

  testWidgets('what was typed stays in a step that one leaves', (tester) async {
    await tester.pumpWidget(_home(_plain()));
    await _type(tester, 'Project', 'Website');
    await _press(tester, 'Next');
    await _type(tester, 'Client', 'Ada');
    await _press(tester, 'Back');
    expect(find.text('Website'), findsOne);
    expect(find.text('Ada'), findsNothing, reason: 'out of sight');
    await _press(tester, 'Next');
    expect(find.text('Ada'), findsOne);
  });

  testWidgets('an optional step can be skipped, and is not checked again', (
    tester,
  ) async {
    var skips = 0, finished = 0;
    await tester.pumpWidget(
      _home(
        _plain(
          steps: [
            _name,
            RawWizardStep(
              id: 'client',
              title: 'Client',
              isOptional: true,
              onSkip: () => skips++,
              child: const _Field('Client', required: true),
            ),
            _review,
          ],
          onFinished: () => finished++,
        ),
      ),
    );
    expect(find.text('Skip'), findsNothing);
    await _type(tester, 'Project', 'Website');
    await _press(tester, 'Next');
    await _press(tester, 'Skip');
    expect(skips, 1);
    expect(_statuses, [
      RawWizardStepStatus.done,
      RawWizardStepStatus.skipped,
      RawWizardStepStatus.current,
    ]);
    await _press(tester, 'Create');
    expect(finished, 1);
  });

  testWidgets('a step that depends on an answer comes as its answer is given, '
      'and keeps its text while it is away', (tester) async {
    var billed = false;
    late StateSetter change;
    await tester.pumpWidget(
      _home(
        StatefulBuilder(
          builder: (context, setState) {
            change = setState;
            return _plain(
              steps: [
                RawWizardStep(
                  id: 'name',
                  title: 'Name',
                  child: _Field(
                    'Project',
                    // Known only as Next saves the step.
                    onSaved: (text) => setState(() => billed = text != 'Own'),
                  ),
                ),
                if (billed)
                  const RawWizardStep(
                    id: 'rate',
                    title: 'Rate',
                    child: _Field('Rate', required: true),
                  ),
                _review,
              ],
            );
          },
        ),
      ),
    );
    expect(_wizard.steps, hasLength(2));
    await _type(tester, 'Project', 'Website');
    await _press(tester, 'Next');
    expect(find.text('Step 2 of 3: Rate'), findsOne);
    await _type(tester, 'Rate', '85');
    await _press(tester, 'Next');
    await _press(tester, 'Back');
    await _press(tester, 'Back');
    await _type(tester, 'Project', 'Own');
    await _press(tester, 'Next');
    expect(find.text('Step 2 of 2: Review'), findsOne);
    change(() => billed = true);
    await tester.pumpAndSettle();
    expect(find.text('Step 3 of 3: Review'), findsOne);
    await _press(tester, 'Back');
    expect(find.text('85'), findsOne);
    // The answer changes while its step shows.
    change(() => billed = false);
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 2: Review'), findsOne);
  });

  testWidgets('a step may ask a server: the wizard is busy until it answers', (
    tester,
  ) async {
    _atDesk();
    var answer = Completer<bool>();
    String? error;
    late StateSetter change;
    await tester.pumpWidget(
      _home(
        StatefulBuilder(
          builder: (context, setState) {
            change = setState;
            return _plain(
              steps: [
                RawWizardStep(
                  id: 'name',
                  title: 'Name',
                  onNext: () => answer.future,
                  child: _Field('Project', error: error),
                ),
                _review,
              ],
            );
          },
        ),
      ),
    );
    await _type(tester, 'Project', 'Website');
    await _press(tester, 'Next');
    expect(_wizard.isBusy, isTrue);
    expect(_wizard.onNext, isNull);
    expect(_wizard.index, 0);
    change(() => error = 'Taken');
    answer.complete(false);
    await tester.pumpAndSettle();
    expect(_wizard.isBusy, isFalse);
    expect(_wizard.index, 0);
    expect(find.text('Taken'), findsOne);
    expect(_focused, 'Project');

    answer = Completer<bool>();
    change(() => error = null);
    await tester.pumpAndSettle();
    await _press(tester, 'Next');
    answer.complete(true);
    await tester.pumpAndSettle();
    expect(_wizard.index, 1);
  });

  testWidgets('a validator can say what the server found', (tester) async {
    _atDesk();
    final taken = <String>{};
    await tester.pumpWidget(
      _home(
        _plain(
          steps: [
            RawWizardStep(
              id: 'name',
              title: 'Name',
              child: _Field(
                'Project',
                check: (text) => taken.contains(text) ? 'Taken' : null,
              ),
              onNext: () async => !taken.add('Website'),
            ),
            _review,
          ],
        ),
      ),
    );
    await _type(tester, 'Project', 'Website');
    await _press(tester, 'Next');
    expect(_wizard.index, 0);
    expect(find.text('Taken'), findsOne);
    expect(_focused, 'Project');
    await _type(tester, 'Project', 'Web shop');
    await _press(tester, 'Next');
    expect(_wizard.index, 1);
  });

  testWidgets('says near the buttons what failed, and tries again', (
    tester,
  ) async {
    _atDesk();
    var online = false;
    var saved = 0;
    await tester.pumpWidget(
      _home(
        _plain(
          steps: [
            RawWizardStep(
              id: 'name',
              title: 'Name',
              child: _name.child,
              onNext: () =>
                  online ? true : throw const FormatException('offline'),
            ),
            _review,
          ],
          errorMessage: (error) =>
              'Not now: ${(error as FormatException).message}',
          onFinished: () async {
            await Future<void>.delayed(const Duration(seconds: 1));
            if (!online) throw const FormatException('gone');
            saved++;
          },
        ),
      ),
    );
    await _type(tester, 'Project', 'Website');
    await _press(tester, 'Next');
    expect((_wizard.index, _wizard.isBusy), (0, false));
    expect(find.text('Not now: offline'), findsOne);
    online = true;
    await _press(tester, 'Next');
    expect(_wizard.index, 1);
    expect(_wizard.errorText, isNull);

    online = false;
    _wizard.nextFocusNode.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump();
    expect(_wizard.isBusy, isTrue);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(_wizard.isBusy, isFalse);
    expect(find.text('Not now: gone'), findsOne);
    expect(_focused, 'RawWizard next');
    online = true;
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump();
    expect(_wizard.errorText, isNull);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(saved, 1);
  });

  testWidgets('a failure the app says nothing about is said and reported', (
    tester,
  ) async {
    await tester.pumpWidget(
      _home(
        _plain(
          steps: const [_review],
          onFinished: () => throw StateError('no'),
        ),
      ),
    );
    await _press(tester, 'Create');
    expect(tester.takeException(), isStateError);
    expect(_wizard.errorText, "That didn't work. Try again.");
    expect(_wizard.isBusy, isFalse);
  });

  testWidgets('a step whose fields scroll starts at its top', (tester) async {
    const tall = SizedBox(height: 900);
    await tester.pumpWidget(
      _home(
        RawWizard(
          steps: const [
            RawWizardStep(id: 'a', title: 'A', child: tall),
            RawWizardStep(id: 'b', title: 'B', child: tall),
          ],
          onFinished: () {},
          builder: (context, wizard) {
            _wizard = wizard;
            return SizedBox(
              height: 300,
              child: SingleChildScrollView(child: wizard.body),
            );
          },
        ),
      ),
    );
    final scroll = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    scroll.jumpTo(500);
    _wizard.onNext!();
    await tester.pumpAndSettle();
    expect((_wizard.index, scroll.pixels), (1, 0));
  });

  testWidgets('the last button checks every step, and opens the first that is '
      'wrong', (tester) async {
    _atDesk();
    final done = Completer<void>();
    var finished = 0;
    await tester.pumpWidget(
      _home(
        _plain(
          onFinished: () {
            finished++;
            return done.future;
          },
        ),
      ),
    );
    await _type(tester, 'Project', 'Website');
    await _press(tester, 'Next');
    await _type(tester, 'Client', 'Ada');
    await _press(tester, 'Next');
    // Back to both by the list of steps, which doesn't check them.
    _wizard.steps[1].onPressed!();
    await tester.pumpAndSettle();
    await _type(tester, 'Client', '');
    _wizard.steps[0].onPressed!();
    await tester.pumpAndSettle();
    await _type(tester, 'Project', '');
    _wizard.steps[2].onPressed!();
    await tester.pumpAndSettle();
    await _press(tester, 'Create');
    expect(finished, 0);
    expect(_wizard.index, 0);
    expect(_focused, 'Project');
    expect(find.text('Project?'), findsOne);
    expect(_statuses, [
      RawWizardStepStatus.current,
      RawWizardStepStatus.error,
      RawWizardStepStatus.done,
    ]);
    await _type(tester, 'Project', 'Website');
    await _press(tester, 'Next');
    expect(find.text('Client?'), findsOne);
    await _type(tester, 'Client', 'Ada');
    await _press(tester, 'Next');
    await _press(tester, 'Create');
    expect(finished, 1);
    expect(_wizard.isBusy, isTrue);
    done.complete();
    await tester.pumpAndSettle();
    expect(_wizard.isBusy, isFalse);
  });

  testWidgets('nobody jumps ahead; a saved draft starts where it was left', (
    tester,
  ) async {
    await tester.pumpWidget(_home(_plain()));
    expect(_wizard.steps.map((step) => step.onPressed), everyElement(isNull));
    tester.state<RawWizardState>(find.byType(RawWizard)).goTo('review');
    await tester.pumpAndSettle();
    expect(_wizard.index, 0);

    final ids = <String>[];
    Widget at(String step) => _home(
      _plain(key: const ValueKey('draft'), step: step, onStepChanged: ids.add),
    );
    await tester.pumpWidget(at('review'));
    expect(_wizard.index, 2);
    expect(_statuses.take(2), everyElement(RawWizardStepStatus.done));
    // A step of the draft that isn't right is found at the end.
    await _press(tester, 'Create');
    expect(_wizard.index, 0);
    expect(find.text('Project?'), findsOne);
    expect(ids, ['name']);
    // The address changes the step, and is not told of it.
    await tester.pumpWidget(at('client'));
    await tester.pumpAndSettle();
    expect(_wizard.index, 1);
    expect(ids, ['name']);
    // An address of no step changes nothing.
    await tester.pumpWidget(at('nowhere'));
    await tester.pumpAndSettle();
    expect(_wizard.index, 1);
  });

  group('the way back', () {
    late bool? sure;
    late int asked;

    setUp(() {
      sure = null;
      asked = 0;
    });

    Future<void> open(WidgetTester tester, Route<void> Function() route) async {
      await tester.pumpWidget(harness(const Text('Home')));
      unawaited(
        tester.state<NavigatorState>(find.byType(Navigator)).push(route()),
      );
      await tester.pumpAndSettle();
    }

    Widget wizard() => Align(
      child: SizedBox(
        width: 300,
        child: _plain(
          confirmLeave: () {
            asked++;
            return sure ?? false;
          },
        ),
      ),
    );

    Future<void> back(WidgetTester tester) async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    testWidgets('of a page: a step back, and out from the first step', (
      tester,
    ) async {
      await open(
        tester,
        () => PageRouteBuilder<void>(pageBuilder: (_, _, _) => wizard()),
      );
      await back(tester);
      expect(find.text('Home'), findsOne, reason: 'nothing was changed');
      expect(asked, 0);

      await open(
        tester,
        () => PageRouteBuilder<void>(pageBuilder: (_, _, _) => wizard()),
      );
      await _type(tester, 'Project', 'Website');
      await _press(tester, 'Next');
      await back(tester);
      expect(_wizard.index, 0);
      expect(asked, 0);
      await back(tester);
      expect(asked, 1);
      expect(find.text('Website'), findsOne, reason: 'refused');
      sure = true;
      await back(tester);
      expect(asked, 2);
      expect(find.text('Home'), findsOne);
    });

    for (final (name, route) in <(String, Route<void> Function(Widget))>[
      (
        'a dialog',
        (child) => RawModalRoute<void>(builder: (context, details) => child),
      ),
      (
        'a bottom sheet',
        (child) => RawBottomSheetRoute<void>(
          builder: (context, details) => ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: SizedBox(height: 300, child: child),
          ),
        ),
      ),
    ]) {
      testWidgets('of $name: back is a step back; Escape, a press beside it '
          'and its close button ask, and leave', (tester) async {
        await open(tester, () => route(wizard()));
        await _type(tester, 'Project', 'Website');
        await _press(tester, 'Next');
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect((asked, _wizard.index), (1, 1));
        await tester.tapAt(const Offset(4, 4));
        await tester.pumpAndSettle();
        expect((asked, _wizard.index), (2, 1));
        await rawCloseRoute(tester.element(find.byType(RawWizard)));
        await tester.pumpAndSettle();
        expect((asked, _wizard.index), (3, 1));
        await back(tester);
        expect((asked, _wizard.index), (3, 0));
        sure = true;
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(asked, 4);
        expect(find.byType(RawWizard), findsNothing);
      });
    }

    testWidgets('of a dialog: the head stays where the first step put it, and '
        'goes up when a step has no room below', (tester) async {
      await open(
        tester,
        () => RawBottomSheetRoute<void>(
          dialogFrom: 600,
          builder: (context, details) => ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: _plain(
              steps: const [
                RawWizardStep(id: 'a', title: 'A', child: SizedBox(height: 99)),
                RawWizardStep(
                  id: 'b',
                  title: 'B',
                  child: SizedBox(height: 301),
                ),
                RawWizardStep(
                  id: 'c',
                  title: 'C',
                  child: SizedBox(height: 420),
                ),
              ],
            ),
          ),
        ),
      );
      Rect dialog() => tester.getRect(find.byType(RawWizard));
      final first = dialog();
      expect(first.center.dy, moreOrLessEquals(300, epsilon: 1));
      await _press(tester, 'Next');
      expect(dialog().top, first.top);
      expect(dialog().height, first.height + 202);
      await _press(tester, 'Next');
      expect(dialog().bottom, 600 - 16);
      expect(dialog().top, lessThan(first.top));
      await back(tester);
      await back(tester);
      expect(dialog(), first);
    });

    testWidgets('a sheet dragged down asks, and comes back up', (tester) async {
      await open(
        tester,
        () => RawBottomSheetRoute<void>(
          builder: (context, details) => ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: SizedBox(height: 300, child: wizard()),
          ),
        ),
      );
      await _type(tester, 'Project', 'Website');
      await _press(tester, 'Next');
      final top = tester.getTopLeft(find.byType(RawWizard));
      await tester.fling(find.byType(RawWizard), const Offset(0, 250), 2000);
      await tester.pumpAndSettle();
      expect((asked, _wizard.index), (1, 1));
      expect(tester.getTopLeft(find.byType(RawWizard)), top);
    });

    testWidgets('the close button leaves', (tester) async {
      sure = true;
      await open(
        tester,
        () => PageRouteBuilder<void>(pageBuilder: (_, _, _) => wizard()),
      );
      await _type(tester, 'Project', 'Website');
      await _press(tester, 'Next');
      _wizard.onLeave!();
      await tester.pumpAndSettle();
      expect(asked, 1);
      expect(find.text('Home'), findsOne);
    });

    testWidgets('a wizard with nothing behind it has no way out', (
      tester,
    ) async {
      await tester.pumpWidget(_home(_plain()));
      expect(_wizard.onLeave, isNull);
    });
  });

  group('Enter', () {
    Future<void> enter(WidgetTester tester) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
    }

    testWidgets('in a field of one line goes on', (tester) async {
      await tester.pumpWidget(_home(_plain()));
      await _type(tester, 'Project', 'Website');
      // An input method is still at it.
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'Websites',
          selection: TextSelection.collapsed(offset: 8),
          composing: TextRange(start: 0, end: 8),
        ),
      );
      await enter(tester);
      expect(_wizard.index, 0);
      await _type(tester, 'Project', 'Website');
      await enter(tester);
      expect(_wizard.index, 1);
      await tester.tap(find.byKey(const ValueKey('Client')));
      await enter(tester);
      expect(_wizard.index, 1);
      expect(find.text('Client?'), findsOne);
      expect(_focused, 'Client');
    });

    testWidgets('stays with a field that uses it', (tester) async {
      await tester.pumpWidget(
        _home(
          _plain(
            steps: [
              RawWizardStep(
                id: 'notes',
                title: 'Notes',
                child: Column(
                  children: [
                    const _Field('Notes', maxLines: 3),
                    _Field('Search', onSubmitted: (_) {}),
                  ],
                ),
              ),
              _review,
            ],
          ),
        ),
      );
      for (final field in ['Notes', 'Search']) {
        await tester.tap(find.byKey(ValueKey(field)));
        await enter(tester);
        expect(_wizard.index, 0, reason: field);
      }
    });
  });

  group('the focus', () {
    testWidgets('goes to the first field after a mouse or a key, and on Next '
        'after a step back', (tester) async {
      await tester.pumpWidget(_home(_plain()));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      Future<void> click(String name) async {
        await mouse.down(tester.getCenter(find.text(name)));
        await mouse.up();
        await tester.pumpAndSettle();
      }

      await _type(tester, 'Project', 'Website');
      await click('Next');
      expect(_focused, 'Client');
      await click('Back');
      expect(_focused, 'RawWizard next');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(_wizard.index, 1);
      expect(_focused, 'Client');
    });

    testWidgets('goes to the text of a field that begins with a button', (
      tester,
    ) async {
      _atDesk();
      final rate = RawWizardStep(
        id: 'rate',
        title: 'Rate',
        child: _Field(
          'Amount',
          before: RawButton(
            onPressed: () {},
            builder: (context, states, _) => const Text('EUR'),
          ),
        ),
      );
      await tester.pumpWidget(_home(_plain(steps: [_name, rate])));
      await _type(tester, 'Project', 'Website');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(_wizard.index, 1);
      expect(_focused, 'Amount');
    });

    testWidgets('a look over the answers starts at its button', (tester) async {
      _atDesk();
      var saved = 0;
      final review = RawWizardStep(
        id: 'review',
        title: 'Review',
        child: RawButton(
          onPressed: () => _wizard.steps.first.onPressed!(),
          builder: (context, states, _) => const Text('Change the name'),
        ),
      );
      await tester.pumpWidget(
        _home(_plain(steps: [_name, review], onFinished: () => saved++)),
      );
      await _type(tester, 'Project', 'Website');
      // Held down, Enter doesn't run through both steps.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(_focused, 'RawWizard next');
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect((_wizard.index, saved), (1, 0));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(saved, 1);
    });

    testWidgets('opens no keyboard after a finger, and Tab finds the field', (
      tester,
    ) async {
      await tester.pumpWidget(_home(_plain()));
      await _type(tester, 'Project', 'Website');
      await _press(tester, 'Next');
      expect(_focused, 'RawWizard step');
      expect(tester.testTextInput.isVisible, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focused, 'Client');
    });

    testWidgets('is in the field of the next step after a screen reader in a '
        'browser', (tester) async {
      debugRawWebSemanticsOverride = true;
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      addTearDown(() {
        debugRawWebSemanticsOverride = null;
        FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic;
      });
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_home(_plain()));
      await _type(tester, 'Project', 'Website');
      final next = tester.getSemantics(find.text('Next'));
      tester.platformDispatcher.onSemanticsActionEvent!(
        SemanticsActionEvent(
          type: SemanticsAction.tap,
          viewId: tester.view.viewId,
          nodeId: next.id,
        ),
      );
      await tester.pumpAndSettle();
      expect(_wizard.index, 1);
      expect(_focused, 'Client');
      semantics.dispose();
    });
  });

  testWidgets('a screen reader hears the new step', (tester) async {
    final heard = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        if (message case {
          'type': 'announce',
          'data': {'message': final String words},
        }) {
          heard.add(words);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
    );
    await tester.pumpWidget(
      harness(
        _plain(),
        wrap: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(supportsAnnounce: true),
          child: app!,
        ),
      ),
    );
    await _type(tester, 'Project', 'Website');
    await _press(tester, 'Next');
    await _type(tester, 'Client', 'Ada');
    await _press(tester, 'Next');
    _wizard.steps.first.onPressed!();
    await tester.pumpAndSettle();
    await _type(tester, 'Project', '');
    _wizard.steps.last.onPressed!();
    await tester.pumpAndSettle();
    heard.clear();
    await _press(tester, 'Create');
    expect(heard, contains('Step 1 of 3, Name. 1 field needs attention'));
    await _type(tester, 'Project', 'Website');
    await _press(tester, 'Next');
    expect(heard.last, 'Step 2 of 3, Client');
  });

  group('the height', () {
    const steps = [
      RawWizardStep(id: 'a', title: 'A', child: SizedBox(height: 100)),
      RawWizardStep(id: 'b', title: 'B', child: SizedBox(height: 300)),
    ];
    final next = find.ancestor(
      of: find.text('Next'),
      matching: find.byType(RawButton),
    );

    Future<double> halfWay(WidgetTester tester, Widget app) async {
      await tester.pumpWidget(app);
      final top = tester.getTopLeft(next).dy;
      _wizard.onNext!();
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final bar = find.ancestor(
        of: find.text('Create'),
        matching: find.byType(RawButton),
      );
      final now = tester.getTopLeft(bar).dy - top;
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(bar).dy - top, 200);
      return now;
    }

    const motion = RawMotion.timed(
      duration: Duration(milliseconds: 200),
      curve: Curves.linear,
    );

    testWidgets('goes with the motion', (tester) async {
      expect(
        await halfWay(tester, _home(_plain(steps: steps, motion: motion))),
        moreOrLessEquals(100, epsilon: 1),
      );
    });

    testWidgets('changes at once without one, and with Reduce Motion', (
      tester,
    ) async {
      expect(await halfWay(tester, _home(_plain(steps: steps))), 200);
      await tester.pumpWidget(const SizedBox());
      expect(
        await halfWay(
          tester,
          harness(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 400,
                child: _plain(steps: steps, motion: motion),
              ),
            ),
            reduceMotion: true,
          ),
        ),
        200,
      );
    });
  });

  testWidgets('a new step begins at its top in a page that scrolls', (
    tester,
  ) async {
    const tall = [
      RawWizardStep(id: 'a', title: 'A', child: SizedBox(height: 1500)),
      RawWizardStep(id: 'b', title: 'B', child: SizedBox(height: 1500)),
    ];
    await tester.pumpWidget(
      harness(SingleChildScrollView(child: _plain(steps: tall))),
    );
    await tester.scrollUntilVisible(find.text('Next'), 300);
    await _press(tester, 'Next');
    expect(tester.getTopLeft(find.byType(RawWizard)).dy, 0);
  });
}
