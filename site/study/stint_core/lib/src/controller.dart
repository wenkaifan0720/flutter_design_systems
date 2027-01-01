import 'dart:async' show Timer;
import 'dart:math' show max, min;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show MemoryImage;
import 'package:ui_core/ui_core.dart' show RawChatMessage, RawTapTargets;

import 'assistant.dart';
import 'crew.dart';
import 'files.dart';
import 'fixtures.dart';
import 'forms.dart';
import 'models.dart';
import 'projects.dart';
import 'repository.dart';
import 'style_fonts.dart';
import 'tap_targets.dart' show largerTouchFloor;
import 'words.dart';
import 'task_table.dart';

// The studio's own projects and clients, under names their getters on the
// controller don't hide.
const _ownProjects = projects;
const _delivered = deliveredProjects;
const _ownClients = clients;

/// A link to the documentation site can pass these options to any study's
/// public widget.
class StintLaunch {
  const StintLaunch({
    this.place = Place.today,
    this.detail = false,
    this.timeView = TimeView.timesheet,
    this.taskView = TaskView.details,
    this.arrangement = Arrangement.board,
    this.taskLayout = TaskLayout.list,
    this.projectView = ProjectView.projects,
    this.project,
    this.chat,
    this.status,
    this.appearance = Appearance.system,
    this.language = StintLanguage.en,
    this.scale,
    this.compact = false,
    this.accent,
    this.preset,
    this.scenario = '',
    this.semantics = false,
    this.photograph = false,
    this.settings,
  });

  /// The app [uri] asks for. [renamed] gives a preset's new name by an old one
  /// a link may still have.
  factory StintLaunch.fromUri(
    Uri uri, {
    Map<String, String> renamed = const {},
  }) {
    final fragment = Uri.tryParse(uri.fragment);
    final p = {...uri.queryParameters, ...?fragment?.queryParameters};
    final page =
        p['page'] ??
        fragment?.pathSegments.where((s) => s.isNotEmpty).lastOrNull;
    final scale = double.tryParse(p['scale'] ?? '');
    return StintLaunch(
      place: switch (page) {
        'detail' || 'comments' => Place.tasks,
        'report' => Place.time,
        'project' || 'team' => Place.projects,
        'chat' || 'assistant' => Place.chats,
        _ => Place.values.asNameMap()[page] ?? Place.today,
      },
      projectView: page == 'team' ? ProjectView.team : ProjectView.projects,
      // A project's page: the field guide, out in the field.
      project: page == 'project' ? p['id'] ?? 'guide' : null,
      chat: page == 'chat' ? p['id'] ?? 'quill' : null,
      detail: page == 'detail' || page == 'comments',
      timeView: page == 'report' ? TimeView.report : TimeView.timesheet,
      taskView: page == 'comments' ? TaskView.comments : TaskView.details,
      arrangement: p['layout'] == 'list' ? Arrangement.list : Arrangement.board,
      taskLayout: p['layout'] == 'table' ? TaskLayout.table : TaskLayout.list,
      status: TaskStatus.values.asNameMap()[p['status']],
      appearance: switch (p['brightness'] ?? p['theme']) {
        'day' || 'light' => Appearance.light,
        'night' || 'dark' => Appearance.dark,
        _ => Appearance.system,
      },
      // dir=rtl: links from before there was a lang open in Arabic.
      language: p['dir'] == 'rtl'
          ? StintLanguage.ar
          : StintLanguage.forCode(p['lang']),
      scale: scale != null && scale.isFinite
          ? scale.clamp(1, 2).toDouble()
          : null,
      compact: p['density'] == 'compact',
      accent: p['palette'] ?? p['accent'],
      preset: renamed[p['preset']] ?? p['preset'],
      scenario: p['state'] ?? '',
      semantics: p['a11y'] == '1',
      photograph: p['photo'] == '1',
    );
  }
  final Place place;
  final bool detail, compact, semantics;

  /// The view the Time place opens on.
  final TimeView timeView;

  /// The view an opened task starts on.
  final TaskView taskView;

  /// How Tasks shows at first.
  final Arrangement arrangement;

  /// The same for an edition with the earlier pages.
  final TaskLayout taskLayout;

  /// The view Projects opens on.
  final ProjectView projectView;

  /// The project open in Projects at first, by ID; null: none.
  final String? project;

  /// The chat open in Chats at first, by ID; null: none.
  final String? chat;

  /// The status Tasks filters by at first; null: open tasks.
  final TaskStatus? status;
  final Appearance appearance;
  final StintLanguage language;
  final double? scale;
  final String scenario;

  /// A site palette by [StintPalette.id]. Null keeps the selected style’s colours.
  final String? accent;

  /// A shipped style ID. Null opens the look’s default style.
  final String? preset;

  /// Whether an edition with glass lays a photograph under its chats, to see
  /// the glass over one.
  final bool photograph;

  /// Settings a host shares with the running app: the documentation page's
  /// quick controls change them while it runs, and the app's own Settings
  /// page changes the same object. Null: the app makes its own from these
  /// options.
  final StintSettings? settings;

