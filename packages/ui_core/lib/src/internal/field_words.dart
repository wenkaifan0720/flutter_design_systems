/// How a `RawInputDecorator` passes its label and hint to the text field in it,
/// for a screen reader. Inside ui_core; not exported.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../backdrop_blur.dart';
import '../tap_target.dart';
import 'entry_beside.dart';
import 'hidden_text.dart';

/// Whether a screen reader is told by a flag that a field is required. Only the
/// web does this; on other platforms the label says it.
abstract final class RawRequiredFlag {
  /// True on the web. A test can set it.
  static bool heard = kIsWeb;
}

/// Passes the name, the hint and the state of a field to the control in it.
class RawFieldWords extends InheritedWidget {
  /// Passes them to [child].
  const RawFieldWords({
    super.key,
    required this.name,
    required this.hint,
    required this.invalid,
    this.required = false,
    required super.child,
  });

  /// The label of the field, with "required" if it is; null if it has none.
  final String? name;

  /// The error of the field, then its help text; null if it has neither.
  final String? hint;

  /// Whether the field has an error.
  final bool invalid;

  /// Whether the field is required.
  final bool required;

  /// The data of the nearest field round [context], or null.
  static RawFieldWords? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RawFieldWords>();

  @override
  bool updateShouldNotify(RawFieldWords oldWidget) =>
      name != oldWidget.name ||
      hint != oldWidget.hint ||
      invalid != oldWidget.invalid ||
      required != oldWidget.required;
}

/// Marks [child] as the control that says the name and hint of its field, so
/// that the field doesn't say them itself.
class RawFieldWordsCarried extends SingleChildRenderObjectWidget {
  /// Marks [child], if [isOn].
  const RawFieldWordsCarried({
    super.key,
    this.isOn = true,
    required super.child,
  });

  /// Whether it marks it: a field may come round the control later.
  final bool isOn;

  @override
  RenderFieldWordsCarried createRenderObject(BuildContext context) =>
      RenderFieldWordsCarried(isOn: isOn);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderFieldWordsCarried renderObject,
  ) => renderObject.isOn = isOn;
}

/// The render object of [RawFieldWordsCarried].
class RenderFieldWordsCarried extends RenderProxyBox
    implements RawPaintsNothing {
  /// Marks its child, if [isOn].
  RenderFieldWordsCarried({required this.isOn});

  /// Whether it marks it. The field round it reads this as it is built.
  bool isOn;
}

/// What a field tells a screen reader itself, so that it isn't said twice.
abstract interface class RawFieldSays {
  /// The label it says; null for none.
  String? get saysLabel;

  /// The hint it says; null for none.
  String? get saysHint;

  /// Whether what is in it is on its node, if that [isApart], on a node of its
  /// own, or not.
  bool takesIn({required bool isApart});
}

/// Makes the text entry of a tag input one element for a screen reader, with the
/// name, hint and state of its field.
///
/// If the entry has another control in it, such as a clear button, each stays
/// an element of its own.
class RawFieldWordsEntry extends SingleChildRenderObjectWidget {
  /// Gives [child] the name, hint and state of its field.
  const RawFieldWordsEntry({
    super.key,
    required this.isInField,
    required this.name,
    required this.hint,
    required this.invalid,
    required this.required,
    required super.child,
  });

  /// Whether a field is round it. Without one, an entry with a text of its own,
  /// such as a label, is left as it is.
  final bool isInField;

  /// The name of the field.
  final String? name;

  /// The error of the field, then its help text.
  final String? hint;

  /// Whether the field has an error.
  final bool invalid;

  /// Whether the field is required.
  final bool required;

  @override
  RenderFieldWordsEntry createRenderObject(BuildContext context) =>
      RenderFieldWordsEntry(
        isInField,
        name,
        hint,
        invalid,
        required,
        Directionality.maybeOf(context),
        RawTapTargets.of(context).sizeOn(),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderFieldWordsEntry renderObject,
  ) {
    renderObject
      ..isInField = isInField
      ..name = name
      ..hint = hint
      ..invalid = invalid
      ..required = required
      ..textDirection = Directionality.maybeOf(context)
      ..floor = RawTapTargets.of(context).sizeOn()
      // What the entry holds may change (a label of its own, a clear key)
      // while the words stay: describe it again.
      ..markNeedsSemanticsUpdate();
  }
}

