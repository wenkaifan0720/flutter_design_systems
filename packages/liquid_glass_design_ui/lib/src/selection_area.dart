import 'dart:async' show unawaited;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kSecondaryMouseButton, kTouchSlop;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'edit_menu.dart' show GlassEditMenu, GlassEditMenuItem;
import 'fields.dart' show fieldKnobs, markedWash;
import 'glass.dart' show GlassScope;
import 'magnifier.dart' show glassMagnifier;

/// Words on a page that can be marked and copied, across all the texts in [child].
///
/// A finger marks the word it is held on and pulls the knobs at its ends to mark more, with the magnifier and the menu of glass that a field has; a
/// double tap marks a word too, and a tap beside the words ends it. A mouse marks as it is pulled, a word with a double click and a paragraph with a
/// third; Command-C copies, or Control-C where that is the key, and a right click opens the menu. On iOS the menu has Look Up and Search Web too,
/// and Share on an iPhone. Scrolling, the swipes of a list and the taps on buttons and links in it stay as they are.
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
    _magnifier.hide();
    _seen.dispose();
    _words.dispose();
    _focus.dispose();
    super.dispose();
  }

  // Flutter shows the magnifier only while a knob is pulled. Apple's is there as well while a finger that was held on a word pulls on from it.
  final _magnifier = MagnifierController();
  final _seen = ValueNotifier(MagnifierInfo.empty);
  // The finger on the words, and whether it has marked some.
  PointerDownEvent? _finger;
  bool _held = false;

  // Where the other button of a mouse was pressed. Flutter tells it once, and the menu may be built again; what isn't asked for it tells for the
  // next menu.
  Offset? _clicked;

  TextSelectionToolbarAnchors _anchors(SelectableRegionState region) {
    final told = region.contextMenuAnchors;
    return switch (_clicked) {
      final at? => TextSelectionToolbarAnchors(primaryAnchor: at),
      null => told,
    };
  }

  void _came(PointerDownEvent down) {
    _clicked = down.buttons & kSecondaryMouseButton == 0 ? null : down.position;
    if (_finger != null || down.kind != PointerDeviceKind.touch) return;
    _finger = down;
    _held = false;
  }

  void _pulled(PointerMoveEvent move) {
    final down = _finger;
    if (!_held || move.pointer != down?.pointer) return;
    // The end that goes with the finger.
    final end = _words.value.endSelectionPoint;
    if (end == null) return;
    final to = _words.getTransformTo(null),
        foot = MatrixUtils.transformPoint(to, end.localPosition),
        room = MatrixUtils.transformRect(
          to,
          Offset.zero & _words.containerSize,
        );
    _seen.value = MagnifierInfo(
      globalGesturePosition: move.position,
      caretRect: Rect.fromLTWH(
        foot.dx,
        foot.dy - end.lineHeight,
        0,
        end.lineHeight,
      ),
      fieldBounds: room,
      currentLineBoundaries: room,
    );
    // A finger at rest trembles.
    if (_magnifier.overlayEntry != null ||
        (move.position - down!.position).distance < 2) {
      return;
    }
    final lens = glassMagnifier(widget.brightness)
        .magnifierBuilder(context, _magnifier, _seen);
    if (lens == null) return;
    unawaited(_magnifier.show(context: context, builder: (_) => lens));
  }

  void _left(PointerEvent event) {
    if (event.pointer != _finger?.pointer) return;
    _finger = null;
    _held = false;
    _magnifier.hide();
  }

  void _changed(SelectedContent? now) {
    if (_finger != null && now != null) _held = true;
    widget.onSelectionChanged?.call(now);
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

  // What iOS does with marked words, as in its own texts' menu: Flutter offers it in fields alone. Its Translate isn't open to Flutter. An iPad's
  // share sheet needs a place to point at, which Flutter takes from a field.
  List<ContextMenuButtonItem> _ofSystem(SelectableRegionState region) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return const [];
    final words = _words.getSelectedContent()?.plainText ?? '';
    if (words.trim().isEmpty) return const [];
    final display = View.of(context).display,
        phone = display.size.shortestSide / display.devicePixelRatio < 600;
    return [
      for (final (type, method) in [
        (ContextMenuButtonType.lookUp, 'LookUp.invoke'),
        (ContextMenuButtonType.searchWeb, 'SearchWeb.invoke'),
        if (phone) (ContextMenuButtonType.share, 'Share.invoke'),
      ])
        ContextMenuButtonItem(
          type: type,
          onPressed: () {
            region.hideToolbar(false);
            unawaited(
              SystemChannels.platform.invokeMethod<void>(method, words),
            );
          },
        ),
    ];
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
      child: Listener(
        onPointerDown: _came,
        onPointerMove: _pulled,
        onPointerUp: _left,
        onPointerCancel: _left,
        child: DefaultSelectionStyle.merge(
          selectionColor: markedWash(
            context,
            accent,
            MediaQuery.platformBrightnessOf(context) == Brightness.dark ? 1 : 0,
          ),
          child: SelectableRegion(
            key: _region,
            focusNode: widget.focusNode ?? _focus,
            onSelectionChanged: _changed,
            selectionControls: fieldKnobs(context, accent),
            magnifierConfiguration: glassMagnifier(widget.brightness),
            contextMenuBuilder: (context, region) => GlassEditMenu.region(
              region: region,
              anchors: _anchors(region),
              items: [
                for (final b in [
                  ...region.contextMenuButtonItems,
                  ..._ofSystem(region),
                ])
                  GlassEditMenuItem.button(b),
              ],
              brightness: widget.brightness,
            ),
            child: SelectionContainer(delegate: _words, child: widget.child),
          ),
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
