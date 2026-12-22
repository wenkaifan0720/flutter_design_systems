// What a Comic field shows while you edit in it: the selection handles (a square ink mark on a stem), the menu over a
// selection (an inked caption on a phone, a card of rows by a desktop's pointer) and the lens over a drag. The field is
// ui_core's, and so are its gestures, autofill, IME and semantics.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawCorner,
        RawPlatformScope,
        RawTextMagnifier,
        RawTextSelectionMenu,
        RawTextSelectionMenuBar,
        RawTextSelectionMenuDetails,
        RawTextSelectionMenuLayout,
        RawWidgetsLocalizations;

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
/// RawTextField(selectionControls: ComicTextSelectionControls.forPlatform(defaultTargetPlatform))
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
/// phone and a card of rows by a desktop's pointer. Its text is `ComicLocalizations`'.
///
/// ```dart
/// RawTextField(contextMenuBuilder: ComicTextContextMenu.editable)
/// ```
class ComicTextContextMenu extends StatelessWidget {
  /// A menu of [buttonItems] at [anchors].
  const ComicTextContextMenu({
    super.key,
    this.style,
    required this.anchors,
    required this.buttonItems,
  });

  /// This text context menu's style, over [ComicComponentThemes.menuStyle]: fill (the bar and its overflow), side or edge (their borders).
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and
  /// `tapTargetSize`.
  final ComicStyle? style;

  /// Where the selection is: the menu stands above it, or below when there is no space.
  final TextSelectionToolbarAnchors anchors;

  /// What the menu offers.
  final List<ContextMenuButtonItem> buttonItems;

  /// The menu for [state]'s selection: `EditableText.contextMenuBuilder`.
  static Widget editable(BuildContext context, EditableTextState state) =>
      ComicTextContextMenu(
        anchors: state.contextMenuAnchors,
        buttonItems: labelled(state.context, state.contextMenuButtonItems),
      );

  /// [items], each with its text read at [context], the field's own: the menu itself stands in the app's overlay,
  /// above the text Comic's theme gives the field.
  static List<ContextMenuButtonItem> labelled(
    BuildContext context,
    List<ContextMenuButtonItem> items,
  ) => [
    for (final item in items)
      item.label == null ? item.copyWith(label: labelOf(context, item)) : item,
  ];

  /// The text for [item]: its own label, else the part's word for its kind:
  /// Comic's own where the app installed them for its language (or speaks
  /// English), else ui_core's, which follow the app's language.
  static String labelOf(BuildContext context, ContextMenuButtonItem item) {
    if (item.label != null) return item.label!;
    final own = Localizations.of<ComicLocalizations>(
      context,
      ComicLocalizations,
    );
    final english = Localizations.maybeLocaleOf(context)?.languageCode == 'en';
    if (own == null && !english) {
      final word = RawTextSelectionMenu.labelOf(context, item);
      if (word.isNotEmpty) return word;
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
  Widget build(BuildContext context) => RawTextSelectionMenu(
    anchors: anchors,
    buttonItems: buttonItems,
    builder: _card,
  );

  Widget _card(BuildContext context, RawTextSelectionMenuDetails menu) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.menuStyle], const {});
    final c = t.colors;
    final bar = menu.layout == RawTextSelectionMenuLayout.bar;
    // A phone's caption is the control's paper by day, with the paper's ink; by night, and on a desktop, the card's.
    final ink = bar && !c.dark ? c.onPaper : c.text;
    final items = [
      for (final item in menu.items)
        ComicPressable(
          look: look,
          onPressed: item.onPressed,
          semanticLabel: item.label,
          tintColor: ink,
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
                alignment: bar
                    ? Alignment.center
                    : AlignmentDirectional.centerStart,
                widthFactor: 1,
                heightFactor: 1,
                child: ExcludeSemantics(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    style: t.type
                        .text(13, 1, weight: FontWeight.w500, color: ink)
                        .merge(look.textStyle),
                  ),
                ),
              ),
            ),
          ),
        ),
    ];
    // A control to the next or the previous page of a bar too wide for the
    // screen: an entry of the menu's own with a chevron for its words.
    Widget page(bool forward, VoidCallback onPressed) => ComicPressable(
      look: look,
      onPressed: onPressed,
      semanticLabel: forward
          ? RawWidgetsLocalizations.of(context).nextPageTooltip
          : RawWidgetsLocalizations.of(context).previousPageTooltip,
      tintColor: ink,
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
            alignment: bar
                ? Alignment.center
                : AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: ExcludeSemantics(
              child: DefaultTextStyle(
                style: t.type
                    .text(13, 1, weight: FontWeight.w500, color: ink)
                    .merge(look.textStyle),
                child: _PageChevron(forward: forward),
              ),
            ),
          ),
        ),
      ),
    );
    final card = ComicStateDecoration(
      decoration: ShapeDecoration(
        color: look.backgroundColor ?? (bar && !c.dark ? c.control : c.card),
        shape: comicShapeOr(look, t.shapes.medium, t, RawCorner.medium)
            .copyWith(
              side: BorderSide(
                color: look.sideColor ?? look.side?.color ?? c.nightLine,
              ),
            ),
      ),
      child: bar
          ? RawTextSelectionMenuBar(
              previousBuilder: (context, onPressed) => page(false, onPressed),
              nextBuilder: (context, onPressed) => page(true, onPressed),
              children: items,
            )
          : IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: items,
              ),
            ),
    );
    return bar ? card : comicSized(look, card);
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

