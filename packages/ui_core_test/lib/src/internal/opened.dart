/// What a control opens, as a screen reader finds it. Not exported.
library;

import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The controls on the screen, first those that say whether they are expanded.
List<Rect> controlsOn(WidgetTester tester) {
  final expands = <Rect>[], others = <Rect>[];
  _visit(tester, (node, data, rect) {
    if (!data.hasAction(SemanticsAction.tap)) return;
    (data.flagsCollection.isExpanded == Tristate.none ? others : expands).add(
      rect,
    );
  });
  return [...expands, ...others];
}

/// The controls that say whether what they open is open, with what each says.
Map<Rect, bool> opensOn(WidgetTester tester) {
  final opens = <Rect, bool>{};
  _visit(tester, (node, data, rect) {
    final expanded = data.flagsCollection.isExpanded;
    if (expanded == Tristate.none || !data.hasAction(SemanticsAction.tap)) {
      return;
    }
    opens[rect] = expanded == Tristate.isTrue;
  });
  return opens;
}

/// The names of the buttons that say that they are open or closed and also that they are selected or not, and mean the
/// same: a screen reader says it twice.
List<String> saidTwiceOn(WidgetTester tester) {
  final twice = <String>[];
  _visit(tester, (node, data, rect) {
    final flags = data.flagsCollection;
    if (flags.isButton &&
        flags.isExpanded != Tristate.none &&
        flags.isExpanded == flags.isSelected) {
      twice.add(data.label);
    }
  });
  return twice;
}

/// The names of the elements that say whether something is open but can't be pressed and are no text field: a screen
/// reader finds them beside the control that they belong to.
List<String> idleOpensOn(WidgetTester tester) {
  final idle = <String>[];
  _visit(tester, (node, data, rect) {
    if (data.flagsCollection.isExpanded != Tristate.none &&
        data.flagsCollection.isEnabled != Tristate.isFalse &&
        !data.flagsCollection.isTextField &&
        !data.hasAction(SemanticsAction.tap)) {
      idle.add(data.label);
    }
  });
  return idle;
}

/// The nodes of the controls on the screen, by their names. A control that is made anew has another one.
Set<(String, int)> idsOn(WidgetTester tester) {
  final ids = <(String, int)>{};
  _visit(tester, (node, data, rect) {
    if (data.flagsCollection.isTextField ||
        data.hasAction(SemanticsAction.tap)) {
      ids.add((data.label, node.id));
    }
  });
  return ids;
}

/// The middle of what has the focus.
Offset? focusedOn(WidgetTester tester) {
  Offset? middle;
  _visit(tester, (node, data, rect) {
    if (data.flagsCollection.isFocused == Tristate.isTrue) middle = rect.center;
  });
  return middle;
}

/// Goes to the first control on the screen with Tab and presses it with Enter.
Future<void> openByKey(WidgetTester tester) async {
  final control = controlsOn(tester).first.center;
  for (var i = 0; i < 9 && focusedOn(tester) != control; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
  }
  expect(focusedOn(tester), control, reason: 'Tab never comes to its button.');
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await restOf(tester);
}

/// What a screen reader is told from now on, until the test ends.
List<String> hear(WidgetTester tester) {
  final announced = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockDecodedMessageHandler<dynamic>(
    SystemChannels.accessibility,
    (message) async {
      if (message case {
        'type': 'announce',
        'data': {'message': final String words},
      }) {
        announced.add(words);
      }
      return null;
    },
  );
  addTearDown(
    () => messenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      null,
    ),
  );
  return announced;
}

/// How many elements say [words], in their name, their hint or their value.
int timesSaidOn(WidgetTester tester, String words) {
  var times = 0;
  _visit(tester, (node, data, rect) {
    if ([data.label, data.hint, data.value].any((w) => w.contains(words))) {
      times++;
    }
  });
  return times;
}

/// The names of the live regions on the screen.
List<String> liveOn(WidgetTester tester) {
  final live = <String>[];
  _visit(tester, (node, data, rect) {
    if (data.flagsCollection.isLiveRegion) live.add(data.label);
  });
  return live;
}

/// Whether the first text field on the screen says that its list is open; null when it says nothing.
bool? fieldOpenOn(WidgetTester tester) {
  Tristate? said;
  _visit(tester, (node, data, rect) {
    if (data.flagsCollection.isTextField) {
      said ??= data.flagsCollection.isExpanded;
    }
  });
  return switch (said) {
    Tristate.isTrue => true,
    Tristate.isFalse => false,
    _ => null,
  };
}

/// The middle of the first text field on the screen.
Offset fieldOn(WidgetTester tester) {
  Offset? middle;
  _visit(tester, (node, data, rect) {
    if (data.flagsCollection.isTextField) middle ??= rect.center;
  });
  expect(middle, isNotNull, reason: 'It has no text field.');
  return middle!;
}

/// The buttons on the screen by their names, with the place of each.
List<(String, Rect)> buttonsOn(WidgetTester tester) {
  final buttons = <(String, Rect)>[];
  _visit(tester, (node, data, rect) {
    if (data.hasAction(SemanticsAction.tap)) buttons.add((data.label, rect));
  });
  return buttons;
}

/// All that a screen reader finds on the screen, with the place of each.
Map<String, Rect> saidOn(WidgetTester tester) {
  final said = <String, Rect>{};
  _visit(tester, (node, data, rect) {
    final before = said[data.label];
    said[data.label] = before == null ? rect : before.expandToInclude(rect);
  });
  return said..remove('');
}

void _visit(
  WidgetTester tester,
  void Function(SemanticsNode node, SemanticsData data, Rect rect) see,
) {
  void visit(SemanticsNode node, Matrix4 above) {
    final transform = node.transform;
    final to = transform == null ? above : above.multiplied(transform);
    if (!node.isMergedIntoParent) {
      final data = node.getSemanticsData();
      if (!data.flagsCollection.isHidden) {
        see(node, data, MatrixUtils.transformRect(to, node.rect));
      }
    }
    node.visitChildren((child) {
      visit(child, to);
      return true;
    });
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root, Matrix4.identity());
  }
}

/// Lets everything that moves come to its end.
Future<void> restOf(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}
