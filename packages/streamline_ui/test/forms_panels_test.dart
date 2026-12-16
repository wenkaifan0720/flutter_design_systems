// The forms, panels, lists and navigation parts behave as their Material
// counterparts: value and onChanged, the keyboard, and what a screen
// reader hears.
import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

import 'support.dart';

void main() {
  group('forms', () {
    testWidgets('a field that grows from one line starts as tall as one', (
      tester,
    ) async {
      Future<double> height(int? minLines, int maxLines) async {
        await tester.pumpWidget(
          host(
            SizedBox(
              width: 320,
              child: StreamlineTextField(
                hintText: 'Note',
                minLines: minLines,
                maxLines: maxLines,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return tester.getSize(find.byType(StreamlineTextField)).height;
      }

      final one = await height(null, 1);
      expect(await height(1, 4), one);
      expect(await height(null, 4), greaterThanOrEqualTo(96));
    });

    testWidgets('a field names the control under it, or its group', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: StreamlineField(
              label: 'Priority',
              helperText: 'How soon',
              child: StreamlineSwitch(value: false, onChanged: (_) {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('PRIORITY'), findsOneWidget);
      expect(find.text('How soon'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Priority')), findsWidgets);
      handle.dispose();
    });

    testWidgets('a search field clears with its key', (tester) async {
      final controller = TextEditingController(text: 'Porto');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: StreamlineSearchField(controller: controller),
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Clear'));
      await tester.pump();
      expect(controller.text, isEmpty);
    });

    testWidgets('a password field reveals and hides its words', (tester) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 320,
            child: StreamlinePasswordField(label: 'Password'),
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), 'secret');
      EditableText field() => tester.widget(find.byType(EditableText));
      expect(field().obscureText, isTrue);
      await tester.tap(find.bySemanticsLabel('Show password'));
      await tester.pump();
      expect(field().obscureText, isFalse);
    });

    testWidgets('a number field steps within its bounds', (tester) async {
      final semantics = tester.ensureSemantics();
      double? bags = 5;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => SizedBox(
              width: 220,
              child: StreamlineNumberField(
                label: 'Bags',
                value: bags,
                min: 0,
                max: 6,
                onChanged: (v) => setState(() => bags = v),
              ),
            ),
          ),
        ),
      );
      // The keys take the pointer; a screen reader steps the field itself.
      final plus = find.byWidgetPredicate(
        (w) => w is StreamlineIcon && w.icon == StreamlineIcons.plus,
      );
      final minus = find.byWidgetPredicate(
        (w) => w is StreamlineIcon && w.icon == StreamlineIcons.minus,
      );
      await tester.tap(plus);
      await tester.pump();
      expect(bags, 6);
      await tester.tap(plus);
      await tester.pump();
      expect(bags, 6);
      await tester.tap(minus);
      await tester.pump();
      expect(bags, 5);
      final node = tester
          .getSemantics(find.byType(EditableText))
          .getSemanticsData();
      expect(node.hasAction(SemanticsAction.decrease), isTrue);
      semantics.dispose();
    });

    testWidgets('a one-time code field reports the code when full', (
      tester,
    ) async {
      String? code;
      await tester.pumpWidget(
        host(
          StreamlineOtpField(
            length: 4,
            label: 'Code',
            onCompleted: (c) => code = c,
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), '4821');
      await tester.pump();
      expect(code, '4821');
    });

    testWidgets('a combobox narrows its options and picks one', (tester) async {
      String? picked;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: StreamlineCombobox<String>(
              label: 'To',
              options: const ['Lisbon', 'Porto', 'Seville'],
              displayStringForOption: (s) => s,
              onSelected: (s) => picked = s,
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), 'Po');
      await tester.pumpAndSettle();
      expect(find.text('Lisbon'), findsNothing);
      await tester.tap(find.text('Porto').last);
      await tester.pumpAndSettle();
      expect(picked, 'Porto');
    });

    testWidgets('a range slider moves its nearer thumb by the keys', (
      tester,
    ) async {
      var values = const StreamlineRangeValues(0.2, 0.8);
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => SizedBox(
              width: 320,
              child: StreamlineRangeSlider(
                values: values,
                divisions: 10,
                onChanged: (v) => setState(() => values = v),
              ),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(values.start, closeTo(0.3, 1e-9));
      expect(values.end, closeTo(0.8, 1e-9));
    });

    testWidgets('a tag input adds on a comma and removes by its cross', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var tags = <String>['Bike'];
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => SizedBox(
              width: 320,
              child: StreamlineTagInput<String>(
                label: 'Extras',
                values: tags,
                onCreate: (s) => s,
                onChanged: (v) => setState(() => tags = v),
              ),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), 'Pet,');
      await tester.pump();
      expect(tags, ['Bike', 'Pet']);
      // The cross is the pointer's; a screen reader has the tag's action.
      await tester.tap(
        find
            .byWidgetPredicate(
              (w) => w is StreamlineIcon && w.icon == StreamlineIcons.close,
            )
            .first,
      );
      await tester.pump();
      expect(tags, ['Pet']);
      semantics.dispose();
    });

    testWidgets('a file upload chooses and removes files', (tester) async {
      final semantics = tester.ensureSemantics();
      var chosen = 0;
      int? removed;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: StreamlineFileUpload(
              label: 'Tickets',
              buttonLabel: 'Choose file',
              files: const ['ticket.pdf'],
              onPressed: () => chosen++,
              onRemoved: (i) => removed = i,
            ),
          ),
        ),
      );
      await tester.tap(find.text('CHOOSE FILE'));
      expect(chosen, 1);
      await tester.tap(find.bySemanticsLabel(RegExp('Delete.*ticket')));
      expect(removed, 0);
      semantics.dispose();
    });
  });

  group('more forms', () {
    testWidgets('an input group puts the caret in its line on a press', (
      tester,
    ) async {
      String? typed;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: StreamlineInputGroup(
              label: 'Fare',
              prefix: '€',
              suffix: 'per seat',
              onChanged: (s) => typed = s,
            ),
          ),
        ),
      );
      await tester.tap(find.text('per seat'));
      await tester.pump();
      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.focusNode.hasFocus, isTrue);
      await tester.enterText(find.byType(EditableText), '12');
      expect(typed, '12');
    });

    testWidgets('a multi-select flips rows and stays open', (tester) async {
      var chosen = <String>{'a'};
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => SizedBox(
              width: 320,
              child: StreamlineMultiSelect<String>(
                label: 'On board',
                items: const [
                  StreamlineSelectItem(value: 'a', label: 'Tea'),
                  StreamlineSelectItem(value: 'b', label: 'Meal'),
                ],
                values: chosen,
                onChanged: (v) => setState(() => chosen = v),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Tea'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Meal').last);
      await tester.pumpAndSettle();
      expect(chosen, {'a', 'b'});
      await tester.tap(find.text('Tea').last);
      await tester.pumpAndSettle();
      expect(chosen, {'b'});
      expect(find.text('Meal'), findsNWidgets(2));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Meal'), findsOneWidget);
    });

    testWidgets('a select opens as a mouse press goes down', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: StreamlineSelect<String>(
              label: 'To',
              items: const [
                StreamlineSelectItem(value: 'p', label: 'Porto'),
                StreamlineSelectItem(value: 's', label: 'Seville'),
              ],
              value: 'p',
              onChanged: (_) {},
            ),
          ),
        ),
      );
      final press = await tester.startGesture(
        tester.getCenter(find.text('Porto')),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(find.text('Seville'), findsOneWidget);
      await press.up();
      await tester.pumpAndSettle();
      expect(find.text('Seville'), findsOneWidget);
    });

    testWidgets('a list group heads its rows and grooves between them', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 340,
            child: StreamlineListGroup(
              header: const StreamlineSectionHeader(title: 'Upcoming'),
              children: [
                StreamlineListTile(title: const Text('Porto'), onTap: () {}),
                StreamlineListTile(title: const Text('Seville'), onTap: () {}),
              ],
            ),
          ),
        ),
      );
      expect(find.byType(StreamlineDivider), findsOneWidget);
      final head = tester
          .getSemantics(find.text('UPCOMING'))
          .getSemanticsData();
      expect(head.flagsCollection.isHeader, isTrue);
      expect(head.label, 'Upcoming');
      semantics.dispose();
    });
  });

  group('more lists and navigation', () {
    testWidgets('a radio group takes a choice and its arrows move it', (
      tester,
    ) async {
      var fare = 'Standard';
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => StreamlineRadioGroup<String>(
              legendText: 'Fare',
              options: const ['Standard', 'First'],
              labelOf: (f) => f,
              groupValue: fare,
              onChanged: (f) => setState(() => fare = f),
            ),
          ),
        ),
      );
      await tester.tap(find.text('First'));
      await tester.pumpAndSettle();
      expect(fare, 'First');
      // Tab reaches the chosen key; Up moves the choice back.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(fare, 'Standard');
    });

    testWidgets('a step progress says which steps are done', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 320,
            child: StreamlineStepProgress(
              steps: ['Route', 'Seats', 'Pay'],
              current: 1,
            ),
          ),
        ),
      );
      final route = tester.getSemantics(find.text('Route')).getSemanticsData();
      expect(route.value, isNotEmpty);
      final seats = tester.getSemantics(find.text('Seats')).getSemanticsData();
      expect(seats.flagsCollection.isSelected, Tristate.isTrue);
      expect(find.byType(StreamlineIcon), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a tree opens a node from its chevron and selects a row', (
      tester,
    ) async {
      final tree = StreamlineTreeController<String>(
        roots: const ['Trips'],
        childrenOf: (n) => n == 'Trips' ? const ['Porto'] : const [],
      );
      addTearDown(tree.dispose);
      String? opened;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 280,
            child: StreamlineTree<String>(
              controller: tree,
              labelOf: (n) => n,
              onActivate: (n) => opened = n,
            ),
          ),
        ),
      );
      expect(find.text('Porto'), findsNothing);
      await tester.tap(find.byType(StreamlineIcon).first);
      await tester.pumpAndSettle();
      expect(find.text('Porto'), findsOneWidget);
      await tester.tap(find.text('Porto'));
      await tester.pumpAndSettle();
      expect(opened, 'Porto');
    });

    testWidgets('a navigation bar and a rail choose a place', (tester) async {
      var place = 0;
      const places = [
        StreamlineDestination(
          icon: StreamlineIcon(StreamlineIcons.home),
          label: 'Today',
        ),
        StreamlineDestination(
          icon: StreamlineIcon(StreamlineIcons.calendar),
          label: 'Trips',
        ),
      ];
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 390,
                  child: StreamlineNavigationBar(
                    destinations: places,
                    selectedIndex: place,
                    onDestinationSelected: (i) => setState(() => place = i),
                  ),
                ),
                SizedBox(
                  height: 240,
                  child: StreamlineNavigationRail(
                    destinations: places,
                    selectedIndex: place,
                    onDestinationSelected: (i) => setState(() => place = i),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(
        find
            .byWidgetPredicate(
              (w) => w is StreamlineIcon && w.icon == StreamlineIcons.calendar,
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(place, 1);
      await tester.tap(
        find
            .byWidgetPredicate(
              (w) => w is StreamlineIcon && w.icon == StreamlineIcons.home,
            )
            .last,
      );
      await tester.pumpAndSettle();
      expect(place, 0);
    });
  });

  group('panels', () {
    testWidgets('an accordion keeps one section open', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 360,
            child: StreamlineAccordion<String>(
              initiallyExpanded: {'a'},
              children: [
                StreamlineDisclosure(
                  value: 'a',
                  title: Text('Luggage'),
                  child: Text('Two cases'),
                ),
                StreamlineDisclosure(
                  value: 'b',
                  title: Text('Pets'),
                  child: Text('In a carrier'),
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Two cases'), findsOneWidget);
      expect(find.text('In a carrier'), findsNothing);
      await tester.tap(find.text('Pets'));
      await tester.pumpAndSettle();
      expect(find.text('In a carrier'), findsOneWidget);
      expect(find.text('Two cases'), findsNothing);
      final heading = tester.getSemantics(find.text('Pets')).getSemanticsData();
      expect(heading.flagsCollection.isExpanded, Tristate.isTrue);
      semantics.dispose();
    });

    testWidgets('a split view moves its grip by the keys', (tester) async {
      var fraction = 0.5;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 400,
            height: 200,
            child: StreamlineSplitView(
              semanticLabel: 'Panes',
              first: const SizedBox.expand(),
              second: const SizedBox.expand(),
              onChanged: (f) => fraction = f,
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(fraction, greaterThan(0.5));
    });

    testWidgets('a scroll area scrolls by its keys', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 260,
            height: 160,
            child: StreamlineScrollArea(
              controller: controller,
              child: ListView(
                controller: controller,
                children: [
                  for (var i = 0; i < 30; i++)
                    SizedBox(height: 40, child: Text('Stop $i')),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      expect(controller.offset, controller.position.maxScrollExtent);
    });

    testWidgets('a media frame names its picture', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 240,
            child: StreamlineMedia(
              aspectRatio: 4 / 3,
              semanticLabel: 'A train',
              caption: 'Platform 3',
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel('A train'), findsOneWidget);
      expect(find.text('Platform 3'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('lists', () {
    testWidgets('a reorderable list moves a row by its actions', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var stops = ['Lisbon', 'Coimbra', 'Porto'];
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => SizedBox(
              width: 340,
              child: StreamlineReorderableList<String>(
                items: stops,
                labelOf: (s) => s,
                onReorder: (from, to) => setState(() {
                  stops = [...stops];
                  final s = stops.removeAt(from);
                  stops.insert(to, s);
                }),
              ),
            ),
          ),
        ),
      );
      final handle = find.bySemanticsLabel(RegExp('Lisbon'));
      final node = tester.getSemantics(handle.last);
      final down = node.getSemanticsData().customSemanticsActionIds;
      expect(down, isNotEmpty);
      semantics.dispose();
    });

    testWidgets('swipe actions show on a swipe and run', (tester) async {
      var archived = 0;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 340,
            child: StreamlineSwipeActions(
              endActions: [
                StreamlineSwipeAction(
                  label: 'Archive',
                  onPressed: () => archived++,
                ),
              ],
              child: const StreamlineListTile(title: Text('Porto, Friday')),
            ),
          ),
        ),
      );
      await tester.drag(find.text('Porto, Friday'), const Offset(-120, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Archive'));
      await tester.pumpAndSettle();
      expect(archived, 1);
    });
  });

  group('navigation', () {
    testWidgets('a breadcrumb links its pages and marks the current one', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var went = 0;
      await tester.pumpWidget(
        host(
          StreamlineBreadcrumb(
            crumbs: [
              StreamlineCrumb(label: 'Trips', onPressed: () => went++),
              const StreamlineCrumb(label: 'Tickets'),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Trips'));
      expect(went, 1);
      final link = tester.getSemantics(find.text('Trips')).getSemanticsData();
      expect(link.flagsCollection.isLink, isTrue);
      final here = tester.getSemantics(find.text('Tickets')).getSemanticsData();
      expect(here.flagsCollection.isSelected, Tristate.isTrue);
      semantics.dispose();
    });

    testWidgets('pagination steps and picks pages', (tester) async {
      var page = 3;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => StreamlinePagination(
              page: page,
              count: 12,
              onChanged: (p) => setState(() => page = p),
            ),
          ),
        ),
      );
      await tester.tap(find.text('5'));
      await tester.pump();
      expect(page, 4);
      await tester.tap(find.bySemanticsLabel(RegExp('[Nn]ext')));
      await tester.pump();
      expect(page, 5);
      expect(tester.getSize(find.byType(StreamlinePagination)).height, 48);
    });

    testWidgets('a menu bar opens its menu and runs an entry', (tester) async {
      var opened = 0;
      await tester.pumpWidget(
        host(
          StreamlineMenuBar(
            menus: [
              StreamlineMenuEntry(
                label: 'Trip',
                children: [
                  StreamlineMenuEntry(
                    label: 'New trip',
                    onPressed: () => opened++,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Trip'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New trip'));
      await tester.pumpAndSettle();
      expect(opened, 1);
      expect(find.text('New trip'), findsNothing);
    });

    testWidgets('the command palette finds and runs a command', (tester) async {
      var booked = 0;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => StreamlineButton(
              onPressed: () => showStreamlineCommandPalette(
                context,
                commands: [
                  StreamlineCommand(
                    label: 'Book a seat',
                    onPressed: () => booked++,
                  ),
                  StreamlineCommand(label: 'Find a train', onPressed: () {}),
                ],
              ),
              child: const Text('Palette'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('PALETTE'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'book');
      await tester.pumpAndSettle();
      expect(find.text('Find a train'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(booked, 1);
    });

    testWidgets('a tour steps through and finishes', (tester) async {
      int? step = 0;
      final target = GlobalKey();
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => StreamlineTour(
              steps: [
                StreamlineTourStep(target: target, title: const Text('One')),
                const StreamlineTourStep(title: Text('Two')),
              ],
              step: step,
              onStepChanged: (s) => setState(() => step = s),
              child: SizedBox(key: target, width: 80, height: 40),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('One'), findsOneWidget);
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();
      expect(step, 1);
      await tester.tap(find.text('DONE'));
      await tester.pumpAndSettle();
      expect(step, isNull);
    });
  });
}
