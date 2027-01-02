/// The studio's crew: its people and its agents, what they talk about, and
/// what waits for an answer. Every agent here is scripted: no network and no
/// model, but what it does in the workspace really happens there.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart' show RawWorkState;

import 'assistant_words.dart';
import 'controller.dart';
import 'crew_words.dart';
import 'fixtures.dart';
import 'models.dart';
import 'projects.dart';
import 'words.dart';

part 'crew_seeds.dart';
part 'crew_script.dart';

/// What an agent can be asked for.
enum Wish {
  /// Quill's.
  brief,
  intro,
  shorten,
  check,
  translate,

  /// Tally's.
  week,
  missing,
  hours,

  /// Pin's.
  draft,
  plan,
  remind,
}

/// A teammate that isn't a person: it has one job, rules for what it may do
/// by itself, and routines.
@immutable
class Agent {
  const Agent({
    required this.id,
    required this.name,
    required this.job,
    required this.about,
    required this.good,
  });

  /// Its name is the same in every language.
  final String id, name;
  final TeamText job;

  /// What it does, in a sentence.
  final TeamText about;

  /// What to ask it for, a few words each: New chat shows them.
  final List<(Wish, TeamText)> good;
}

/// The agent [id]; null for a person.
Agent? agentOf(String id) {
  for (final agent in agents) {
    if (agent.id == id) return agent;
  }
  return null;
}

/// What an agent did for one message, step by step.
class AgentWork {
  AgentWork(
    this.steps, {
    this.done = 0,
    this.finished = false,
    this.seconds = 0,
  });

  /// Work that is over: every step done.
  AgentWork.over(List<TeamText> steps, {required int seconds})
    : this(steps, done: steps.length, finished: true, seconds: seconds);

  final List<TeamText> steps;
  int done, seconds;
  bool finished, stopped = false;

  /// Counts the starts, so that a stopped run never finishes a later one.
  int _run = 0;
}

/// What a message shows under its words.
enum CardKind {
  /// Three plant names an agent changed: the old and the new ones.
  names,

  /// Three pictures, to choose one from.
  plates,

  /// The files for the printer: send them, or ask the client first.
  print,

  /// A text before and after, word by word.
  intro,

  /// A project's brief before and after, line by line.
  brief,

  /// A project's hours by person, against its budget.
  hours,

  /// Maya's week, day by day.
  week,

  /// Tasks an agent suggests, with who does them and when.
  plan,

  /// Two entries that belong to no project yet.
  entries,

  /// A reminder to a teammate, to read before it is sent.
  reminder;

  /// Whether it is a question: it waits for an answer.
  bool get asks => switch (this) {
    plates || hours || week => false,
    _ => true,
  };
}

/// What became of a card's question; none while nobody has answered.
enum Answer { kept, undone, sent, waiting, approved }

/// A task an agent suggests: what, for whom and when.
typedef PlannedTask = ({TeamText title, String who, DateTime due});

/// One message of a talk.
class Message {
  Message(
    this.who,
    this.at,
    this.text, {
    this.work,
    this.card,
    this.plan = const [],
    this.isNew = false,
    this.answer,
    this.voice,
  });

  /// Its author, by ID.
  final String who;
  final DateTime at;

  /// The words; a teammate's name after an @ is a mention.
  final TeamText text;
  final AgentWork? work;
  final CardKind? card;

  /// The tasks of a [CardKind.plan].
  final List<PlannedTask> plan;

  /// Whether it came while the app was open: it moves in.
  final bool isNew;

  /// How long it is when it was spoken; its words are what was heard.
  final Duration? voice;
  Answer? answer;

  // What a kept card added to the workspace, to take it back.
  final Set<String> _added = {};
  TeamText? _before;

  /// The brief a kept card replaced.
  TeamText? get before => _before;

  /// Whether the words stand whole: they arrive once an agent has finished.
  bool get arrived => work?.finished ?? true;

  bool get stopped => work?.stopped ?? false;

  /// Whether its card is a question that waits for an answer.
  bool get asks =>
      arrived &&
      (card?.asks ?? false) &&
      (answer == null || answer == Answer.approved);
}

/// A talk: a project's room, or a chat with one or several of the crew.
class Talk {
  Talk(
    this.id, {
    required this.members,
    this.project,
    this.title,
    List<Message>? messages,
    this.unread = 0,
  }) : messages = messages ?? [];

  final String id;

  /// Who is in it beside Maya, by ID.
  List<String> members;

