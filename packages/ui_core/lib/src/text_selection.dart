import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'localizations.dart';
import 'motion.dart' show RawMotion, RawMotionMode, RawMotionScope;
import 'platform.dart';
import 'pressable.dart';
import 'tap_target.dart';

/// Selection handles a design system draws, for
/// `RawTextField.selectionControls` (or any [EditableText]'s).
///
/// [handleBuilder] draws one handle in a box of [handleSize]; the overlay
/// around it takes the drags. [handleAnchor] is the point of that box that
/// stands on the selection's end. A tap on a handle goes to the field (a
/// tap on the caret's handle shows or hides the menu, as on Android). A
/// handle the field has hidden takes no tap: Flutter keeps a focused field's
/// handles in the overlay while hidden, faded out, and one under the caret
/// would otherwise take a tap meant for what is below it.
///
/// ```dart
/// RawTextSelectionControls(
///   handleSize: (lineHeight) => const Size(16, 16),
///   handleBuilder: (context, type, lineHeight) => const DecoratedBox(
///     decoration: BoxDecoration(
///       color: Color(0xFF1B6EF3),
///       shape: BoxShape.circle,
///     ),
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawTextSelectionControls extends TextSelectionControls
    with TextSelectionHandleControls {
  /// Handles drawn by [handleBuilder] in boxes of [handleSize].
  RawTextSelectionControls({
    required this.handleBuilder,
    required this.handleSize,
    this.handleAnchor,
  });

  /// Draws one handle: a selection's start ([TextSelectionHandleType.left]
  /// in a left-to-right text), its end, or the caret's
  /// ([TextSelectionHandleType.collapsed]), for a line `textLineHeight`
  /// tall. It fills the box [handleSize] gives.
  final Widget Function(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight,
  )
  handleBuilder;

  /// A handle's size for a line `textLineHeight` tall.
  final Size Function(double textLineHeight) handleSize;

  /// The point of a handle's box that stands on the selection's end, at the
  /// bottom of its line; null: the box's top centre.
  final Offset Function(TextSelectionHandleType type, double textLineHeight)?
  handleAnchor;

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) {
    final handle = SizedBox.fromSize(
      size: getHandleSize(textLineHeight),
      child: handleBuilder(context, type, textLineHeight),
    );
    return _HandleHitArea(onTap: onTap, child: handle);
  }

  @override
  Size getHandleSize(double textLineHeight) => handleSize(textLineHeight);

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) =>
      handleAnchor?.call(type, textLineHeight) ??
      Offset(getHandleSize(textLineHeight).width / 2, 0);

  /// Plain handles in the field's caret colour
  /// ([DefaultSelectionStyle.cursorColor]), shaped and placed as
  /// `TextField`'s on [platform]: a drop on Android and Fuchsia, a bar
  /// with a dot on iOS (where a handle takes no tap, and the caret's is an
  /// empty box that still takes a drag), none on macOS, Windows and Linux,
  /// where a pointer selects.
  static TextSelectionControls platform(TargetPlatform platform) =>
      switch (platform) {
        TargetPlatform.android || TargetPlatform.fuchsia => _dropHandles,
        TargetPlatform.iOS => _barHandles,
        TargetPlatform.macOS ||
        TargetPlatform.linux ||
        TargetPlatform.windows => _noHandles,
      };
}

// Material's handle: a circle with its top-start quarter squared off.
const double _dropSize = 22.0;

final RawTextSelectionControls _dropHandles = RawTextSelectionControls(
  handleSize: (lineHeight) => const Size.square(_dropSize),
  handleAnchor: (type, lineHeight) => switch (type) {
    TextSelectionHandleType.collapsed => const Offset(_dropSize / 2, -4),
    TextSelectionHandleType.left => const Offset(_dropSize, 0),
    TextSelectionHandleType.right => Offset.zero,
  },
  handleBuilder: (context, type, lineHeight) {
    final Widget drop = CustomPaint(
      painter: _DropPainter(_handleColor(context)),
    );
    // The drop points to 10:30; turn it to point up-right, up-left or up.
    return switch (type) {
      TextSelectionHandleType.left => Transform.rotate(
        angle: math.pi / 2.0,
        child: drop,
      ),
      TextSelectionHandleType.right => drop,
      TextSelectionHandleType.collapsed => Transform.rotate(
        angle: math.pi / 4.0,
        child: drop,
      ),
    };
  },
);

Color _handleColor(BuildContext context) =>
    DefaultSelectionStyle.of(context).cursorColor ?? const Color(0xFF000000);

class _DropPainter extends CustomPainter {
  const _DropPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final radius = size.width / 2.0;
    final circle = Rect.fromCircle(
      center: Offset(radius, radius),
      radius: radius,
    );
    final point = Rect.fromLTWH(0.0, 0.0, radius, radius);
    canvas.drawPath(
      Path()
        ..addOval(circle)
        ..addRect(point),
      paint,
    );
  }

  @override
  bool shouldRepaint(_DropPainter oldDelegate) => color != oldDelegate.color;
}

// Cupertino's handle: a bar the line's height with a dot on its end.
const double _barOverlap = 1.5;
const double _barDotRadius = 6;

Size _barSize(double lineHeight) =>
    Size(_barDotRadius * 2, lineHeight + _barDotRadius * 2 - _barOverlap);

final RawTextSelectionControls _barHandles = _UntappableHandles(
  handleSize: _barSize,
  handleAnchor: (type, lineHeight) {
    final size = _barSize(lineHeight);
    return switch (type) {
      // The dot is at the top of the start handle; its anchor is at the
      // bottom of the line.
      TextSelectionHandleType.left => Offset(size.width / 2, size.height),
      // The end handle is turned over; its anchor is near the top of the
      // dot, for a slight overlap.
      TextSelectionHandleType.right => Offset(
        size.width / 2,
        size.height - 2 * _barDotRadius + _barOverlap,
      ),
      // The caret's (empty) handle is centred on the line.
      TextSelectionHandleType.collapsed => Offset(
        size.width / 2,
        lineHeight + (size.height - lineHeight) / 2,
      ),
    };
  },
  handleBuilder: (context, type, lineHeight) {
    final Widget bar = CustomPaint(painter: _BarPainter(_handleColor(context)));
    return switch (type) {
      TextSelectionHandleType.left => bar,
      TextSelectionHandleType.right => RotatedBox(quarterTurns: 2, child: bar),
      // An empty box, so the caret can still be dragged.
      TextSelectionHandleType.collapsed => const SizedBox.expand(),
    };
  },
);

// iOS's handles take no tap.
class _UntappableHandles extends RawTextSelectionControls {
  _UntappableHandles({
    required super.handleBuilder,
    required super.handleSize,
    super.handleAnchor,
  });

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) => super.buildHandle(context, type, textLineHeight);
}

class _BarPainter extends CustomPainter {
  const _BarPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const halfStrokeWidth = 1.0;
    final circle = Rect.fromCircle(
      center: const Offset(_barDotRadius, _barDotRadius),
      radius: _barDotRadius,
    );
    final line = Rect.fromPoints(
      const Offset(
        _barDotRadius - halfStrokeWidth,
        2 * _barDotRadius - _barOverlap,
      ),
      Offset(_barDotRadius + halfStrokeWidth, size.height),
    );
    canvas.drawPath(
      Path()
        ..addOval(circle)
        // The line slightly overlaps the circle.
        ..addRect(line),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BarPainter oldDelegate) => color != oldDelegate.color;
}

final RawTextSelectionControls _noHandles = RawTextSelectionControls(
  handleSize: (lineHeight) => Size.zero,
  handleAnchor: (type, lineHeight) => Offset.zero,
  handleBuilder: (context, type, lineHeight) => const SizedBox.shrink(),
);

