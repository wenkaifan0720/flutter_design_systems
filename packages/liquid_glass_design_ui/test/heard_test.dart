// What a screen reader hears as an error comes, as something opens over the page, and as the arrow keys go through a list.
import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/ring.dart' show Ring;
import 'package:ui_core_test/arrows_heard.dart';
import 'package:ui_core_test/error_heard.dart';
import 'package:ui_core_test/opens_heard.dart';

void main() {
  for (final device in GlassDevice.values) {
    Widget app(Widget home) => GlassApp(device: device, home: home);

    group('with the design of a ${device.name}:', () {
      final day = DateTime(2026, 12, 29, 9, 41),
          first = DateTime(2026),
          last = DateTime(2028);
      Widget date(String? error, [GlassDatePickerMode? mode]) =>
          GlassDatePicker(
            value: day,
            onChanged: (_) {},
            firstDate: first,
            lastDate: last,
            mode: mode ?? GlassDatePickerMode.date,
            semanticLabel: 'Day',
            errorText: error,
          );
      Widget city(String? error) => GlassMenuPicker<String>(
        value: 'Lisbon',
        options: const ['Lisbon', 'Porto'],
        onChanged: (_) {},
        semanticLabel: 'City',
        errorText: error,
      );
      Widget guests(String? error) => GlassNumberField(
        value: 2,
        onChanged: (_) {},
        semanticLabel: 'Guests',
        errorText: error,
      );
      // At the end of a row, which then shows the words itself.
      Widget row(Widget control) => GlassListSection(
        children: [GlassListRow(title: const Text('Row'), trailing: control)],
      );
      testErrorHeard(
        app: app,
        fields: {
          'a text field': (error) =>
              GlassTextField(semanticLabel: 'City', errorText: error),
          'a text field in a list': (error) => GlassListSection(
            children: [
              GlassTextField(
                fieldStyle: GlassTextFieldStyle.plain,
                semanticLabel: 'City',
                errorText: error,
              ),
            ],
          ),
          'a password': (error) =>
              GlassPasswordField(semanticLabel: 'Password', errorText: error),
          'a number': guests,
          'a number in a row': (error) => row(guests(error)),
          'a combo box': (error) => GlassComboBox<String>(
            options: const ['Lisbon'],
            onSelected: (_) {},
            semanticLabel: 'City',
            errorText: error,
          ),
          'tags': (error) => GlassTagInput<String>(
            values: const ['Lisbon'],
            onChanged: (_) {},
            semanticLabel: 'Places',
            errorText: error,
          ),
          'a date': date,
          'a time': (error) => date(error, GlassDatePickerMode.time),
          'a date in a row': (error) => row(date(error)),
          'a menu picker': city,
          'a menu picker in a row': (error) => row(city(error)),
          'a one-time code': (error) => GlassOtpField(
            semanticLabel: 'Code',
            errorText: error,
            onCompleted: (_) {},
          ),
        },
      );

      Widget calls(FutureOr<void> Function(BuildContext context) open) =>
          Builder(
            builder: (context) => GlassButton(
              onPressed: () => unawaited(Future.sync(() => open(context))),
              child: const Text('Open'),
            ),
          );
      Widget opens(
        Widget Function(bool open, ValueChanged<bool> set, Widget button) build,
      ) => _Open(build);
      var field = false;
      // Return presses its button, so the keyboard rests in it and on none.
      Widget answered(BuildContext context) => Padding(
        padding: const EdgeInsets.all(20),
        child: GlassButton(
          isDefaultAction: true,
          onPressed: () {},
          child: const Text('Done'),
        ),
      );
      Widget inside(BuildContext context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (field) const SizedBox(width: 200, child: GlassTextField()),
            GlassButton(onPressed: () {}, child: const Text('Done')),
          ],
        ),
      );
      final parts = <String, (Widget Function(), String)>{
        'a sheet': (
          () => opens(
            (open, set, button) => GlassSheet(
              open: open,
              onOpenChanged: set,
              semanticLabel: 'Delivery note',
              content: inside,
              child: button,
            ),
          ),
          'Delivery note',
        ),
        'a sheet with a button for Return': (
          () => opens(
            (open, set, button) => GlassSheet(
              open: open,
              onOpenChanged: set,
              semanticLabel: 'Delivery note',
              content: answered,
              child: button,
            ),
          ),
          'Delivery note',
        ),
        'a popover with a button for Return': (
          () => opens(
            (open, set, button) => GlassPopover(
              open: open,
              onOpenChanged: set,
              semanticLabel: 'Delivery note',
              content: answered,
              child: button,
            ),
          ),
          'Delivery note',
        ),
        'a sheet of its own route': (
          () => calls(
            (context) => showGlassSheet<void>(
              context,
              semanticLabel: 'Delivery note',
              builder: inside,
            ),
          ),
          'Delivery note',
        ),
        'an alert': (
          () => calls(
            (context) => showGlassAlert(
              context,
              title: 'Delivery note',
              actions: [GlassAlertAction(label: 'OK', onPressed: () {})],
            ),
          ),
          'Delivery note',
        ),
        'a choice of actions': (
          () => opens(
            (open, set, button) => GlassConfirmationDialog(
              open: open,
              onOpenChanged: set,
              title: 'Delivery note',
              actions: [
                GlassAlertAction(label: 'Save', onPressed: () {}),
                GlassAlertAction(
                  label: 'Cancel',
                  cancel: true,
                  onPressed: () {},
                ),
              ],
              child: button,
            ),
          ),
          'Delivery note',
        ),
        'a popover': (
          () => opens(
            (open, set, button) => GlassPopover(
              open: open,
              onOpenChanged: set,
              semanticLabel: 'Delivery note',
              content: inside,
              child: button,
            ),
          ),
          'Delivery note',
        ),
        'an unfolding button': (
          () => opens(
            (open, set, button) => GlassUnfold(
              open: open,
              onOpenChanged: set,
              semanticLabel: 'Delivery note',
              content: inside,
              child: const Text('Open'),
            ),
          ),
          'Delivery note',
        ),
        'the command palette': (
          () => calls(
            (context) => showGlassCommandPalette(
              context,
              semanticLabel: 'Delivery note',
              commands: [GlassCommand(label: 'Print', onPressed: () {})],
            ),
          ),
          'Delivery note',
        ),
      };
      testOpensHeard(app: app, opens: parts);

      // Opened by the screen reader's own press, no button in it has the keyboard.
      for (final what in [
        'a sheet with a button for Return',
        'a popover with a button for Return',
        'an alert',
        'a choice of actions',
      ]) {
        final (build, name) = parts[what]!;
        if (device == GlassDevice.mobile && what == 'a choice of actions') {
          continue;
        }
        testWidgets(
          "$what opened by a screen reader on a Mac has its name where the keyboard is",
          (t) async {
            final semantics = t.ensureSemantics();
            await t.pumpWidget(app(Center(child: build())));
            await t.pumpAndSettle();
            t.semantics.tap(find.semantics.byLabel('Open'));
            await t.pumpAndSettle();
            final focused = [
              for (final node
                  in find.semantics
                      .byPredicate(
                        (node) =>
                            node.getSemanticsData().flagsCollection.isFocused ==
                            Tristate.isTrue,
                      )
                      .evaluate())
                node.label,
            ];
            expect(focused, [name]);
            semantics.dispose();
          },
          variant: TargetPlatformVariant.only(TargetPlatform.macOS),
        );
      }

      for (final MapEntry(key: name, value: (build, _)) in parts.entries) {
        // It is there to be typed in.
        if (name == 'the command palette') continue;
        testWidgets(
          '$name opens by a finger without a ring and without the on-screen keyboard',
          (t) async {
            // On a Mac a field has the keyboard at once.
            field = device == GlassDevice.mobile;
            addTearDown(() => field = false);
            await t.pumpWidget(app(Center(child: build())));
            await t.pumpAndSettle();
            final rings = find.byWidgetPredicate((w) => w is Ring && w.shown);
            await t.tap(find.text('Open'));
            await t.pumpAndSettle();
            expect(
              FocusManager.instance.primaryFocus?.debugLabel,
              isNot(contains('GlassButton')),
            );
            expect(rings, findsNothing);
            expect(t.testTextInput.isVisible, isFalse);
            // The same with Return: now the keyboard is seen in it.
            await t.pumpWidget(const SizedBox());
            await t.pumpWidget(app(Center(child: build())));
            await t.pumpAndSettle();
            await t.sendKeyEvent(LogicalKeyboardKey.tab);
            await t.pump();
            expect(rings, findsOneWidget);
            await t.sendKeyEvent(LogicalKeyboardKey.enter);
            await t.pumpAndSettle();
            expect(
              find.text(name == 'an alert' ? 'OK' : 'Done').hitTestable(),
              name == 'a choice of actions' ? findsNothing : findsOneWidget,
            );
          },
        );
      }

      testArrowsHeard(
        app: app,
        lists: {
          'a menu': (
            () => GlassMenu(
              semanticLabel: 'More',
              items: [
                for (final name in ['Copy', 'Move', 'Print'])
                  GlassMenuItem(label: name, onPressed: () {}),
              ],
              child: const Text('Open'),
            ),
            const ['Copy', 'Move', 'Print'],
          ),
          'a menu picker': (
            () => GlassMenuPicker<String>(
              value: 'Lisbon',
              options: const ['Lisbon', 'Porto', 'Faro'],
              onChanged: (_) {},
              semanticLabel: 'City',
            ),
            const ['Lisbon', 'Porto', 'Faro'],
          ),
          'a combo box': (
            () => SizedBox(
              width: 300,
              child: GlassComboBox<String>(
                options: const ['Lisbon', 'Lille', 'Lima'],
                onSelected: (_) {},
                semanticLabel: 'City',
              ),
            ),
            const ['Lisbon', 'Lille', 'Lima'],
          ),
          'the options of tags': (
            () => SizedBox(
              width: 300,
              child: GlassTagInput<String>(
                values: const [],
                options: const ['Lisbon', 'Lille', 'Lima'],
                onChanged: (_) {},
                semanticLabel: 'Places',
              ),
            ),
            const ['Lisbon', 'Lille', 'Lima'],
          ),
          'the command palette': (
            () => SizedBox(
              width: 400,
              child: GlassCommandPalette(
                commands: [
                  for (final name in ['New note', 'New folder', 'New list'])
                    GlassCommand(label: name, onPressed: () {}),
                ],
              ),
            ),
            const ['New note', 'New folder', 'New list'],
          ),
        },
        typed: const {
          'a combo box': 'li',
          'the options of tags': 'li',
          'the command palette': 'new',
        },
      );
    });
  }
}

// A button that opens what [build] puts round it.
class _Open extends StatefulWidget {
  const _Open(this.build);

  final Widget Function(bool open, ValueChanged<bool> set, Widget button) build;

  @override
  State<_Open> createState() => _OpenState();
}

class _OpenState extends State<_Open> {
  bool _open = false;

  void _set(bool open) => setState(() => _open = open);

  @override
  Widget build(BuildContext context) => widget.build(
    _open,
    _set,
    GlassButton(onPressed: () => _set(true), child: const Text('Open')),
  );
}
