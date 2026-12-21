import 'package:flutter/painting.dart' show ImageProvider;
import 'package:ui_core/ui_core.dart' show RawChatStatus;

import 'fixtures.dart';
import 'models.dart';
import 'projects.dart';

typedef WorkspaceData = ({
  List<Task> tasks,
  List<TimeEntry> entries,
  RunningTimer? timer,
  List<StudioEvent> activity,
  List<Comment> comments,

  /// The minutes tracked on each task, by its ID.
  Map<String, int> tracked,

  /// The IDs of today's tasks in the order Maya put them; tasks she hasn't
  /// placed follow by due time.
  List<String> plan,

  /// The files on the tasks, in the order they were added.
  List<Attachment> attachments,

  /// When Maya last read each task's comments, by the task's ID.
  Map<String, DateTime> readAt,

  /// Each project's plan, by the project's ID.
  Map<String, ProjectPlan> plans,
});

/// A single in-memory source of truth. Empty starts a writable, empty workspace.
/// A simulated failure consumes one request, so Retry exercises a real reload.
class StintRepository {
  StintRepository({
    this.latency = Duration.zero,
    bool empty = false,
    this.failNext = false,
    DateTime Function()? clock,
    this.chooseFiles,
  }) : now = clock ?? studyClock(),
       _timer = empty ? null : seedTimer,
       _activity = empty ? [] : seedActivity(),
       _tasks = {
         if (!empty)
           for (final task in seedTasks()) task.id: task,
       },
       _entries = empty ? [] : seedEntries(),
       _comments = empty ? [] : seedComments(),
       _tracked = empty ? {} : {...seedTracked},
       _attachments = empty ? [] : seedAttachments(),
       _readAt = empty ? {} : seedReadAt(),
       _plans = {
         if (!empty)
           for (final plan in seedPlans()) plan.project: plan,
       };

  Duration latency;
  bool failNext;

  /// Where files to attach come from in place of the device's chooser, as
  /// [now] stands in for its clock: a test hands its own.
  final Future<List<PickedFile>> Function()? chooseFiles;
  final Map<String, Task> _tasks;
  final List<TimeEntry> _entries;
  final DateTime Function() now;
  RunningTimer? _timer;
  final List<StudioEvent> _activity;
  final List<Comment> _comments;
  final Map<String, int> _tracked;
  final List<String> _plan = [];
  final List<Attachment> _attachments;
  final Map<String, DateTime> _readAt;
  final Map<String, ProjectPlan> _plans;
  int _nextEntry = 1, _nextFile = 1;

  WorkspaceData get snapshot => (
    tasks: List.unmodifiable(_tasks.values),
    entries: List.unmodifiable(_entries),
    timer: _timer,
    activity: List.unmodifiable(_activity),
    comments: List.unmodifiable(_comments),
    tracked: Map.unmodifiable(_tracked),
    plan: List.unmodifiable(_plan),
    attachments: List.unmodifiable(_attachments),
    readAt: Map.unmodifiable(_readAt),
    plans: Map.unmodifiable(_plans),
  );

  Future<WorkspaceData> load() async {
    final fail = failNext;
    failNext = false;
    await Future<void>.delayed(latency);
    if (fail) throw const StintLoadFailure();
    return snapshot;
  }

  /// Saves [task], stamped as edited now, and returns it as saved.
  Task put(Task task) {
    final at = now();
    final finished = task.done && _tasks[task.id]?.done == false;
    final saved = _tasks[task.id] = task.copyWith(edited: at);
    if (finished) {
      if (_timer?.taskId == task.id) _stop(at);
      _record(ActivityKind.finished, task.title, at);
    }
    return saved;
  }

  /// Adds [file] to a task as Maya's, none of it sent yet ([send] sends it).
  Attachment attach(String taskId, PickedFile file, ImageProvider? picture) {
    final attachment = Attachment(
      id: 'upload-${_nextFile++}',
      task: taskId,
      name: TranslatedText.asEntered(file.name),
      size: file.size,
      person: 'maya',
      at: now(),
      picture: picture,
      sent: 0,
    );
    _attachments.add(attachment);
    return attachment;
  }

  /// Marks [share] more of the attachment [id] as sent, up to all of it;
  /// false once it is all there, or gone.
  bool send(String id, double share) {
    final at = _attachments.indexWhere((a) => a.id == id);
    if (at < 0) return false;
    final sent = (_attachments[at].sent + share).clamp(0.0, 1.0);
    _attachments[at] = _attachments[at].sending(sent);
    return sent < 1;
  }