  /// These options, with [settings] shared with the app.
  StintLaunch sharing(StintSettings settings) => StintLaunch(
    place: place,
    detail: detail,
    timeView: timeView,
    taskView: taskView,
    arrangement: arrangement,
    taskLayout: taskLayout,
    projectView: projectView,
    project: project,
    chat: chat,
    status: status,
    appearance: appearance,
    language: language,
    scale: scale,
    compact: compact,
    accent: accent,
    preset: preset,
    scenario: scenario,
    semantics: semantics,
    photograph: photograph,
    settings: settings,
  );

  StintRepository createRepository() => StintRepository(
    empty: scenario == 'empty',
    failNext: scenario == 'error',
    latency: Duration(milliseconds: scenario == 'loading' ? 3000 : 220),
  );
}

class StintSettings extends ChangeNotifier {
  StintSettings(StintLaunch launch)
    : appearance = launch.appearance,
      language = launch.language,
      scale = launch.scale,
      compact = launch.compact,
      accent = launch.accent,
      preset = launch.preset;
  Appearance appearance;
  StintLanguage language;
  bool compact;
  double? scale;

  /// The hours Maya means to work in a week, in minutes.
  int weekTarget = 20 * 60;

  /// A site palette by [StintPalette.id], or null for the style’s own colours.
  String? accent;

  /// The visual style selected in the running edition.
  String? preset;

  /// The typefaces of the running edition's styles, where they have some: a host
  /// loads a style's before it sets [preset] to it.
  StyleFonts? styleFonts;

  /// The page open in the app, as a launch link names it (`page`), for a host
  /// that opens another look on it; null while no app has opened.
  final page = ValueNotifier<String?>(null);

  /// The palettes the running edition offers, the look's own first. The
  /// edition hands them over as it opens ([StintController.new]); a host
  /// lists them.
  List<StintPalette> get palettes => _stylePalettes[preset] ?? _palettes;
  List<StintPalette> _palettes = const [];
  set palettes(List<StintPalette> value) {
    if (listEquals(value, _palettes)) return;
    _palettes = List.unmodifiable(value);
    notifyListeners();
  }

  /// The palettes drawn for one style, by the style's id: [palettes] while
  /// that style is chosen, in place of the look's. The style's own colours
  /// are not among them.
  Map<String, List<StintPalette>> _stylePalettes = const {};
  set stylePalettes(Map<String, List<StintPalette>> value) {
    if (mapEquals(value, _stylePalettes)) return;
    _stylePalettes = Map.unmodifiable(value);
    notifyListeners();
  }

  /// The palette in effect: [accent] among [palettes], else the look's own
  /// (the first); null while no edition has handed its palettes over, and in
  /// a style with palettes of its own while it keeps its own colours.
  StintPalette? get palette =>
      palettes.where((p) => p.id == accent).firstOrNull ??
      (_stylePalettes.containsKey(preset) ? null : _palettes.firstOrNull);

  /// [accent] when it is one of [ids], else the first of them: the preset a
  /// look's theme takes.
  String presetOf(List<String> ids) =>
      ids.contains(accent) ? accent! : ids.first;

  /// Whether the app asks for larger tap targets: a touch floor under
  /// [largerTouchFloor] is raised to it ([StintTapTargets]), as an app that
  /// wants bigger targets raises its look's. Off, the look keeps its own
  /// sizes. A host page's "Tap targets" toggle turns it on.
  bool get largerTargets => _largerTargets;
  bool _largerTargets = false;
  set largerTargets(bool value) {
    if (value == _largerTargets) return;
    _largerTargets = value;
    notifyListeners();
  }

  /// The floors the running look declares, as its host scopes them; null
  /// until the edition has built ([StintTapTargets] hands them over).
  RawTapTargets? get lookTargets => _lookTargets;
  RawTapTargets? _lookTargets;
  set lookTargets(RawTapTargets? value) {
    if (value == _lookTargets) return;
    _lookTargets = value;
    notifyListeners();
  }

  /// The floors in effect: the look's ([RawTapTargets.fallback] before it
  /// has built), its touch floor raised to [largerTouchFloor] while
  /// [largerTargets] asks for it.
  RawTapTargets get targets {
    final look = _lookTargets ?? RawTapTargets.fallback;
    return raisesTargets ? look.copyWith(touch: largerTouchFloor) : look;
  }

  /// Whether [targets] raises the look's touch floor: [largerTargets] is on
  /// and the look's is under [largerTouchFloor].
  bool get raisesTargets {
    final touch = (_lookTargets ?? RawTapTargets.fallback).touch;
    return _largerTargets &&
        (touch.width < largerTouchFloor.width ||
            touch.height < largerTouchFloor.height);
  }

  /// Whether the app speaks Arabic, right to left.
  bool get arabic => language == StintLanguage.ar;
  StintWords get words => StintWords(language);
  void update(void Function() apply) {
    apply();
    notifyListeners();
  }

  @override
  void dispose() {
    page.dispose();
    super.dispose();
  }
}