// A handle that takes [onTap]'s tap anywhere in the circle round its box: a
// handle the builder turns (Material's drop turns 45° for the caret) draws
// past its box, and a tap on what it draws counts, as on TextField's handle.
class _HandleHitArea extends SingleChildRenderObjectWidget {
  const _HandleHitArea({required this.onTap, required super.child});

  final VoidCallback? onTap;

  @override
  _RenderHandleHitArea createRenderObject(BuildContext context) =>
      _RenderHandleHitArea(onTap);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHandleHitArea renderObject,
  ) {
    renderObject.onTap = onTap;
  }
}

class _RenderHandleHitArea extends RenderProxyBox {
  _RenderHandleHitArea(this._onTap);

  VoidCallback? _onTap;
  set onTap(VoidCallback? value) {
    _onTap = value;
    _tap?.onTap = value;
  }

  TapGestureRecognizer? _tap;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (_onTap == null) return super.hitTest(result, position: position);
    final radius = Offset(size.width, size.height).distance / 2;
    if ((position - size.center(Offset.zero)).distance > radius) return false;
    final hitChild = hitTestChildren(result, position: position);
    result.add(BoxHitTestEntry(this, position));
    return hitChild;
  }

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (event is PointerDownEvent && _onTap != null) {
      (_tap ??= TapGestureRecognizer(
        debugOwner: this,
      )..onTap = _onTap).addPointer(event);
    }
  }

  @override
  void dispose() {
    _tap?.dispose();
    super.dispose();
  }
}

/// One entry of a [RawTextSelectionMenu], in the words of
/// [RawWidgetsLocalizations].
///
/// {@category Forms & fields}
@immutable
class RawTextSelectionMenuItem {
  /// An entry labelled [label] doing [onPressed].
  const RawTextSelectionMenuItem({
    required this.label,
    required this.onPressed,
    required this.type,
  });

  /// What the entry says.
  final String label;

  /// What it does; null: it is shown disabled (iOS's "No Replacements
  /// Found").
  final VoidCallback? onPressed;

  /// Which entry it is: cut, copy, paste, a spell check suggestion
  /// ([ContextMenuButtonType.custom])...
  final ContextMenuButtonType type;
}

/// How a [RawTextSelectionMenu] stands.
///
/// {@category Forms & fields}
enum RawTextSelectionMenuLayout {
  /// A row over the selection, or under it where there is no room above: on
  /// Android, iOS and Fuchsia.
  bar,

  /// A column at the pointer: on macOS, Windows and Linux. A spell check
  /// menu under a word on Android stands as one too.
  list,
}

/// What a [RawTextSelectionMenu]'s builder lays out.
///
/// {@category Forms & fields}
@immutable
class RawTextSelectionMenuDetails {
  /// A menu of [items] standing as [layout] says.
  const RawTextSelectionMenuDetails({
    required this.items,
    required this.layout,
  });

  /// The entries, in order.
  final List<RawTextSelectionMenuItem> items;

  /// How the menu stands: lay a bar out as a row, a list as a column.
  final RawTextSelectionMenuLayout layout;
}

/// Lays out a [RawTextSelectionMenu]'s entries.
///
/// {@category Forms & fields}
typedef RawTextSelectionMenuBuilder = Widget Function(
  BuildContext context,
  RawTextSelectionMenuDetails menu,
);

