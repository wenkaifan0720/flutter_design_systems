// A list, a menu or a route opened from inside a popover's surface: a pick
// in it is not a press outside the popover, which stays open.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _fruit = ['Apple', 'Banana', 'Cherry'];
const _fieldKey = ValueKey('field');

Widget _page(Widget surface) => harness(
  Align(
    alignment: Alignment.topCenter,
    child: Padding(
      padding: const EdgeInsets.only(top: 40),
      child: RawPopover(
        anchorBuilder: (context, anchor) => RawButton(
          onPressed: anchor.toggle,
          builder: (context, states, _) =>
              plainFace('Filter', key: const ValueKey('anchor')),
        ),
        overlayBuilder: (context, info) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [const Text('In the popover'), surface],
        ),
      ),
    ),
  ),
);

Widget _option(BuildContext context, String option, Set<WidgetState> states) =>
    SizedBox(height: 40, child: Text(option));

Widget _field(
  BuildContext context,
  TextEditingController controller,
  FocusNode focusNode,
  VoidCallback submit,
) => plainField(
  key: _fieldKey,
  controller: controller,
  focusNode: focusNode,
  onSubmitted: submit,
);

Finder get _surface => find.text('In the popover');

Future<void> _openPopover(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('anchor')));
  await tester.pumpAndSettle();
  expect(_surface, findsOneWidget);
}

// A list pushed as a route from a button in the surface: its picks pop it.
class _Picker extends StatefulWidget {
  const _Picker({this.stayOpen = true});

  final bool stayOpen;

  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  String picked = 'none';

  Future<void> _pick() async {
    final route = RawDialogRoute<String>(
      barrierLabel: 'Dismiss',
      pageBuilder: (context, _, _) => Align(
        alignment: Alignment.bottomCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final f in _fruit)
              RawButton(
                onPressed: () => Navigator.of(context).pop(f),
                builder: (context, states, _) =>
                    plainFace(f, key: ValueKey('pick-$f')),
              ),
          ],
        ),
      ),
    );
    final pushed = Navigator.of(context, rootNavigator: true).push(route);
    final value = await (widget.stayOpen
        ? RawPopover.stayOpenWhile(context, pushed)
        : pushed);
    if (mounted && value != null) setState(() => picked = value);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      RawButton(
        onPressed: _pick,
        builder: (context, states, _) =>
            plainFace('Pick', key: const ValueKey('pick')),
      ),
      Text('Picked $picked'),
    ],
  );
}

