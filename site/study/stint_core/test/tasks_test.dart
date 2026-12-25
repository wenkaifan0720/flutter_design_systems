import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart'
    show RawDataTableSelection, RawSortDirection;

void main() {
  late StintController c;
  setUp(() async {
    c = StintController(StintRepository(latency: Duration.zero));
    await c.refresh();
  });
  tearDown(() => c.dispose());

  test('labels filter as projects and people do, and reset clears them', () {
    c.filter((f) {
      f.status = TaskStatus.all;
      f.labels = {Label.review, Label.fieldwork};
    });
    expect(c.filters.count, 2);
    expect(c.visible, isNotEmpty);
    for (final t in c.visible) {
      expect(
        t.labels.intersection({Label.review, Label.fieldwork}),
        isNotEmpty,
      );
    }
    expect(c.visible.any((t) => t.labels.contains(Label.planning)), isFalse);
    c.filter((f) => f.reset());
    expect(c.filters.labels, isEmpty);
    expect(c.visible.length, 100);
  });

  test('a table sorts by its headings, in the language of the app', () {
    final table = c.table;
    expect(table.columns.map((col) => col.label), [
      'Title',
      'Project',
      'Assignee',
      'Due date',
      'Estimate',
    ]);
    table.sort('estimate');
    final minutes = [for (final t in table.pageRows) t.estimate];
    expect(minutes, [...minutes]..sort());
    table.sort('estimate');
    expect(table.sortOf('estimate'), RawSortDirection.descending);
    expect(table.pageRows.first.estimate, 120);
    c.settings.update(() => c.settings.language = StintLanguage.es);
    expect(table.columns.first.label, 'Título');
    expect(table.text(table.pageRows.first, table.columns[1]), isNotEmpty);
  });

  test(
    'done tasks come 50 to a page, and other filters go back to the first',
    () {
      final table = c.table;
      expect(table.pageSize, isNull);
      expect(table.pageRows.length, 30);
      c.filter((f) => f.status = TaskStatus.done);
      expect(table.pageSize, TaskTable.donePageSize);
      expect(table.pageCount, 2);
      table.goToPage(1);
      expect(table.pageRows.length, 20);
      c.filter((f) => f.search = 'weekly');
      expect(table.page, 0);
      expect(table.pageCount, 1);
    },
  );

  test("a table picks what the list's Select picks", () {
    final table = c.table;
    final [first, second, third, ...] = table.pageRows;
    table.toggle(first);
    expect(c.selected, {first.id});
    expect(c.selecting, isTrue);
    table.toggle(third, extend: true);
    expect(c.selected, {first.id, second.id, third.id});
    expect(table.isSelected(second), isTrue);
    expect(table.pageSelection, RawDataTableSelection.some);
    table.togglePage();
    expect(c.selected.length, table.pageRows.length);
    table.togglePage();
    expect(c.selected, isEmpty);
    c.toggleSelection(second.id);
    expect(table.selectedRows, [second]);
  });

  test('a new task opens empty, joins the list once saved, and untouched is '
      'no change', () {
    c.filter((f) => f.projects = {'guide'});
    c.newTask();
    final d = c.draft!;
    expect(d.isNew, isTrue);
    expect(c.place, Place.tasks);
    expect(d.task.id, 'ST-141');
    expect(d.task.project, 'guide');
    expect((d.task.assignee, d.task.due), ('maya', studyToday));
    expect(d.dirty, isFalse);
    expect(c.saveTask(), isFalse);
    d.title('Hang the guide proofs', c.words.language);
    expect(c.saveTask(), isTrue);
    expect(c.draft!.isNew, isFalse);
    expect(c.visible.map((t) => t.id), contains('ST-141'));
    c.newTask();
    expect(c.draft!.task.id, 'ST-142');
  });
}
