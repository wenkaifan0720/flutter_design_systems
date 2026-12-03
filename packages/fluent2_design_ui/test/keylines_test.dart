// Sections, fields, and choice indicators share a leading edge. The space
// around an indicator remains tappable in either text direction.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_review/ui_core_review.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

void _none() {}

/// Settings as an app has it: a form section of a field and its choices, a
/// list section of rows, and a card.
class _Settings extends StatelessWidget {
  const _Settings();

  @override
  Widget build(BuildContext context) => Fluent2Scaffold(
    topBar: const Fluent2AppBar(title: Text('Settings')),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Fluent2Spacing.xxl,
      children: [
        Fluent2FormSection(
          title: const Text('Notifications'),
          description: const Text('How Northwind reaches you.'),
          footnote: const Text('You can change these at any time.'),
          children: [
            Fluent2FormField(
              labelText: 'Email',
              child: Fluent2TextField(
                value: 'kai@northwind.example',
                onChanged: (_) {},
              ),
            ),
            Fluent2Checkbox(
              value: true,
              onChanged: (_) {},
              label: const Text('Email me a digest'),
            ),
            Fluent2Checkbox(
              value: false,
              onChanged: (_) {},
              label: const Text('Mentions only'),
              labelPosition: Fluent2LabelPosition.before,
            ),
            Fluent2Switch(
              value: true,
              onChanged: (_) {},
              label: const Text('Push notifications'),
            ),
            Fluent2Switch(
              value: false,
              onChanged: (_) {},
              label: const Text('Sounds'),
              labelPosition: Fluent2LabelPosition.above,
            ),
            Fluent2RadioGroup<String>(
              label: const Text('Digest'),
              options: const [
                Fluent2Radio('daily', Text('Daily')),
                Fluent2Radio('weekly', Text('Weekly')),
              ],
              value: 'weekly',
              onChanged: (_) {},
            ),
          ],
        ),
        const Fluent2ListSection(
          title: Text('Account'),
          rows: [
            Fluent2ListItem(
              icon: Fluent2Icon(Fluent2Icons.person),
              title: Text('Profile'),
              chevron: true,
              onTap: _none,
            ),
            Fluent2ListItem(
              icon: Fluent2Icon(Fluent2Icons.lockClosed),
              title: Text('Sign-in and security'),
              value: Text('On'),
              chevron: true,
              onTap: _none,
            ),
            Fluent2ListItem(
              icon: Fluent2Icon(Fluent2Icons.signOut),
              title: Text('Sign out'),
              onTap: _none,
            ),
          ],
        ),
        const Fluent2Card(
          children: [
            Fluent2CardHeader(
              header: Text('Storage'),
              description: Text('62 GB of 100 GB used'),
            ),
            Text('Files you share count against the owner\'s storage.'),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Fluent2Button(onPressed: _none, child: Text('Manage')),
            ),
          ],
        ),
      ],
    ),
  );
}

Future<void> _pump(
  WidgetTester t,
  Widget page,
  Size size,
  TextDirection direction,
) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (BuildContext context, Widget? child) => Directionality(
        textDirection: direction,
        child: Fluent2Host(brightness: Brightness.light, child: child!),
      ),
      home: page,
    ),
  );
  await t.pumpAndSettle();
}

Finder _named(String type) =>
    find.byWidgetPredicate((w) => w.runtimeType.toString() == type);

