import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'edit_menu.dart' show GlassEditMenu;
import 'fields.dart' show fieldKnobs;
import 'glass.dart' show GlassScope;
import 'magnifier.dart' show glassMagnifier;

/// Words on a page that can be marked and copied, across all the texts in [child].
///
/// A finger marks the word it is held on and pulls the knobs at its ends to mark more, with the magnifier and the menu of glass that a field has; a
/// double tap marks a word too, and a tap beside the words ends it. A mouse marks as it is pulled, a word with a double click and a paragraph with a
/// third; Command-C copies, or Control-C where that is the key, and a right click opens the menu. Scrolling, the swipes of a list and the taps
/// on buttons and links in it stay as they are.
///
/// What is marked has a wash of the page's accent ([GlassScope.accentOf]). Put it round the words of one page or one sheet, inside what scrolls or
/// round it. Words that shouldn't be marked go in a [SelectionContainer.disabled], as a picture's caption might.
///
/// ```dart
/// GlassSelectionArea(
///   child: Column(
///     crossAxisAlignment: CrossAxisAlignment.start,
///     children: const [Text('Heather moor'), Text('Six miles, two hours.')],
///   ),
/// )
/// ```
class GlassSelectionArea extends StatefulWidget {
  /// Makes the words in [child] ones to mark.
  const GlassSelectionArea({
    super.key,
    this.onSelectionChanged,
    this.focusNode,
    this.brightness,
    required this.child,
  });

  /// Called with what is marked, and with null once nothing is.
  final ValueChanged<SelectedContent?>? onSelectionChanged;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Light or dark glass for the menu and the magnifier; null: the platform's.
  final Brightness? brightness;

  /// The page's words, and what else is among them.
  final Widget child;

  @override
  State<GlassSelectionArea> createState() => _GlassSelectionAreaState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<ValueChanged<SelectedContent?>?>.has(
          'onSelectionChanged',
          onSelectionChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      );
  }
}

class _GlassSelectionAreaState extends State<GlassSelectionArea> {
  final _region = GlobalKey<SelectableRegionState>();
  late final _words = _Words(() => context.findRenderObject());
  // The Tab key goes past it: words are no control.
  final _focus = FocusNode(
    debugLabel: 'GlassSelectionArea',
    skipTraversal: true,
  );

  @override
  void dispose() {
    _words.dispose();
    _focus.dispose();
    super.dispose();
  }

  // Where a finger came down beside the words.
  PointerDownEvent? _beside;

  // A tap beside the words, not a scroll that begins there. A mouse's systems keep what is marked.
  void _lifted(PointerUpEvent up) {
    final down = _beside;
    _beside = null;
    if (down == null ||
        down.pointer != up.pointer ||
        (up.position - down.position).distance > kTouchSlop) {
      return;
    }
    _region.currentState
      ?..hideToolbar()
      ..clearSelection();
  }

  @override
  Widget build(BuildContext context) {
    final accent = GlassScope.accentOf(context);
    final touch = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS ||
      TargetPlatform.android ||
      TargetPlatform.fuchsia => true,
      _ => false,
    };
    return TapRegion(
      // Flutter's own for the region's knobs and its menu.
      groupId: SelectableRegion,
      onTapOutside: touch ? (down) => _beside = down : null,
      onTapUpOutside: touch ? _lifted : null,
      child: DefaultSelectionStyle.merge(
        selectionColor: accent.withValues(alpha: .25),
        child: SelectableRegion(
          key: _region,
          focusNode: widget.focusNode ?? _focus,
          onSelectionChanged: widget.onSelectionChanged,
          selectionControls: fieldKnobs(context, accent),
          magnifierConfiguration: glassMagnifier(widget.brightness),
          contextMenuBuilder: (context, region) =>
              GlassEditMenu.selectableRegion(
                selectableRegionState: region,
                brightness: widget.brightness,
              ),
          child: SelectionContainer(delegate: _words, child: widget.child),
        ),
      ),
    );
  }
}

// What is marked in one text, and where on the screen its first and its last line are.
typedef _Part = ({String text, Rect start, Rect end});

// The marked words of several texts as one, each text on a line of its own as it is on the page: Flutter's own puts the next one right behind the
// last letter.
class _Words extends StaticSelectionContainerDelegate {
  _Words(this.page);

  final RenderObject? Function() page;

  @override
  SelectedContent? getSelectedContent() {
    final parts = <_Part>[];
    _collect(selectables, parts);
    if (parts.isEmpty) return null;
    final all = StringBuffer(parts.first.text);
    List<Rect>? sentences;
    for (var i = 1; i < parts.length; i++) {
      final last = parts[i - 1], next = parts[i];
      // A link in a sentence is a text of its own to Flutter.
      sentences ??= _sentences();
      final together = sentences.any(
        (it) => it.contains(last.end.center) && it.contains(next.start.center),
      );
      if (!together) {
        final high = math.min(last.end.height, next.start.height);
        final level =
            math.min(last.end.bottom, next.start.bottom) -
                math.max(last.end.top, next.start.top) >
            high / 2;
        all.write(level ? ' ' : '\n');
      }
      all.write(next.text);
    }
    return SelectedContent(plainText: all.toString());
  }

  // Where the texts are that have others in them.
  List<Rect> _sentences() {
    final found = <Rect>[];
    void look(RenderObject at) {
      if (at is RenderParagraph && at.hasSize && at.firstChild != null) {
        found.add(
          MatrixUtils.transformRect(
            at.getTransformTo(null),
            Offset.zero & at.size,
          ),
        );
      } else {
        at.visitChildren(look);
      }
    }

    page()?.visitChildren(look);
    return found;
  }

  // What is marked in [from], text by text. A list has a container of its own, in which its texts are.
  static void _collect(List<Selectable> from, List<_Part> into) {
    for (final one in from) {
      if (one case State<SelectionContainer>(
        widget: SelectionContainer(
          delegate: final MultiSelectableSelectionContainerDelegate inner,
        ),
      )) {
        _collect(inner.selectables, into);
      } else if (one.getSelectedContent()?.plainText case final text?
          when text.isNotEmpty) {
        final boxes = one.value.selectionRects, to = one.getTransformTo(null);
        if (boxes.isEmpty) continue;
        into.add((
          text: text,
          start: MatrixUtils.transformRect(to, boxes.first),
          end: MatrixUtils.transformRect(to, boxes.last),
        ));
      }
    }
  }
}