class TaskFilters {
  TaskStatus status = TaskStatus.open;
  TaskSort sort = TaskSort.due;
  String search = '';

  /// The projects and teammates to show, by ID; none shows them all.
  Set<String> projects = const {}, assignees = const {};

  /// The labels to show; none shows them all.
  Set<Label> labels = const {};

  /// How many of them somebody chose. Showing the open tasks is where the
  /// list starts, and no choice.
  int get chosen =>
      (status == TaskStatus.open ? 0 : 1) +
      projects.length +
      assignees.length +
      labels.length;

  /// Whether a filter or the search leaves tasks out.
  bool get narrows => chosen != 0 || search.trim().isNotEmpty;

  /// Back to where the list starts.
  void clear() {
    status = TaskStatus.open;
    sort = TaskSort.due;
    projects = const {};
    assignees = const {};
    labels = const {};
    search = '';
  }

  /// A copy to change, as a sheet does until Apply.
  TaskFilters copy() => TaskFilters()
    ..status = status
    ..sort = sort
    ..search = search
    ..projects = projects
    ..assignees = assignees
    ..labels = labels;

  /// Takes [other]'s choices; the search stays.
  void take(TaskFilters other) {
    status = other.status;
    sort = other.sort;
    projects = other.projects;
    assignees = other.assignees;
    labels = other.labels;
  }
}

class StintController extends ChangeNotifier {
  /// [palettes] are the edition's, the look's own first, and [stylePalettes]
  /// those drawn for one style alone: they go to [settings] for a host's
  /// menu. A link to a place that isn't among
  /// [places] opens Today.
  StintController(
    this.repository, {
    StintLaunch launch = const StintLaunch(),
    List<StintPalette> palettes = const [],
    Map<String, List<StintPalette>> stylePalettes = const {},
    this.places = Place.values,
  }) : settings = launch.settings ?? StintSettings(launch),
       _ownsSettings = launch.settings == null,
       place = places.contains(launch.place) ? launch.place : Place.today,
       timeView = launch.timeView,
       taskView = launch.taskView,
       arrangement = launch.arrangement,
       taskLayout = launch.taskLayout,
       projectView = launch.projectView,
       openedProject = launch.project,
       openedChat = launch.chat,
       _initialDetail = launch.detail {
    settings
      ..palettes = palettes
      ..stylePalettes = stylePalettes;
    if (launch.status case final status?) filters.status = status;
    settings.page.value = page;
  }

  final StintRepository repository;
  final StintSettings settings;
  final filters = TaskFilters();
  final _selected = <String>{};
  Set<String> get selected => Set.unmodifiable(_selected);
  bool selecting = false, signedIn = true;

  /// The edition's places, in their order.
  final List<Place> places;
  Place place;
  TimeView timeView;
  TaskView taskView;

  /// How Tasks shows on a wide window: a list beside the open task, or a
  /// table across the window that opens a task over it. A phone shows the
  /// list.
  TaskLayout taskLayout;

  /// Whether Tasks shows as a board or a list.
  Arrangement arrangement;

  /// Which view Projects shows: the projects by client, or the team.
  ProjectView projectView;

  /// The project open in Projects, by ID: its page, pushed over the list on
  /// a phone and beside it on a wide window. Null while none is open.
  String? openedProject;

  /// The chat open in Chats, by ID; null while none is open.
  String? openedChat;

  /// The page open now, as a launch link names it. A new task has no page of
  /// its own: it is Tasks.
  String get page => switch (place) {
    Place.tasks when _initialDetail || (draft != null && !draft!.isNew) =>
      taskView == TaskView.comments ? 'comments' : 'detail',
    Place.projects when openedProject != null => 'project',
    Place.projects when projectView == ProjectView.team => 'team',
    Place.time when timeView == TimeView.report => 'report',
    Place.chats when openedChat != null => 'chat',
    _ => place.name,
  };

  @override
  void notifyListeners() {
    settings.page.value = page;
    super.notifyListeners();
  }

  /// The Tasks table's model, made on first use.
  TaskTable get table => _table ??= TaskTable(this);
  TaskTable? _table;
  DataState state = DataState.loading;
  WorkspaceData data = (
    tasks: const [],
    entries: const [],
    timer: null,
    activity: const [],
    comments: const [],
    tracked: const {},
    plan: const [],
    attachments: const [],
    readAt: const {},
    plans: const {},
    newProjects: const [],
    newClients: const [],
  );
  DateTime week = mondayOf(studyToday);
  TaskDraft? draft;
  bool _initialDetail, _disposed = false;
  final bool _ownsSettings;
  int _request = 0;

  StintWords get words => settings.words;

  /// The projects under way: the studio's own, then those added since.
  List<Project> get projects => [..._ownProjects, ...data.newProjects];

  /// Every project, those under way first.
  List<Project> get everyProject => [...projects, ..._delivered];

  /// Whom the studio works for.
  List<Client> get clients => [..._ownClients, ...data.newClients];

  String projectName(String id) =>
      words.text(everyProject.firstWhere((p) => p.id == id).name);