/// The render object of [RawFieldWordsEntry]. Its tap target can be larger than
/// its box ([reach]).
class RenderFieldWordsEntry extends RenderProxyBox
    with EntryBeside
    implements RawPaintsNothing {
  /// Creates it with a tap target of at least [floor].
  RenderFieldWordsEntry(
    this._isInField,
    this._name,
    this._hint,
    this._invalid,
    this._required,
    this._textDirection,
    this._floor,
  );

  bool _isInField;

  /// Whether a field is round it.
  bool get isInField => _isInField;
  set isInField(bool value) {
    if (value == _isInField) return;
    _isInField = value;
    markNeedsSemanticsUpdate();
  }

  // Whether it is one element: in a field always, and without one if there is
  // nothing in it but its text field.
  bool get _isOne => _isInField || !_holdsText() && !_holdsAnotherControl();

  Size _floor;

  /// The smallest size of the tap target.
  Size get floor => _floor;
  set floor(Size value) {
    if (value == _floor) return;
    _floor = value;
    markNeedsSemanticsUpdate();
  }

  /// The tap target: the box, at least as wide as [floor], and as high as the
  /// field is with one line. In a field with several lines it reaches as far
  /// towards the next line of tags as towards the edge of the field, or further
  /// where it would be lower than [floor].
  Rect get reach {
    if (!hasSize) return Rect.zero;
    final own = Offset.zero & size;
    if (!_isOne) return own;
    final declared = _declared(own);
    // Where nothing round it says how far a tap reaches, the node keeps to
    // what it is given.
    final room = _room;
    if (room == null || !room.hasSize) return declared;
    final toEntry = _transformFrom(room);
    if (toEntry == null) return declared;
    final bounds = MatrixUtils.transformRect(toEntry, Offset.zero & room.size);
    final tags = <Rect>[
      for (final tag in room.tags)
        if (tag.hasSize && tag.attached)
          if (_transformFrom(tag) case final toTag?)
            MatrixUtils.transformRect(toTag, Offset.zero & tag.size),
    ];
    // Across first: the room's width less the tags on the entry's line.
    var start = bounds.left;
    var end = bounds.right;
    for (final t in tags) {
      if (t.bottom <= own.top || t.top >= own.bottom) continue;
      if (t.right <= own.left) start = math.max(start, t.right);
      if (t.left >= own.right) end = math.min(end, t.left);
    }
    final across = _place(own.left, own.right, floor.width, start, end);
    // Then down: to the edges of the room, the field's border and padding too, or
    // to the lines of tags above and below.
    final edge = (
      math.min(own.top, bounds.top),
      math.max(own.bottom, bounds.bottom),
    );
    var (top, bottom) = edge;
    for (final t in tags) {
      if (t.bottom <= own.top) top = math.max(top, t.bottom);
      if (t.top >= own.bottom) bottom = math.min(bottom, t.top);
    }
    final least = math.min(own.top - top, bottom - own.bottom);
    final down = _place(
      top > edge.$1 ? own.top - least : top,
      bottom < edge.$2 ? own.bottom + least : bottom,
      floor.height,
      top,
      bottom,
    );
    return Rect.fromLTRB(
      across.$1,
      down.$1,
      across.$2,
      down.$2,
    ).expandToInclude(declared);
  }

  // A span from [from] to [to] grown to [least] about its middle, slid
  // inside [min] to [max] (cut to them where it can't fit); never smaller
  // than the span itself.
  static (double, double) _place(
    double from,
    double to,
    double least,
    double min,
    double max,
  ) {
    final length = math.max(to - from, least);
    var a = (from + to) / 2 - length / 2;
    var b = a + length;
    if (a < min) {
      b = math.min(max, b + (min - a));
      a = min;
    }
    if (b > max) {
      a = math.max(min, a - (b - max));
      b = max;
    }
    return (math.min(a, from), math.max(b, to));
  }

  // The transform from [box]'s units to this one's; null where none is.
  Matrix4? _transformFrom(RenderObject box) {
    final toBox = getTransformTo(box);
    return toBox.invert() == 0 ? null : toBox;
  }

  // The nodes this one merges that declare a larger area than their box (a
  // design's own band round its line): their union with [own], in its units.
  Rect _declared(Rect own) {
    if (_holdsAnotherControl()) return own;
    var area = own;
    void visit(RenderObject n) {
      if (n is RenderExcludeSemantics && n.excluding) return;
      if (n is RenderBox && n.hasSize) {
        final bounds = n.semanticBounds;
        if (bounds != Offset.zero & n.size) {
          final toEntry = n.getTransformTo(this);
          area = area.expandToInclude(
            MatrixUtils.transformRect(toEntry, bounds),
          );
        }
      }
      n.visitChildrenForSemantics(visit);
    }

    visitChildrenForSemantics(visit);
    return area;
  }

  RenderFieldWordsRoom? get _room {
    for (var node = parent; node != null; node = node.parent) {
      if (node is RenderFieldWordsRoom) return node;
    }
    return null;
  }

  Rect? _reported;

  @override
  Rect get semanticBounds => reach;

  @override
  void paint(PaintingContext context, Offset offset) {
    // The tags and the room move without this entry laying out again: its
    // node follows its reach.
    final reach = this.reach;
    if (_reported != reach) {
      _reported = reach;
      markNeedsSemanticsUpdate();
    }
    super.paint(context, offset);
  }

  /// What the field is called; it says so on its own node.
  String? get name => _name;
  String? _name;
  set name(String? value) {
    if (value == _name) return;
    _name = value;
    markNeedsSemanticsUpdate();
  }

  String? _hint;
  set hint(String? value) {
    if (value == _hint) return;
    _hint = value;
    markNeedsSemanticsUpdate();
  }

  bool _invalid;
  set invalid(bool value) {
    if (value == _invalid) return;
    _invalid = value;
    markNeedsSemanticsUpdate();
  }

  bool _required;
  set required(bool value) {
    if (value == _required) return;
    _required = value;
    markNeedsSemanticsUpdate();
  }

  TextDirection? _textDirection;
  set textDirection(TextDirection? value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsSemanticsUpdate();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (!_isOne) return;
    config.isSemanticBoundary = true;
    if (!_holdsAnotherControl()) config.isMergingSemanticsOfDescendants = true;
    final (:label, :hint) = _said();
    final name = _name;
    if (name != null && name.isNotEmpty && !label) config.label = name;
    final help = _hint;
    if (help != null && help.isNotEmpty && !hint) config.hint = help;
    if (config.label.isNotEmpty || config.hint.isNotEmpty) {
      config.textDirection = _textDirection;
    }
    config.validationResult = _invalid
        ? SemanticsValidationResult.invalid
        : SemanticsValidationResult.none;
    if (_required) config.isRequired = true;
  }

  // Whether the entry says the name, or the hint, already: on a field of
  // its own round its text, in a Semantics label or hint, or in words it
  // shows.
  ({bool label, bool hint}) _said() {
    final name = _name?.trim().toLowerCase() ?? '';
    final help = _hint?.trim().toLowerCase() ?? '';
    var label = false;
    var hint = false;
    bool says(String? text, String words) =>
        words.isNotEmpty &&
        text != null &&
        text.split('\n').any((line) => line.trim().toLowerCase() == words);
    void visit(RenderObject n) {
      if ((label && hint) || (n is RenderExcludeSemantics && n.excluding)) {
        return;
      }
      if (n case final RawFieldSays field) {
        label = label || says(field.saysLabel, name);
        hint = hint || says(field.saysHint, help);
      }
      if (n is RenderSemanticsAnnotations) {
        label = label || says(n.properties.label, name);
        hint = hint || says(n.properties.hint, help);
        if (n.excludeSemantics) return;
      }
      if (n is RenderParagraph) {
        label = label || says(n.text.toPlainText(), name);
      }
      n.visitChildrenForSemantics(visit);
    }

    visitChildrenForSemantics(visit);
    return (label: label, hint: hint);
  }

  // Whether a screen reader finds a text in it besides the one that is typed.
  bool _holdsText() {
    var found = false;
    void visit(RenderObject n) {
      if (found || (n is RenderExcludeSemantics && n.excluding)) return;
      if (isTextEntry(n)) return;
      if (n is RenderParagraph) {
        found = true;
        return;
      }
      n.visitChildrenForSemantics(visit);
    }

    visitChildrenForSemantics(visit);
    return found;
  }

  // Whether the entry holds a control besides its text entry and the press
  // round it (a clear key): merged, its action would fold into the entry's.
  bool _holdsAnotherControl() {
    bool holdsEntry(RenderObject n) {
      if (isTextEntry(n)) return true;
      var found = false;
      n.visitChildrenForSemantics((c) => found = found || holdsEntry(c));
      return found;
    }

    var found = false;
    void visit(RenderObject n) {
      if (found || (n is RenderExcludeSemantics && n.excluding)) return;
      if (isTextEntry(n)) return;
      // A design may lay the tags in the entry, before its words.
      if (n is _RenderTag || _acts(n) && !holdsEntry(n)) {
        found = true;
        return;
      }
      n.visitChildrenForSemantics(visit);
    }

    visitChildrenForSemantics(visit);
    return found;
  }

  // A node a press acts on, or one with a state of its own.
  static bool _acts(RenderObject n) {
    if (n is RenderSemanticsGestureHandler) {
      return n.onTap != null || n.onLongPress != null;
    }
    if (n is RenderSemanticsAnnotations) {
      final p = n.properties;
      return p.button == true ||
          p.link == true ||
          p.toggled != null ||
          p.checked != null ||
          p.onTap != null ||
          p.onLongPress != null ||
          p.onIncrease != null ||
          p.onDecrease != null;
    }
    return false;
  }
}