/// The menu over a selection, placed as `TextField` places its own: on a
/// phone or tablet a bar above the selection (below it where there is no
/// room above, clear of the screen's padding), on a desktop a list at the
/// pointer. The design system draws it in [builder]; a bar with more
/// entries than fit in a phone's width can page them with
/// [RawTextSelectionMenuBar], as Cupertino's toolbar does.
///
/// ```dart
/// RawTextField(
///   contextMenuBuilder: (context, editableTextState) =>
///       RawTextSelectionMenu.editable(
///         context,
///         editableTextState,
///         builder: (context, menu) => Row(
///           mainAxisSize: MainAxisSize.min,
///           children: [
///             for (final item in menu.items)
///               GestureDetector(
///                 onTap: item.onPressed,
///                 child: Text(item.label),
///               ),
///           ],
///         ),
///       ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawTextSelectionMenu extends StatelessWidget {
  /// A menu of [buttonItems] at [anchors].
  const RawTextSelectionMenu({
    super.key,
    required this.anchors,
    required this.buttonItems,
    required this.builder,
    this.layout,
  });

  /// Where the selection is ([EditableTextState.contextMenuAnchors]).
  final TextSelectionToolbarAnchors anchors;

  /// The entries ([EditableTextState.contextMenuButtonItems]). With none,
  /// the menu shows nothing.
  final List<ContextMenuButtonItem> buttonItems;

  /// Draws the menu.
  final RawTextSelectionMenuBuilder builder;

  /// How the menu stands; null: the platform's ([RawPlatformScope.of]).
  final RawTextSelectionMenuLayout? layout;

  /// The menu for [editableTextState]'s selection: its entries, labelled, at
  /// its anchors, drawn by [builder]. For a field's
  /// `contextMenuBuilder`.
  static Widget editable(
    BuildContext context,
    EditableTextState editableTextState, {
    required RawTextSelectionMenuBuilder builder,
  }) => RawTextSelectionMenu(
    anchors: editableTextState.contextMenuAnchors,
    buttonItems: editableTextState.contextMenuButtonItems,
    builder: builder,
  );

  /// What [item] says: its own label, else [RawWidgetsLocalizations]' word
  /// for its type ([RawWidgetsLocalizations.cutButtonLabel], ...); nothing
  /// for a custom entry with no label.
  static String labelOf(BuildContext context, ContextMenuButtonItem item) {
    if (item.label != null) return item.label!;
    final words = RawWidgetsLocalizations.of(context);
    return switch (item.type) {
      ContextMenuButtonType.cut => words.cutButtonLabel,
      ContextMenuButtonType.copy => words.copyButtonLabel,
      ContextMenuButtonType.paste => words.pasteButtonLabel,
      ContextMenuButtonType.selectAll => words.selectAllButtonLabel,
      ContextMenuButtonType.delete => words.deleteButtonTooltip,
      ContextMenuButtonType.lookUp => words.lookUpButtonLabel,
      ContextMenuButtonType.searchWeb => words.searchWebButtonLabel,
      ContextMenuButtonType.share => words.shareButtonLabel,
      ContextMenuButtonType.liveTextInput => words.scanTextButtonLabel,
      ContextMenuButtonType.custom => '',
    };
  }

  /// The entries of iOS's own edit menu ([SystemContextMenu]) for
  /// [editableTextState], as Flutter picks them, with Look Up, Search Web and
  /// Share in [RawWidgetsLocalizations]' words (iOS words Cut, Copy, Paste
  /// and Select All itself).
  static List<IOSSystemContextMenuItem> systemItems(
    BuildContext context,
    EditableTextState editableTextState,
  ) {
    final words = RawWidgetsLocalizations.of(context);
    return [
      for (final item in SystemContextMenu.getDefaultItems(editableTextState))
        switch (item) {
          IOSSystemContextMenuItemLookUp() => IOSSystemContextMenuItemLookUp(
            title: words.lookUpButtonLabel,
          ),
          IOSSystemContextMenuItemSearchWeb() =>
            IOSSystemContextMenuItemSearchWeb(
              title: words.searchWebButtonLabel,
            ),
          IOSSystemContextMenuItemShare() => IOSSystemContextMenuItemShare(
            title: words.shareButtonLabel,
          ),
          _ => item,
        },
    ];
  }

  /// The spell check menu's entries for the word at [editableTextState]'s
  /// caret, as `TextField`'s menus offer them: up to three suggestions,
  /// then Delete; on iOS and macOS the suggestions alone, or "No Replacements
  /// Found" (disabled) when there are none. Null off a misspelled word.
  static List<ContextMenuButtonItem>? spellCheckItems(
    BuildContext context,
    EditableTextState editableTextState,
  ) {
    final span = editableTextState.findSuggestionSpanAtCursorIndex(
      editableTextState.currentTextEditingValue.selection.baseOffset,
    );
    if (span == null) return null;
    final apple = _isApple(defaultTargetPlatform);
    if (apple && span.suggestions.isEmpty) {
      return [
        ContextMenuButtonItem(
          onPressed: null,
          label: RawWidgetsLocalizations.of(context)
              .noSpellCheckReplacementsLabel,
        ),
      ];
    }
    return [
      for (final suggestion in span.suggestions.take(3))
        ContextMenuButtonItem(
          onPressed: () {
            if (!editableTextState.mounted) return;
            _replaceText(
              editableTextState,
              suggestion,
              span.range,
              moveCaret: apple,
            );
          },
          label: suggestion,
        ),
      if (!apple)
        ContextMenuButtonItem(
          onPressed: () {
            if (!editableTextState.mounted) return;
            _replaceText(
              editableTextState,
              '',
              editableTextState.currentTextEditingValue.composing,
              moveCaret: false,
            );
          },
          type: ContextMenuButtonType.delete,
        ),
    ];
  }

  static void _replaceText(
    EditableTextState editableTextState,
    String text,
    TextRange replacementRange, {
    required bool moveCaret,
  }) {
    assert(
      !editableTextState.widget.readOnly &&
          !editableTextState.widget.obscureText,
    );
    var newValue = editableTextState.textEditingValue.replaced(
      replacementRange,
      text,
    );
    if (moveCaret) {
      newValue = newValue.copyWith(
        selection: TextSelection.collapsed(
          offset: replacementRange.start + text.length,
        ),
      );
    }
    editableTextState.userUpdateTextEditingValue(
      newValue,
      SelectionChangedCause.toolbar,
    );
    // Schedule a call to bringIntoView() after renderEditable updates.
    SchedulerBinding.instance.addPostFrameCallback((duration) {
      if (editableTextState.mounted) {
        editableTextState.bringIntoView(
          editableTextState.textEditingValue.selection.extent,
        );
      }
    }, debugLabel: 'RawTextSelectionMenu.bringIntoView');
    editableTextState.hideToolbar();
  }

  /// The spell check menu for [editableTextState], drawn by [builder] and
  /// placed as `TextField`'s: a bar at the selection on iOS and macOS, a
  /// list under the word elsewhere. Nothing off a misspelled word. For
  /// `SpellCheckConfiguration.spellCheckSuggestionsToolbarBuilder`.
  static Widget spellCheck(
    BuildContext context,
    EditableTextState editableTextState, {
    required RawTextSelectionMenuBuilder builder,
  }) {
    final buttonItems = spellCheckItems(context, editableTextState);
    if (buttonItems == null || buttonItems.isEmpty) {
      return const SizedBox.shrink();
    }
    final anchors = editableTextState.contextMenuAnchors;
    if (_isApple(defaultTargetPlatform)) {
      return RawTextSelectionMenu(
        anchors: anchors,
        buttonItems: buttonItems,
        builder: builder,
        layout: RawTextSelectionMenuLayout.bar,
      );
    }
    final items = _labelled(context, buttonItems);
    return _UnderWordPlacement(
      anchor: anchors.secondaryAnchor ?? anchors.primaryAnchor,
      child: builder(
        context,
        RawTextSelectionMenuDetails(
          items: items,
          layout: RawTextSelectionMenuLayout.list,
        ),
      ),
    );
  }

  /// [spellCheck] drawn by [defaultBuilder]:
  /// `RawTextField.inferSpellCheckConfiguration`'s menu.
  static Widget defaultSpellCheckMenuBuilder(
    BuildContext context,
    EditableTextState editableTextState,
  ) => spellCheck(context, editableTextState, builder: defaultBuilder);

  /// A plain menu, so a field works before a design system draws its own:
  /// the entries in [DefaultTextStyle]'s font on a surface light or dark as
  /// the platform is ([MediaQuery.platformBrightnessOf]), each at least the
  /// tap target ([RawTapTargets]), a disabled one dimmed. Its bar pages
  /// what doesn't fit ([RawTextSelectionMenuBar]).
  static Widget defaultBuilder(
    BuildContext context,
    RawTextSelectionMenuDetails menu,
  ) => _PlainMenu(menu: menu);

  static List<RawTextSelectionMenuItem> _labelled(
    BuildContext context,
    List<ContextMenuButtonItem> buttonItems,
  ) => [
    for (final item in buttonItems)
      RawTextSelectionMenuItem(
        label: labelOf(context, item),
        onPressed: item.onPressed,
        type: item.type,
      ),
  ];

  @override
  Widget build(BuildContext context) {
    if (buttonItems.isEmpty) return const SizedBox.shrink();
    final platform = RawPlatformScope.of(context);
    final layout =
        this.layout ??
        switch (platform) {
          TargetPlatform.android ||
          TargetPlatform.fuchsia ||
          TargetPlatform.iOS => RawTextSelectionMenuLayout.bar,
          TargetPlatform.macOS ||
          TargetPlatform.linux ||
          TargetPlatform.windows => RawTextSelectionMenuLayout.list,
        };
    final menu = builder(
      context,
      RawTextSelectionMenuDetails(
        items: _labelled(context, buttonItems),
        layout: layout,
      ),
    );
    return switch (layout) {
      RawTextSelectionMenuLayout.bar => _BarPlacement(
        anchorAbove: anchors.primaryAnchor,
        anchorBelow: anchors.secondaryAnchor ?? anchors.primaryAnchor,
        apple: platform == TargetPlatform.iOS,
        child: menu,
      ),
      RawTextSelectionMenuLayout.list => _ListPlacement(
        anchor: anchors.primaryAnchor,
        child: menu,
      ),
    };
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextSelectionToolbarAnchors>('anchors', anchors),
      )
      ..add(IterableProperty<ContextMenuButtonItem>('buttonItems', buttonItems))
      ..add(
        ObjectFlagProperty<RawTextSelectionMenuBuilder>.has('builder', builder),
      )
      ..add(
        EnumProperty<RawTextSelectionMenuLayout>(
          'layout',
          layout,
          defaultValue: null,
        ),
      );
  }
}

bool _isApple(TargetPlatform platform) => switch (platform) {
  TargetPlatform.iOS || TargetPlatform.macOS => true,
  _ => false,
};

// Between the menu and the screen's edges, as Flutter's toolbars keep.
const double _screenPadding = 8.0;

// Between the menu and the selection: above it, and below it (Material's
// below clears the handles, 22 less 2).
const double _contentDistance = 8.0;
const double _contentDistanceBelow = 20.0;

// How close iOS's bar comes to the screen's sides.
const double _appleSidePadding = 26.0;

// A bar above the selection where it fits, else below it: Material's
// TextSelectionToolbar, or on iOS CupertinoTextSelectionToolbar.
class _BarPlacement extends StatelessWidget {
  const _BarPlacement({
    required this.anchorAbove,
    required this.anchorBelow,
    required this.apple,
    required this.child,
  });

  final Offset anchorAbove;
  final Offset anchorBelow;
  final bool apple;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final paddingAbove = padding.top + _screenPadding;
    var above = anchorAbove - const Offset(0, _contentDistance);
    var below =
        anchorBelow +
        Offset(0, apple ? _contentDistance : _contentDistanceBelow);
    if (apple) {
      final width = MediaQuery.widthOf(context);
      double side(double x) => clampDouble(
        x,
        _appleSidePadding + padding.left,
        width - padding.right - _appleSidePadding,
      );
      above = Offset(side(above.dx), above.dy);
      below = Offset(side(below.dx), below.dy);
    }
    final local = Offset(_screenPadding, paddingAbove);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        _screenPadding,
        paddingAbove,
        _screenPadding,
        _screenPadding,
      ),
      child: CustomSingleChildLayout(
        delegate: _BarLayout(
          anchorAbove: above - local,
          anchorBelow: below - local,
          // Material keeps the bar a further distance from the top.
          room: apple ? 0 : _contentDistance,
        ),
        child: child,
      ),
    );
  }
}

