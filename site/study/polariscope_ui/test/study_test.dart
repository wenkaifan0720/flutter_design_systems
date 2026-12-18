import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_polariscope/stint_polariscope.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  void window(WidgetTester tester, double width) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 900);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> launch(
    WidgetTester tester,
    StintLaunch options, {
    StintRepository? repo,
  }) async {
    await tester.pumpWidget(
      StintPolariscope(
        key: UniqueKey(),
        launch: options,
        repository: repo ?? StintRepository(),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final width in [390.0, 1440.0]) {
    for (final ar in [false, true]) {
      testWidgets(
        'Five places at $width, ${ar ? "Arabic night 2x" : "English day"}',
        (tester) async {
          window(tester, width);
          for (final page in ['today', 'tasks', 'detail', 'time', 'settings']) {
            await launch(
              tester,
              StintLaunch.fromUri(
                Uri.parse(
                  'https://stint.example/?page=$page&theme=${ar ? "night" : "day"}&dir=${ar ? "rtl" : "ltr"}&scale=${ar ? 2 : 1}',
                ),
              ),
            );
            expect(tester.takeException(), isNull, reason: page);
            expect(find.byType(Directionality), findsWidgets);
            if (page == 'today' && width == 390) {
              final words = StintWords(
                ar ? StintLanguage.ar : StintLanguage.en,
              );
              expect(
                tester.getCenter(find.text(words.greeting)).dy,
                lessThan(450),
              );
              // The places stand in a row at the phone's foot.
              final places = find.bySemanticsLabel(
                RegExp('^${RegExp.escape(words.today)}'),
              );
              expect([
                for (var i = 0; i < places.evaluate().length; i++)
                  tester.getCenter(places.at(i)).dy,
              ], contains(greaterThan(700)));
            }
          }
        },
      );
    }
  }

  Finder ball(String label) => find.byWidgetPredicate(
    (w) => w is PolariscopeIconButton && w.semanticLabel == label,
  );

  testWidgets('phone week switcher keeps its keys beside the range at 2x', (
    tester,
  ) async {
    window(tester, 390);
    for (final arabic in [false, true]) {
      final words = StintWords(arabic ? StintLanguage.ar : StintLanguage.en);
      await launch(
        tester,
        StintLaunch(
          place: Place.time,
          scale: 2,
          language: arabic ? StintLanguage.ar : StintLanguage.en,
        ),
      );
      final previous = ball(words.previousWeek), next = ball(words.nextWeek);
      final week = mondayOf(studyToday);
      Finder range(DateTime start) =>
          find.text(words.weekRange(start, compact: true));
      final label = tester.widget<Text>(range(week));
      expect(label.maxLines, isNull);
      expect(label.overflow, isNot(TextOverflow.ellipsis));
      final date = tester.getRect(range(week));
      final before = tester.getRect(previous), after = tester.getRect(next);
      expect(after.size, before.size);
      // On one centre line, to the pixel or so.
      expect(before.center.dy, closeTo(date.center.dy, 2));
      expect(after.center.dy, closeTo(date.center.dy, 2));
      expect((arabic ? after : before).right, lessThanOrEqualTo(date.left));
      expect((arabic ? before : after).left, greaterThanOrEqualTo(date.right));
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(range(addDays(week, 7)), findsOneWidget);
      await tester.tap(next);
      await tester.pumpAndSettle();
      final crossing = find.text(
        words.weekRange(addDays(week, 14)).replaceFirst(' – ', ' –\n'),
      );
      expect(crossing, findsOneWidget);
      expect(tester.widget<Text>(crossing).maxLines, isNull);
      expect(
        tester.getRect(previous).center.dy,
        closeTo(tester.getRect(crossing).center.dy, 2),
      );
      await tester.tap(previous);
      await tester.pumpAndSettle();
      await tester.tap(previous);
      await tester.pumpAndSettle();
      expect(range(week), findsOneWidget);
    }
  });

  testWidgets(
    'phone edit survives resize, keyboard save persists and a dirty departure asks first',
    (tester) async {
      window(tester, 390);
      final repo = StintRepository();
      await launch(
        tester,
        const StintLaunch(place: Place.tasks, detail: true),
        repo: repo,
      );
      final title = find.byWidgetPredicate(
        (v) => v is EditableText && v.controller.text == 'Proof the studio map',
      );
      await tester.enterText(title, 'Hang the courtyard map');
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Discard'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Discard'), findsNothing);
      tester.view.physicalSize = const Size(1440, 900);
      await tester.pumpAndSettle();
      final edited = find.byWidgetPredicate(
        (v) =>
            v is EditableText && v.controller.text == 'Hang the courtyard map',
      );
      expect(edited, findsOneWidget);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(repo.snapshot.tasks.first.title.$1, 'Hang the courtyard map');
      await tester.enterText(edited, 'Unfinished');
      await tester.tap(find.text('Settings').first);
      await tester.pumpAndSettle();
      expect(find.text('Discard'), findsOneWidget);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.text(const StintWords().aboutDetail), findsWidgets);
      expect(repo.snapshot.tasks.first.title.$1, 'Hang the courtyard map');
    },
  );

  testWidgets(
    'a blank search result clears, the palette opens Time and an entry validates before it is saved',
    (tester) async {
      window(tester, 390);
      final repo = StintRepository();
      const words = StintWords();
      await launch(tester, const StintLaunch(place: Place.tasks), repo: repo);
      final search = find.byType(EditableText).first;
      await tester.enterText(search, 'nonexistent task');
      await tester.pumpAndSettle();
      expect(find.text(words.noMatches), findsOneWidget);
      await tester.enterText(search, '');
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      final command = find.byType(EditableText).last;
      await tester.enterText(command, words.time);
      await tester.pumpAndSettle();
      await tester.tap(find.text(words.time).hitTestable().last);
      await tester.pumpAndSettle();
      final add = find.text(words.addEntry);
      await tester.ensureVisible(add.first);
      await tester.tap(add.hitTestable().first);
      await tester.pumpAndSettle();
      final formButton = find
          .widgetWithText(PolariscopeButton, words.addEntry)
          .last;
      await tester.ensureVisible(formButton);
      await tester.tap(formButton);
      await tester.pumpAndSettle();
      expect(find.text(words.noteError), findsWidgets);
      final note = find.byType(EditableText).last;
      await tester.ensureVisible(note);
      await tester.enterText(note, 'Prepare the worktable');
      await tester.pumpAndSettle();
      await tester.ensureVisible(formButton);
      await tester.tap(formButton);
      await tester.pumpAndSettle();
      expect(repo.snapshot.entries.length, 21);
      expect(repo.snapshot.entries.last.note.$1, 'Prepare the worktable');
    },
  );

  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder selectField(String label) =>
      find.byWidgetPredicate((w) => w is PolariscopeSelect && w.label == label);

  testWidgets(
    'search, filter keys, the list window and row keys share their edges',
    (tester) async {
      window(tester, 1440);
      for (final arabic in [false, true]) {
        await launch(
          tester,
          StintLaunch(
            place: Place.tasks,
            language: arabic ? StintLanguage.ar : StintLanguage.en,
          ),
        );
        final words = StintWords(arabic ? StintLanguage.ar : StintLanguage.en);
        final field = tester.getRect(find.byType(PolariscopeSearchField));
        // The window's rows span it: its first row measures it.
        expect(find.text(words.totalTasks(30)), findsOneWidget);
        final group = tester.getRect(
          find
              .byWidgetPredicate(
                (w) =>
                    w.key is ValueKey<String> &&
                    (w.key! as ValueKey<String>).value.startsWith(
                      'task-well-row-',
                    ),
              )
              .first,
        );
        final filters = tester.getRect(
          find.widgetWithText(
            PolariscopeButton,
            '${words.filters} (${words.number(1)})',
          ),
        );
        final select = tester.getRect(
          find.widgetWithText(PolariscopeButton, words.select),
        );
        expect(group.left, closeTo(field.left, 0.01));
        expect(group.right, closeTo(field.right, 0.01));
        expect((arabic ? select : filters).left, closeTo(field.left, 0.01));
        expect((arabic ? filters : select).right, closeTo(field.right, 0.01));
        expect(filters.height, select.height);
        final menu1 = tester.getRect(
          ball('${words.actions}${words.dot}ST-101'),
        );
        final menu2 = tester.getRect(
          ball('${words.actions}${words.dot}ST-102'),
        );
        expect(menu1.left, menu2.left);
        expect(menu1.right, menu2.right);
      }
    },
  );

  testWidgets(
    'project, assignee and status intersect, sort, bulk delete and undo',
    (tester) async {
      window(tester, 1440);
      final repo = StintRepository();
      await launch(tester, const StintLaunch(place: Place.tasks), repo: repo);
      await press(
        tester,
        find.widgetWithText(PolariscopeButton, 'Filters (1)'),
      );
      for (final name in ['Open studio', 'Maya Reed']) {
        await press(tester, find.widgetWithText(PolariscopeCheckbox, name));
      }
      for (final choice in [('Status', 'Open'), ('Sort by', 'Title')]) {
        await press(tester, selectField(choice.$1));
        await press(tester, find.text(choice.$2).hitTestable().last);
      }
      // A wide window's filters change the list as they go.
      for (
        var i = 0;
        i < 2 &&
            find.byType(PolariscopeCheckboxGroup<String>).evaluate().isNotEmpty;
        i++
      ) {
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
      }
      final rows = find.byType(PolariscopeSwipeActions);
      expect(rows, findsNWidgets(2));
      final titles = tester
          .widgetList<PolariscopeListTile>(
            find.descendant(
              of: rows,
              matching: find.byType(PolariscopeListTile),
            ),
          )
          .map((row) => (row.title as Text).data!)
          .toList();
      expect(titles, ['Label the display shelves', 'Proof the studio map']);
      await press(
        tester,
        find.widgetWithText(PolariscopeButton, 'Select tasks'),
      );
      for (final title in titles) {
        await press(tester, find.text(title));
      }
      await press(tester, ball('Delete'));
      expect(repo.snapshot.tasks.length, 98);
      await press(tester, find.text('Undo').hitTestable().last);
      expect(repo.snapshot.tasks.length, 100);
      await press(tester, ball('Task actions · ST-101'));
      await press(tester, find.text('Move to project').hitTestable().last);
      await press(tester, find.text('Workshop series').hitTestable().last);
      expect(
        repo.snapshot.tasks.firstWhere((t) => t.id == 'ST-101').project,
        'workshops',
      );
      await press(tester, ball('Task actions · ST-116'));
      await press(tester, find.text('Mark done').hitTestable().last);
      expect(
        repo.snapshot.tasks.firstWhere((t) => t.id == 'ST-116').done,
        isTrue,
      );
    },
  );

  testWidgets(
    'failed reads retry, a delayed read shows the skeleton and empty Today explains itself',
    (tester) async {
      window(tester, 800);
      await launch(
        tester,
        const StintLaunch(place: Place.tasks),
        repo: StintRepository(failNext: true),
      );
      expect(find.text(const StintWords().loadError), findsOneWidget);
      await press(tester, find.text('Try again'));
      expect(find.text('Proof the studio map'), findsOneWidget);
      await tester.pumpWidget(
        StintPolariscope(
          key: UniqueKey(),
          launch: const StintLaunch(scenario: 'loading', place: Place.tasks),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(PolariscopeSkeleton), findsWidgets);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('Proof the studio map'), findsOneWidget);
      await launch(
        tester,
        const StintLaunch(),
        repo: StintRepository(empty: true),
      );
      expect(find.text(const StintWords().allClear), findsOneWidget);
    },
  );

  testWidgets(
    'calendar, assignee search, reminder time and title validation save together',
    (tester) async {
      window(tester, 390);
      final repo = StintRepository();
      await launch(
        tester,
        const StintLaunch(place: Place.tasks, detail: true),
        repo: repo,
      );
      Finder title() => find.descendant(
        of: find.byWidgetPredicate(
          (v) => v is PolariscopeTextField && v.label == 'Title',
        ),
        matching: find.byType(EditableText),
      );
      await tester.enterText(title(), '');
      await tester.pumpAndSettle();
      await press(
        tester,
        find.widgetWithText(PolariscopeButton, 'Save changes'),
      );
      expect(find.text(const StintWords().titleError), findsOneWidget);
      await tester.enterText(title(), 'Check the studio map');
      final assignee = find.descendant(
        // Assignee: Project's combobox comes first.
        of: find.byType(PolariscopeCombobox<String>).last,
        matching: find.byType(EditableText),
      );
      await tester.ensureVisible(assignee);
      await tester.enterText(assignee, 'Noor');
      await tester.pumpAndSettle();
      await press(tester, find.text('Noor Haddad').hitTestable().last);
      await press(tester, find.byType(PolariscopeDatePicker));
      expect(find.byType(PolariscopeCalendar), findsOneWidget);
      await press(tester, find.text('24').hitTestable().last);
      // The reminder's time is typed in its own field, under the switch.
      expect(find.byType(PolariscopeTimeField), findsOneWidget);
      await press(
        tester,
        find.widgetWithText(PolariscopeButton, 'Save changes'),
      );
      final task = repo.snapshot.tasks.first;
      expect(task.assignee, 'noor');
      expect(task.title.$1, 'Check the studio map');
      expect(task.due, DateTime(2026, 11, 24));
    },
  );

  testWidgets('an entry starts on the day picked, and its day unfolds', (
    tester,
  ) async {
    window(tester, 390);
    final repo = StintRepository();
    await launch(tester, const StintLaunch(place: Place.time), repo: repo);
    await press(tester, find.widgetWithText(PolariscopeButton, 'Add entry'));
    await press(tester, find.byType(PolariscopeDateTimePicker));
    await press(tester, find.text('17').hitTestable().last);
    await press(tester, find.widgetWithText(PolariscopeButton, 'OK'));
    await tester.enterText(find.byType(EditableText).last, 'Sort the plates');
    await tester.pumpAndSettle();
    await press(
      tester,
      find.widgetWithText(PolariscopeButton, 'Add entry').last,
    );
    expect(repo.snapshot.entries.last.date, DateTime(2026, 11, 17));
    expect(find.text('Sort the plates'), findsOneWidget);
  });

  testWidgets('settings retain night and Arabic through sign-out and return', (
    tester,
  ) async {
    window(tester, 800);
    await launch(tester, const StintLaunch(place: Place.settings));
    const en = StintWords();
    Future<void> pick(String row, String choice, String apply) async {
      await press(tester, find.text(row).first);
      await press(tester, find.text(choice).hitTestable().last);
      await press(tester, find.widgetWithText(PolariscopeButton, apply).last);
    }

    await pick(en.appearance, en.appearanceName(Appearance.night), en.apply);
    await pick(en.languageLabel, 'العربية', en.apply);
    const ar = StintWords(StintLanguage.ar);
    final ctx = tester.element(find.text(ar.aboutDetail));
    expect(Directionality.of(ctx), TextDirection.rtl);
    expect(PolariscopeTheme.of(ctx).colors.brightness, Brightness.dark);
    await press(tester, find.text(ar.signOut).first);
    await press(tester, find.text(ar.cancel));
    expect(find.text(ar.signOutMessage), findsNothing);
    await press(tester, find.text(ar.signOut).first);
    await press(tester, find.text(ar.signOut).hitTestable().last);
    expect(find.text(ar.signedOut), findsOneWidget);
    await press(tester, find.text(ar.returnToStudio));
    expect(find.text(ar.greeting), findsOneWidget);
  });

  testWidgets('the text size setting scales the type', (tester) async {
    window(tester, 800);
    await launch(tester, const StintLaunch(place: Place.settings));
    const en = StintWords();
    double size() =>
        MediaQuery.textScalerOf(tester.element(find.text(en.aboutDetail)))
            .scale(15);
    final before = size();
    await press(tester, find.text(en.textSize).first);
    await press(tester, find.text(en.percent(2)).hitTestable().last);
    await press(tester, find.widgetWithText(PolariscopeButton, en.apply).last);
    expect(size(), before * 2);
  });

  // Pick an Assignee and press Save: the list must not open again.
  // On the web the press focuses the key (the browser
  // focuses its semantics node, and its Focus takes the focus); the save
  // disables the key, and Flutter hands focus back to the combobox.
  for (final width in [390.0, 1440.0]) {
    testWidgets(
      'A pressed Save lets its focus go, not back to the list, at $width',
      (tester) async {
        window(tester, width);
        const w = StintWords();
        await launch(
          tester,
          const StintLaunch(place: Place.tasks, detail: true),
        );
        // The Assignee field's own words: from 1024 the side column's
        // account row names Maya too.
        final field = find.descendant(
          of: find.byType(PolariscopeCombobox<String>).last,
          matching: find.text('Maya Reed'),
        );
        await tester.ensureVisible(field);
        await tester.pumpAndSettle();
        await tester.tap(field);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Noor Haddad').hitTestable().last);
        await tester.pumpAndSettle();
        expect(find.text('Sam Okafor').hitTestable(), findsNothing);
        // The web's press: the key takes the focus as it goes down.
        final save = find.text(w.save).last;
        Focus.of(tester.element(save)).requestFocus();
        await tester.pump();
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(
          find.text('Sam Okafor').hitTestable(),
          findsNothing,
          reason: 'the Assignee list opened again',
        );
        final focus = FocusManager.instance.primaryFocus?.context;
        expect(
          focus?.widget is EditableText ||
              focus?.findAncestorWidgetOfExactType<EditableText>() != null,
          isFalse,
          reason: 'a field took the focus back',
        );
      },
    );
  }

  testWidgets('Unsaved changes sets Discard as a loss', (tester) async {
    const w = StintWords();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await launch(tester, const StintLaunch(place: Place.tasks, detail: true));
    final title = find.byWidgetPredicate(
      (v) => v is EditableText && v.controller.text == 'Proof the studio map',
    );
    await tester.enterText(title, 'Walk the studio map');
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    final dialog = tester.widget<PolariscopeDialog>(
      find.byType(PolariscopeDialog),
    );
    final keys = dialog.actions.whereType<PolariscopeButton>().toList();
    expect(keys.map((k) => (k.child as Text).data), [
      w.cancel,
      w.discard,
      w.save,
    ]);
    expect(
      keys
          .where((k) => k.isDestructiveAction)
          .map((k) => (k.child as Text).data),
      [w.discard],
    );
  });

  testWidgets('the shortcuts read the platform\'s keys', (tester) async {
    window(tester, 800);
    await launch(tester, const StintLaunch(place: Place.settings));
    expect(find.byType(PolariscopeKbd), findsNWidgets(4));
    expect(find.byType(RawCommandShortcut), findsOneWidget);
  });
}
