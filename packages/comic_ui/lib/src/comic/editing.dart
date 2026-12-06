// What an Comic field shows while you edit in it, in place of Material's: the selection handles (a square ink mark on a stem) and the menu over a selection (an inked caption on a phone, a card of rows by a desktop's pointer). The field
// itself is Flutter's, and so are its gestures, autofill, IME and semantics.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawCorner;
import 'package:material_ui/material_ui.dart' show MaterialLocalizations;

import 'parts/geometry.dart';
import 'localizations.dart';
import 'press.dart';
import 'theme.dart';
import 'knobs.dart' show ComicSpace;
import 'component_themes.dart';
import 'parts/style_guard.dart';
import 'parts/corners.dart';

/// Whether [platform] edits by touch: handles and a menu over the selection, rather than a pointer's right-click menu.
bool comicTouchEditing(TargetPlatform platform) => switch (platform) {
  TargetPlatform.android ||
  TargetPlatform.fuchsia ||
  TargetPlatform.iOS => true,
  TargetPlatform.macOS ||
  TargetPlatform.windows ||
  TargetPlatform.linux => false,
};

/// Comic's selection handles: a square solid mark on a stem, under the selection's ends. On a desktop there are
/// none, as a pointer selects by dragging.
///
/// ```dart
/// TextField(selectionControls: ComicTextSelectionControls.forPlatform(Theme.of(context).platform))
/// ```
class ComicTextSelectionControls extends TextSelectionControls
    with TextSelectionHandleControls {
  ComicTextSelectionControls._(this._touch);

  /// The handles a phone or a tablet draws.
  static final ComicTextSelectionControls touch = ComicTextSelectionControls._(
    true,
  );

  /// A desktop's: none.
  static final ComicTextSelectionControls desktop =
      ComicTextSelectionControls._(false);

  /// The controls for [platform].
  static ComicTextSelectionControls forPlatform(TargetPlatform platform) =>
      comicTouchEditing(platform) ? touch : desktop;

  final bool _touch;
  static const double _side = 22;

  @override
  Size getHandleSize(double textLineHeight) =>
      _touch ? const Size(_side, _side) : Size.zero;

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) =>
      _touch ? const Offset(_side / 2, 0) : Offset.zero;

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) {
    if (!_touch) return const SizedBox.shrink();
    final colors = ComicTheme.of(context).colors;
    final color = colors.dark ? colors.text : colors.onPaper;
    // The overlay that stands it takes the drags and taps, as it does Material's.
    return SizedBox.square(
      dimension: _side,
      child: CustomPaint(painter: _HandlePainter(color)),
    );
  }
}

class _HandlePainter extends CustomPainter {
  _HandlePainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size s) {
    final m = s.width / 2;
    canvas.drawLine(Offset(m, 0), Offset(m, 8), comicStrokePaint(color, 2));
    canvas.drawRect(Rect.fromLTWH(m - 6, 8, 12, 12), comicFillPaint(color));
  }

  @override
  bool shouldRepaint(_HandlePainter o) => o.color != color;
}

/// The menu over a selection: Cut, Copy, Paste, Select all and what else the platform offers, as a drawn caption on a
/// phone and a card of rows by a desktop's pointer. Its words are `ComicLocalizations`'.
///
/// ```dart
/// TextField(contextMenuBuilder: ComicTextContextMenu.editable)
/// ```
class ComicTextContextMenu extends StatelessWidget {
  /// A menu of [buttonItems] at [anchors].
  const ComicTextContextMenu({
    super.key,
    this.style,
    required this.anchors,
    required this.buttonItems,
  });

  /// This text context menu's style, over [ComicComponentThemes.menuStyle]: fill (the bar and its overflow), side or edge (their rims).
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and
  /// `tapTargetSize`.
  final ComicStyle? style;

  /// Where the selection is: the menu stands above it, or below when there is no room.
  final TextSelectionToolbarAnchors anchors;

  /// What the menu offers.
  final List<ContextMenuButtonItem> buttonItems;

  /// The menu for [state]'s selection: `EditableText.contextMenuBuilder`.
  static Widget editable(BuildContext context, EditableTextState state) =>
      ComicTextContextMenu(
        anchors: state.contextMenuAnchors,
        buttonItems: labelled(state.context, state.contextMenuButtonItems),
      );

  /// [items], each with its words read at [context], the field's own: the menu itself stands in the app's overlay,
  /// above the words Comic's theme gives the field.
  static List<ContextMenuButtonItem> labelled(
    BuildContext context,
    List<ContextMenuButtonItem> items,
  ) => [
    for (final item in items)
      item.label == null ? item.copyWith(label: labelOf(context, item)) : item,
  ];