  /// The name of a teammate, a person or an agent.
  String personName(String id) =>
      agentOf(id)?.name ?? words.text(team.firstWhere((p) => p.id == id).name);
  Future<void> refresh() async {
    final request = ++_request;
    state = DataState.loading;
    notifyListeners();
    try {
      final result = await repository.load();
      if (_disposed || request != _request) return;
      data = result;
      state = DataState.ready;
      if (_initialDetail && result.tasks.isNotEmpty) {
        _setDraft(result.tasks.first);
        if (taskView == TaskView.comments) {
          repository.markRead(result.tasks.first.id);
          data = repository.snapshot;
        }
      }
      _initialDetail = false;
    } on StintLoadFailure {
      if (_disposed || request != _request) return;
      state = DataState.error;
    }
    notifyListeners();
  }

  List<Task> get openTasks =>
      data.tasks.where((t) => !t.done).toList()..sort(_dueOrder);

  /// The tasks due today, in the order Maya gave them ([movePlan]); those
  /// she hasn't placed follow by due time.
  List<Task> get todayTasks {
    final plan = data.plan;
    int place(Task task) {
      final at = plan.indexOf(task.id);
      return at < 0 ? plan.length : at;
    }

    return data.tasks
        .where(
          (t) =>
              calendarDay(t.due) == studyToday && agentOf(t.assignee) == null,
        )
        .toList()
      ..sort((a, b) {
        final order = place(a).compareTo(place(b));
        return order != 0 ? order : _dueOrder(a, b);
      });
  }

  /// Moves the plan's task at [from] to [to], counted once it has left its
  /// place, as a reorderable list reports a move.
  void movePlan(int from, int to) {
    final ids = [for (final task in todayTasks) task.id];
    if (from < 0 || from >= ids.length) return;
    final id = ids.removeAt(from);
    ids.insert(to.clamp(0, ids.length), id);
    repository.orderPlan(ids);
    _sync();
  }

  /// The running task's minutes at [now], its earlier sessions and this one,
  /// against its estimate; null while no timer runs.
  ({int spent, int estimate})? estimateAt(DateTime now) {
    final timer = data.timer;
    if (timer == null) return null;
    final task = data.tasks.where((t) => t.id == timer.taskId).firstOrNull;
    if (task == null) return null;
    final run = now.difference(timer.start).inMinutes;
    return (
      spent: (data.tracked[task.id] ?? 0) + (run < 0 ? 0 : run),
      estimate: task.estimate,
    );
  }

  List<Task> get laterThisWeek {
    final tomorrow = addDays(studyToday, 1),
        nextMonday = addDays(mondayOf(studyToday), 7);
    return openTasks
        .where((t) => !t.due.isBefore(tomorrow) && t.due.isBefore(nextMonday))
        .toList();
  }

  List<TimeEntry> get todayBlocks =>
      entriesFor(mondayOf(studyToday))
          .where((entry) => entry.date == studyToday)
          .toList();

  Task? currentTask(String person) {
    final id = person == 'maya'
        ? data.timer?.taskId
        : teammateTimers[person]?.$1;
    return data.tasks.where((t) => t.id == id && !t.done).firstOrNull;
  }

  void track(String taskId) {
    repository.track(taskId);
    _sync();
  }

  void stopTimer() {
    repository.stopTimer();
    _sync();
  }

  /// The step of the guided tour on show, or null while it is off.
  int? tourStep;

  /// Shows Today, which the tour walks over, from its first step.
  void startTour() {
    navigate(Place.today);
    showTourStep(0);
  }

  /// Moves the tour to [step]; null ends it.
  void showTourStep(int? step) {
    tourStep = step;
    notifyListeners();
  }

  /// A task's comments in the order they were written.
  List<ThreadComment> thread(String taskId) {
    final comments = data.comments.where((c) => c.task == taskId).toList();
    final positions = RawChatMessage.runPositionsOf(
      comments,
      senderOf: (c) => c.person,
      timeOf: (c) => c.at,
    );
    return [
      for (final (i, comment) in comments.indexed)
        (
          comment: comment,
          position: positions[i],
          opensDay:
              i == 0 ||
              calendarDay(comment.at) != calendarDay(comments[i - 1].at),
        ),
    ];
  }

  /// Posts Maya's comment on a task; a blank one is not posted.
  Future<void> comment(String taskId, String text) async {
    if (text.trim().isEmpty) return;
    final sent = repository.comment(taskId, text.trim());
    _sync();
    await sent;
    if (!_disposed) _sync();
  }

  /// Takes back what Maya wrote last on a task.
  void takeBackComment(String taskId) {
    repository.takeBackComment(taskId);
    _sync();
  }

  /// The teammates' comments on a task that Maya hasn't read: those written
  /// since she last opened its comments.
  int unread(String taskId) {
    final read = data.readAt[taskId];
    return data.comments
        .where(
          (c) =>
              c.task == taskId &&
              c.person != 'maya' &&
              (read == null || c.at.isAfter(read)),
        )
        .length;
  }

