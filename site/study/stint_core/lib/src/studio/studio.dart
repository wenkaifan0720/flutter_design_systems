import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawMentionsController, RawToastController;

import '../../stint_core.dart';
import '../page_turn.dart' show PageTurn, PlaceOfPage;
import 'entry.dart';
import 'faces.dart';
import 'kit.dart';
import 'new_project.dart';
import 'rooms.dart';

/// The studio for everything under it. It stands above the app's navigator, so
/// a menu, a sheet and a dialog read it too.
class StudioScope extends InheritedNotifier<StintCrew> {
  const StudioScope({
    super.key,
    required StintCrew crew,
    required this.host,
    required super.child,
  }) : super(notifier: crew);

  /// The state of the look's workspace.
  final GlobalKey<StudioHost> host;
}

extension StudioContext on BuildContext {
  /// The crew: who reads it is built again when it changes.
  StintCrew get crew =>
      dependOnInheritedWidgetOfExactType<StudioScope>()!.notifier!;

  /// The app round the page, for what a press does.
  StudioHost get host =>
      getInheritedWidgetOfExactType<StudioScope>()!.host.currentState!;

  StintWords get words => crew.c.words;
  StudioKit get kit => host.kit;
  bool get isPhone => MediaQuery.sizeOf(this).width < 600;

  /// The place the page belongs to: what a page is drawn by that differs from
  /// place to place. On its way out it is still of its own, where
  /// [StintController.place] is the next one's.
  Place get place => PlaceOfPage.of(this) ?? crew.c.place;
}

/// What says how far the agent at a task is, such as a line with "27 of 36". It is
/// built again with each picture that is done, and nothing round it is.
class SaysHowFar extends StatelessWidget {
  /// [builder] says it of [task].
  const SaysHowFar(this.task, {super.key, required this.builder});

  /// The task, by ID.
  final String task;

  /// Builds what says it.
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew;
    return ListenableBuilder(
      listenable: crew.counts(task) ? crew.pictures : kAlwaysDismissedAnimation,
      builder: (context, _) => builder(context),
    );
  }
}