  /// The words for [item]: its own label, else the part's word for its kind: Comic's own where the app installed them
  /// for its language (or speaks English), else Material's, which follow the app's language.
  static String labelOf(BuildContext context, ContextMenuButtonItem item) {
    if (item.label != null) return item.label!;
    final own = Localizations.of<ComicLocalizations>(
      context,
      ComicLocalizations,
    );
    final english = Localizations.maybeLocaleOf(context)?.languageCode == 'en';
    final platform = own == null && !english
        ? Localizations.of<MaterialLocalizations>(
            context,
            MaterialLocalizations,
          )
        : null;
    if (platform != null) {
      final word = switch (item.type) {
        ContextMenuButtonType.cut => platform.cutButtonLabel,
        ContextMenuButtonType.copy => platform.copyButtonLabel,
        ContextMenuButtonType.paste => platform.pasteButtonLabel,
        ContextMenuButtonType.selectAll => platform.selectAllButtonLabel,
        ContextMenuButtonType.delete => platform.deleteButtonTooltip,
        ContextMenuButtonType.lookUp => platform.lookUpButtonLabel,
        ContextMenuButtonType.searchWeb => platform.searchWebButtonLabel,
        ContextMenuButtonType.share => platform.shareButtonLabel,
        ContextMenuButtonType.liveTextInput => platform.scanTextButtonLabel,
        _ => null,
      };
      if (word != null) return word;
    }
    final w = own ?? const ComicLocalizationsEn();
    return switch (item.type) {
      ContextMenuButtonType.cut => w.cut,
      ContextMenuButtonType.copy => w.copy,
      ContextMenuButtonType.paste => w.paste,
      ContextMenuButtonType.selectAll => w.selectAll,
      ContextMenuButtonType.delete => w.delete,
      ContextMenuButtonType.lookUp => w.lookUp,
      ContextMenuButtonType.searchWeb => w.searchWeb,
      ContextMenuButtonType.share => w.share,
      ContextMenuButtonType.liveTextInput => w.scanText,
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    if (buttonItems.isEmpty) return const SizedBox.shrink();
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.menuStyle], const {});
    final c = t.colors;
    final touch = comicTouchEditing(defaultTargetPlatform);
    final items = [
      for (final item in buttonItems)
        ComicPressable(
          look: look,
          onPressed: item.onPressed,
          semanticLabel: labelOf(context, item),
          tintColor: touch ? c.onPaper : c.text,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: comicTargetOf(context),
              minWidth: comicTargetOf(context),
            ),
            child: Padding(
              padding:
                  look.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(horizontal: ComicSpace.gap),
              child: Align(
                alignment: touch
                    ? Alignment.center
                    : AlignmentDirectional.centerStart,
                widthFactor: 1,
                heightFactor: 1,
                child: ExcludeSemantics(
                  child: Text(
                    labelOf(context, item),
                    maxLines: 1,
                    style: t.type
                        .text(
                          13,
                          1,
                          weight: FontWeight.w500,
                          color: touch ? c.onPaper : c.text,
                        )
                        .merge(look.textStyle),
                  ),
                ),
              ),
            ),
          ),
        ),
    ];
    final padding = MediaQuery.paddingOf(context);
    if (touch) {
      const gap = 8.0;
      final above = padding.top + gap;
      final shift = Offset(gap, above);
      return Padding(
        padding: EdgeInsets.fromLTRB(gap, above, gap, gap),
        child: CustomSingleChildLayout(
          delegate: TextSelectionToolbarLayoutDelegate(
            anchorAbove: anchors.primaryAnchor - shift - const Offset(0, gap),
            anchorBelow:
                (anchors.secondaryAnchor ?? anchors.primaryAnchor) -
                shift +
                const Offset(0, gap),
          ),
          child: ComicStateDecoration(
            decoration: ShapeDecoration(
              color: look.backgroundColor ?? (c.dark ? c.card : c.control),
              shape:
                  comicShapeOr(
                    look,
                    ComicTheme.of(context).shapes.medium,
                    ComicTheme.of(context),
                    RawCorner.medium,
                  ).copyWith(
                    side: BorderSide(
                      color: look.sideColor ?? look.side?.color ?? c.nightLine,
                    ),
                  ),
            ),
            child: Wrap(children: items),
          ),
        ),
      );
    }
    final shift = Offset(padding.left, padding.top);
    return comicSized(
      look,
      Padding(
        padding: EdgeInsets.fromLTRB(padding.left, padding.top, 0, 0),
        child: CustomSingleChildLayout(
          delegate: DesktopTextSelectionToolbarLayoutDelegate(
            anchor: anchors.primaryAnchor - shift,
          ),
          child: ComicStateDecoration(
            decoration: ShapeDecoration(
              color: look.backgroundColor ?? c.card,
              shape:
                  comicShapeOr(
                    look,
                    ComicTheme.of(context).shapes.medium,
                    ComicTheme.of(context),
                    RawCorner.medium,
                  ).copyWith(
                    side: BorderSide(
                      color: look.sideColor ?? look.side?.color ?? c.nightLine,
                    ),
                  ),
            ),
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: items,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextSelectionToolbarAnchors>('anchors', anchors),
      )
      ..add(
        IterableProperty<ContextMenuButtonItem>('buttonItems', buttonItems),
      );
  }
}
