import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart'
    show RawContextMenu, RawWidgetsLocalizations;

import 'screen.dart';

// Whether [part] by itself, without what is in it, tells a screen reader of a press.
bool _tellsAPress(RenderObject part) {
  if (part is RenderParagraph || part is RenderEditable) return false;
  final own = SemanticsConfiguration();
  // What a part says of itself is asked by the framework alone.
  // ignore: invalid_use_of_protected_member
  part.describeSemanticsConfiguration(own);
  return own.onTap != null;
}

// The node that is heard for [node]: the one it is merged into, if it is.
SemanticsNode _heardAs(SemanticsNode node) {
  while (node.isMergedIntoParent) {
    node = node.parent!;
  }
  return node;
}

bool _isIn(RenderObject part, RenderObject whole) {
  for (RenderObject? up = part; up != null; up = up.parent) {
    if (up == whole) return true;
  }
  return false;
}

// What is left of [box], all that [part] draws, after everything over it has cut
// it off.
Rect _inSight(RenderObject part, Rect box) {
  var child = part;
  for (var up = part.parent; up != null; child = up, up = up.parent) {
    if (up.describeApproximatePaintClip(child) case final clip?) {
      box = box.intersect(
        MatrixUtils.transformRect(up.getTransformTo(null), clip),
      );
    }
  }
  return box;
}

// Whether [part], which is heard, and [other], which is pressed, make one control: what
// has both in it is no larger than its [place].
bool _areOne(RenderObject part, RenderObject other, Rect place) {
  var whole = other;
  while (!_isIn(part, whole)) {
    whole = whole.parent!;
  }
  return whole is RenderBox &&
      place
          .inflate(12)
          .contains(whole.localToGlobal(whole.size.topLeft(Offset.zero))) &&
      place
          .inflate(12)
          .contains(whole.localToGlobal(whole.size.bottomRight(Offset.zero)));
}

// Whether [other] is drawn over [part], and is not the ground it stands on.
bool _liesOver(RenderObject other, RenderObject part) {
  if (_isIn(part, other)) return false;
  var above = other, whole = other.parent!;
  while (!_isIn(part, whole)) {
    above = whole;
    whole = whole.parent!;
  }
  var passed = false, over = false;
  whole.visitChildren((child) {
    if (child == above) over = passed;
    if (_isIn(part, child)) passed = true;
  });
  return over;
}

// Whether [other] is of a layer that has opened over the one [part] is on, as a menu
// is.
bool _hasOpenedOver(RenderObject other, RenderObject part) {
  var whole = other;
  while (!_isIn(part, whole)) {
    whole = whole.parent!;
  }
  return '${whole.runtimeType}' == '_RenderTheater';
}

// Whether [part] takes a press at [place], and nothing far larger does.
bool _hears(RenderBox part, Rect place) =>
    part is RenderPointerListener &&
    part.onPointerDown != null &&
    place.inflate(12).contains(part.localToGlobal(Offset.zero)) &&
    place
        .inflate(12)
        .contains(part.localToGlobal(part.size.bottomRight(Offset.zero)));

// Whether [part], the frame of a field at [place], takes a press for it: it is as high
// as the field, and may be far wider.
bool _frames(RenderBox part, Rect place) {
  if (part is! RenderPointerListener || part.onPointerDown == null) {
    return false;
  }
  final box = part.localToGlobal(Offset.zero) & part.size;
  return box.contains(place.center) &&
      box.top >= place.top - 12 &&
      box.bottom <= place.bottom + 12;
}

// Whether a press anywhere along the middle of [place] reaches [part].
bool _isPressedIn(WidgetTester tester, RenderObject part, Rect place) {
  for (var x = place.left + 4; x < place.right; x += 8) {
    final path = tester.hitTestOnBinding(Offset(x, place.center.dy)).path;
    for (final entry in path) {
      if (entry.target case final RenderBox target when _isIn(target, part)) {
        return true;
      }
    }
  }
  return false;
}

// Whether [part] lies in a list that can be pulled out from under [over].
bool _movesFrom(RenderObject part, RenderObject? over) {
  for (var up = part.parent; up != null; up = up.parent) {
    if (up is RenderAbstractViewport && (over == null || !_isIn(over, up))) {
      return true;
    }
  }
  return false;
}