/// What the pages ask of the app round them: the ways from one to another, and
/// what several of them do. A look's workspace is one.
mixin StudioHost<T extends StatefulWidget> on State<T> {
  StintController get c;
  StudioKit get kit;
  StintWords get w => c.words;
  StintCrew get crew => c.crew;

  /// Whether the list of rooms and chats stands beside every page.
  bool get beside;

  /// Search, for a page that has none beside it.
  Widget? get searchAct;

  /// Adds an entry to the time sheet.
  Future<void> addTime() async {
    final saved = await kit.sheet<bool>(
      context,
      title: w.addEntry,
      builder: (_) => [EntryForm(c)],
    );
    if (mounted && saved == true) say(context, w.entrySaved);
  }

  // The notices on the screen with a way back, the newest last.
  final _waysBack = <(StudioNotice, VoidCallback)>[];

  /// Says what was done. [undo] takes it back, by the notice's button or, while the
  /// notice is there, by the key for it.
  void say(BuildContext context, String text, {VoidCallback? undo}) {
    StudioNotice? notice;
    void forget() => _waysBack.removeWhere((way) => way.$1 == notice);
    final shown = kit.notice(
      context,
      text,
      act: undo == null
          ? null
          : (
              w.undo,
              () {
                forget();
                undo();
              },
            ),
    );
    notice = switch (shown) {
      RawToastController(:final id, :final closed, :final dismiss) =>
        StudioNotice(closed, dismiss, id: id),
      StudioNotice() => shown,
      _ => null,
    };
    if (notice == null) return;
    if (notice.id case final id?) {
      _waysBack.removeWhere((way) => way.$1.id == id);
    }
    if (undo == null) return;
    _waysBack.add((notice, undo));
    notice.closed.whenComplete(forget);
  }

  // What Undo has just brought back, by ID.
  var _back = const <String>{};

  /// Says that [rows] are gone. [undo] brings them back, and the first of them that
  /// is on the page has the focus then.
  void sayGone(
    BuildContext context,
    String text, {
    required Iterable<String> rows,
    required VoidCallback undo,
  }) => say(
    context,
    text,
    undo: () {
      _back = rows.toSet();
      undo();
      WidgetsBinding.instance.addPostFrameCallback((_) => _back = const {});
    },
  );

  /// Whether [row] has just come back and takes the focus: one row does.
  bool takesFocus(String row) {
    if (!_back.contains(row)) return false;
    _back = const {};
    return true;
  }

  /// Does what the button on the newest notice with a way back does. Whether there
  /// was one.
  bool takeBack() {
    if (_waysBack.isEmpty) return false;
    final (notice, undo) = _waysBack.removeLast();
    notice.dismiss();
    undo();
    return true;
  }

  /// The look's own lines among those of Display in Settings.
  List<Widget> get ownDisplay => const [];

  /// Board and List are two pages with one control over them: under this key it
  /// goes from one to the other, so its mark moves rather than starts anew.
  final taskViews = GlobalKey();

  /// The words Tasks is searched for.
  final search = TextEditingController();

  final _begun = <String, RawMentionsController>{};

  /// What Maya writes in a chat or under a task, by its ID: words she hasn't sent
  /// are there again when she comes back.
  RawMentionsController wordsFor(String id) =>
      _begun[id] ??= RawMentionsController();

  /// The chat whose first line Maya has just written: its field takes the
  /// keyboard over from the one on the page for a new chat.
  String? writesOn;

  /// The stage Tasks shows on a phone, and whether it shows all that is done.
  Stage stage = Stage.todo;
  bool allDone = false;

  /// The questions Today shows; a look may let Maya put one off.
  List<Need> get needs => crew.needs;

  /// How much in [place] waits for Maya herself: the questions on Today, and
  /// what people wrote to her. An agent's news stands in its row.
  int waitingIn(Place place) => switch (place) {
    Place.today => needs.length,
    Place.chats => crew.chats.fold(
      0,
      (sum, talk) => switch (talk.last?.who) {
        final who? when agentOf(who) == null => sum + talk.unread,
        _ => sum,
      },
    ),
    _ => 0,
  };

  /// What waits in [place], in words.
  String waitingWords(Place place) => place == Place.today
      ? w.questionCount(waitingIn(place))
      : w.unreadCount(waitingIn(place));

  /// The task whose page is open, by its ID. A look that writes a new one
  /// elsewhere, on a sheet, opens no page for it.
  String? get openTask => c.draft?.task.id;

  /// Whether a page stands over its place's list.
  bool get opened => switch (c.place) {
    Place.tasks => openTask != null,
    Place.projects => c.openedProject != null,
    Place.chats => c.openedChat != null,
    Place.settings => true,
    _ => false,
  };

  /// The view each project's room was left in: a task opened from it leads back
  /// there.
  final roomViews = <String, RoomView>{};

  /// The agent whose page opens with what it may do, rather than the talk.
  String? about;

  /// What Settings tells Maya of, by its line.
  final told = {0, 1, 2};
  void tell(int notice, {required bool on}) =>
      setState(() => on ? told.add(notice) : told.remove(notice));

  /// The project whose room the task opened last was opened from: closed, it leads
  /// back there.
  String? cameFrom;

  /// Today, where the open talk was opened from there: closed, it leads back to it,
  /// and not to the talks or the projects.
  Place? talkFrom;

  void _opensTalk() => talkFrom = c.place == Place.today ? Place.today : null;

  /// Leaves the open talk for the page it was opened from.
  void leaveTalk() => switch (talkFrom) {
    final from? => c.navigate(from),
    null when c.place == Place.projects => c.openProject(null),
    null => c.openChat(null),
  };

  /// Whether a question of the app's own is open.
  bool asking = false;

  @override
  void dispose() {
    search.dispose();
    for (final words in _begun.values) {
      words.dispose();
    }
    super.dispose();
  }

  /// Whether the open task may be left. One that is there already keeps its
  /// changes by itself, and what can't be kept, an empty title, goes back to
  /// what it was; a new one asks.
  Future<bool> mayLeave() async {
    if (c.draft?.dirty != true) return true;
    if (!c.draft!.isNew) {
      c.keepNow();
      return true;
    }
    if (asking) return false;
    asking = true;
    try {
      final keep = await kit.ask<bool>(
        context,
        title: w.dirty,
        message: w.leaveMessage,
        answers: [
          (true, w.save, StudioAct.main),
          (false, w.discard, StudioAct.danger),
          (null, w.cancel, StudioAct.plain),
        ],
      );
      return mounted && keep != null && (!keep || c.createTask());
    } finally {
      asking = false;
    }
  }

  /// How far down each place's page was scrolled last.
  final leftAt = <Place, double>{};

  /// How often each place was begun anew: it doesn't stand where it was left then.
  final begun = <Place, int>{};

  /// Goes to [place], which stands where it was left, or [anew] at its top. Where
  /// one is there already, it goes to its top.
  Future<void> go(Place place, {bool anew = false}) async {
    if (place == c.place && (!opened || place == Place.settings)) {
      return PageTurn.toTop(context);
    }
    if (!await mayLeave() || !mounted) return;
    if (anew) {
      begun.update(place, (times) => times + 1, ifAbsent: () => 1);
      leftAt.remove(place);
    }
    talkFrom = null;
    c.navigate(place);
  }

  /// Leads to the timer that runs, which Today begins with.
  Future<void> showTimer() => go(Place.today, anew: true);

  /// Leads to this week's hours.
  Future<void> showThisWeek() async {
    await go(Place.time, anew: true);
    if (mounted && c.place == Place.time) c.showWeek(studyToday);
  }

  Future<void> open(Task task, {String? from}) async {
    if (c.draft?.task.id != task.id && await mayLeave() && mounted) {
      cameFrom = from;
      c.openTask(task);
    }
  }

  /// Leaves the open task for the page it was opened from. What was changed a
  /// moment ago is kept, however it is left.
  void leaveTask() {
    c.keepNow();
    final from = cameFrom;
    from == null ? c.openTask(null) : c.showProject(from);
  }

  /// Opens a new task, once the open one may be left.
  Future<void> create({String? project}) async {
    if (!await mayLeave() || !mounted) return;
    cameFrom = project;
    c.newTask(project: project);
  }

  /// Opens a project's room.
  Future<void> openRoom(String project) async {
    if (!await mayLeave() || !mounted) return;
    _opensTalk();
    c.showProject(project);
  }

  Future<void> openTalk(String id) async {
    if (!await mayLeave() || !mounted) return;
    _opensTalk();
    c.navigate(Place.chats);
    c.openChat(id);
  }

  /// Starts a chat: whom it is for comes first.
  Future<void> newChat() async {
    if (!await mayLeave() || !mounted) return;
    _opensTalk();
    c.navigate(Place.chats);
    c.openChat('new');
  }

  /// Opens the chat with [who], or a new one.
  Future<void> message(String who) async {
    if (!await mayLeave() || !mounted) return;
    _opensTalk();
    c.navigate(Place.chats);
    crew.chatWith([who]);
  }

  /// Opens the page about an agent: its rules, its routines and its week.
  Future<void> showAgent(String agent) async {
    if (!await mayLeave() || !mounted) return;
    about = agent;
    _opensTalk();
    c.navigate(Place.chats);
    crew.chatWith([agent]);
  }

  /// Takes a chat out of the list, with a notice that puts it back.
  void deleteChat(Talk talk) {
    final title = crew.titleOf(talk), at = crew.removeChat(talk);
    sayGone(
      context,
      w.chatDeleted(title),
      rows: [talk.id],
      undo: () => crew.restoreChat(talk, at),
    );
  }

  Future<void> newProject() async {
    final id = await kit.sheet<String>(
      context,
      title: w.newProject,
      builder: (_) => [ProjectForm(crew)],
    );
    if (mounted && id != null) {
      say(context, w.projectReady(c.projectName(id)));
    }
  }

  /// Changes a project's dates, budget, people and brief.
  Future<void> editProject(String project) async {
    final plan = c.planOf(project), members = crew.roomOf(project).members;
    final saved = await kit.sheet<String>(
      context,
      title: c.projectName(project),
      builder: (_) => [ProjectForm(crew, project: project)],
    );
    if (!mounted || saved == null) return;
    say(
      context,
      w.saved,
      undo: () {
        crew.roomOf(project).members = members;
        c.setPlan(plan);
      },
    );
  }

  /// What can be begun: a chat, a project, a task or an entry.
  List<
    ({StudioSign sign, String short, String name, Future<void> Function() act})
  >
  get beginnings => [
    (sign: StudioSign.chat, short: w.aChat, name: w.newChat, act: newChat),
    (
      sign: StudioSign.project,
      short: w.aProject,
      name: w.newProject,
      act: newProject,
    ),
    (sign: StudioSign.task, short: w.aTask, name: w.newTask, act: create),
    (sign: StudioSign.entry, short: w.anEntry, name: w.addEntry, act: addTime),
  ];

  /// Whether Search may open: not over a question, the tour or the way back in.
  bool get maySearch => c.signedIn && !asking && c.tourStep == null;

  /// All that Search finds: the agents' offers, then everything there is to open
  /// or to do.
  List<StudioCommand> get commands => [
    if (c.draft != null)
      StudioCommand(
        w.save,
        save,
        group: w.actions,
        leading: kit.sign(StudioSign.check),
      ),
    for (final agent in agents)
      for (final thing in agent.good)
        StudioCommand(
          w.text(thing.$2),
          () async {
            if (!await mayLeave() || !mounted) return;
            c.navigate(Place.chats);
            crew.askFor(agent, thing);
          },
          group: w.askAnAgent,
          keywords: [agent.name, w.text(agent.job)],
          leading: Builder(
            builder: (context) => kit.face(context, agent.id, size: 22),
          ),
        ),
    for (final (:sign, short: _, :name, :act) in beginnings)
      StudioCommand(name, act, group: w.startNew, leading: kit.sign(sign)),
    for (final place in [...Place.tabs, Place.settings])
      StudioCommand(
        w.nameOf(place),
        () => go(place),
        group: w.goTo,
        leading: kit.sign(signOfPlace(place)),
      ),
    for (final project in c.projects)
      StudioCommand(
        c.projectName(project.id),
        () => openRoom(project.id),
        group: w.projects,
        leading: Builder(
          builder: (context) =>
              kit.projectMark(context, project.id, small: true),
        ),
      ),
    for (final talk in crew.chats)
      StudioCommand(
        crew.titleOf(talk),
        () => openTalk(talk.id),
        group: w.nameOf(Place.chats),
        leading: TalkFace(talk, size: 22),
      ),
    for (final task in c.openTasks)
      StudioCommand(
        w.text(task.title),
        () => open(task),
        group: w.tasks,
        keywords: [task.id, c.projectName(task.project)],
        leading: kit.sign(StudioSign.open),
      ),
    for (final look in [Appearance.light, Appearance.dark])
      StudioCommand(
        w.appearanceName(look),
        () => c.settings.update(() => c.settings.appearance = look),
        group: w.appearance,
        leading: kit.sign(
          look == Appearance.dark ? StudioSign.dark : StudioSign.light,
        ),
      ),
    StudioCommand(
      w.takeTour,
      takeTour,
      group: w.about,
      leading: kit.sign(StudioSign.tour),
    ),
  ];

  /// The task Today's stopped timer would start, once Maya chooses one.
  String? queued;
  void queue(String task) => setState(() => queued = task);

  /// The task Maya's timer runs on, the ones it could run on instead, and the
  /// one a stopped timer would start: the chosen one, else the plan's first open
  /// one.
  ({Task? task, List<Task> choices, Task? next}) get timer {
    final running = c.data.timer?.taskId;
    final choices = [
      for (final task in c.openTasks)
        if (task.id != running) task,
    ];
    final byId = {for (final task in choices) task.id: task};
    return (
      task: running == null ? null : c.currentTask('maya'),
      choices: choices,
      next:
          byId[queued] ??
          c.todayTasks
              .where((t) => !t.done && byId.containsKey(t.id))
              .firstOrNull ??
          choices.firstOrNull,
    );
  }

  /// The way to begin one of them, from [anchor].
  Future<void> startNew(BuildContext anchor) async {
    final all = beginnings;
    final chosen = await kit.menu<int>(
      anchor,
      label: w.startNew,
      choices: [
        for (final (i, one) in all.indexed)
          StudioChoice(i, one.short, leading: kit.sign(one.sign)),
      ],
    );
    if (mounted && chosen != null) await all[chosen].act();
  }

  /// Moves [task] to [stage], with a notice that takes it back.
  void moveTo(Task task, Stage stage) {
    final was = crew.stageOf(task);
    if (was == stage) return;
    crew.move(task, stage, 0, shown: crew.inStage(stage));
    say(
      context,
      w.movedTo(w.text(task.title), stage),
      undo: () => crew.move(
        c.data.tasks.firstWhere((t) => t.id == task.id),
        was,
        0,
        shown: crew.inStage(was),
      ),
    );
  }

  void resetFilters() {
    search.clear();
    c.filter((f) => f.clear());
  }

  void save() {
    if (c.signedIn && c.draft?.dirty == true && c.saveTask()) {
      releaseSaveFocus();
      say(context, w.saved);
    }
  }

  Future<void> signOut() async {
    final sure = await kit.ask<bool>(
      context,
      title: w.signOutMessage,
      answers: [
        (true, w.signOut, StudioAct.danger),
        (null, w.cancel, StudioAct.plain),
      ],
    );
    if (!mounted || sure != true) return;
    for (final words in _begun.values) {
      words.clear();
    }
    c.signIn(false);
  }

  Future<void> takeTour() async {
    // It begins with what stands at the top.
    await go(Place.today, anew: true);
    if (mounted && c.place == Place.today) c.startTour();
  }
}