class _BarLayout extends SingleChildLayoutDelegate {
  _BarLayout({
    required this.anchorAbove,
    required this.anchorBelow,
    required this.room,
  });

  final Offset anchorAbove;
  final Offset anchorBelow;
  final double room;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final roomAbove = anchorAbove.dy - room;
    final roomBelow = size.height - anchorBelow.dy;
    // Above the selection where it fits, else below it where it fits. Where
    // neither side has room (a short view, a large text size), the side with
    // more, moved in as far as it must to stay inside the overlay.
    final above =
        roomAbove >= childSize.height ||
        (roomBelow < childSize.height && roomAbove > roomBelow);
    final anchor = above ? anchorAbove : anchorBelow;
    return Offset(
      TextSelectionToolbarLayoutDelegate.centerOn(
        anchor.dx,
        childSize.width,
        size.width,
      ),
      clampDouble(
        above ? anchor.dy - childSize.height : anchor.dy,
        0,
        math.max(0.0, size.height - childSize.height),
      ),
    );
  }

  @override
  bool shouldRelayout(_BarLayout oldDelegate) =>
      anchorAbove != oldDelegate.anchorAbove ||
      anchorBelow != oldDelegate.anchorBelow ||
      room != oldDelegate.room;
}

// A list at the pointer, as Flutter's desktop toolbars stand.
class _ListPlacement extends StatelessWidget {
  const _ListPlacement({required this.anchor, required this.child});

  final Offset anchor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final paddingAbove = MediaQuery.paddingOf(context).top + _screenPadding;
    final local = Offset(_screenPadding, paddingAbove);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        _screenPadding,
        paddingAbove,
        _screenPadding,
        _screenPadding,
      ),
      child: CustomSingleChildLayout(
        delegate: DesktopTextSelectionToolbarLayoutDelegate(
          anchor: anchor - local,
        ),
        child: child,
      ),
    );
  }
}

// A list under the word, moved up as far as it must to stay on the screen,
// clear of the keyboard: Material's spell check menu.
class _UnderWordPlacement extends StatelessWidget {
  const _UnderWordPlacement({required this.anchor, required this.child});

  final Offset anchor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final paddingAbove = media.padding.top + _screenPadding;
    final local = Offset(_screenPadding, paddingAbove);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        _screenPadding,
        paddingAbove,
        _screenPadding,
        _screenPadding + media.viewInsets.bottom,
      ),
      child: CustomSingleChildLayout(
        delegate: _UnderWordLayout(anchor - local),
        child: child,
      ),
    );
  }
}

class _UnderWordLayout extends SingleChildLayoutDelegate {
  _UnderWordLayout(this.anchor);

  final Offset anchor;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    TextSelectionToolbarLayoutDelegate.centerOn(
      anchor.dx,
      childSize.width,
      size.width,
    ),
    anchor.dy + childSize.height > size.height
        ? size.height - childSize.height
        : anchor.dy,
  );

  @override
  bool shouldRelayout(_UnderWordLayout oldDelegate) =>
      anchor != oldDelegate.anchor;
}

// The plain menu: a rounded surface of plain entries.
class _PlainMenu extends StatelessWidget {
  const _PlainMenu({required this.menu});

  final RawTextSelectionMenuDetails menu;

  @override
  Widget build(BuildContext context) {
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final surface = dark ? const Color(0xFF2C2C2E) : const Color(0xFFFFFFFF);
    final text = dark ? const Color(0xFFFFFFFF) : const Color(0xFF1C1B1F);
    final target = RawTapTargets.of(context).sizeOn();
    final bar = menu.layout == RawTextSelectionMenuLayout.bar;
    final entries = [
      for (final item in menu.items)
        _PlainEntry(
          item: item,
          color: text,
          minSize: Size(bar ? target.width : 0, target.height),
          alignment: bar ? Alignment.center : AlignmentDirectional.centerStart,
        ),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        // A bar too wide for the screen pages its entries, as Cupertino's does
        // (Material's moves the rest behind a "more" button), so it stays a
        // row high and keeps its place above the selection.
        child: bar
            ? RawTextSelectionMenuBar(
                previousBuilder: (context, onPressed) => _PageButton(
                  forward: false,
                  color: text,
                  minSize: target,
                  onPressed: onPressed,
                ),
                nextBuilder: (context, onPressed) => _PageButton(
                  forward: true,
                  color: text,
                  minSize: target,
                  onPressed: onPressed,
                ),
                children: entries,
              )
            : IntrinsicWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: entries,
                ),
              ),
      ),
    );
  }
}

/// Builds a [RawTextSelectionMenuBar]'s control to the previous or the next
/// page; [onPressed] turns the page.
///
/// {@category Forms & fields}
typedef RawTextSelectionMenuBarControlBuilder = Widget Function(
  BuildContext context,
  VoidCallback onPressed,
);

/// A text selection menu's bar that shows as many of its [children] as fit
/// in its width and pages the rest, as Cupertino's toolbar does on iOS: a
/// control to the next page ends each page that has more after it, and a
/// control to the previous page starts each page after the first. A design
/// system gives the items and the two controls and draws the bar's frame
/// around it, as Cupertino's toolbar builder wraps its paged row.
///
/// Pages fill in order: a child joins the page while it fits beside the
/// controls the page shows (the next page's when more children follow). A
/// child too wide for a page of its own is given the page's room. Every
/// child and control takes the height of the tallest, so the bar keeps its
/// height from page to page. Only the page shown paints, takes taps and
/// reaches the semantics tree (and a test's finders, as an offstage widget
/// does not).
///
/// A page turns from the controls, from a horizontal fling (toward the
/// line's start for the next page, as on iOS, mirrored right to left), and
/// as the focus moves: Tab and Shift+Tab go through every child in order,
/// and through each control where it shows, and the bar turns to the page
/// of the child they reach. A control pressed by key that leaves with the
/// page it turns from hands the focus to the other control. A turn fades
/// the page out and the next in on [motion], the bar resizing on it too.
/// Other children (another count, or one that is not an update of the one
/// before it) start again at the first page.
///
/// ```dart
/// RawTextSelectionMenuBar(
///   previousBuilder: (context, onPressed) => RawButton(
///     onPressed: onPressed,
///     semanticLabel: RawWidgetsLocalizations.of(context).previousPageTooltip,
///     builder: (context, states, child) => child!,
///     child: const Text('‹'),
///   ),
///   nextBuilder: (context, onPressed) => RawButton(
///     onPressed: onPressed,
///     semanticLabel: RawWidgetsLocalizations.of(context).nextPageTooltip,
///     builder: (context, states, child) => child!,
///     child: const Text('›'),
///   ),
///   children: [
///     for (final word in ['Cut', 'Copy', 'Paste', 'Select All'])
///       RawButton(
///         onPressed: () {},
///         builder: (context, states, child) => child!,
///         child: Text(word),
///       ),
///   ],
/// )
/// ```
///
/// {@category Forms & fields}
class RawTextSelectionMenuBar extends StatefulWidget {
  /// A bar of [children] in pages, turned by the controls [previousBuilder]
  /// and [nextBuilder] build.
  const RawTextSelectionMenuBar({
    super.key,
    required this.previousBuilder,
    required this.nextBuilder,
    this.motion,
    required this.children,
  });

  /// The items, in order: often a button for each of the menu's
  /// [RawTextSelectionMenuItem]s.
  final List<Widget> children;

  /// Builds the control to the previous page, shown on each page after the
  /// first. [RawWidgetsLocalizations.previousPageTooltip] is its name.
  final RawTextSelectionMenuBarControlBuilder previousBuilder;

  /// Builds the control to the next page, shown on each page before the
  /// last. [RawWidgetsLocalizations.nextPageTooltip] is its name.
  final RawTextSelectionMenuBarControlBuilder nextBuilder;