void main() {
  for (final direction in TextDirection.values) {
    final rtl = direction == TextDirection.rtl;
    double edge(Rect r) => rtl ? r.right : r.left;

    for (final size in const [Size(390, 1500), Size(1440, 1200)]) {
      testWidgets(
        'A labelled choice keeps its focus ring close at ${size.width} in ${direction.name}',
        (t) async {
          var toggles = 0;
          await _pump(
            t,
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Fluent2Switch(
                    value: false,
                    label: const Text('Away'),
                    labelPosition: Fluent2LabelPosition.before,
                    onChanged: (_) => toggles++,
                  ),
                  Fluent2Checkbox(
                    value: false,
                    label: const Text('Team'),
                    onChanged: (_) {},
                  ),
                  Fluent2RadioGroup<String>(
                    value: 'daily',
                    options: const [Fluent2Radio('daily', Text('Daily'))],
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
            size,
            direction,
          );
          for (final (label, mark) in [
            ('Away', _named('_Track')),
            ('Team', _named('_Indicator')),
            (
              'Daily',
              find
                  .descendant(
                    of: find.byType(Fluent2Radio<String>),
                    matching: find.byType(Container),
                  )
                  .first,
            ),
          ]) {
            await t.sendKeyEvent(LogicalKeyboardKey.tab);
            await t.pumpAndSettle();
            final ring = t.getRect(find.byType(Fluent2FocusRing));
            final face = t
                .getRect(find.text(label))
                .expandToInclude(t.getRect(mark));
            expect(
              face.left - ring.left,
              inInclusiveRange(4, 12),
              reason: label,
            );
            expect(
              ring.right - face.right,
              inInclusiveRange(4, 12),
              reason: label,
            );
          }
          final target = t.getRect(find.byType(Fluent2Switch));
          await t.tapAt(
            Offset(rtl ? target.left + 6 : target.right - 6, target.center.dy),
          );
          expect(toggles, 1);
        },
      );

      testWidgets(
        '${direction.name}, ${size.width.round()} wide: Settings holds its keylines',
        (t) async {
          await _pump(t, const _Settings(), size, direction);
          final report = await const DesignKeylineCheck(look: 'Fluent 2')
              .check(t.element(find.byType(_Settings)), runAsync: t.runAsync);
          report.verify();
        },
        // ui_core's check reads drawn pixels (the rasterizer's, as a
        // golden's): run where the goldens run.
        tags: const ['goldens'],
      );
    }

    // The look's own measure, beside ui_core's check:
    // the form's head, its field, the list section and the card stand on one
    // leading keyline; every choice control's indicator (and a label before
    // or above it) stands 8 in from it, as Fluent React lays them out.
    testWidgets(
      '${direction.name}, 390 wide: the screen\'s parts start on one keyline',
      (t) async {
        await _pump(t, const _Settings(), const Size(390, 1500), direction);
        final line = edge(t.getRect(find.text('Notifications')));
        final radio = find
            .descendant(
              of: find.byType(Fluent2Radio<String>).first,
              matching: find.byType(Container),
            )
            .first;
        final parts = <String, Finder>{
          'the field\'s label': find.text('Email'),
          'the field': find.byType(Fluent2TextField),
          'the list\'s head': find.text('Account'),
          'the list\'s card': find.byType(Fluent2ListGroup),
          'the card': find.byType(Fluent2Card),
        };
        for (final MapEntry(key: name, value: part) in parts.entries) {
          expect(edge(t.getRect(part)), closeTo(line, 0.5), reason: name);
        }
        final choices = <String, Finder>{
          'a checkbox': _named('_Indicator').first,
          'a label before its checkbox': find.text('Mentions only'),
          'a switch': _named('_Track').first,
          'a label above its switch': find.text('Sounds'),
          'a radio': radio,
        };
        for (final MapEntry(key: name, value: part) in choices.entries) {
          expect(
            (edge(t.getRect(part)) - line).abs(),
            closeTo(8, 0.5),
            reason: name,
          );
        }
      },
    );

    testWidgets(
      '${direction.name}: a choice control stands its box 8 in from the keyline and answers a tap',
      (t) async {
        var taps = 0;
        await _pump(
          t,
          Fluent2Scaffold(
            body: Fluent2FormSection(
              title: const Text('Notifications'),
              children: [
                Fluent2Checkbox(
                  value: false,
                  onChanged: (_) => taps++,
                  label: const Text('Email me a digest'),
                ),
              ],
            ),
          ),
          const Size(390, 600),
          direction,
        );
        final box = t.getRect(_named('_Indicator'));
        final line = t.getRect(find.text('Notifications'));
        // As Fluent React lays it out: the box 8 in from the title's keyline.
        expect((edge(box) - edge(line)).abs(), closeTo(8, 0.5));
        await t.tapAt(box.center);
        await t.tapAt(t.getCenter(find.text('Email me a digest')));
        expect(taps, 2);
      },
    );
  }
}
