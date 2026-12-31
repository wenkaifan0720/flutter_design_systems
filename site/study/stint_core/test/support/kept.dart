import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'screen.dart';

/// The names of what can be pressed on the page now, whatever figures are in them.
///
/// What the studio's own tasks, projects, chats and people are called is left out: a
/// list builds only as many of its rows as it has room for. A list that goes sideways,
/// as a row of tabs in a narrow window, is pulled along to its end.
Future<Set<String>> pressable(WidgetTester tester) async {
  final lists = [
    for (final list in sidewaysLists(tester))
      if (list.position case final place
          when place is! PageMetrics && place.hasContentDimensions)
        (list, place, place.pixels),
  ];
  final names = _pressableNow(tester);
  // As one is pulled, the page may put another in its place.
  void leaveOutGone() => lists.removeWhere(
    (list) => !list.$1.mounted || list.$1.position != list.$2,
  );
  while (lists.any((list) => list.$2.pixels < list.$2.maxScrollExtent)) {
    for (final (_, place, _) in lists) {
      place.jumpTo(
        math.min(
          place.pixels + place.viewportDimension / 2,
          place.maxScrollExtent,
        ),
      );
    }
    await settle(tester, 100, 50);
    names.addAll(_pressableNow(tester));
    leaveOutGone();
  }
  for (final (_, place, was) in lists) {
    place.jumpTo(was);
  }
  return names;
}

// What stands between a control's name and what else it says.
final _afterName = RegExp(r'\n|[,،、，]');

Set<String> _pressableNow(WidgetTester tester) {
  final c = tester
      .widget<StudioScope>(find.byType(StudioScope).first)
      .host
      .currentState!
      .c;
  final own = [
    for (final task in c.data.tasks) c.words.text(task.title),
    for (final project in c.everyProject) c.projectName(project.id),
    for (final client in c.clients) c.clientName(client.id),
    for (final talk in c.crew.chats) c.crew.titleOf(talk),
    for (final person in team) c.words.firstName(c.personName(person.id)),
    for (final agent in agents) agent.name,
  ].map((name) => name.toLowerCase()).toSet();
  return {
    for (final control in heard(tester))
      if (control.getSemanticsData() case final data
          when data.hasAction(SemanticsAction.tap) &&
              !data.flagsCollection.isHidden)
        if ((data.label.isEmpty ? data.tooltip : data.label)
                .split(_afterName)
                .first
                .trim()
            case final name
            when (name.isNotEmpty || data.value.isNotEmpty) &&
                !own.any(name.toLowerCase().contains))
          // A menu's key says what is chosen: it is another control than a tab.
          (data.value.isEmpty ? name : '$name: ${data.value}').replaceAll(
            RegExp(r'\p{N}+', unicode: true),
            '#',
          ),
  };
}
