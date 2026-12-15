import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// A page a dialog covers keeps its semantics without building them again, and
// Flutter (before https://github.com/flutter/flutter/pull/192724) can then read
// an out of date place for a button built again past the list's end, and
// throw in PipelineOwner.flushSemantics, whatever nodes stand round the button.
void main() {
  for (final (name, button) in <(String, Widget Function(String, double))>[
    ('a button', _button),
    (
      'a button read by its name',
      (label, size) => _button(label, size, exclude: true),
    ),
    (
      'a button that keeps its parts',
      (label, size) => _button(label, size, merge: false),
    ),
    ('a button in a tooltip', (label, size) => _tooltip(_button(label, size))),
    (
      'a button in a tap target',
      (label, size) => _target(_button(label, size)),
    ),
    (
      'a button read by its name in a tap target',
      (label, size) => _target(_button(label, size, exclude: true)),
    ),
    (
      'a button read by its name in a tap target in a tooltip',
      (label, size) => _tooltip(_target(_button(label, size, exclude: true))),
    ),
    (
      'a button in a merged row',
      (label, size) => MergeSemantics(child: _target(_button(label, size))),
    ),
    (
      'a button in a group',
      (label, size) => Semantics(
        container: true,
        explicitChildNodes: true,
        label: 'Group',
        child: _button(label, size),
      ),
    ),
  ]) {
    testWidgets('a list that changes under a dialog: $name', (tester) async {
      final dialog = ValueNotifier(false);
      final width = ValueNotifier(300.0);
      final title = ValueNotifier('Tasks');
      addTearDown(dialog.dispose);
      addTearDown(width.dispose);
      addTearDown(title.dispose);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: SizedBox.square(
                  dimension: 400,
                  child: ValueListenableBuilder(
                    valueListenable: title,
                    builder: (context, title, list) => Semantics(
                      container: true,
                      explicitChildNodes: true,
                      label: title,
                      child: list,
                    ),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: ValueListenableBuilder(
                        valueListenable: width,
                        builder: (context, width, _) =>
                            _rows(width: width, button: button),
                      ),
                    ),
                  ),
                ),
              ),
              ValueListenableBuilder(
                valueListenable: dialog,
                builder: (context, open, _) => open
                    ? const BlockSemantics(child: SizedBox.expand())
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
      // The window widens, and every button with it.
      width.value = 360;
      await tester.pump();
      dialog.value = true;
      await tester.pump();
      // The page changes behind the dialog: its name, its list, its buttons.
      width.value = 380;
      title.value = 'Settings';
      await tester.pump();
      expect(tester.takeException(), isNull);

      dialog.value = false;
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.semantics.byLabel('Settings'), findsOne);
      expect(
        find.semantics.byPredicate(
          (node) =>
              node.getSemanticsData().label == 'More 0' &&
              node.getSemanticsData().hasAction(SemanticsAction.tap),
        ),
        findsAtLeast(1),
      );
    });
  }
}

Widget _tooltip(Widget child) => MergeSemantics(
  child: Semantics(tooltip: 'About this task', child: child),
);

Widget _target(Widget child) =>
    RawTapTargetPadding(minSize: const Size.square(48), child: child);

Widget _button(
  String label,
  double size, {
  bool exclude = false,
  bool merge = true,
}) => RawButton(
  onPressed: () {},
  semanticLabel: label,
  excludeSemantics: exclude,
  mergeSemantics: merge,
  builder: (context, states, _) => SizedBox.square(dimension: size),
);

// Rows taller than their button, which stands at the foot: the last row laid
// out past the list's end has its button out of the list's reach.
Widget _rows({
  required double width,
  required Widget Function(String label, double size) button,
}) => SizedBox(
  width: width,
  child: ListView.builder(
    itemCount: 20,
    itemBuilder: (context, i) => SizedBox(
      height: 100,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: LayoutBuilder(builder: (_, _) => Text('Task $i'))),
          // Its own size, not its row's: it is laid out again only when that
          // changes.
          button('More $i', width < 350 ? 36 : 40),
        ],
      ),
    ),
  ),
);