  /// How a page turns: the page fades out and the next fades in, and the
  /// bar resizes. Null: Cupertino's toolbar's, 125 ms on [Curves.decelerate].
  /// Reduced motion, and a [RawMotionScope], apply as to every part.
  final RawMotion? motion;

  static const RawMotion _cupertino = RawMotion.timed(
    duration: Duration(milliseconds: 125),
    curve: Curves.decelerate,
  );

  @override
  State<RawTextSelectionMenuBar> createState() =>
      _RawTextSelectionMenuBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<RawTextSelectionMenuBarControlBuilder>.has(
          'previousBuilder',
          previousBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawTextSelectionMenuBarControlBuilder>.has(
          'nextBuilder',
          nextBuilder,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      );
  }
}

class _RawTextSelectionMenuBarState extends State<RawTextSelectionMenuBar>
    with SingleTickerProviderStateMixin {
  // The page shown, and the one a turn under way goes to.
  int _page = 0;
  int? _target;

  // The child each page starts with, as the last layout found them.
  List<int> _starts = const [0];

  // Around each control: whether it holds the focus, and where to put it.
  final FocusNode _previous = FocusNode(
    debugLabel: 'RawTextSelectionMenuBar previous',
    canRequestFocus: false,
    skipTraversal: true,
  );
  final FocusNode _next = FocusNode(
    debugLabel: 'RawTextSelectionMenuBar next',
    canRequestFocus: false,
    skipTraversal: true,
  );

  // The control the focus goes to once the turn under way has shown its
  // page: the focused control that pressed it leaves.
  FocusNode? _handOff;

  late final AnimationController _fade = AnimationController(
    vsync: this,
    value: 1,
  )..addStatusListener(_faded);

  RawMotionMode _mode = RawMotionMode.full;

  RawMotion get _motion => widget.motion ?? RawTextSelectionMenuBar._cupertino;

  int get _last => _starts.length - 1;

  @override
  void didUpdateWidget(RawTextSelectionMenuBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_same(oldWidget.children, widget.children)) {
      _page = 0;
      _target = null;
      _handOff = null;
      _fade.value = 1;
    }
  }

  static bool _same(List<Widget> a, List<Widget> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!Widget.canUpdate(a[i], b[i])) return false;
    }
    return true;
  }

  @override
  void dispose() {
    _fade.dispose();
    _previous.dispose();
    _next.dispose();
    super.dispose();
  }

  // From the layout: where the pages start. The controls' focus and order
  // follow them, so the bar builds again after this frame when they move.
  void _laidOut(List<int> starts) {
    if (listEquals(starts, _starts)) return;
    _starts = starts;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _page = math.min(_page, _last);
        if (_target case final target? when target > _last) _target = _last;
      });
    });
  }

  void _turnTo(int page) {
    final to = page.clamp(0, _last);
    if (to == (_target ?? _page)) return;
    _target = to;
    if (!_fade.isDismissed) {
      _motion.drive(_fade, 0, mode: _mode, effects: true);
    }
    // At rest out already, or out at once (no motion): a controller that
    // lands there reports no status when it never reported coming in.
    if (_fade.isDismissed && _target != null) _show();
  }

  void _press(int by) {
    final to = ((_target ?? _page) + by).clamp(0, _last);
    final leaves = by > 0 ? to == _last : to == 0;
    if (leaves && (by > 0 ? _next : _previous).hasFocus) {
      _handOff = by > 0 ? _previous : _next;
    }
    _turnTo(to);
  }

  // The bar turns to the page of the child the focus reaches.
  void _follow(int index) {
    var page = 0;
    while (page < _last && _starts[page + 1] <= index) {
      page++;
    }
    _turnTo(page);
  }

  void _faded(AnimationStatus status) {
    if (status.isDismissed && _target != null) _show();
  }

  void _show() {
    setState(() {
      _page = _target!;
      _target = null;
    });
    _motion.drive(_fade, 1, mode: _mode, effects: true);
    final handOff = _handOff;
    _handOff = null;
    if (handOff == null) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) handOff.traversalDescendants.firstOrNull?.requestFocus();
    });
  }

  Widget _control(
    FocusNode node, {
    required bool shown,
    required double order,
    required Widget child,
  }) => FocusTraversalOrder(
    order: NumericFocusOrder(order),
    child: ExcludeFocus(
      excluding: !shown,
      child: Focus(focusNode: node, includeSemantics: false, child: child),
    ),
  );

  @override
  Widget build(BuildContext context) {
    _mode = RawMotionScope.of(context);
    final textDirection = Directionality.of(context);
    final children = widget.children;
    final page = math.min(_page, _last);
    final end = page < _last ? _starts[page + 1] : children.length;
    final duration = RawMotion.durationOf(_motion, mode: _mode);
    final row = GestureDetector(
      // A screen reader turns the page from the controls: a fling's
      // scroll actions would reach it with no direction to turn.
      excludeFromSemantics: true,
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity == 0) return;
        // Toward the line's end: back a page, as on iOS.
        final towardEnd =
            (velocity > 0) == (textDirection == TextDirection.ltr);
        _turnTo((_target ?? _page) + (towardEnd ? -1 : 1));
      },
      // Tab runs along the row as if every page stood in it: the
      // children in order, each control where its page puts it.
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: _PagedRow(
          page: page,
          textDirection: textDirection,
          onLayout: _laidOut,
          children: [
            _control(
              _previous,
              shown: page > 0,
              order: _starts[page] - 0.5,
              child: widget.previousBuilder(context, () => _press(-1)),
            ),
            for (var i = 0; i < children.length; i++)
              FocusTraversalOrder(
                key: switch (children[i].key) {
                  final key? => ValueKey<Key>(key),
                  null => null,
                },
                order: NumericFocusOrder(i.toDouble()),
                child: Focus(
                  canRequestFocus: false,
                  skipTraversal: true,
                  includeSemantics: false,
                  onFocusChange: (focused) {
                    if (focused) _follow(i);
                  },
                  child: children[i],
                ),
              ),
            _control(
              _next,
              shown: page < _last,
              order: end - 0.5,
              child: widget.nextBuilder(context, () => _press(1)),
            ),
          ],
        ),
      ),
    );
    return FadeTransition(
      opacity: _fade,
      // With no time to take (motion off), the bar takes its new size at
      // once: an AnimatedSize of no duration may not lay out.
      child: duration == Duration.zero
          ? row
          : AnimatedSize(
              duration: duration,
              curve: RawMotion.curveOf(_motion, mode: _mode),
              child: row,
            ),
    );
  }
}

// The plain menu's page control: a chevron to the line's end or its start.
class _PageButton extends StatelessWidget {
  const _PageButton({
    required this.forward,
    required this.color,
    required this.minSize,
    required this.onPressed,
  });

