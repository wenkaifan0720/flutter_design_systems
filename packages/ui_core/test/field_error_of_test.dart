import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

Widget _layout(BuildContext context, RawInputDecoratorDetails parts) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [parts.control, ?parts.error],
);

// Records RawInputDecorator.isErrorOf where it is built.
class _Reads extends StatelessWidget {
  const _Reads(this.seen);

  final ValueSetter<bool> seen;

  @override
  Widget build(BuildContext context) {
    seen(RawInputDecorator.isErrorOf(context));
    return const SizedBox(width: 10, height: 10);
  }
}

void main() {
  testWidgets('isErrorOf: false outside a field and in a field that is fine', (
    tester,
  ) async {
    late bool error;
    await tester.pumpWidget(harness(_Reads((e) => error = e)));
    expect(error, isFalse);
    await tester.pumpWidget(
      harness(
        RawInputDecorator(builder: _layout, child: _Reads((e) => error = e)),
      ),
    );
    expect(error, isFalse);
  });

  testWidgets('isErrorOf: true under an error text, under isError, and under '
      'a field inside a field in error; it follows the error', (tester) async {
    late bool error;
    Widget field({
      String? errorText,
      bool isError = false,
      bool nested = false,
    }) {
      Widget child = _Reads((e) => error = e);
      if (nested) child = RawInputDecorator(builder: _layout, child: child);
      return harness(
        RawInputDecorator(
          errorText: errorText,
          isError: isError,
          builder: _layout,
          child: child,
        ),
      );
    }

    await tester.pumpWidget(field(errorText: 'Wrong'));
    expect(error, isTrue);
    await tester.pumpWidget(field());
    expect(error, isFalse);
    await tester.pumpWidget(field(isError: true));
    expect(error, isTrue);
    await tester.pumpWidget(field(errorText: 'Wrong', nested: true));
    expect(error, isTrue);
    await tester.pumpWidget(field(nested: true));
    expect(error, isFalse);
  });

  testWidgets('a button told the field\'s error carries it and says it is '
      'invalid', (tester) async {
    final semantics = tester.ensureSemantics();
    late Set<WidgetState> states;
    await tester.pumpWidget(
      harness(
        Center(
          child: RawInputDecorator(
            labelText: 'Size',
            errorText: 'Pick a size.',
            builder: _layout,
            child: Builder(
              builder: (context) => RawButton(
                isError: RawInputDecorator.isErrorOf(context),
                onPressed: () {},
                builder: (context, s, child) {
                  states = s;
                  return plainFace('Medium');
                },
              ),
            ),
          ),
        ),
      ),
    );
    expect(states, contains(WidgetState.error));
    expect(
      tester
          .getSemantics(find.text('Medium'))
          .getSemanticsData()
          .validationResult,
      SemanticsValidationResult.invalid,
    );
    semantics.dispose();
  });

  testWidgets(
    'a group whose fields say which is wrong keeps its error to itself',
    (tester) async {
      final seen = <String, bool>{};
      Widget box(String name, {bool isError = false}) => RawInputDecorator(
        labelText: name,
        isError: isError,
        builder: (context, parts) {
          seen[name] = parts.isError;
          return parts.control;
        },
        child: Builder(
          builder: (context) {
            seen['$name inside'] = RawInputDecorator.isErrorOf(context);
            return const SizedBox(width: 10, height: 10);
          },
        ),
      );
      Widget group({required bool marksInside, String? outer}) =>
          Directionality(
            textDirection: TextDirection.ltr,
            child: RawInputDecorator(
              errorText: outer,
              builder: (context, parts) => parts.control,
              child: RawInputDecorator(
                labelText: 'Date of birth',
                errorText: 'Enter a real year.',
                errorMarksInside: marksInside,
                builder: (context, parts) {
                  seen['group'] = parts.isError;
                  return parts.control;
                },
                child: Row(children: [box('Day'), box('Year', isError: true)]),
              ),
            ),
          );

      await tester.pumpWidget(group(marksInside: false));
      expect(seen['group'], isTrue);
      expect(seen['Day'], isFalse);
      expect(seen['Day inside'], isFalse);
      expect(seen['Year'], isTrue);
      expect(seen['Year inside'], isTrue);

      // A field round the group in error stops at the group too.
      await tester.pumpWidget(group(marksInside: false, outer: 'Check this.'));
      expect(seen['Day inside'], isFalse);

      // By default the group's error reaches every field inside.
      await tester.pumpWidget(group(marksInside: true));
      expect(seen['Day'], isTrue);
      expect(seen['Day inside'], isTrue);
    },
  );
}