/// Round the tags and the text entry of a tag input: a tap that no tag takes
/// goes to the entry.
class RawFieldWordsRoom extends SingleChildRenderObjectWidget {
  /// Puts [child], the tags and the entry, in one area.
  const RawFieldWordsRoom({super.key, required super.child});

  @override
  RenderFieldWordsRoom createRenderObject(BuildContext context) =>
      RenderFieldWordsRoom();
}

/// Marks a tag in a [RawFieldWordsRoom].
class RawFieldWordsTag extends SingleChildRenderObjectWidget {
  /// Marks [child] as a tag.
  const RawFieldWordsTag({super.key, required super.child});

  @override
  RenderProxyBox createRenderObject(BuildContext context) => _RenderTag();
}

class _RenderTag extends RenderProxyBox {}

/// Marks a tag as drawn, whose end removes it: a press beside it, up to [size],
/// is a press on the end.
class RawFieldWordsRemove extends SingleChildRenderObjectWidget {
  /// Marks [child].
  const RawFieldWordsRemove({
    super.key,
    required this.size,
    required super.child,
  });

  /// The size of the area to press.
  final Size size;

  @override
  RenderProxyBox createRenderObject(BuildContext context) =>
      _RenderRemove(size, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderRemove)
      ..target = size
      ..textDirection = Directionality.of(context);
  }
}

