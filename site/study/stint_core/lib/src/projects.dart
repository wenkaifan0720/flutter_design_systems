import 'dart:math' show max;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show TextEditingController;
import 'package:ui_core/ui_core.dart' show RawTreeController;

import 'controller.dart';
import 'fixtures.dart';
import 'models.dart';

/// Whom the studio does its work for; the studio's own work is under its
/// own name.
typedef Client = ({String id, TeamText name});

/// The stages a project moves through. The first three are the words of
/// Stint's labels: a project is planned, worked in the field and reviewed
/// before it is delivered.
enum ProjectStage {
  planning,
  fieldwork,
  review,
  delivered;

  /// The stage after this one; null once delivered.
  ProjectStage? get next => this == delivered ? null : values[index + 1];
}

/// What a project page shows and changes: its client and stage, its dates,
/// its budget, the people on it and the team's hours on it so far.
@immutable
class ProjectPlan {
  const ProjectPlan({
    required this.project,
    required this.client,
    required this.stage,
    required this.start,
    required this.end,
    required this.budget,
    required this.members,
    required this.logged,
  });

  /// The project, by ID.
  final String project;

  /// Whom it is for, by ID.
  final String client;
  final ProjectStage stage;

  /// Its first and last days.
  final DateTime start, end;

  /// The hours budgeted for it, in minutes.
  final int budget;

  /// The people on it by ID, its lead first.
  final List<String> members;

  /// The minutes the rest of the team logged on it each week, from the
  /// Monday of [start]: Maya's own entries come from her timesheet
  /// ([StintProjectFacts.weeksOf] adds them).
  final List<int> logged;

  /// Whether it is over: delivered.
  bool get delivered => stage == ProjectStage.delivered;

  ProjectPlan copyWith({
    ProjectStage? stage,
    DateTime? start,
    DateTime? end,
    int? budget,
  }) => ProjectPlan(
    project: project,
    client: client,
    stage: stage ?? this.stage,
    start: start ?? this.start,
    end: end ?? this.end,
    budget: budget ?? this.budget,
    members: members,
    logged: logged,
  );
}

/// One week of a project: its Monday, the minutes worked on it that week,
/// and the minutes to date by the week's end.
typedef ProjectWeek = ({DateTime monday, int minutes, int toDate});

/// What Projects reads off the workspace: the clients and their projects,
/// each project's hours week by week, and what each teammate is doing.
extension StintProjectFacts on StintController {
  /// The plan of [project].
  ProjectPlan planOf(String project) => data.plans[project]!;

  String clientName(String id) =>
      words.text(clients.firstWhere((c) => c.id == id).name);

  /// The clients with projects, in the studio's order.
  List<Client> get clientsWithWork => [
    for (final client in clients)
      if (projectsFor(client.id).isNotEmpty) client,
  ];

  /// The projects for [client], those under way first.
  List<ProjectPlan> projectsFor(String client) => [
    for (final project in everyProject)
      if (data.plans[project.id] case final plan? when plan.client == client)
        plan,
  ];

  /// The weeks of [project], from the Monday of its start to the last week
  /// with time on it: the team's minutes and Maya's own entries.
  List<ProjectWeek> weeksOf(String project) {
    final plan = planOf(project);
    final first = mondayOf(plan.start);
    final mine = <DateTime, int>{};
    for (final entry in data.entries) {
      if (entry.project != project || entry.date.isBefore(first)) continue;
      final monday = mondayOf(entry.date);
      mine[monday] = (mine[monday] ?? 0) + entry.end - entry.start;
    }
    var count = plan.logged.length;
    for (final monday in mine.keys) {
      count = max(count, monday.difference(first).inDays ~/ 7 + 1);
    }
    var toDate = 0;
    return [
      for (var i = 0; i < count; i++)
        () {
          final monday = addDays(first, 7 * i);
          final minutes =
              (i < plan.logged.length ? plan.logged[i] : 0) +
              (mine[monday] ?? 0);
          toDate += minutes;
          return (monday: monday, minutes: minutes, toDate: toDate);
        }(),
    ];
  }

  /// The minutes worked on [project] so far.
  int minutesOn(String project) => weeksOf(project).lastOrNull?.toDate ?? 0;