/// What is wrong with the controls on the page now, for who presses them and for who
/// hears them:
///
/// - a press at the middle of a control doesn't reach it, for something lies over it
///   or it hears none. What lies under a bar and can be pulled out from under it is
///   reached so, and what lies under a notice or an open menu once that is gone. A switch or a link
///   may be heard with the words beside it, and pressed itself, and a field is pressed
///   anywhere in its frame;
/// - several choices of a group are heard as one: none but the first can be chosen.
///
/// The window has one pixel to a point.
Iterable<String> controlFaults(WidgetTester tester) sync* {
  final window = Offset.zero & tester.view.physicalSize;
  final sideways = [
    for (final list in sidewaysLists(tester)) list.context.findRenderObject()!,
  ];
  // A page without a navigator has no sheets.
  final pages = find.byType(Navigator).evaluate().firstOrNull;
  final handle = pages == null
      ? null
      : RawWidgetsLocalizations.of(pages).dragHandleLabel;
  final drawnBy = <SemanticsNode, RenderObject>{};
  // The presses each node has taken in.
  final presses = <SemanticsNode, List<RenderObject>>{};
  SemanticsNode? node;
  void read(RenderObject part) {
    final outer = node;
    node = part.debugSemantics ?? node;
    if (node case final own?) {
      drawnBy.putIfAbsent(own, () => part);
      if (_tellsAPress(part)) (presses[_heardAs(own)] ??= []).add(part);
    }
    part.visitChildrenForSemantics(read);
    node = outer;
  }

  read(tester.binding.renderViews.first);

  for (final MapEntry(key: own, value: parts) in presses.entries) {
    final data = own.getSemanticsData(), flags = data.flagsCollection;
    if (flags.isSelected == Tristate.none &&
        flags.isChecked == CheckedState.none &&
        !flags.isInMutuallyExclusiveGroup) {
      continue;
    }
    // One press may be told by several parts, each in the other.
    final apart = [
      for (final part in parts)
        if (!parts.any((other) => other != part && _isIn(other, part))) part,
    ];
    if (apart.length > 1) {
      final said = data.label.replaceAll('\n', ', ');
      yield '${apart.length} choices are heard as one: "$said"';
    }
  }

  for (final control in heard(tester)) {
    final data = control.getSemanticsData();
    if (!data.hasAction(SemanticsAction.tap) || data.flagsCollection.isHidden) {
      continue;
    }
    final part = drawnBy[control];
    final place = placeOf(control);
    if (part == null ||
        // A row at a list's end may have its first line in sight, or a field its margin.
        place.shortestSide <
            (part is RenderBox && part.size.height > place.height + 1
                ? 12
                : 4) ||
        // The sheet is dragged by what lies round its handle, too.
        data.label == handle ||
        !_inSight(part, window).contains(place.center)) {
      continue;
    }
    final path = tester.hitTestOnBinding(place.center).path;
    final reached = [
      for (final entry in path)
        if (entry.target case final RenderBox target) target,
    ];
    final over = reached.firstOrNull;
    if (reached.any((target) => _isIn(target, part))) continue;
    if (over != null && _areOne(part, over, place)) continue;
    // The ground behind a dialog is pressed beside the dialog.
    if (place.width >= window.width * .9 &&
        place.height >= window.height * .9) {
      continue;
    }
    if (_movesFrom(part, over)) continue;
    // A press in the page's margin goes to the page's edge: what a list that goes
    // sideways has there is pulled into the page first.
    if ((place.left < 40 || place.right > window.right - 40) &&
        sideways.any((list) => _isIn(part, list))) {
      continue;
    }
    // A notice goes by itself, and a menu once something is chosen from it.
    if (over != null && (_isNotice(over) || _hasOpenedOver(over, part))) {
      continue;
    }
    final covered = over != null && _liesOver(over, part);
    if (!covered) {
      // What a screen reader is told may lie over what is pressed.
      if (reached.any((target) => _hears(target, place))) continue;
      if (data.flagsCollection.isTextField &&
          reached.any((target) => _frames(target, place))) {
        continue;
      }
      if (_isPressedIn(tester, part, place)) continue;
    }
    // A screen reader's way to a menu lies under the keys of its own region.
    if (data.identifier == RawContextMenu.readerButtonIdentifier) continue;
    final said = (data.label.isEmpty ? data.tooltip : data.label)
        .split('\n')
        .first;
    yield covered
        ? 'over the middle of "$said" lies ${_named(over)}'
        : 'a press at the middle of "$said" is not heard';
  }
}

// Whether [part] is of a notice: what a screen reader says as it comes.
bool _isNotice(RenderObject part) {
  for (RenderObject? up = part; up != null; up = up.parent) {
    if (up is RenderSemanticsAnnotations &&
        (up.properties.liveRegion ?? false)) {
      return true;
    }
  }
  return false;
}

// The nearest widget of the app's own round [part].
String _named(RenderObject part) {
  if (part.debugCreator case DebugCreator(:final element)) {
    var name = '${element.widget.runtimeType}';
    element.visitAncestorElements((up) {
      name = '${up.widget.runtimeType}';
      return name.startsWith('_') ||
          const {
            'Semantics',
            'Listener',
            'RawGestureDetector',
            'GestureDetector',
            'MouseRegion',
            'DecoratedBox',
            'Padding',
          }.contains(name);
    });
    return name;
  }
  return '${part.runtimeType}';
}