  final bool forward;
  final Color color;
  final Size minSize;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return RawButton(
      onPressed: onPressed,
      minimumSize: Size(math.min(minSize.width, 36), minSize.height),
      mouseCursor: SystemMouseCursors.basic,
      semanticLabel: forward
          ? words.nextPageTooltip
          : words.previousPageTooltip,
      builder: (context, states, child) => ColoredBox(
        color: states.contains(WidgetState.pressed)
            ? color.withValues(alpha: 0.1)
            : states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.focused)
            ? color.withValues(alpha: 0.08)
            : const Color(0x00000000),
        child: child,
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: CustomPaint(
          size: const Size(8, 14),
          painter: _ChevronPainter(
            color: color,
            // Forward points to the end of the line: right, or left in RTL.
            right: forward == (Directionality.of(context) == TextDirection.ltr),
          ),
        ),
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter({required this.color, required this.right});

  final Color color;
  final bool right;

  @override
  void paint(Canvas canvas, Size size) {
    final (tip, tail) = right ? (size.width, 0.0) : (0.0, size.width);
    canvas.drawPath(
      Path()
        ..moveTo(tail, 0)
        ..lineTo(tip, size.height / 2)
        ..lineTo(tail, size.height),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter oldDelegate) =>
      color != oldDelegate.color || right != oldDelegate.right;
}

// Lays out a page of children in a row: its children are the previous
// control, the items, then the next control. Pages fill greedily: an item
// starts a new page when it, and the next control after it if more follow,
// would overflow.
class _PagedRow extends MultiChildRenderObjectWidget {
  const _PagedRow({
    required this.page,
    required this.textDirection,
    required this.onLayout,
    required super.children,
  });

  final int page;
  final TextDirection textDirection;
  final ValueChanged<List<int>> onLayout;

  @override
  MultiChildRenderObjectElement createElement() => _PagedRowElement(this);

  @override
  _RenderPagedRow createRenderObject(BuildContext context) => _RenderPagedRow(
    page: page,
    textDirection: textDirection,
    onLayout: onLayout,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderPagedRow renderObject) {
    renderObject
      ..page = page
      ..textDirection = textDirection
      ..onLayout = onLayout;
  }
}

// Only the page shown is onstage, as Cupertino's toolbar keeps its other
// pages from a test's finders.
class _PagedRowElement extends MultiChildRenderObjectElement {
  _PagedRowElement(_PagedRow super.widget);

  @override
  void debugVisitOnstageChildren(ElementVisitor visitor) {
    visitChildren((child) {
      final data = child.renderObject?.parentData;
      if (data is _PagedRowParentData && data.shown) visitor(child);
    });
  }
}

class _PagedRowParentData extends ContainerBoxParentData<RenderBox> {
  bool shown = false;
}

class _RenderPagedRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PagedRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PagedRowParentData> {
  _RenderPagedRow({
    required this._page,
    required this._textDirection,
    required this.onLayout,
  });

  int _page;
  set page(int value) {
    if (value == _page) return;
    _page = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  ValueChanged<List<int>> onLayout;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PagedRowParentData) {
      child.parentData = _PagedRowParentData();
    }
  }

  // The pages under [constraints], from each child's size there: the item
  // each starts with, each item's width, the controls' widths, the page
  // shown and the bar's size.
  ({
    List<RenderBox> items,
    List<double> widths,
    List<int> starts,
    double previous,
    double next,
    int page,
    Size size,
  })?
  _plan(BoxConstraints constraints, ChildLayouter layoutChild) {
    final items = getChildrenAsList();
    if (items.length < 3) return null;
    final previous = items.removeAt(0);
    final next = items.removeLast();
    final loose = BoxConstraints(
      maxWidth: constraints.maxWidth,
      maxHeight: constraints.maxHeight,
    );
    final back = layoutChild(previous, loose);
    final forward = layoutChild(next, loose);
    var height = math.max(back.height, forward.height);
    final widths = <double>[];
    final starts = <int>[0];
    var x = 0.0;
    for (var i = 0; i < items.length; i++) {
      var size = layoutChild(items[i], loose);
      final trail = i < items.length - 1 ? forward.width : 0.0;
      double lead() => starts.length > 1 ? back.width : 0.0;
      if (i != starts.last &&
          lead() + x + size.width + trail > constraints.maxWidth) {
        starts.add(i);
        x = 0;
      }
      // A child too wide for a page of its own: the page's room.
      final room = math.max(0.0, constraints.maxWidth - lead() - trail);
      if (i == starts.last && size.width > room) {
        size = layoutChild(items[i], loose.copyWith(maxWidth: room));
      }
      widths.add(size.width);
      height = math.max(height, size.height);
      x += size.width;
    }
    final page = _page.clamp(0, starts.length - 1);
    final end = page < starts.length - 1 ? starts[page + 1] : items.length;
    var width = 0.0;
    if (page > 0) width += back.width;
    for (var i = starts[page]; i < end; i++) {
      width += widths[i];
    }
    if (page < starts.length - 1) width += forward.width;
    return (
      items: items,
      widths: widths,
      starts: starts,
      previous: back.width,
      next: forward.width,
      page: page,
      size: constraints.constrain(Size(width, height)),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _plan(constraints, ChildLayoutHelper.dryLayoutChild)?.size ??
      constraints.smallest;

  @override
  void performLayout() {
    final plan = _plan(constraints, ChildLayoutHelper.layoutChild);
    var child = firstChild;
    while (child != null) {
      final data = child.parentData! as _PagedRowParentData;
      data.shown = false;
      child = data.nextSibling;
    }
    if (plan == null) {
      size = constraints.smallest;
      return;
    }
    onLayout(plan.starts);
    size = plan.size;
    final pages = plan.starts.length;
    final rtl = _textDirection == TextDirection.rtl;
    void place(RenderBox child, double x, double width, bool shown) {
      child.layout(BoxConstraints.tightFor(width: width, height: size.height));
      (child.parentData! as _PagedRowParentData)
        ..shown = shown
        ..offset = Offset(rtl ? size.width - x - width : x, 0);
    }

    // Each page as wide as its children and the controls it shows.
    double widthOf(int page) {
      final end = page < pages - 1 ? plan.starts[page + 1] : plan.items.length;
      var width = page > 0 ? plan.previous : 0.0;
      if (page < pages - 1) width += plan.next;
      for (var i = plan.starts[page]; i < end; i++) {
        width += plan.widths[i];
      }
      return width;
    }

    // The other pages stand beside the one shown, before it or after it, so
    // the focus moves between their children as along one row.
    final origins = List<double>.filled(pages, 0);
    for (var page = plan.page + 1; page < pages; page++) {
      origins[page] =
          origins[page - 1] +
          (page - 1 == plan.page ? size.width : widthOf(page - 1));
    }
    for (var page = plan.page - 1; page >= 0; page--) {
      origins[page] = origins[page + 1] - widthOf(page);
    }
    for (var page = 0; page < pages; page++) {
      final end = page < pages - 1 ? plan.starts[page + 1] : plan.items.length;
      var x = origins[page] + (page > 0 ? plan.previous : 0.0);
      for (var i = plan.starts[page]; i < end; i++) {
        place(plan.items[i], x, plan.widths[i], page == plan.page);
        x += plan.widths[i];
      }
    }
    place(firstChild!, 0, plan.previous, plan.page > 0);
    place(lastChild!, size.width - plan.next, plan.next, plan.page < pages - 1);
  }

  // Without paging: every item in one row.
  double _items(double Function(RenderBox child) measure, bool sum) {
    final children = getChildrenAsList();
    if (children.length < 3) return 0;
    var result = 0.0;
    for (final child in children.sublist(1, children.length - 1)) {
      result = sum ? result + measure(child) : math.max(result, measure(child));
    }
    return result;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _items((child) => child.getMinIntrinsicWidth(height), false);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _items((child) => child.getMaxIntrinsicWidth(height), true);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _items((child) => child.getMinIntrinsicHeight(double.infinity), false);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _items((child) => child.getMaxIntrinsicHeight(double.infinity), false);

  @override
  void paint(PaintingContext context, Offset offset) {
    var child = firstChild;
    while (child != null) {
      final data = child.parentData! as _PagedRowParentData;
      if (data.shown) context.paintChild(child, offset + data.offset);
      child = data.nextSibling;
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    var child = lastChild;
    while (child != null) {
      final data = child.parentData! as _PagedRowParentData;
      if (data.shown &&
          result.addWithPaintOffset(
            offset: data.offset,
            position: position,
            hitTest: (result, transformed) =>
                child!.hitTest(result, position: transformed),
          )) {
        return true;
      }
      child = data.previousSibling;
    }
    return false;
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    var child = firstChild;
    while (child != null) {
      final data = child.parentData! as _PagedRowParentData;
      if (data.shown) visitor(child);
      child = data.nextSibling;
    }
  }
}

class _PlainEntry extends StatelessWidget {
  const _PlainEntry({
    required this.item,
    required this.color,
    required this.minSize,
    required this.alignment,
  });

  final RawTextSelectionMenuItem item;
  final Color color;
  final Size minSize;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final enabled = item.onPressed != null;
    // A button as the menus' own are (Material's TextButton, Cupertino's
    // desktop row): it takes focus, and a key presses it, as a tap does.
    return RawButton(
      onPressed: item.onPressed,
      minimumSize: minSize,
      // The pointer keeps its arrow over the menu, as over Material's.
      mouseCursor: SystemMouseCursors.basic,
      builder: (context, states, child) => ColoredBox(
        color: switch (states) {
          _ when states.contains(WidgetState.pressed) => color.withValues(
            alpha: 0.1,
          ),
          _
              when states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.focused) =>
            color.withValues(alpha: 0.08),
          _ => const Color(0x00000000),
        },
        child: child,
      ),
      child: Align(
        alignment: alignment,
        widthFactor: 1,
        heightFactor: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            item.label,
            style: DefaultTextStyle.of(context).style.copyWith(
              color: enabled ? color : color.withValues(alpha: 0.38),
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

/// A lens over the text under a drag, placed and moved as the platform's
/// own, the platform its field presents ([RawPlatformScope.of]): on Android
/// as Material's `TextMagnifier` (kept over the line and
/// within it, a move to another line taking 70 ms, the focal point shifted
/// at the field's edges), on iOS as `CupertinoTextMagnifier` (it follows
/// the touch above the line, fades in and out with [controller], and leaves
/// as the drag goes 48 pixels below the line). For a
/// [TextMagnifierConfiguration]'s builder.
///
/// ```dart
/// TextMagnifierConfiguration(
///   magnifierBuilder: (context, controller, magnifierInfo) =>
///       RawTextMagnifier(
///         magnifierInfo: magnifierInfo,
///         controller: controller,
///       ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawTextMagnifier extends StatefulWidget {
  /// A lens over the drag [magnifierInfo] tells of.
  const RawTextMagnifier({
    super.key,
    required this.magnifierInfo,
    this.controller,
    this.size,
    this.magnificationScale,
    this.decoration,
    this.filterQuality = FilterQuality.high,
  });

  /// Where the drag is, from the configuration's builder.
  final ValueNotifier<MagnifierInfo> magnifierInfo;

  /// Shows and hides the lens, from the configuration's builder; the iOS
  /// lens fades in and out with it.
  final MagnifierController? controller;

  /// The lens's size; null: the platform's (77.37 by 37.9 on Android, 80 by
  /// 47.5 on iOS).
  final Size? size;

  /// How much the lens enlarges; null: the platform's (1.25 on Android, 1
  /// on iOS).
  final double? magnificationScale;

  /// The lens's shape, border and shadows; null: the platform's, its iOS
  /// border in the caret colour ([DefaultSelectionStyle.cursorColor]).
  final MagnifierDecoration? decoration;

  /// How the lens samples what it enlarges: [FilterQuality.high], Flutter's
  /// [RawMagnifier]'s, smooths it; [FilterQuality.none] keeps each pixel a
  /// sharp square, for a pixel-art lens.
  final FilterQuality filterQuality;

  @override
  State<RawTextMagnifier> createState() => _RawTextMagnifierState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ValueNotifier<MagnifierInfo>>(
          'magnifierInfo',
          magnifierInfo,
        ),
      )
      ..add(
        DiagnosticsProperty<MagnifierController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Size>('size', size, defaultValue: null))
      ..add(
        DoubleProperty(
          'magnificationScale',
          magnificationScale,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MagnifierDecoration>(
          'decoration',
          decoration,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<FilterQuality>(
          'filterQuality',
          filterQuality,
          defaultValue: FilterQuality.high,
        ),
      );
  }
}

// Material's lens.
const Size _materialSize = Size(77.37, 37.9);
const double _materialFocalShift = 22.0;
const double _materialScale = 1.25;
const Duration _lineJump = Duration(milliseconds: 70);

// Cupertino's lens.
const Size _appleSize = Size(80, 47.5);
const double _appleAboveFocalPoint = -26;
const double _appleHideBelow = 48.0;
const double _appleDragResistance = 10.0;
const double _appleSidePaddingLens = 10.0;
const Duration _appleDrag = Duration(milliseconds: 45);
const Duration _appleInOut = Duration(milliseconds: 150);

class _RawTextMagnifierState extends State<RawTextMagnifier>
    with SingleTickerProviderStateMixin {
  Offset? _position;
  Timer? _animateTimer;
  Offset _focalShift = Offset.zero;
  AnimationController? _inOut;
  CurvedAnimation? _inOutCurve;

  // The platform its field presents ([RawPlatformScope], which reaches the
  // overlay it shows in), read as it opens.
  late final bool _apple =
      (context.getInheritedWidgetOfExactType<RawPlatformScope>()?.platform ??
          defaultTargetPlatform) ==
      TargetPlatform.iOS;

  Size get _size => widget.size ?? (_apple ? _appleSize : _materialSize);

  @override
  void initState() {
    super.initState();
    if (_apple) {
      _inOut = AnimationController(vsync: this, duration: _appleInOut)
        ..addListener(() => setState(() {}));
      _inOutCurve = CurvedAnimation(parent: _inOut!, curve: Curves.easeOut);
      widget.controller?.animationController = _inOut;
    }
    widget.magnifierInfo.addListener(_place);
  }

  @override
  void dispose() {
    widget.magnifierInfo.removeListener(_place);
    if (_inOut != null && widget.controller?.animationController == _inOut) {
      widget.controller?.animationController = null;
    }
    _animateTimer?.cancel();
    _inOutCurve?.dispose();
    _inOut?.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    _place();
    super.didChangeDependencies();
  }

  @override
  void didUpdateWidget(RawTextMagnifier oldWidget) {
    if (oldWidget.magnifierInfo != widget.magnifierInfo) {
      oldWidget.magnifierInfo.removeListener(_place);
      widget.magnifierInfo.addListener(_place);
    }
    if (oldWidget.controller != widget.controller && _inOut != null) {
      if (oldWidget.controller?.animationController == _inOut) {
        oldWidget.controller?.animationController = null;
      }
      widget.controller?.animationController = _inOut;
    }
    super.didUpdateWidget(oldWidget);
  }

  void _place() => _apple ? _placeApple() : _placeMaterial();

  // Material's TextMagnifier: over the line, within it.
  void _placeMaterial() {
    final info = widget.magnifierInfo.value;
    final size = _size;
    final scale = widget.magnificationScale ?? _materialScale;
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    final basic = Offset(size.width / 2, size.height + _materialFocalShift);
    final x = clampDouble(
      info.globalGesturePosition.dx,
      info.currentLineBoundaries.left,
      info.currentLineBoundaries.right,
    );
    final unadjusted = Offset(x, info.caretRect.center.dy) - basic & size;
    final adjusted = MagnifierController.shiftWithinBounds(
      bounds: screen,
      rect: unadjusted,
    );
    final position = adjusted.topLeft;
    // The focal point stays within the field: shift it when the lens is at
    // the field's edge.
    final edge = (size.width / 2) / scale;
    final double focalX;
    if (info.fieldBounds.width < edge * 2) {
      focalX = info.fieldBounds.center.dx;
    } else {
      focalX = clampDouble(
        adjusted.center.dx,
        info.fieldBounds.left + edge,
        info.fieldBounds.right - edge,
      );
    }
    final shift = Offset(
      focalX - adjusted.center.dx,
      unadjusted.top - adjusted.top,
    );
    // A move to another line animates.
    var timer = _animateTimer;
    if (_position != null && position.dy != _position!.dy) {
      if (_animateTimer?.isActive ?? false) _animateTimer!.cancel();
      timer = Timer(_lineJump, () => setState(() => _animateTimer = null));
    }
    setState(() {
      _position = position;
      _animateTimer = timer;
      _focalShift = shift;
    });
  }

  // CupertinoTextMagnifier: follows the touch above the line.
  void _placeApple() {
    final info = widget.magnifierInfo.value;
    final size = _size;
    final lineCentre = info.caretRect.center.dy;
    final controller = widget.controller;
    if (lineCentre - info.globalGesturePosition.dy < -_appleHideBelow) {
      // The drag went far below the line: hide, as iOS does.
      if (controller?.shown ?? false) {
        controller!.hide(removeFromOverlay: false);
      }
      return;
    }
    if (!(controller?.shown ?? false)) _inOut?.forward();
    final lensY = math.max(
      lineCentre,
      lineCentre -
          (lineCentre - info.globalGesturePosition.dy) / _appleDragResistance,
    );
    final raw = Offset(
      info.globalGesturePosition.dx - size.width / 2,
      lensY - (size.height - _appleAboveFocalPoint),
    );
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    final adjusted = MagnifierController.shiftWithinBounds(
      bounds: Rect.fromLTRB(
        screen.left + _appleSidePaddingLens,
        screen.top - (size.height + _appleAboveFocalPoint),
        screen.right - _appleSidePaddingLens,
        screen.bottom + (size.height + _appleAboveFocalPoint),
      ),
      rect: raw & size,
    ).topLeft;
    setState(() {
      _position = adjusted;
      _focalShift = Offset(0, lineCentre - lensY);
    });
  }

  // Flutter's RawMagnifier, which samples at FilterQuality.high; at any
  // other quality, ui_core's lens, built as RawMagnifier is.
  Widget _lens({
    required MagnifierDecoration decoration,
    required Offset focalPointOffset,
    required double magnificationScale,
    required Size size,
    Widget? child,
  }) => widget.filterQuality == FilterQuality.high
      ? RawMagnifier(
          decoration: decoration,
          focalPointOffset: focalPointOffset,
          magnificationScale: magnificationScale,
          size: size,
          child: child,
        )
      : _Lens(
          decoration: decoration,
          focalPointOffset: focalPointOffset,
          magnificationScale: magnificationScale,
          size: size,
          filterQuality: widget.filterQuality,
          child: child,
        );

  @override
  Widget build(BuildContext context) {
    final position = _position ?? Offset.zero;
    final size = _size;
    if (!_apple) {
      return AnimatedPositioned(
        top: position.dy,
        left: position.dx,
        duration: _animateTimer != null ? _lineJump : Duration.zero,
        child: _lens(
          decoration:
              widget.decoration ??
              const MagnifierDecoration(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(40)),
                ),
                shadows: [
                  BoxShadow(
                    blurRadius: 1.5,
                    offset: Offset(0.0, 2.0),
                    spreadRadius: 0.75,
                    color: Color.fromARGB(25, 0, 0, 0),
                  ),
                ],
              ),
          magnificationScale: widget.magnificationScale ?? _materialScale,
          focalPointOffset:
              _focalShift + Offset(0, _materialFocalShift + size.height / 2),
          size: size,
          child: const ColoredBox(color: Color.fromARGB(8, 158, 158, 158)),
        ),
      );
    }
    final shown = _inOutCurve?.value ?? 1.0;
    final defaultY = size.height / 2 - _appleAboveFocalPoint;
    final focal =
        Offset(0, defaultY + _appleAboveFocalPoint * (1 - shown)) + _focalShift;
    final base =
        widget.decoration ??
        MagnifierDecoration(
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(Radius.elliptical(60, 50)),
            side: BorderSide(color: _handleColor(context), width: 2.0),
          ),
          shadows: const [
            BoxShadow(
              color: Color.fromARGB(25, 0, 0, 0),
              blurRadius: 11,
              spreadRadius: 0.2,
              blurStyle: BlurStyle.outer,
            ),
          ],
        );
    return AnimatedPositioned(
      duration: _appleDrag,
      curve: Curves.easeOut,
      left: position.dx,
      top: position.dy,
      child: Transform.translate(
        offset: Offset.lerp(
          const Offset(0, -_appleAboveFocalPoint),
          Offset.zero,
          shown,
        )!,
        child: _lens(
          size: size,
          focalPointOffset: focal,
          decoration: MagnifierDecoration(
            opacity: shown * base.opacity,
            shape: base.shape,
            shadows: base.shadows,
          ),
          magnificationScale: widget.magnificationScale ?? 1.0,
        ),
      ),
    );
  }
}

// RawMagnifier at a filter quality of its choosing (Flutter's samples at
// FilterQuality.high): the lens's shape clips the enlarged backdrop, and the
// decoration's border and shadows paint over it.
class _Lens extends StatelessWidget {
  const _Lens({
    required this.decoration,
    required this.focalPointOffset,
    required this.magnificationScale,
    required this.size,
    required this.filterQuality,
    this.child,
  });

  final MagnifierDecoration decoration;
  final Offset focalPointOffset;
  final double magnificationScale;
  final Size size;
  final FilterQuality filterQuality;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    alignment: Alignment.center,
    children: [
      ClipPath.shape(
        shape: decoration.shape,
        child: Opacity(
          opacity: decoration.opacity,
          child: _LensFilter(
            focalPointOffset: focalPointOffset,
            magnificationScale: magnificationScale,
            filterQuality: filterQuality,
            child: SizedBox.fromSize(size: size, child: child),
          ),
        ),
      ),
      // After the filter, so the lens doesn't enlarge its own border.
      IgnorePointer(
        child: Opacity(
          opacity: decoration.opacity,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: decoration.shape,
              shadows: decoration.shadows,
            ),
            child: SizedBox.fromSize(size: size),
          ),
        ),
      ),
    ],
  );
}

class _LensFilter extends SingleChildRenderObjectWidget {
  const _LensFilter({
    required this.focalPointOffset,
    required this.magnificationScale,
    required this.filterQuality,
    super.child,
  });

