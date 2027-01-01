// A combobox that takes a text which is no option, and a search field with
// suggestions: Enter is for what is typed until an arrow key goes to an option.
import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _sizes = ['10', '12', '100', 'Auto'];

class _Sizes extends StatefulWidget {
  const _Sizes({
    this.value = '12',
    this.isSearch = false,
    this.accepts = true,
    this.requiresSelection = true,
    this.search,
    this.showsLoading = false,
    super.key,
  });

  final String? value;
  final bool isSearch, accepts, requiresSelection, showsLoading;
  final RawOptionSearch<String>? search;

  @override
  State<_Sizes> createState() => _SizesState();
}

class _SizesState extends State<_Sizes> {
  late String? value = widget.value;
  final did = <String>[];

  void _select(String size) {
    did.add('select $size');
    if (!widget.isSearch && widget.accepts) setState(() => value = size);
  }

  String? _create(String text) {
    did.add('create $text');
    final size = double.tryParse(text);
    return size == null ? null : '${size.round()}';
  }

  @override
  Widget build(BuildContext context) => RawCombobox<String>(
    options: _sizes,
    search: widget.search,
    loadingBuilder: widget.showsLoading ? (_) => const Text('Loading') : null,
    value: value,
    requireSelection: widget.requiresSelection,
    isOptionEnabled: (size) => size != '100',
    onSelected: _select,
    onCreate: widget.isSearch ? null : _create,
    onSubmitted: widget.isSearch ? (text) => did.add('submit $text') : null,
    fieldBuilder: (context, field) => Row(
      children: [
        SizedBox(
          width: 200,
          child: EditableText(
            controller: field.controller,
            focusNode: field.focusNode,
            style: const TextStyle(fontSize: 14, color: Color(0xFF000000)),
            cursorColor: const Color(0xFF000000),
            backgroundCursorColor: const Color(0xFF808080),
            onEditingComplete: field.submit,
          ),
        ),
        Text(field.isOpen ? 'open' : 'closed'),
      ],
    ),
    optionBuilder: (context, size, states) => SizedBox(
      height: 40,
      child: Text(
        states.contains(WidgetState.focused) ? '$size <' : 'size $size',
      ),
    ),
  );
}

final _field = find.byType(EditableText);

String _text(WidgetTester tester) =>
    tester.widget<EditableText>(_field).controller.text;

Future<_SizesState> _pump(WidgetTester tester, _Sizes sizes) async {
  await tester.pumpWidget(
    harness(Align(alignment: Alignment.topCenter, child: sizes)),
  );
  return tester.state(find.byType(_Sizes));
}

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(_field, text);
  await tester.pumpAndSettle();
}