  /// The project whose room it is; null for a chat.
  final String? project;

  /// What a chat of several is called; null: by its members' names.
  final String? title;
  final List<Message> messages;

  /// The messages Maya hasn't read.
  int unread;

  bool get isRoom => project != null;

  /// The one teammate it is with; null in a room and among several.
  String? get only => !isRoom && members.length == 1 ? members.single : null;

  Message? get last => messages.lastOrNull;

  /// Whether an agent is at work on an answer in it.
  bool get working => messages.any((m) => !m.arrived && !m.stopped);
}

/// Something an agent can't settle by itself. The same question stands on
/// Today and where it was asked, and an answer in one place answers both.
sealed class Need {
  const Need();

  /// The agent that asks, by ID.
  String get agent;
  DateTime get at;
  String get id;
}

/// A question on a card in a talk.
class CardNeed extends Need {
  const CardNeed(this.talk, this.message);
  final Talk talk;
  final Message message;
  @override
  String get agent => message.who;
  @override
  DateTime get at => message.at;
  @override
  String get id => '${talk.id}-${message.card!.name}-${message.at.minute}';
}

/// A task an agent came back with.
class TaskNeed extends Need {
  const TaskNeed(this.task, this.at);
  final Task task;
  @override
  final DateTime at;
  @override
  String get agent => task.assignee;
  @override
  String get id => 'task-${task.id}';
}

/// Where a task stands on the board.
enum Stage { todo, working, needsYou, done }

/// What an agent comes back with: the question on the board, the words on
/// Today, the button and what it says once pressed.
typedef Outcome = ({
  TeamText ask,
  TeamText words,
  TeamText button,
  TeamText done,
});

/// Somebody at work right now: a person with a timer on, or an agent.
class AtWork {
  AtWork(this.who, this.task, this.since, {this.done, this.of});
  final String who;

  /// The task, by ID.
  final String task;
  final DateTime since;

  /// How far an agent is, of how many.
  int? done;
  final int? of;
}

/// How far an agent may go by itself.
enum Rule { always, ask, never }

/// Something an agent did: what, for which project, when, and its steps.
typedef PastWork = ({
  TeamText title,
  String? project,
  TeamText when,
  List<TeamText> steps,
});

/// Something an agent does by itself, and whether it is on.
typedef Routine = ({TeamText name, TeamText when, bool on});

/// A file of a project: the folder it is in, who put it there and when.
typedef ProjectFile = ({
  TeamText folder,
  TeamText name,
  FileKind kind,
  String who,
  DateTime at,
});

/// What a project's file holds. A plate is one of the guide's three pictures.
enum FileKind { text, map, plate, sheet }