class _RenderRemove extends RenderProxyBox {
  _RenderRemove(this.target, this.textDirection);

  Size target;
  TextDirection textDirection;

  // The area to press, at the end of the tag's [box].
  Rect areaIn(Rect box) {
    final width = math.min(target.width, box.width);
    return Rect.fromLTWH(
      textDirection == TextDirection.ltr ? box.right - width : box.left,
      box.center.dy - math.max(target.height, box.height) / 2,
      width,
      math.max(target.height, box.height),
    );
  }
}

/// The render object of [RawFieldWordsRoom].
class RenderFieldWordsRoom extends RenderProxyBox implements RawPaintsNothing {
  /// The tags in it, in paint order.
  List<RenderBox> get tags {
    final found = <RenderBox>[];
    void visit(RenderObject n) {
      if (n is RenderFieldWordsRoom) return;
      if (n is _RenderTag) {
        found.add(n);
        return;
      }
      n.visitChildren(visit);
    }

    visitChildren(visit);
    return found;
  }

  // The entry under it: the first one not in a room of its own.
  RenderFieldWordsEntry? _entry() {
    RenderFieldWordsEntry? found;
    void visit(RenderObject n) {
      if (found != null || n is RenderFieldWordsRoom) return;
      if (n is RenderFieldWordsEntry) {
        found = n;
        return;
      }
      n.visitChildren(visit);
    }

    visitChildren(visit);
    return found;
  }