  /// The minutes tracked on a task by [now]: its sessions so far, and the
  /// one running on it.
  int trackedOn(String taskId, DateTime now) {
    final timer = data.timer;
    final run = timer?.taskId == taskId ? now.difference(timer!.start) : null;
    return (data.tracked[taskId] ?? 0) + max(0, run?.inMinutes ?? 0);
  }

  /// The files on a task, in the order they were added.
  List<Attachment> attachments(String taskId) =>
      data.attachments.where((a) => a.task == taskId).toList();

  /// Asks for files to attach: the device's chooser, or the repository's
  /// stand-in for it. A test hands its own.
  late FilePicking pickFiles = repository.chooseFiles ?? chooseFiles;

  /// Asks for files ([pickFiles]) and attaches them to the task [taskId].
  Future<void> addFiles(String taskId) async {
    final files = await pickFiles();
    if (!_disposed) attach(taskId, files);
  }

  final _uploads = <String, Timer>{};

  /// Attaches [files] to the task [taskId] as Maya's. Each shows at once and
  /// fills in as it uploads, at about half a megabyte a second, as from a
  /// phone in the field; a small one takes a second or so all the same, so
  /// that its progress shows.
  void attach(String taskId, List<PickedFile> files) {
    if (files.isEmpty) return;
    for (final file in files) {
      final bytes = file.data;
      final attachment = repository.attach(
        taskId,
        file,
        bytes != null && showsPicture(file.name) ? MemoryImage(bytes) : null,
      );
      final share = min(0.08, 51200 / max(file.size, 1));
      _uploads[attachment.id] = Timer.periodic(
        const Duration(milliseconds: 100),
        (timer) {
          if (!repository.send(attachment.id, share)) {
            timer.cancel();
            _uploads.remove(attachment.id);
          }
          _sync();
        },
      );
    }
    _sync();
  }

  /// Takes the attachment [id] off its task, stopping its upload if it is
  /// still on its way, and returns it for [restoreAttachment].
  Attachment? removeAttachment(String id) {
    _uploads.remove(id)?.cancel();
    final removed = repository.detach(id);
    _sync();
    return removed;
  }

  /// Puts back an attachment [removeAttachment] took off.
  void restoreAttachment(Attachment attachment) {
    repository.reattach(attachment);
    _sync();
  }

  /// Goes up from the open task to its [project], as a breadcrumb does:
  /// the project's page in Projects.
  void showProject(String project) {
    _setDraft(null);
    _selected.clear();
    selecting = false;
    place = Place.projects;
    projectView = ProjectView.projects;
    openedProject = project;
    notifyListeners();
  }

  /// Shows the open tasks of [project] in Tasks, as a project page's Show
  /// tasks does: Tasks, filtered to it alone.
  void showProjectTasks(String project) {
    filters
      ..status = TaskStatus.open
      ..projects = {project};
    navigate(Place.tasks);
  }

  /// Opens the project [id] in Projects; null closes the one open.
  void openProject(String? id) {
    openedProject = id;
    notifyListeners();
  }

  /// Opens the chat [id] in Chats; null closes the one open.
  void openChat(String? id) {
    openedChat = id;
    notifyListeners();
  }

  /// Adds a project with its plan, and its client if the studio has none of
  /// that ID yet.
  void addProject(Project project, ProjectPlan plan, {Client? client}) {
    repository.addProject(project, plan, client: client);
    _sync();
  }

  /// Takes a project added since the studio's own away again, with its tasks.
  void removeProject(String id) {
    if (openedProject == id) openedProject = null;
    repository
      ..remove([
        for (final task in data.tasks)
          if (task.project == id) task.id,
      ])
      ..removeProject(id);
    _sync();
  }

  /// Adds [tasks], numbered on from the last one, and returns their IDs.
  List<String> addTasks(Iterable<Task Function(String id)> tasks) {
    final ids = <String>[];
    for (final task in tasks) {
      final id = _nextId();
      repository.put(task(id));
      ids.add(id);
      data = repository.snapshot;
    }
    _sync();
    return ids;
  }

  /// Writes entries onto Maya's timesheet and returns their IDs.
  Set<String> enter(
    Iterable<
      ({DateTime date, int start, int end, String project, TeamText note})
    >
    entries,
  ) {
    final ids = repository.enter(entries);
    _sync();
    return ids;
  }

  /// Takes the entries [ids] off the timesheet again.
  void unlog(Set<String> ids) {
    repository.unlog(ids);
    _sync();
  }

  String _nextId() {
    final last = data.tasks
        .map((t) => int.tryParse(t.id.substring(3)) ?? 0)
        .fold(100, max);
    return 'ST-${last + 1}';
  }

  /// Shows Projects' [view].
  void showProjects(ProjectView view) {
    projectView = view;
    notifyListeners();
  }

  /// Sets the budget of [project] to [minutes].
  void setBudget(String project, int minutes) =>
      _replan(project, (plan) => plan.copyWith(budget: minutes));