class StintCrew extends ChangeNotifier {
  StintCrew(this.c) {
    for (final talk in _seedRooms()) {
      rooms[talk.project!] = talk;
    }
    chats.addAll(_seedChats());
    _runs.addAll(_seedRuns());
    _seedStages();
    c.addListener(_follow);
    // Its words change with the reader's language.
    c.settings.addListener(_follow);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => _second());
  }

  final StintController c;
  late final Timer _clock;
  bool _gone = false;

  /// The seconds since the app opened, for what shows a running clock: it
  /// alone changes each second.
  final seconds = ValueNotifier<int>(0);

  /// The pictures described since the app opened: what says how far an agent is
  /// ([SaysHowFar]) hears of the next one, and no page is built again for it.
  final pictures = ValueNotifier<int>(0);

  DateTime get now => c.repository.now();

  void _changed() {
    if (!_gone) notifyListeners();
  }

  // The workspace's own changes are the crew's too: a task done, a project
  // added.
  void _follow() => _changed();

  @override
  void dispose() {
    _gone = true;
    _clock.cancel();
    c.removeListener(_follow);
    c.settings.removeListener(_follow);
    seconds.dispose();
    pictures.dispose();
    super.dispose();
  }

  // Talks.

  /// Each project's room, by the project's ID.
  final Map<String, Talk> rooms = {};

  /// The chats, the latest first.
  final List<Talk> chats = [];

  Talk roomOf(String project) => rooms.putIfAbsent(
    project,
    () => Talk(
      project,
      project: project,
      members: [
        for (final id in c.planOf(project).members)
          if (id != 'maya') id,
        if (!c.planOf(project).delivered) ...['tally', 'pin'],
      ],
    ),
  );

  Talk? chatOf(String id) => chats.where((t) => t.id == id).firstOrNull;

  /// What a talk is called: the project, the one it is with, or the first
  /// names of several.
  String titleOf(Talk talk) => switch (talk) {
    Talk(:final project?) => c.projectName(project),
    Talk(:final title?) => title,
    Talk(:final only?) => c.personName(only),
    _ => talk.members.map(shortName).join(c.words.listSeparator),
  };

  /// A teammate's first name, as a talk uses it.
  String shortName(String id) => c.words.firstName(c.personName(id));

  /// Maya has seen the talk.
  void read(Talk talk) {
    if (talk.unread == 0) return;
    talk.unread = 0;
    _changed();
  }

  /// The questions nobody has answered, the newest first.
  List<Need> get needs => [
    for (final task in c.data.tasks)
      if (!task.done &&
          stageOf(task) == Stage.needsYou &&
          !_cards.containsKey(task.id) &&
          agentOf(task.assignee) != null)
        TaskNeed(task, _backAt[task.id] ?? studyMorning),
    for (final talk in [...rooms.values, ...chats])
      for (final message in talk.messages)
        if (message.asks) CardNeed(talk, message),
  ]..sort((a, b) => b.at.compareTo(a.at));

  int needsOf(String agent) => needs.where((n) => n.agent == agent).length;

  /// How many of them are about [project].
  int needsIn(String project) => needs
      .where(
        (need) => switch (need) {
          CardNeed(:final talk) => talk.project == project,
          TaskNeed(:final task) => task.project == project,
        },
      )
      .length;

  /// What an agent is at: working, waiting for Maya, paused or free.
  RawWorkState stateOf(String agent) {
    if (_busy.contains(agent) || _runs.any((r) => r.who == agent)) {
      return RawWorkState.working;
    }
    if (_paused.contains(agent)) return RawWorkState.paused;
    if (needsOf(agent) > 0) return RawWorkState.needsYou;
    return RawWorkState.waiting;
  }

  final _busy = <String>{}, _paused = <String>{};
  bool isPaused(String agent) => _paused.contains(agent);

  /// Pauses [agent], or lets it go on.
  void pause(String agent) {
    if (!_paused.remove(agent)) {
      _paused.add(agent);
      _runs.removeWhere((run) => run.who == agent);
    }
    _changed();
  }

  // Who is at work.

  final List<AtWork> _runs = [];

  /// Everybody at work now: Maya and the others with a timer on, then the
  /// agents.
  List<AtWork> get atWork {
    final there = {for (final task in c.data.tasks) task.id};
    return [
      if (c.data.timer case final timer?)
        AtWork('maya', timer.taskId, timer.start),
      for (final MapEntry(:key, value: (task, since)) in teammateTimers.entries)
        if (c.currentTask(key) != null)
          AtWork(key, task, atMinute(studyToday, since)),
      ..._runs,
    ].where((at) => there.contains(at.task)).toList();
  }

  void _second() {
    if (_gone) return;
    seconds.value++;
    var isDone = false;
    for (final run in [..._runs]) {
      final of = run.of;
      if (of == null || seconds.value.isOdd) continue;
      final done = run.done = run.done! + 1;
      _doing[run.task] = inEveryLanguage((w) => w.pictureOf(done, of));
      pictures.value++;
      if (done == of) {
        isDone = true;
        _runs.remove(run);
        _finish(run.task);
      }
    }
    if (seconds.value == 24) _novemberIsIn();
    if (isDone) _changed();
  }

  /// Whether an agent at work on [task] counts what it has done.
  bool counts(String task) =>
      _runs.any((run) => run.task == task && run.of != null);

  // Tally finishes its sum and says so in the guide's room.
  void _novemberIsIn() {
    if (!_runs.any((run) => run.who == 'tally')) return;
    _runs.removeWhere((run) => run.who == 'tally');
    // A studio that starts empty has no guide.
    if (c.data.plans['guide'] == null) return;
    final used = c.minutesOn('guide'), plan = c.planOf('guide');
    _post(
      roomOf('guide'),
      Message(
        'tally',
        now,
        inEveryLanguage((w) => w.novemberIsIn(used, plan.budget, plan.end)),
        isNew: true,
      ),
    );
    _finish('ST-144');
  }

  void _finish(String task) {
    _doing.remove(task);
    _stages.remove(task);
    if (c.data.tasks.any((t) => t.id == task && !t.done)) {
      c.changeTasks([task], done: true);
    }
  }

  // [talk] with a new message: a chat comes to the top of its list.
  void _post(Talk talk, Message message) {
    talk.messages.add(message);
    if (!isOpen(talk) && message.who != 'maya') talk.unread++;
    if (!talk.isRoom && chats.remove(talk)) chats.insert(0, talk);
  }

  /// Whether Maya is looking at [talk].
  bool isOpen(Talk talk) => talk.isRoom
      ? c.place == Place.projects && c.openedProject == talk.project
      : c.place == Place.chats && c.openedChat == talk.id;

  /// Opens the chat with [members], or starts one: with a single teammate
  /// there is only one. [text], if there is any, is Maya's first message.
  Talk chatWith(List<String> members, {String text = '', String? title}) {
    final talk = _open(members, title: title);
    if (text.trim().isNotEmpty) unawaited(say(talk, text));
    c.openChat(talk.id);
    return talk;
  }

  /// Asks [agent] for one of the things it is good at, in its chat.
  Talk askFor(Agent agent, (Wish, TeamText) thing) {
    final talk = _open([agent.id]);
    unawaited(_tell(talk, thing.$2, agent: agent.id, wish: thing.$1));
    c.openChat(talk.id);
    return talk;
  }

  Talk _open(List<String> members, {String? title}) {
    var talk = members.length == 1 ? chatOf(members.single) : null;
    if (talk == null) {
      talk = Talk(
        members.length == 1 ? members.single : 'chat-${chats.length + 1}',
        members: members,
        title: title,
      );
      chats.insert(0, talk);
    }
    return talk;
  }

  /// Takes a chat out of the list; [put back][restoreChat] undoes it.
  int removeChat(Talk talk) {
    final at = chats.indexOf(talk);
    chats.remove(talk);
    if (c.openedChat == talk.id) c.openChat(null);
    _changed();
    return at;
  }

  void restoreChat(Talk talk, int at) {
    chats.insert(at.clamp(0, chats.length), talk);
    _changed();
  }

  // Tasks.

  final _stages = <String, Stage>{};
  final _doing = <String, TeamText>{};
  final _backAt = <String, DateTime>{};

  // The question in a talk a task waits for.
  final _cards = <String, CardKind>{};

  // The tasks of a column in the order Maya gave them.
  final _order = <Stage, List<String>>{};

  /// Where [task] stands on the board: done, waiting for Maya, in work
  /// (somebody's timer is on it), or to do.
  Stage stageOf(Task task) {
    if (task.done) return Stage.done;
    if (_stages[task.id] case final stage?) return stage;
    final running =
        c.data.timer?.taskId == task.id ||
        teammateTimers.values.any((t) => t.$1 == task.id);
    return running ? Stage.working : Stage.todo;
  }

  /// What an agent is at with [task], or asks about it; null when there is
  /// nothing to say.
  String? doingOf(String task) => switch (_doing[task]) {
    final doing? => c.words.text(doing),
    null => null,
  };

  /// The question [task] waits for in a talk; null when there is none.
  CardNeed? questionOf(String task) {
    final card = _cards[task];
    if (card == null) return null;
    for (final need in needs) {
      if (need is CardNeed && need.message.card == card) return need;
    }
    return null;
  }

  /// The tasks in [stage] that pass Tasks' search and filters.
  List<Task> inStage(Stage stage) {
    final f = c.filters, words = c.words;
    final search = f.search.trim().toLowerCase();
    final order = _order[stage] ?? const [];
    int place(Task task) {
      final at = order.indexOf(task.id);
      return at < 0 ? order.length : at;
    }

    return [
      for (final task in c.data.tasks)
        if (stageOf(task) == stage &&
            (f.projects.isEmpty || f.projects.contains(task.project)) &&
            (f.assignees.isEmpty || f.assignees.contains(task.assignee)) &&
            (f.labels.isEmpty || task.labels.any(f.labels.contains)) &&
            (search.isEmpty ||
                [
                  words.text(task.title),
                  task.id,
                  c.projectName(task.project),
                  c.personName(task.assignee),
                ].any((text) => text.toLowerCase().contains(search))))
          task,
    ]..sort((a, b) {
      final placed = place(a).compareTo(place(b));
      if (placed != 0) return placed;
      final due = stage == Stage.done
          ? b.edited.compareTo(a.edited)
          : a.due.compareTo(b.due);
      return due != 0 ? due : a.id.compareTo(b.id);
    });
  }

  /// Whether [task] is due this week or late: the board shows it at once,
  /// the later ones on demand.
  bool isSoon(Task task) => task.due.isBefore(addDays(mondayOf(studyToday), 7));

  /// Moves [task] to [stage], to stand at [index] among [shown], the cards
  /// its column shows.
  void move(Task task, Stage stage, int index, {List<Task> shown = const []}) {
    final ids = [
      for (final other in shown)
        if (other.id != task.id) other.id,
    ];
    _order[stage] = ids..insert(index.clamp(0, ids.length), task.id);
    _doing.remove(task.id);
    if (stage == Stage.done) {
      _stages.remove(task.id);
      c.changeTasks([task.id], done: true);
    } else {
      _stages[task.id] = stage;
      if (task.done) {
        c.changeTasks([task.id], done: false);
      } else {
        _changed();
      }
    }
  }

  /// Gives [task] to [who]. An agent starts at once and comes back with it.
  Future<void> give(Task task, String who) async {
    c.saveTasks([task.copyWith(assignee: who)]);
    if (agentOf(who) == null || stageOf(task) != Stage.todo) return;
    bool mine() =>
        !_gone &&
        c.data.tasks.any(
          (t) => t.id == task.id && t.assignee == who && !t.done,
        );
    await _wait(600);
    if (!mine()) return;
    _stages[task.id] = Stage.working;
    _busy.add(who);
    for (final step in _taskSteps) {
      _doing[task.id] = step;
      _changed();
      await _wait(1900);
      if (!mine() || _stages[task.id] != Stage.working) {
        _busy.remove(who);
        if (!_gone) _changed();
        return;
      }
    }
    _busy.remove(who);
    _stages[task.id] = Stage.needsYou;
    _doing[task.id] = outcomeOf(task).ask;
    _backAt[task.id] = now;
    _changed();
  }

  /// What an agent comes back with for [task].
  Outcome outcomeOf(Task task) =>
      _outcomes[task.id] ??
      (
        ask: inEveryLanguage((w) => w.haveALook),
        words: const (
          'A first version is in the project’s files.',
          'النسخة الأولى في ملفات المشروع.',
          '初稿在项目的文件里。',
          'Hay una primera versión en los archivos del proyecto.',
        ),
        button: const ('Done', 'تم', '完成', 'Hecho'),
        done: task.title,
      );

  /// Maya agrees with what an agent came back with.
  void accept(Task task) {
    _doing.remove(task.id);
    _stages.remove(task.id);
    c.changeTasks([task.id], done: true);
  }

  /// And takes it back.
  void reopen(Task task) {
    _stages[task.id] = Stage.needsYou;
    _doing[task.id] = outcomeOf(task).ask;
    c.changeTasks([task.id], done: false);
  }

  // Agents.

  late final Map<String, List<(TeamText, Rule)>> rules = _seedRules();
  late final Map<String, List<Routine>> routines = _seedRoutines();

  void setRule(String agent, int i, Rule rule) {
    rules[agent]![i] = (rules[agent]![i].$1, rule);
    _changed();
  }

  void setRoutine(String agent, int i, {required bool on}) {
    final routine = routines[agent]![i];
    routines[agent]![i] = (name: routine.name, when: routine.when, on: on);
    _changed();
  }

  /// What [agent] did lately.
  List<PastWork> pastOf(String agent) => _past[agent]!;

  /// The agents on [project].
  List<String> agentsOn(String project) => [
    for (final id in roomOf(project).members)
      if (agentOf(id) != null) id,
  ];

  // Hours.

  // How the others' earlier weeks compare with this one: the study has their
  // entries for this week only.
  static const _earlier = [1.0, .94, 1.06, .89, 1.02];
  static double _share(DateTime week) {
    final back = mondayOf(studyToday).difference(week).inDays ~/ 7;
    return back < 0 ? 0 : _earlier[back % _earlier.length];
  }

  /// The minutes somebody worked each day of this week, Monday first.
  List<int> daysOf(String id) => id == 'maya'
      ? c.dailyMinutes(mondayOf(studyToday))
      : [...?teammateDays[id], 0, 0];

  int weekOf(String id) => daysOf(id).fold(0, (sum, day) => sum + day);

  /// What somebody worked on in the week of the Monday [week], this one by
  /// default: a project and its minutes, the largest first.
  List<(String, int)> byProject(String id, {DateTime? week}) {
    final monday = week ?? mondayOf(studyToday);
    if (id != 'maya') {
      final share = _share(monday);
      return [
        for (final (project, minutes)
            in teammateProjects[id] ?? const <(String, int)>[])
          if ((minutes * share).round() case final worked when worked > 0)
            (project, worked),
      ];
    }
    final minutes = <String, int>{};
    for (final e in c.entriesFor(monday)) {
      minutes[e.project] = (minutes[e.project] ?? 0) + e.end - e.start;
    }
    return [for (final e in minutes.entries) (e.key, e.value)]
      ..sort((a, b) => b.$2.compareTo(a.$2));
  }

  /// The minutes worked on [project] so far by person, the largest first.
  /// An agent's minutes count in no budget: [agentsHoursOn] has them.
  List<(String, int)> hoursBy(String project) {
    final plan = c.planOf(project);
    final team = plan.logged.fold(0, (sum, week) => sum + week);
    final maya = c.minutesOn(project) - team;
    final shares = _shares[project] ?? const {};
    var left = team;
    final hours = <(String, int)>[];
    for (final MapEntry(key: id, value: share) in shares.entries.skip(1)) {
      final minutes = (team * share).round();
      hours.add((id, minutes));
      left -= minutes;
    }
    if (shares.isNotEmpty) hours.add((shares.keys.first, left));
    if (maya > 0) hours.add(('maya', maya));
    return hours..sort((a, b) => b.$2.compareTo(a.$2));
  }

  /// The minutes the agents worked on [project] this week.
  List<(String, int)> agentsHoursOn(String project) => [
    for (final agent in agents)
      for (final (id, minutes) in byProject(agent.id))
        if (id == project) (agent.id, minutes),
  ];

  // Projects.

  final _signs = <String, ({int sign, int hue})>{};

  /// The sign and the hue of a project added since the studio's own, as
  /// numbers its look reads; null for the studio's own.
  ({int sign, int hue})? signOf(String project) => _signs[project];

  /// Puts [ids], people and agents, on [project] and in its room.
  void setMembers(String project, List<String> ids) {
    final people = [
      for (final id in ids)
        if (agentOf(id) == null) id,
    ];
    roomOf(project).members = [
      for (final id in ids)
        if (id != 'maya') id,
    ];
    c.setPlan(
      c
          .planOf(project)
          .copyWith(members: people.isEmpty ? const ['maya'] : people),
    );
  }

  /// The files of [project], by folder.
  List<ProjectFile> filesOf(String project) => _files[project] ?? const [];

  /// Adds a project and opens its room. With [plan], Pin drafts its first
  /// tasks there.
  String addProject({
    required String name,
    required String? client,
    required String newClient,
    required DateTime start,
    required DateTime end,
    required int budget,
    required List<String> members,
    required String brief,
    required int sign,
    required int hue,
    required bool plan,
  }) {
    final id = 'new-${rooms.length + 1}';
    final added = client == null
        ? (
            id: 'client-${c.clients.length + 1}',
            name: TranslatedText.asEntered(newClient.trim()),
          )
        : null;
    _signs[id] = (sign: sign, hue: hue);
    final people = [
      for (final m in members)
        if (agentOf(m) == null) m,
    ];
    rooms[id] = Talk(
      id,
      project: id,
      members: [
        for (final m in members)
          if (m != 'maya') m,
        if (plan && !members.contains('pin')) 'pin',
      ],
      messages: [
        Message(
          'maya',
          now,
          brief.trim().isEmpty
              ? inEveryLanguage((w) => w.roomFor(name.trim()))
              : TranslatedText.asEntered(brief.trim()),
        ),
      ],
    );
    c.addProject(
      (id: id, name: TranslatedText.asEntered(name.trim())),
      ProjectPlan(
        project: id,
        client: added?.id ?? client!,
        stage: ProjectStage.planning,
        start: start,
        end: end,
        budget: budget,
        members: people.isEmpty ? const ['maya'] : people,
        logged: const [],
        brief: TranslatedText.asEntered(brief.trim()),
      ),
      client: added,
    );
    c.showProject(id);
    if (plan) unawaited(_draft(id));
    return id;
  }

  static Future<void> _wait(int ms) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  /// When a message came, as a talk writes it.
  String stamp(DateTime at) => c.words.talkStamp(at, studyToday);

  /// The same in a list of chats; see [StintWords.talkDay].
  String dayOf(DateTime at) => c.words.talkDay(at, studyToday);

  final _asked = <String>{};
  final _entryProjects = ['guide', 'studio'];
  int? _cover;

  // The reminder to Sam, once Maya changed or sent it.
  String? _reminder;
}