  /// Takes the attachment [id] off its task, and returns it.
  Attachment? detach(String id) {
    final at = _attachments.indexWhere((a) => a.id == id);
    return at < 0 ? null : _attachments.removeAt(at);
  }

  /// Puts back an attachment [detach] took, where it was.
  void reattach(Attachment attachment) {
    if (_attachments.any((a) => a.id == attachment.id)) return;
    final at = _attachments.indexWhere((a) => a.at.isAfter(attachment.at));
    _attachments.insert(at < 0 ? _attachments.length : at, attachment);
  }

  /// Saves a project's [plan] over the one it had.
  void replan(ProjectPlan plan) => _plans[plan.project] = plan;

  /// Notes that Maya has read the task's comments as of now.
  void markRead(String taskId) => _readAt[taskId] = now();

  List<Task> remove(Iterable<String> ids) {
    final removed = <Task>[];
    for (final id in ids) {
      if (id == _timer?.taskId) stopTimer();
      final task = _tasks.remove(id);
      if (task != null) removed.add(task);
    }
    return removed;
  }

  /// Selecting another open task closes the previous session at the same instant.
  void track(String taskId) {
    final task = _tasks[taskId];
    if (task == null || task.done || _timer?.taskId == taskId) return;
    final at = now();
    _stop(at);
    _timer = (taskId: taskId, start: at);
    _record(ActivityKind.started, task.title, at);
  }

  void stopTimer() => _stop(now());

  /// Puts today's plan in the order of [ids].
  void orderPlan(List<String> ids) => _plan
    ..clear()
    ..addAll(ids);

  /// Posts [text] on a task as Maya: [snapshot] holds it at once, on its way,
  /// and as sent when this completes.
  Future<void> comment(String taskId, String text) async {
    final task = _tasks[taskId];
    if (task == null) return;
    final id = 'comment-${_comments.length + 1}', at = now();
    Comment posted(RawChatStatus status) => (
      id: id,
      task: taskId,
      person: 'maya',
      text: TranslatedText.asEntered(text),
      at: at,
      status: status,
    );
    _comments.add(posted(RawChatStatus.sending));
    _record(ActivityKind.commented, task.title, at);
    await Future<void>.delayed(latency);
    _comments[_comments.indexWhere((c) => c.id == id)] = posted(
      RawChatStatus.sent,
    );
  }

  void _stop(DateTime at) {
    final timer = _timer;
    if (timer == null) return;
    final task = _tasks[timer.taskId]!;
    _timer = null;
    // Timesheets use whole minutes. A session shorter than a minute gets
    // one minute; split at midnight so each day and week keeps its own work.
    var day = calendarDay(timer.start);
    var start = minuteOfDay(timer.start);
    final firstMinute = atMinute(day, start);
    final endMinute = atMinute(at, minuteOfDay(at));
    final finish = endMinute.isAfter(firstMinute)
        ? endMinute
        : firstMinute.add(const Duration(minutes: 1));
    var minutes = 0;
    do {
      final nextDay = addDays(day, 1);
      final end = finish.isBefore(nextDay) ? minuteOfDay(finish) : 1440;
      _appendBlock(day, start, end, task.project, task.title);
      minutes += end - start;
      day = nextDay;
      start = 0;
    } while (day.isBefore(finish));
    _tracked.update(
      timer.taskId,
      (tracked) => tracked + minutes,
      ifAbsent: () => minutes,
    );
    _record(ActivityKind.logged, task.title, at, minutes);
  }

  void _record(
    ActivityKind kind,
    TeamText subject,
    DateTime at, [
    int minutes = 0,
  ]) {
    _activity.insert(0, (
      person: 'maya',
      kind: kind,
      subject: subject,
      at: at,
      minutes: minutes,
    ));
    if (_activity.length > 8) _activity.removeLast();
  }

  void restore(Iterable<Task> tasks) {
    for (final task in tasks) {
      _tasks.putIfAbsent(task.id, () => task);
    }
  }

  void log({
    required DateTime date,
    required int start,
    required int end,
    required String project,
    required TeamText note,
  }) {
    _appendBlock(date, start, end, project, note);
    _record(ActivityKind.logged, note, now(), end - start);
  }

  void _appendBlock(
    DateTime date,
    int start,
    int end,
    String project,
    TeamText note,
  ) => _entries.add((
    id: 'new-${_nextEntry++}',
    date: calendarDay(date),
    start: start,
    end: end,
    project: project,
    note: note,
  ));
}

class StintLoadFailure implements Exception {
  const StintLoadFailure();
}