  /// The budget a field's [input] asks for, in whole hours in any of the
  /// keyboards' digits, set on [project]; the error to show instead when it
  /// isn't a whole number of hours from 1 to 9999.
  String? budgetFrom(String project, String input) {
    final hours = words.parseMinutes(input.trim());
    if (hours == null || hours < 1 || hours > 9999) return words.budgetError;
    if (planOf(project).budget != hours * 60) setBudget(project, hours * 60);
    return null;
  }

  /// Sets the first and last days of [project].
  void setDates(String project, DateTime start, DateTime end) => _replan(
    project,
    (plan) => plan.copyWith(start: calendarDay(start), end: calendarDay(end)),
  );

  /// Gives [project] a new brief.
  void setBrief(String project, TeamText brief) =>
      _replan(project, (plan) => plan.copyWith(brief: brief));

  /// Saves [tasks] as they are given, as a plan for a day or its undoing
  /// does; one deleted meanwhile stays deleted.
  void saveTasks(Iterable<Task> tasks) {
    final known = {for (final task in data.tasks) task.id};
    for (final task in tasks.where((t) => known.contains(t.id))) {
      repository.put(task);
    }
    _sync();
  }

  /// The assistant's talk, made on first use and kept until the app closes.
  StintAssistant get assistant => _assistant ??= StintAssistant(this);
  StintAssistant? _assistant;

  /// The studio's crew, made on first use and kept until the app closes: its
  /// agents, what everyone talks about and what waits for an answer.
  StintCrew get crew => _crew ??= StintCrew(this);
  StintCrew? _crew;

  /// Moves [project] on to its next stage.
  void advanceStage(String project) => _replan(project, (plan) {
    final next = plan.stage.next;
    return next == null ? plan : plan.copyWith(stage: next);
  });

  /// Puts [plan] in the place of its project's own.
  void setPlan(ProjectPlan plan) => _replan(plan.project, (_) => plan);

  void _replan(String project, ProjectPlan Function(ProjectPlan) change) {
    repository.replan(change(planOf(project)));
    _sync();
  }

  /// Only the visible clock and relative dates subscribe, at their own cadence.
  /// One that is laid out another way as the window changes listens anew.
  Stream<DateTime> ticks(Duration interval) => Stream.multi((listener) {
    final timer = Timer.periodic(
      interval,
      (_) => listener.add(repository.now()),
    );
    listener.onCancel = timer.cancel;
  });

  int _dueOrder(Task a, Task b) {
    final order = a.due.compareTo(b.due);
    return order != 0 ? order : a.id.compareTo(b.id);
  }

  /// Whether the task list shows a row to open: the empty detail pane asks
  /// for a choice only then, not beside an empty, unmatched or failed list.
  bool get hasRowToOpen => state == DataState.ready && visible.isNotEmpty;

  List<Task> get visible {
    final f = filters, search = f.search.trim().toLowerCase();
    final tasks = data.tasks
        .where(
          (t) =>
              (f.status == TaskStatus.all ||
                  t.done == (f.status == TaskStatus.done)) &&
              (f.projects.isEmpty || f.projects.contains(t.project)) &&
              (f.assignees.isEmpty || f.assignees.contains(t.assignee)) &&
              (f.labels.isEmpty || t.labels.any(f.labels.contains)) &&
              (search.isEmpty ||
                  [
                    words.text(t.title),
                    t.id,
                    projectName(t.project),
                    personName(t.assignee),
                  ].any((text) => text.toLowerCase().contains(search))),
        )
        .toList();
    tasks.sort((a, b) {
      final order = switch (f.sort) {
        TaskSort.due => 0,
        TaskSort.priority => b.priority.index.compareTo(a.priority.index),
        TaskSort.title => words.text(a.title).compareTo(words.text(b.title)),
      };
      // Done work reads back from the latest.
      if (order != 0) return order;
      return f.status == TaskStatus.done ? _dueOrder(b, a) : _dueOrder(a, b);
    });
    return tasks;
  }

  void filter(void Function(TaskFilters) change) {
    change(filters);
    _unmark();
    notifyListeners();
  }

  void toggleSelection([String? id]) {
    if (id == null) {
      selecting = !selecting;
      _selected.clear();
    } else {
      selecting = true;
      if (!_selected.remove(id)) _selected.add(id);
    }
    notifyListeners();
  }

  void selectResults() {
    selecting = true;
    _selected.addAll(visible.map((t) => t.id));
    notifyListeners();
  }

  /// Picks the tasks [ids], or with [on] false drops them, as a table's box
  /// for its page or a Shift press across rows does.
  void pick(Iterable<String> ids, {bool on = true}) {
    selecting = true;
    on ? _selected.addAll(ids) : _selected.removeAll(ids);
    notifyListeners();
  }

  /// Picks just the tasks [ids], as a finger drawn over the rows of a list does.
  void pickOnly(Set<String> ids) {
    selecting = true;
    _selected
      ..clear()
      ..addAll(ids);
    notifyListeners();
  }

  /// Chooses [ids] without rows to pick from: the list only marks them, as a
  /// desktop's does by Shift and a click.
  void mark(Set<String> ids) {
    selecting = false;
    _selected
      ..clear()
      ..addAll(ids);
    notifyListeners();
  }