/// Comic's lens over the text under a drag on Android and iOS: a panel in the
/// theme's corners, inked round its edge, placed and moved as the platform's
/// own.
///
/// ```dart
/// RawTextField(magnifierConfiguration: ComicTextMagnifier.configuration)
/// ```
class ComicTextMagnifier extends StatelessWidget {
  /// A lens over the drag [magnifierInfo] tells of.
  const ComicTextMagnifier({
    super.key,
    required this.magnifierInfo,
    this.controller,
  });

  /// The lens on Android and iOS, none elsewhere: a field's
  /// `magnifierConfiguration`.
  static const TextMagnifierConfiguration configuration =
      TextMagnifierConfiguration(magnifierBuilder: _build);

  static Widget? _build(
    BuildContext context,
    MagnifierController controller,
    ValueNotifier<MagnifierInfo> magnifierInfo,
  ) {
    // The platform the field presents, as its gestures follow it.
    final platform = RawPlatformScope.of(context);
    return comicTouchEditing(platform) && platform != TargetPlatform.fuchsia
        ? ComicTextMagnifier(
            magnifierInfo: magnifierInfo,
            controller: controller,
          )
        : null;
  }

  /// Where the drag is, from the configuration's builder.
  final ValueNotifier<MagnifierInfo> magnifierInfo;

  /// Shows and hides the lens, from the configuration's builder.
  final MagnifierController? controller;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final ink = c.dark ? c.text : c.onPaper;
    return RawTextMagnifier(
      magnifierInfo: magnifierInfo,
      controller: controller,
      decoration: MagnifierDecoration(
        shape: t.shapes.medium.copyWith(
          side: BorderSide(color: ink, width: t.borderWidth(2)),
        ),
        shadows: const [],
      ),
    );
  }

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
      );
  }
}

// A page control's arrow: a chevron toward the line's start for the previous
// page and toward its end for the next, in the row's text colour, three
// quarters as tall as its text.
class _PageChevron extends StatelessWidget {
  const _PageChevron({required this.forward});

  final bool forward;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;
    final side = (style.fontSize ?? 14) * 0.75;
    return SizedBox.square(
      dimension: side,
      child: CustomPaint(
        painter: _ChevronPainter(
          style.color ?? const Color(0xFF000000),
          toRight: forward == (Directionality.of(context) == TextDirection.ltr),
        ),
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter(this.color, {required this.toRight});

  final Color color;
  final bool toRight;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / 2;
    final x = (size.width - w) / 2;
    final h = size.height;
    final (from, to) = toRight ? (x, x + w) : (x + w, x);
    canvas.drawPath(
      Path()
        ..moveTo(from, 0)
        ..lineTo(to, h / 2)
        ..lineTo(from, h),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = (h / 6).clamp(1.5, 2.5)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.toRight != toRight;
}