  /// Whether [project] has run past its budget.
  bool overBudget(String project) =>
      minutesOn(project) > planOf(project).budget;

  /// The open tasks of [project].
  int openTasksIn(String project) =>
      data.tasks.where((t) => t.project == project && !t.done).length;

  /// The people on [project], by name, its lead first.
  List<String> peopleOn(String project) => [
    for (final person in planOf(project).members) personName(person),
  ];

  /// What [person] does in the studio.
  String roleOf(String person) => words.text(teamRoles[person]!);

  /// The minutes [person] has logged this week: Maya's from her timesheet.
  int weekMinutesOf(String person) => person == 'maya'
      ? totalMinutes(mondayOf(studyToday))
      : teammateWeek[person] ?? 0;

  /// [project]'s chart: a label for each week, the hours to date by its end,
  /// and the budget across them.
  ({List<String> labels, List<double> hours, List<double> budget}) chartOf(
    String project,
  ) {
    final weeks = weeksOf(project), budget = planOf(project).budget / 60;
    return (
      labels: [for (final week in weeks) words.weekOf(week.monday)],
      hours: [for (final week in weeks) week.toDate / 60],
      budget: [for (final _ in weeks) budget],
    );
  }

  /// What a tree's row and a screen reader call [node]: a client's name or
  /// a project's.
  String nodeName(String node) =>
      clients.any((c) => c.id == node) ? clientName(node) : projectName(node);

  /// The projects under way that [person] is on.
  List<String> projectsWith(String person) => [
    for (final project in projects)
      if (data.plans[project.id]?.members.contains(person) ?? false) project.id,
  ];
}

/// A budget field's text: the open project's budget in whole hours, in the
/// language's digits. It takes the budget again as the field shows another
/// project, and keeps what is typed while the same one stays open.
class BudgetText extends TextEditingController {
  BudgetText(this.model);

  /// The workspace whose budgets it edits.
  final StintController model;
  String? _project;

  /// The last error typed, null while the field holds a budget.
  String? error;

  /// The field for [project]: its budget, unless it already shows it.
  BudgetText showing(String project) {
    if (_project != project) {
      _project = project;
      error = null;
      text = model.words.number(model.planOf(project).budget ~/ 60);
    }
    return this;
  }

  /// Sets the budget the field's [input] asks for; [error] says when it
  /// can't.
  void changed(String input) {
    final project = _project;
    if (project != null) error = model.budgetFrom(project, input);
  }
}

/// The projects under their clients, as the nodes of a look's tree by ID:
/// each client a branch, open at first, each project a leaf. It keeps the
/// look's [controller] in step with the workspace: its clients and projects
/// as they load, and the open project chosen.
class ProjectTree<T extends RawTreeController<String>> {
  /// A tree [make] builds: the look's own tree controller's constructor.
  ProjectTree(
    this.model,
    T Function({
      required List<String> roots,
      required List<String> Function(String node) childrenOf,
      Iterable<String> expanded,
    })
    make,
  ) : controller = make(
        roots: _roots(model),
        childrenOf: (node) => _children(model, node),
        expanded: [for (final client in clients) client.id],
      ) {
    _shape = _shapeOf(model);
    model.addListener(_follow);
    _follow();
  }

  /// The workspace it follows.
  final StintController model;

  /// The look's tree controller.
  final T controller;
  late String _shape;

  static List<String> _roots(StintController model) => [
    for (final client in model.clientsWithWork) client.id,
  ];

  static List<String> _children(StintController model, String node) => [
    for (final plan in model.projectsFor(node)) plan.project,
  ];

  static String _shapeOf(StintController model) => [
    for (final client in _roots(model))
      '$client:${_children(model, client).join(',')}',
  ].join(';');

  void _follow() {
    final shape = _shapeOf(model);
    if (shape != _shape) {
      _shape = shape;
      controller.roots = _roots(model);
    }
    final open = model.openedProject;
    if (open != null && !controller.isSelected(open)) controller.select(open);
  }

  /// What a row and a screen reader call [node].
  String labelOf(String node) => model.nodeName(node);

  /// Opens the project [node]; a client's row opens and closes itself.
  void activate(String node) {
    if (!controller.hasChildren(node)) model.openProject(node);
  }

  void dispose() {
    model.removeListener(_follow);
    controller.dispose();
  }
}