// Enter as the system sends it: the key, and what the text input makes of it.
Future<void> _enter(WidgetTester tester) async {
  if (!await tester.sendKeyEvent(LogicalKeyboardKey.enter)) {
    await tester.testTextInput.receiveAction(TextInputAction.done);
  }
  await tester.pumpAndSettle();
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

Future<void> _leave(WidgetTester tester) async {
  FocusManager.instance.primaryFocus!.unfocus();
  await tester.pumpAndSettle();
}

void main() {
  group('with onCreate', () {
    testWidgets('Enter takes what is typed, not the first match', (t) async {
      final sizes = await _pump(t, const _Sizes());
      await _type(t, '1');
      expect(find.text('size 10'), findsOne);
      expect(find.textContaining('<'), findsNothing);
      await _enter(t);
      expect(sizes.did, ['create 1', 'select 1']);
      expect(find.text('closed'), findsOne);
      expect(_text(t), '1');
      // It is no new text any more.
      await _enter(t);
      await _leave(t);
      expect(sizes.did, hasLength(2));
      expect(_text(t), '1');
    });

    testWidgets('leaving takes it too, as the app writes it', (t) async {
      final sizes = await _pump(t, const _Sizes());
      await _type(t, ' 13.0 ');
      await _leave(t);
      expect(sizes.did, ['create 13.0', 'select 13']);
      expect(_text(t), '13');
      await _type(t, '12.9');
      await _leave(t);
      expect(_text(t), '13');
      await _type(t, '14.2');
      await _enter(t);
      expect(_text(t), '14');
    });

    testWidgets('an arrow key goes to an option, and Enter selects it', (
      t,
    ) async {
      final sizes = await _pump(t, const _Sizes());
      await _type(t, '1');
      await _key(t, LogicalKeyboardKey.arrowDown);
      expect(find.text('10 <'), findsOne);
      await _enter(t);
      expect(sizes.did, ['select 10']);
      expect(_text(t), '10');
      await _leave(t);
      expect(sizes.did, hasLength(1));
    });

    testWidgets('more typing leaves the option again', (t) async {
      final sizes = await _pump(t, const _Sizes());
      await _type(t, '1');
      await _key(t, LogicalKeyboardKey.arrowDown);
      expect(find.text('10 <'), findsOne);
      // The same options as before.
      await _type(t, '1 ');
      expect(find.text('size 10'), findsOne);
      await _enter(t);
      expect(sizes.did, ['create 1', 'select 1']);
    });

    testWidgets('the whole text of an option selects that one', (t) async {
      final sizes = await _pump(t, const _Sizes());
      await _type(t, ' 10');
      await _enter(t);
      await _type(t, 'AUTO');
      await _enter(t);
      expect(sizes.did, ['select 10', 'select Auto']);
      expect(_text(t), 'Auto');
      // One that can't be selected isn't made either.
      await _type(t, '100');
      await _enter(t);
      expect(sizes.did, hasLength(2));
    });

    testWidgets('a press on an option makes nothing of the text', (t) async {
      for (final kind in PointerDeviceKind.values.take(2)) {
        final sizes = await _pump(t, _Sizes(key: UniqueKey()));
        await _type(t, '1');
        await t.tap(find.text('size 10'), kind: kind);
        await t.pumpAndSettle();
        await _leave(t);
        expect(sizes.did, ['select 10'], reason: kind.name);
      }
    });

    testWidgets('a text that is refused stays until the focus goes', (t) async {
      final sizes = await _pump(t, const _Sizes());
      await _type(t, 'large');
      await _enter(t);
      expect(sizes.did, ['create large']);
      expect(_text(t), 'large');
      await _leave(t);
      expect(_text(t), '12');
      await _type(t, '');
      await _leave(t);
      expect(sizes.did, ['create large', 'create large']);
      expect(_text(t), '12');
    });

    testWidgets('the field shows the value when the app keeps it', (t) async {
      final sizes = await _pump(t, const _Sizes(accepts: false));
      await _type(t, '13');
      await _leave(t);
      expect(sizes.did, ['create 13', 'select 13']);
      expect(_text(t), '12');
    });

    testWidgets('a refused text may stay', (t) async {
      await _pump(t, const _Sizes(requiresSelection: false));
      await _type(t, 'large');
      await _leave(t);
      expect(_text(t), 'large');
    });
  });

  group('with onSubmitted', () {
    testWidgets('Enter submits the text, also a second time', (t) async {
      final sizes = await _pump(t, const _Sizes(value: null, isSearch: true));
      await t.showKeyboard(_field);
      await t.pumpAndSettle();
      // The list is open, and Enter is still for the empty text.
      expect(find.text('open'), findsOne);
      await _enter(t);
      await _type(t, '1');
      await _enter(t);
      expect(find.text('closed'), findsOne);
      await _enter(t);
      expect(sizes.did, ['submit ', 'submit 1', 'submit 1']);
      await _leave(t);
      expect(sizes.did, hasLength(3));
    });

    testWidgets('an option selected is not submitted', (t) async {
      final sizes = await _pump(t, const _Sizes(value: null, isSearch: true));
      await _type(t, '1');
      await _key(t, LogicalKeyboardKey.arrowUp);
      await _enter(t);
      expect(sizes.did, ['select 12']);
      await _enter(t);
      expect(sizes.did, ['select 12', 'submit 12']);
    });

    testWidgets('Enter in a closed list leaves a dialog open', (t) async {
      var closed = 0;
      await t.pumpWidget(
        harness(
          Actions(
            actions: {
              DismissIntent: CallbackAction<DismissIntent>(
                onInvoke: (_) => closed++,
              ),
            },
            child: const _Sizes(value: null, isSearch: true),
          ),
        ),
      );
      await _type(t, '1');
      await _enter(t);
      await _enter(t);
      expect(closed, 0);
    });

    testWidgets('Escape closes the list, then it clears the field', (t) async {
      await t.pumpWidget(
        harness(
          const Align(
            alignment: Alignment.topCenter,
            child: RawEscapeClears(child: _Sizes(value: null, isSearch: true)),
          ),
        ),
      );
      await _type(t, '1');
      expect(find.text('open'), findsOne);
      await _key(t, LogicalKeyboardKey.escape);
      expect(find.text('closed'), findsOne);
      expect(_text(t), '1');
      await _key(t, LogicalKeyboardKey.escape);
      expect(_text(t), isEmpty);
    });

    for (final shows in [true, false]) {
      testWidgets('what a search finds after Enter opens no list'
          '${shows ? '' : ', which shows nothing meanwhile'}', (t) async {
        final found = Completer<List<String>>();
        final sizes = await _pump(
          t,
          _Sizes(
            value: null,
            isSearch: true,
            showsLoading: shows,
            search: (text) => text.isEmpty ? const [] : found.future,
          ),
        );
        await t.enterText(_field, '1');
        await t.pump();
        await t.pump();
        expect(find.text('Loading'), shows ? findsOne : findsNothing);
        await _enter(t);
        expect(sizes.did, ['submit 1']);
        expect(find.text('Loading'), findsNothing);
        found.complete(const ['10', '12']);
        await t.pumpAndSettle();
        expect(find.text('closed'), findsOne);
        expect(find.text('size 10'), findsNothing);
      });
    }
  });
}