  final Offset focalPointOffset;
  final double magnificationScale;
  final FilterQuality filterQuality;

  @override
  _RenderLensFilter createRenderObject(BuildContext context) =>
      _RenderLensFilter(focalPointOffset, magnificationScale, filterQuality);

  @override
  void updateRenderObject(BuildContext context, _RenderLensFilter lens) {
    lens
      ..focalPointOffset = focalPointOffset
      ..magnificationScale = magnificationScale
      ..filterQuality = filterQuality;
  }
}

// The backdrop under the lens, enlarged about its focal point.
class _RenderLensFilter extends RenderProxyBox {
  _RenderLensFilter(
    this._focalPointOffset,
    this._magnificationScale,
    this._filterQuality,
  );

  Offset get focalPointOffset => _focalPointOffset;
  Offset _focalPointOffset;
  set focalPointOffset(Offset value) {
    if (value == _focalPointOffset) return;
    _focalPointOffset = value;
    markNeedsPaint();
  }

  double get magnificationScale => _magnificationScale;
  double _magnificationScale;
  set magnificationScale(double value) {
    if (value == _magnificationScale) return;
    _magnificationScale = value;
    markNeedsPaint();
  }

  FilterQuality get filterQuality => _filterQuality;
  FilterQuality _filterQuality;
  set filterQuality(FilterQuality value) {
    if (value == _filterQuality) return;
    _filterQuality = value;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  BackdropFilterLayer? get layer => super.layer as BackdropFilterLayer?;

  @override
  void paint(PaintingContext context, Offset offset) {
    final centre = Alignment.center.alongSize(size) + offset;
    final scale = magnificationScale;
    final matrix = Matrix4.identity()
      ..translateByDouble(
        scale * (-focalPointOffset.dx - centre.dx) + centre.dx,
        scale * (-focalPointOffset.dy - centre.dy) + centre.dy,
        0,
        1,
      )
      ..scaleByDouble(scale, scale, scale, 1);
    final filter = ImageFilter.matrix(
      matrix.storage,
      filterQuality: filterQuality,
    );
    layer ??= BackdropFilterLayer();
    layer!.filter = filter;
    context.pushLayer(layer!, super.paint, offset);
  }
}
