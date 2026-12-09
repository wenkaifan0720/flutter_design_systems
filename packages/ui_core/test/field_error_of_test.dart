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
}