  // Tasks that are only marked would be so unseen once the list shows others.
  void _unmark() {
    if (!selecting) _selected.clear();
  }

  /// Shows Tasks as a board or a list.
  void arrange(Arrangement value) {
    arrangement = value;
    _unmark();
    notifyListeners();
  }

  /// The same for an edition with the earlier pages.
  void showLayout(TaskLayout layout) {
    taskLayout = layout;
    notifyListeners();
  }

  /// Opens the task form on a new task, empty but for what a planner would
  /// pick anyway: hers, due today, an hour, in the project she is filtering
  /// by. Save adds it; leaving it untouched drops it.
  void newTask({String? project}) {
    final only =
        project ??
        (filters.projects.length == 1 ? filters.projects.single : null);
    place = Place.tasks;
    taskView = TaskView.details;
    _setDraft(null);
    draft = TaskDraft(
      Task(
        id: _nextId(),
        title: TranslatedText.asEntered(''),
        notes: TranslatedText.asEntered(''),
        project: only ?? projects.first.id,
        assignee: 'maya',
        due: studyToday,
        estimate: 60,
        priority: Priority.normal,
        labels: const {},
        done: false,
        reminder: false,
        reminderMinute: 9 * 60 + 30,
        createdBy: 'maya',
        created: repository.now(),
        edited: repository.now(),
      ),
      isNew: true,
    );
    notifyListeners();
  }

  void navigate(Place value) {
    _setDraft(null);
    openedProject = null;
    openedChat = null;
    place = value;
    _selected.clear();
    selecting = false;
    notifyListeners();
  }

  void openTask(Task? task) {
    place = Place.tasks;
    taskView = TaskView.details;
    _setDraft(task);
    notifyListeners();
  }

  // The draft of the task closed last.
  TaskDraft? _closed;

  /// The draft the page of the task [id] shows: the open one, or the one just
  /// closed, while its page moves away.
  TaskDraft? draftOf(String id) {
    for (final shown in [draft, _closed]) {
      if (shown?.task.id == id) return shown;
    }
    return null;
  }

  // Saves what was changed on the open task, a moment after the last change.
  Timer? _saves;

  /// Keeps what was changed on the open task a moment after the last change, also
  /// when its page is laid out anew meanwhile.
  void keepSoon() {
    _saves?.cancel();
    _saves = Timer(const Duration(milliseconds: 600), keepNow);
  }

  /// Keeps what was changed on the open task at once. A new task waits for its
  /// button, and what can't be kept, an empty title, is left as it is.
  void keepNow() {
    _saves?.cancel();
    final d = draft;
    if (d != null && !d.isNew && d.dirty && d.errors(words).isEmpty) saveTask();
  }

  void _setDraft(Task? task) {
    _saves?.cancel();
    if (draft != null) {
      _closed?.dispose();
      _closed = draft;
    }
    draft = task == null ? null : TaskDraft(task);
  }

  bool saveTask() {
    final d = draft;
    if (d == null || !d.validate(words)) return false;
    _setDraft(repository.put(d.task));
    _sync();
    return true;
  }

  /// Saves the new task that is open. It stays the draft it was written in, so
  /// that its page goes as it is and doesn't turn into the task's on the way.
  bool createTask() {
    final d = draft;
    if (d == null || !d.validate(words)) return false;
    repository.put(d.task);
    _sync();
    return true;
  }

  void changeTasks(Iterable<String> ids, {bool? done, String? project}) {
    final changing = ids.toSet();
    if (changing.contains(draft?.task.id)) keepNow();
    for (final t in data.tasks.where((t) => changing.contains(t.id))) {
      final updated = repository.put(t.copyWith(done: done, project: project));
      if (t.id == draft?.task.id) _setDraft(updated);
    }
    _donePicking(changing);
    _sync();
  }

  // What was done to all that are picked ends the picking; what was done to
  // another one alone doesn't. One that is [gone] is no longer picked.
  void _donePicking(Set<String> ids, {bool gone = false}) {
    if (_selected.isEmpty) return;
    if (gone || ids.containsAll(_selected)) _selected.removeAll(ids);
    if (_selected.isEmpty) selecting = false;
  }

  List<Task> deleteTasks(Iterable<String> ids) {
    final removed = repository.remove(ids.toList());
    if (removed.any((t) => t.id == draft?.task.id)) _setDraft(null);
    _donePicking(ids.toSet(), gone: true);
    _sync();
    return removed;
  }

  void undoDelete(List<Task> tasks) {
    repository.restore(tasks);
    _sync();
  }

  void _sync() {
    data = repository.snapshot;
    notifyListeners();
  }

  List<TimeEntry> entriesFor(DateTime first) =>
      data.entries
          .where(
            (e) =>
                !e.date.isBefore(first) && e.date.isBefore(addDays(first, 7)),
          )
          .toList()
        ..sort((a, b) {
          final day = b.date.compareTo(a.date);
          return day == 0 ? a.start.compareTo(b.start) : day;
        });
  List<int> dailyMinutes(DateTime first) {
    final daily = List.filled(7, 0);
    for (final e in entriesFor(first)) {
      daily[e.date.weekday - 1] += e.end - e.start;
    }
    return daily;
  }