void main() {
  testWidgets('a pick in the list of a combobox in a popover takes the '
      'option and leaves the popover open', (tester) async {
    String? taken;
    await tester.pumpWidget(
      _page(
        RawCombobox<String>(
          options: _fruit,
          semanticLabel: 'Fruit',
          onSelected: (v) => taken = v,
          fieldBuilder: (context, field) =>
              _field(context, field.controller, field.focusNode, field.submit),
          optionBuilder: _option,
        ),
      ),
    );
    await _openPopover(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.text('Cherry'), findsOneWidget);
    await tester.tap(find.text('Cherry'));
    await tester.pumpAndSettle();
    expect(taken, 'Cherry');
    expect(_surface, findsOneWidget, reason: 'the popover stays open');
  });

  testWidgets('a pick in the list of a tag input in a popover adds the tag '
      'and leaves the popover open', (tester) async {
    var tags = <String>[];
    await tester.pumpWidget(
      _page(
        StatefulBuilder(
          builder: (context, setState) => RawTagInput<String>(
            values: tags,
            options: _fruit,
            onChanged: (next) => setState(() => tags = next),
            fieldBuilder: (context, field) => _field(
              context,
              field.controller,
              field.focusNode,
              field.submit,
            ),
            optionBuilder: _option,
            tagBuilder: (context, value, tag) => Text('tag $value'),
          ),
        ),
      ),
    );
    await _openPopover(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Banana'));
    await tester.pumpAndSettle();
    expect(tags, ['Banana']);
    expect(_surface, findsOneWidget, reason: 'the popover stays open');
  });

  for (final route in [false, true]) {
    testWidgets('a pick in the list of a select in a popover takes the option '
        'and leaves the popover open${route ? ' (its list in a route)' : ''}', (
      tester,
    ) async {
      String? value;
      await tester.pumpWidget(
        _page(
          StatefulBuilder(
            builder: (context, setState) => RawSelect<String>(
              options: _fruit,
              value: value,
              onChanged: (v) => setState(() => value = v),
              semanticLabel: 'Fruit',
              presentation: route
                  ? RawSelectPresentation.route(
                      (context, menu) => RawBottomSheetRoute<void>(
                        builder: (context, details) => menu.buildList(context),
                      ),
                    )
                  : const RawSelectPresentation.popover(),
              fieldBuilder: (context, field) => RawButton(
                focusNode: field.focusNode,
                onPressed: field.toggle,
                builder: (context, states, _) =>
                    plainFace(field.label ?? 'Choose', key: _fieldKey),
              ),
              optionBuilder: _option,
            ),
          ),
        ),
      );
      await _openPopover(tester);
      await tester.tap(find.byKey(_fieldKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cherry').last);
      await tester.pumpAndSettle();
      expect(value, 'Cherry');
      expect(_surface, findsOneWidget, reason: 'the popover stays open');
    });
  }

  testWidgets('an overlay shown from inside a popover: in a '
      'RawPopoverTapRegion, a press in it is a press in the popover; '
      'without one, outside it', (tester) async {
    for (final joined in [true, false]) {
      final shown = OverlayPortalController();
      var pressed = 0;
      await tester.pumpWidget(
        _page(
          OverlayPortal(
            controller: shown,
            overlayChildBuilder: (context) {
              final button = RawButton(
                onPressed: () => pressed++,
                builder: (context, states, _) =>
                    plainFace('Over', key: const ValueKey('over')),
              );
              return Positioned(
                left: 0,
                bottom: 0,
                child: joined ? RawPopoverTapRegion(child: button) : button,
              );
            },
            child: const SizedBox(width: 10, height: 10),
          ),
        ),
      );
      await _openPopover(tester);
      shown.show();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('over')));
      await tester.pumpAndSettle();
      expect(pressed, 1);
      expect(_surface, joined ? findsOneWidget : findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('outside a popover, a RawPopoverTapRegion is its child alone', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(const RawPopoverTapRegion(child: Text('Alone'))),
    );
    expect(find.text('Alone'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(RawPopoverTapRegion),
        matching: find.byType(TapRegion),
      ),
      findsNothing,
    );
  });

  testWidgets(
    'a press on the selection menu of a field in a popover (Copy) leaves '
    'the popover open',
    (tester) async {
      final controller = TextEditingController(text: 'Hello there');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _page(
          SizedBox(width: 200, child: RawTextField(controller: controller)),
        ),
      );
      await _openPopover(tester);
      await tester.tapAt(
        tester.getCenter(find.byType(EditableText)),
        buttons: kSecondaryMouseButton,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(find.text('Copy'), findsNothing, reason: 'the menu closed');
      expect(_surface, findsOneWidget, reason: 'the popover stays open');
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('a route pushed from inside a popover with '
      'RawPopover.stayOpenWhile covers it without closing it; its pick and '
      'its barrier pop it alone', (tester) async {
    await tester.pumpWidget(_page(const _Picker()));
    await _openPopover(tester);
    await tester.tap(find.byKey(const ValueKey('pick')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pick-Cherry')), findsOneWidget);
    expect(_surface, findsOneWidget, reason: 'open under the route');
    await tester.tap(find.byKey(const ValueKey('pick-Cherry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pick-Cherry')), findsNothing);
    expect(_surface, findsOneWidget, reason: 'open as the route pops');
    expect(find.text('Picked Cherry'), findsOneWidget);
    expect(
      FocusScope.of(tester.element(find.text('Picked Cherry'))).hasFocus,
      isTrue,
      reason: 'the focus is back in the surface',
    );

    // The barrier: the route goes, the popover stays.
    await tester.tap(find.byKey(const ValueKey('pick')));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 300));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pick-Cherry')), findsNothing);
    expect(_surface, findsOneWidget);

    // Then a press outside closes it, as ever.
    await tester.tapAt(const Offset(5, 300));
    await tester.pumpAndSettle();
    expect(_surface, findsNothing);
  });

  testWidgets('a route pushed from inside a popover without '
      'RawPopover.stayOpenWhile closes it, as a route pushed over its anchor '
      'does', (tester) async {
    await tester.pumpWidget(_page(const _Picker(stayOpen: false)));
    await _openPopover(tester);
    await tester.tap(find.byKey(const ValueKey('pick')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pick-Cherry')), findsOneWidget);
    expect(_surface, findsNothing);
  });

  testWidgets('a route pushed from a popover in a popover keeps both open', (
    tester,
  ) async {
    await tester.pumpWidget(
      _page(
        RawPopover(
          anchorBuilder: (context, anchor) => RawButton(
            onPressed: anchor.toggle,
            builder: (context, states, _) =>
                plainFace('More', key: const ValueKey('inner')),
          ),
          overlayBuilder: (context, info) => const Column(
            mainAxisSize: MainAxisSize.min,
            children: [Text('In the inner popover'), _Picker()],
          ),
        ),
      ),
    );
    await _openPopover(tester);
    await tester.tap(find.byKey(const ValueKey('inner')));
    await tester.pumpAndSettle();
    expect(find.text('In the inner popover'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pick')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pick-Apple')));
    await tester.pumpAndSettle();
    expect(find.text('Picked Apple'), findsOneWidget);
    expect(find.text('In the inner popover'), findsOneWidget);
    expect(_surface, findsOneWidget);
  });
}
