import 'dart:typed_data';

import 'package:flutter/painting.dart' show MemoryImage;
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

void main() {
  late StintRepository repo;
  late StintController c;
  setUp(() {
    repo = StintRepository(clock: () => studyMorning);
    c = StintController(repo);
  });
  tearDown(() => c.dispose());

  test('a task’s facts: who added it, when, when it was saved and the time '
      'on it', () async {
    await c.refresh();
    for (final t in c.data.tasks) {
      expect(team.any((p) => p.id == t.createdBy), isTrue, reason: t.id);
      expect(t.created.isAfter(t.edited), isFalse, reason: t.id);
      expect(t.edited.isAfter(studyMorning), isFalse, reason: t.id);
    }
    final map = c.data.tasks.first;
    c.openTask(map);
    c.draft!.edit(map.copyWith(estimate: 60));
    expect(c.saveTask(), isTrue);
    expect(c.draft!.task.edited, studyMorning);
    expect(c.data.tasks.first.edited, studyMorning);
    // The timer runs on the map from 08:18: 102 minutes by 10:00.
    expect(c.trackedOn(map.id, studyMorning), 102);
    expect(c.trackedOn('ST-131', studyMorning), 40);
  });

  test('comments written since Maya read a task are unread until its '
      'comments show', () async {
    await c.refresh();
    expect(c.unread('ST-101'), 2);
    expect(c.unread('ST-102'), 1);
    expect(c.unread('ST-103'), 0);
    c.openTask(c.data.tasks.first);
    expect(c.unread('ST-101'), 2);
    c.showTask(TaskView.comments);
    expect(c.unread('ST-101'), 0);
    // Her own comment leaves nothing unread.
    await c.comment('ST-101', 'Thanks, both.');
    expect(c.unread('ST-101'), 0);
  });

  test('a link to a task’s comments reads them', () async {
    final launched = StintController(
      StintRepository(clock: () => studyMorning),
      launch: StintLaunch.fromUri(Uri.parse('?page=comments')),
    );
    addTearDown(launched.dispose);
    await launched.refresh();
    expect(launched.unread('ST-101'), 0);
  });

  test('the map’s files: three pictures, then a HEIC photo and a PDF with no '
      'picture to show', () async {
    await c.refresh();
    final files = c.attachments('ST-101');
    expect(files.map((f) => f.picture != null), [
      true,
      true,
      true,
      false,
      false,
    ]);
    expect(files.map((f) => f.kind), [
      AttachmentKind.picture,
      AttachmentKind.picture,
      AttachmentKind.picture,
      AttachmentKind.picture,
      AttachmentKind.document,
    ]);
    expect(files.every((f) => !f.uploading), isTrue);
    expect(fileType(files.last), 'PDF');
    expect(c.attachments('ST-102'), isEmpty);
  });

  testWidgets('a file uploads at a field pace, shows as it goes and can be '
      'stopped', (tester) async {
    await tester.runAsync(c.refresh);
    final photo = (name: 'canal.jpg', size: 1024 * 1024, data: Uint8List(4));
    c.attach('ST-102', [photo, (name: 'notes.heic', size: 300, data: null)]);
    var files = c.attachments('ST-102');
    expect(files.map((f) => f.sent), [0, 0]);
    expect(files.first.picture, isA<MemoryImage>());
    expect(files.last.picture, isNull);
    await tester.pump(const Duration(milliseconds: 1050));
    files = c.attachments('ST-102');
    // Half a megabyte a second: a megabyte is half there after a second.
    expect(files.first.sent, closeTo(0.5, 0.06));
    // A small file still takes a second or so.
    expect(files.last.sent, closeTo(0.8, 0.01));
    c.removeAttachment(files.first.id);
    await tester.pump(const Duration(seconds: 3));
    files = c.attachments('ST-102');
    expect(files.map((f) => f.name.$1), ['notes.heic']);
    expect(files.single.uploading, isFalse);
  });

  test('a file taken off comes back in its place', () async {
    await c.refresh();
    final second = c.attachments('ST-101')[1];
    final removed = c.removeAttachment(second.id)!;
    expect(c.attachments('ST-101').length, 4);
    c.restoreAttachment(removed);
    expect(c.attachments('ST-101')[1].id, second.id);
  });

  test('files come from the chooser a test hands over', () async {
    await c.refresh();
    c.pickFiles = () async => [(name: 'route.pdf', size: 2048, data: null)];
    await c.addFiles('ST-103');
    expect(c.attachments('ST-103').single.name.$1, 'route.pdf');
    c.pickFiles = () async => const [];
    await c.addFiles('ST-103');
    expect(c.attachments('ST-103').length, 1);
  });

  test('a breadcrumb goes up to the open task’s project, and the project '
      'shows its tasks', () async {
    await c.refresh();
    c.openTask(c.data.tasks[1]);
    c.showProject('guide');
    expect(c.draft, isNull);
    expect((c.place, c.openedProject), (Place.projects, 'guide'));
    c.showProjectTasks('guide');
    expect((c.place, c.openedProject), (Place.tasks, null));
    expect(c.filters.projects, {'guide'});
    expect(c.visible.every((t) => t.project == 'guide' && !t.done), isTrue);
  });

  test('sizes and times read in each language', () {
    const en = StintWords(),
        ar = StintWords(StintLanguage.ar),
        ja = StintWords(StintLanguage.ja),
        de = StintWords(StintLanguage.de);
    expect(en.fileSize(884736), '864 KB');
    expect(en.fileSize(2516582), '2.4 MB');
    expect(en.fileSize(2 * 1024 * 1024), '2 MB');
    expect(en.fileSize(12 * 1024 * 1024 + 300000), '12 MB');
    expect(en.fileSize(200), '1 KB');
    expect(de.fileSize(2516582), '2,4 MB');
    expect(ar.fileSize(2516582), '٢٫٤ ميغابايت');
    final yesterday = atMinute(addDays(studyToday, -1), 17 * 60 + 32);
    // A no-break space keeps the time on its day's line.
    expect(en.stamp(yesterday, studyMorning), 'Yesterday,\u00a017:32');
    expect(ja.stamp(yesterday, studyMorning), '昨日\u00a017:32');
    expect(en.uploading(0.4), 'Uploading, 40%');
  });
}