  int totalMinutes(DateTime first) =>
      dailyMinutes(first).fold(0, (sum, day) => sum + day);

  /// The days of a week with entries, latest first, as [entriesFor] lists
  /// them.
  List<DateTime> daysWorked(DateTime first) =>
      {for (final e in entriesFor(first)) e.date}.toList();

  /// When in the day a week's work was done: at least 7:00 to 19:00, and as
  /// early and as late as its entries go.
  WorkedHours workedHours(DateTime first) {
    final entries = entriesFor(first);
    var from = 7, to = 19;
    for (final e in entries) {
      from = min(from, e.start ~/ 60);
      to = max(to, (e.end / 60).ceil());
    }
    final minutes = [
      for (var day = 0; day < 7; day++) List.filled(to - from, 0),
    ];
    for (final e in entries) {
      for (var hour = e.start ~/ 60; hour * 60 < e.end; hour++) {
        minutes[e.date.weekday - 1][hour - from] +=
            min(e.end, (hour + 1) * 60) - max(e.start, hour * 60);
      }
    }
    return (firstHour: from, minutes: minutes);
  }

  /// The finished tasks with time tracked on them: their estimates can be
  /// held against what they took.
  List<Task> get measuredTasks => data.tasks
      .where((t) => t.done && data.tracked.containsKey(t.id))
      .toList();

  /// How many of [measuredTasks] took no longer than their estimate.
  int get withinEstimate =>
      measuredTasks.where((t) => data.tracked[t.id]! <= t.estimate).length;

  void showTime(TimeView view) {
    timeView = view;
    notifyListeners();
  }

  /// Shows the open task's [view]; its comments are read as they show.
  void showTask(TaskView view) {
    taskView = view;
    final open = draft;
    if (view == TaskView.comments && open != null && !open.isNew) {
      repository.markRead(open.task.id);
      data = repository.snapshot;
    }
    notifyListeners();
  }

  final _openDays = <DateTime, Set<DateTime>>{};
  DateTime? _addedDay;

  /// The days of a week whose entries are unfolded: at first every day where
  /// there is room for them ([all]), else the latest and the day of the entry
  /// added last.
  Set<DateTime> openDays(DateTime first, {required bool all}) =>
      _openDays[first] ??
      {
        ...daysWorked(first).take(all ? 7 : 1),
        if (_addedDay case final day? when mondayOf(day) == first) day,
      };

  void unfoldDays(DateTime first, Set<DateTime> days) {
    _openDays[first] = days;
    notifyListeners();
  }

  void shiftWeek(int weeks) {
    week = addDays(week, weeks * 7);
    notifyListeners();
  }

  /// Shows the hours of the week that [day] is in.
  void showWeek(DateTime day) {
    week = mondayOf(day);
    timeView = TimeView.timesheet;
    notifyListeners();
  }

  bool addEntry(EntryDraft d) {
    if (!d.validate(words)) return false;
    final note = d.note.trim();
    repository.log(
      date: d.date,
      start: d.start,
      end: d.end,
      project: d.project,
      note: TranslatedText.asEntered(note),
    );
    week = mondayOf(d.date);
    _addedDay = calendarDay(d.date);
    if (_openDays[week] case final days?) {
      _openDays[week] = {...days, _addedDay!};
    }
    _sync();
    return true;
  }

  void signIn(bool value) {
    signedIn = value;
    navigate(Place.today);
  }

  @override
  void dispose() {
    _disposed = true;
    for (final upload in _uploads.values) {
      upload.cancel();
    }
    _setDraft(null);
    _closed?.dispose();
    _table?.dispose();
    _assistant?.dispose();
    _crew?.dispose();
    if (_ownsSettings) settings.dispose();
    super.dispose();
  }
}

/// A filter that is on, as a chip under the Filters key shows it: its
/// [label] and how to turn it off.
typedef StintActiveFilter = ({String label, VoidCallback clear});

/// The filters that are on, for the chips under the Filters key.
extension StintActiveFilters on StintController {
  /// Each filter somebody chose, in the order the Filters sheet lists them,
  /// with how to turn it off; as many as the key's count says.
  List<StintActiveFilter> get chosenFilters {
    final f = filters;
    return [
      if (f.status != TaskStatus.open)
        (
          label: words.statusName(f.status),
          clear: () => filter((f) => f.status = TaskStatus.open),
        ),
      for (final id in f.projects)
        (
          label: projectName(id),
          clear: () => filter((f) => f.projects = f.projects.difference({id})),
        ),
      for (final id in f.assignees)
        (
          label: personName(id),
          clear: () =>
              filter((f) => f.assignees = f.assignees.difference({id})),
        ),
      for (final label in f.labels)
        (
          label: words.labelName(label),
          clear: () => filter((f) => f.labels = f.labels.difference({label})),
        ),
    ];
  }
}