  // A press above or below the entry's line is a press on the line, across from
  // it: all that is round the line hears it, in the order it does there. So is
  // one above or below the end of a tag that removes it.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final before = result.path.length;
    final hit = super.hitTest(
      result,
      position: _onTag(position) ?? _onLine(position) ?? position,
    );
    // A MouseRegion with `opaque: false` answers false also for what took the
    // press in it. It is a press in the field all the same, which what is round
    // the field hears.
    return hit || result.path.length > before;
  }

  // The spot on the end of a tag across from [position], or null where the press
  // is on a tag already, or as near to another tag or to the entry.
  Offset? _onTag(Offset position) {
    if (!size.contains(position)) return null;
    Rect boxOf(RenderBox part) =>
        MatrixUtils.transformRect(part.getTransformTo(this), part.paintBounds);
    double from(Rect box) => Offset(
      math.max(0, math.max(box.left - position.dx, position.dx - box.right)),
      math.max(0, math.max(box.top - position.dy, position.dy - box.bottom)),
    ).distance;
    final entry = _entry();
    var near = double.infinity;
    if (entry != null && entry.hasSize) {
      // What a screen reader outlines as the entry is the entry's.
      final reach = MatrixUtils.transformRect(
        entry.getTransformTo(this),
        entry.reach,
      );
      if (reach.contains(position)) return null;
      near = from(boxOf(entry));
    }
    Offset? spot;
    RenderBox? nearest;
    for (final tag in tags) {
      final mark = _removeIn(tag);
      final box = boxOf(mark ?? tag);
      final distance = from(box);
      if (box.contains(position)) return null;
      if (distance > near) continue;
      if (distance == near) {
        spot = null;
        continue;
      }
      near = distance;
      nearest = tag;
      spot = mark == null || !mark.areaIn(box).contains(position)
          ? null
          : Offset(
              position.dx,
              position.dy < box.top ? box.top + .5 : box.bottom - .5,
            );
    }
    if (spot == null) return null;
    // A button beside the tag keeps its press.
    final round = <RenderObject>{};
    for (var up = nearest?.parent; up != null && up != this; up = up.parent) {
      round.add(up);
    }
    final met = BoxHitTestResult();
    super.hitTest(met, position: position);
    return met.path.any((e) {
          final t = e.target;
          return t is RenderObject &&
              RenderFieldWordsEntry._acts(t) &&
              !round.contains(t);
        })
        ? null
        : spot;
  }

  static _RenderRemove? _removeIn(RenderBox tag) {
    _RenderRemove? found;
    void visit(RenderObject n) {
      if (found != null) return;
      if (n is _RenderRemove) {
        found = n;
        return;
      }
      n.visitChildren(visit);
    }

    tag.visitChildren(visit);
    return found;
  }

  // The spot on the entry's line across from [position], or null where the
  // press is on the line already, or is not the entry's.
  Offset? _onLine(Offset position) {
    if (!size.contains(position)) return null;
    final entry = _entry();
    if (entry == null || !entry.hasSize || !entry.attached) return null;
    final toRoom = entry.getTransformTo(this);
    if (!MatrixUtils.transformRect(toRoom, entry.reach).contains(position)) {
      return null;
    }
    List<Object> metAt(Offset spot) {
      final result = BoxHitTestResult();
      super.hitTest(result, position: spot);
      return [for (final e in result.path) e.target];
    }

    final met = metAt(position);
    if (met.contains(entry)) return null;
    // A button beside the entry keeps its press. A box round the entry doesn't,
    // painted or with a tap of its own for the whole field.
    final round = <RenderObject>{};
    for (var up = entry.parent; up != null && up != this; up = up.parent) {
      round.add(up);
    }
    if (met.any(
      (t) =>
          t is RenderObject &&
          RenderFieldWordsEntry._acts(t) &&
          !round.contains(t),
    )) {
      return null;
    }
    final toEntry = Matrix4.copy(toRoom);
    if (toEntry.invert() == 0) return null;
    final at = MatrixUtils.transformPoint(toEntry, position);
    final line = MatrixUtils.transformPoint(
      toRoom,
      Offset(
        at.dx.clamp(0.0, math.max(0.0, entry.size.width - 0.5)),
        entry.size.height / 2,
      ),
    );
    // Something may lie on the line there, a button at its end.
    return metAt(line).contains(entry) ? line : null;
  }
}
