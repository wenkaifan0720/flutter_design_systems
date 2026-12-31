import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../chrome_metrics.dart';
import '../parts/corners.dart';
import '../parts/leader.dart';
import '../theme.dart';
import 'button/button.dart';
import 'seal/seal.dart';
import '../parts/content.dart';
import '../book_marks.dart';
import '../style.dart';
import '../parts/styled.dart';

/// What a page shows while its content is loading.
///
/// ```dart
/// LedgerLoadingState(message: Text('Loading activity'))
/// ```
class LedgerLoadingState extends StatelessWidget {
  /// A loading state that says [message].
  const LedgerLoadingState({this.message, this.style, super.key});

  /// The text; null says "Loading" in the app's language.
  final Widget? message;

  /// Its style, over [LedgerComponentThemes.emptyState].
  ///
  /// Uses only `foregroundColor`, `padding` and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ledgerSlotProperty('message', message, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.emptyState], const {});
    final message =
        this.message ?? Text(RawWidgetsLocalizations.of(context).loadingLabel);
    return Semantics(
      label: ledgerTextOf(message),
      liveRegion: true,
      excludeSemantics: true,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        // The leader stands on the capitals' baseline, as a row's does.
        child: Padding(
          padding: so.padding(Directionality.of(context)) ?? EdgeInsets.zero,
          child: Text.rich(
            TextSpan(
              children: [
                ledgerSpanOf(
                  message,
                  upper: true,
                  locale: Localizations.maybeLocaleOf(context),
                ),
                const WidgetSpan(
                  alignment: PlaceholderAlignment.aboveBaseline,
                  baseline: TextBaseline.alphabetic,
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: LedgerChromeMetrics.leaderInset,
                    ),
                    child: _Leader(),
                  ),
                ),
              ],
            ),
            style: so.textStyleOver(t.meta),
          ),
        ),
      ),
    );
  }
}

/// What a page shows when its content couldn't be loaded.
///
/// ```dart
/// LedgerErrorState(title: Text('Activity didn’t load'), message: Text('Check your connection and try again.'), onRetryPressed: reload)
/// ```
class LedgerErrorState extends StatelessWidget {
  /// An error state with [title].
  const LedgerErrorState({
    required this.title,
    this.message,
    this.onRetryPressed,
    this.style,
    super.key,
  });

  /// What went wrong.
  final Widget title;

  /// More about it, such as what to do.
  final Widget? message;

  /// Called by the button "Try again"; null shows no button.
  final VoidCallback? onRetryPressed;

  /// Its style, over [LedgerComponentThemes.emptyState].
  ///
  /// Doesn't use `overlayColor`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('title', title))
      ..add(ledgerSlotProperty('message', message, defaultValue: null))
      ..add(
        ObjectFlagProperty<VoidCallback>.has('onRetryPressed', onRetryPressed),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) => _BlankPage(
    style: style,
    title: title,
    body: message,
    failed: true,
    act: onRetryPressed == null
        ? null
        : LedgerButton(
            Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
            icon: Icon(
              LucideIcons.rotateCw,
              size: LedgerStyleOf(
                [style, context.ledgerTheme.components.emptyState],
                const {WidgetState.error},
              ).iconSize,
            ),
            onPressed: onRetryPressed,
          ),
  );
}

/// What a page shows when there is nothing on it yet, or nothing was found.
///
/// ```dart
/// LedgerEmptyState(title: Text('Nothing for'), titleItalic: Text('“sushi”'), body: Text('Clear the filters to search all of it.'), seal: const LedgerSeal(kicker: Text('Search'), value: Text('No\nentries'), foot: Text('October'), tone: LedgerSealTone.plain), actionLabel: Text('Clear filters'), actionIcon: Icon(LucideIcons.x), onActionPressed: clear)
/// ```
class LedgerEmptyState extends StatelessWidget {
  /// An empty state with [title].
  const LedgerEmptyState({
    required this.title,
    this.titleItalic,
    this.body,
    this.seal,
    this.actionLabel,
    this.actionIcon,
    this.onActionPressed,
    this.actionKey,
    this.style,
    super.key,
  });

  /// What isn't there.
  final Widget title;

  /// A word after [title], in italics.
  final Widget? titleItalic;

  /// More about it.
  final Widget? body;

  /// A stamp at the top.
  final LedgerSeal? seal;

  /// The label of the button; null shows none.
  final Widget? actionLabel;

  /// The icon of the button.
  final Widget? actionIcon;

  /// Called when the button is pressed.
  final VoidCallback? onActionPressed;

  /// The key of the button.
  final Key? actionKey;

  /// Its style, over [LedgerComponentThemes.emptyState].
  ///
  /// Doesn't use `overlayColor` and `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('title', title))
      ..add(ledgerSlotProperty('titleItalic', titleItalic, defaultValue: null))
      ..add(ledgerSlotProperty('body', body, defaultValue: null))
      ..add(DiagnosticsProperty<LedgerSeal>('seal', seal, defaultValue: null))
      ..add(ledgerSlotProperty('actionLabel', actionLabel, defaultValue: null))
      ..add(ledgerSlotProperty('actionIcon', actionIcon, defaultValue: null))
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onActionPressed',
          onActionPressed,
        ),
      )
      ..add(
        DiagnosticsProperty<Key>('actionKey', actionKey, defaultValue: null),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) => _BlankPage(
    style: style,
    title: title,
    titleItalic: titleItalic,
    body: body,
    seal: seal,
    act: actionLabel == null
        ? null
        : LedgerButton(
            actionLabel!,
            key: actionKey,
            icon: actionIcon,
            onPressed: onActionPressed,
          ),
  );
}

/// The page of an empty or an error state.
class _BlankPage extends StatelessWidget {
  const _BlankPage({
    required this.title,
    this.titleItalic,
    this.body,
    this.seal,
    this.act,
    this.failed = false,
    this.style,
  });

  // The state's style, over `components.emptyState`.
  final LedgerStyle? style;

  final Widget title;
  final Widget? titleItalic;
  final Widget? body;
  final LedgerSeal? seal;
  final Widget? act;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf(
      [style, t.components.emptyState],
      {if (failed) WidgetState.error},
    );
    final wide = LedgerLayout.isWide(context);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final pitch = wide ? _linesWide : LedgerChromeMetrics.emptyLines;
    final titleStyle = so.textStyleOver(
      wide
          ? t.title.sized(_titleWide).line(_titleLineWide)
          : t.title
                .sized(LedgerChromeMetrics.emptyTitle)
                .line(LedgerChromeMetrics.emptyTitleLine),
    );
    // The body's lines the fewest whole rules apart that hold a line of its
    // face at the text size, so a larger size keeps to the ruling too.
    final bodySize = scaler.scale(t.body.fontSize!);
    final face = TextPainter(
      text: TextSpan(
        text: 'Hg',
        style: TextStyle(
          fontFamily: t.body.fontFamily,
          fontFamilyFallback: t.body.fontFamilyFallback,
          fontSize: t.body.fontSize,
        ),
      ),
      textScaler: scaler,
      textDirection: direction,
    )..layout();
    final bodyLine =
        pitch * math.max(1, (face.preferredLineHeight / pitch).ceil());
    face.dispose();
    final given = so.padding(direction);
    final pad = given != null
        ? EdgeInsetsDirectional.fromSTEB(
            direction == TextDirection.rtl ? given.right : given.left,
            given.top,
            direction == TextDirection.rtl ? given.left : given.right,
            given.bottom,
          )
        : wide
        ? const EdgeInsetsDirectional.fromSTEB(
            _startWide,
            _topWide,
            _endWide,
            _footWide,
          )
        : const EdgeInsetsDirectional.fromSTEB(
            LedgerChromeMetrics.emptyStart,
            LedgerChromeMetrics.emptyTop,
            LedgerChromeMetrics.emptyEnd,
            LedgerChromeMetrics.emptyFoot,
          );
    final act = this.act;
    final corners = ledgerRadius(t, so, RawCorner.medium);
    final paper = so.backgroundColor ?? t.surface;
    return so.bounded(
      DecoratedBox(
        decoration: RawBoxDecoration(
          color: paper,
          borderRadius: corners,
          boxShadow: so.lift(t.paperShadow),
          border: so.side == null ? null : Border.fromBorderSide(so.side!),
        ),
        child: ClipRRect(
          borderRadius: corners,
          child: _RuledPage(
            pitch: pitch,
            rules: wide
                ? const (_ruleWide, _rule2Wide)
                : const (
                    LedgerChromeMetrics.emptyMarginRule,
                    LedgerChromeMetrics.emptyMarginRule2,
                  ),
            padding: pad,
            titleLine: scaler.scale(titleStyle.fontSize!) * titleStyle.height!,
            bodyLine: bodyLine,
            lines: t.hairline,
            // One ink where the margin crosses the rules, as a printed
            // margin is: its wash laid on the paper first, never over a rule.
            margin: Color.alphaBlend(
              so.sideColor ?? (failed ? t.danger : t.accentRule),
              paper,
            ),
            textDirection: direction,
            seal: seal,
            title: Semantics(
              header: true,
              child: Text.rich(
                TextSpan(
                  children: [
                    ledgerSpanOf(title),
                    if (titleItalic case final italic?) ...[
                      const TextSpan(text: ' '),
                      TextSpan(
                        style: titleStyle.italic,
                        children: [ledgerSpanOf(italic)],
                      ),
                    ],
                  ],
                ),
                style: titleStyle,
              ),
            ),
            body: body == null
                ? null
                : ledgerText(
                    body!,
                    style: so
                        .textStyleOver(t.body.colored(t.textSecondary))
                        .copyWith(height: bodyLine / bodySize),
                  ),
            // The act's own paper under its face: the rule its words stand
            // on stops at its edge.
            act: act == null
                ? null
                : DecoratedBox(
                    decoration: BoxDecoration(
                      color: paper,
                      borderRadius: ledgerStep(t, RawCorner.full),
                    ),
                    child: act,
                  ),
          ),
        ),
      ),
    );
  }

  // The desktop's `.empty`: `padding: 36px 36px 32px
  // 56px`, `repeating-linear-gradient(180deg, transparent 0 35px, rule-2
  // 35px 36px)`, the green rules at 28-29 and 32-33; `.empty-t` 44px/46px.
  static const double _topWide = 36;
  static const double _endWide = 36;
  static const double _footWide = 32;
  static const double _startWide = 56;
  static const double _linesWide = 36;
  static const double _ruleWide = 28;
  static const double _rule2Wide = 32;
  static const double _titleWide = 44;
  static const double _titleLineWide = 46;
}

enum _Part { seal, title, body, act }

/// Lays out the page of an empty state, with its text on the lines.
class _RuledPage extends SlottedMultiChildRenderObjectWidget<_Part, RenderBox> {
  const _RuledPage({
    required this.pitch,
    required this.rules,
    required this.padding,
    required this.titleLine,
    required this.bodyLine,
    required this.lines,
    required this.margin,
    required this.textDirection,
    required this.title,
    this.seal,
    this.body,
    this.act,
  });

  final double pitch;
  final (double, double) rules;
  final EdgeInsetsDirectional padding;
  final double titleLine;
  final double bodyLine;
  final Color lines;
  final Color margin;
  final TextDirection textDirection;
  final Widget title;
  final Widget? seal;
  final Widget? body;
  final Widget? act;

  @override
  Iterable<_Part> get slots => _Part.values;

  @override
  Widget? childForSlot(_Part slot) => switch (slot) {
    _Part.seal => seal,
    _Part.title => title,
    _Part.body => body,
    _Part.act => act,
  };

  @override
  _RenderRuledPage createRenderObject(BuildContext context) =>
      _RenderRuledPage()..configure(this);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderRuledPage renderObject,
  ) => renderObject.configure(this);
}

/// Where each piece is, and where the first line is.
typedef _Laid = ({
  Size size,
  double firstRule,
  Map<_Part, Offset> at,
  Map<_Part, BoxConstraints> constraints,
});

class _RenderRuledPage extends RenderBox
    with SlottedContainerRenderObjectMixin<_Part, RenderBox> {
  late double _pitch;
  late (double, double) _rules;
  late EdgeInsetsDirectional _padding;
  late double _titleLine;
  late double _bodyLine;
  late Color _lines;
  late Color _margin;
  late TextDirection _textDirection;
  double _firstRule = 0;

  void configure(_RuledPage page) {
    final relayout =
        !_isConfigured ||
        page.pitch != _pitch ||
        page.padding != _padding ||
        page.titleLine != _titleLine ||
        page.bodyLine != _bodyLine ||
        page.textDirection != _textDirection;
    final repaint =
        relayout ||
        page.rules != _rules ||
        page.lines != _lines ||
        page.margin != _margin;
    _isConfigured = true;
    _pitch = page.pitch;
    _rules = page.rules;
    _padding = page.padding;
    _titleLine = page.titleLine;
    _bodyLine = page.bodyLine;
    _lines = page.lines;
    _margin = page.margin;
    _textDirection = page.textDirection;
    if (relayout) {
      markNeedsLayout();
    } else if (repaint) {
      markNeedsPaint();
    }
  }

  bool _isConfigured = false;

  bool get _rtl => _textDirection == TextDirection.rtl;

  // The parts in paint and hit order.
  Iterable<(_Part, RenderBox)> get _parts sync* {
    for (final part in _Part.values) {
      final child = childForSlot(part);
      if (child != null) yield (part, child);
    }
  }

  _Laid _lay(
    BoxConstraints constraints,
    Size Function(RenderBox, BoxConstraints) layoutChild,
    double? Function(RenderBox, BoxConstraints) baselineOf,
  ) {
    final pad = _padding.resolve(_textDirection);
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : _widest() + pad.horizontal;
    final room = math.max(0.0, width - pad.horizontal);
    final at = <_Part, Offset>{};
    final given = <_Part, BoxConstraints>{};
    double start(double w) => _rtl ? width - pad.right - w : pad.left;
    var y = pad.top;
    var bottom = pad.top;

    final seal = childForSlot(_Part.seal);
    if (seal != null) {
      final c = BoxConstraints(maxWidth: room);
      final s = layoutChild(seal, c);
      given[_Part.seal] = c;
      at[_Part.seal] = Offset(_rtl ? pad.left : width - pad.right - s.width, y);
      y += s.height + LedgerChromeMetrics.emptyTitleTop;
    }

    // The title's last line on the first rule, the rule on a whole pixel.
    final title = childForSlot(_Part.title)!;
    final tc = BoxConstraints(maxWidth: room);
    final ts = layoutChild(title, tc);
    given[_Part.title] = tc;
    final tb = baselineOf(title, tc) ?? ts.height;
    final firstRule = (y + tb + _lastLineDrop(ts.height, _titleLine))
        .roundToDouble();
    at[_Part.title] = Offset(start(ts.width), y);
    bottom = y + ts.height;
    var written = firstRule;

    // Each later part on the first rule past the last words written, its
    // box clear of the box over it.
    void stand(_Part part, double clear, double line) {
      final child = childForSlot(part);
      if (child == null) return;
      final c = BoxConstraints(maxWidth: room);
      final s = layoutChild(child, c);
      given[part] = c;
      final b = baselineOf(child, c) ?? s.height;
      var rule = written + _pitch;
      while (rule - b < bottom + clear) {
        rule += _pitch;
      }
      at[part] = Offset(start(s.width), rule - b);
      bottom = rule - b + s.height;
      written = rule + _lastLineDrop(s.height, line);
    }

    stand(_Part.body, 0, _bodyLine);
    stand(_Part.act, _actClear, double.infinity);

    final tall = bottom + pad.bottom;
    final size = constraints.constrain(
      Size(
        width,
        constraints.hasBoundedHeight
            ? math.max(tall, constraints.maxHeight)
            : tall,
      ),
    );
    return (size: size, firstRule: firstRule, at: at, constraints: given);
  }

  // How far a block's last line stands under its first: its lines [line]
  // apart; a single line (or a part with no lines) none.
  static double _lastLineDrop(double height, double line) {
    if (!line.isFinite || line <= 0) return 0;
    final count = math.max(1, (height / line).round());
    return (count - 1) * line;
  }

  // The room between the act's face and the words over it.
  static const double _actClear = 12;

  double _widest() {
    var most = 0.0;
    for (final (_, child) in _parts) {
      most = math.max(most, child.getMaxIntrinsicWidth(double.infinity));
    }
    return most;
  }

  @override
  void performLayout() {
    final laid = _lay(
      constraints,
      ChildLayoutHelper.layoutChild,
      (child, _) =>
          child.getDistanceToBaseline(TextBaseline.alphabetic, onlyReal: true),
    );
    for (final (part, child) in _parts) {
      (child.parentData! as BoxParentData).offset = laid.at[part]!;
    }
    _firstRule = laid.firstRule;
    size = laid.size;
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) => _lay(
    constraints,
    ChildLayoutHelper.dryLayoutChild,
    (child, c) => child.getDryBaseline(c, TextBaseline.alphabetic),
  ).size;

  @override
  double computeMinIntrinsicWidth(double height) {
    var most = 0.0;
    for (final (_, child) in _parts) {
      most = math.max(most, child.getMinIntrinsicWidth(double.infinity));
    }
    return most + _padding.horizontal;
  }

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _widest() + _padding.horizontal;

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final title = childForSlot(_Part.title)!;
    final distance = title.getDistanceToActualBaseline(baseline);
    if (distance == null) return null;
    return distance + (title.parentData! as BoxParentData).offset.dy;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    final rule = Paint()..color = _lines;
    for (var y = _firstRule; y < size.height; y += _pitch) {
      canvas.drawRect(
        Rect.fromLTWH(offset.dx, offset.dy + y, size.width, 1),
        rule,
      );
    }
    final margin = Paint()..color = _margin;
    for (final x in [_rules.$1, _rules.$2]) {
      canvas.drawRect(
        Rect.fromLTWH(
          offset.dx + (_rtl ? size.width - x - 1 : x),
          offset.dy,
          1,
          size.height,
        ),
        margin,
      );
    }
    for (final (_, child) in _parts) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final (_, child) in _parts.toList().reversed) {
      final at = (child.parentData! as BoxParentData).offset;
      final hit = result.addWithPaintOffset(
        offset: at,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}

/// The row of dots that shows that something is loading.
class _Leader extends StatelessWidget {
  const _Leader();

  @override
  Widget build(BuildContext context) {
    final still = LedgerMotion.isReduced(context);
    final t = context.ledgerTheme;
    return RawLoopBuilder(
      time: const Duration(milliseconds: 1800),
      running: !still,
      builder: (context, drawn, _) => CustomPaint(
        size: const Size(
          LedgerChromeMetrics.loadingLeader,
          2 * LedgerChromeMetrics.leaderCentre,
        ),
        painter: _DrawnLeader(
          still ? 1 : drawn,
          t.textSecondary,
          t.marks.leader,
          rtl: Directionality.of(context) == TextDirection.rtl,
        ),
      ),
    );
  }
}

/// Paints the first dots, up to [drawn].
class _DrawnLeader extends CustomPainter {
  _DrawnLeader(this.drawn, this.color, this.leader, {required this.rtl});

  final double drawn;
  final Color color;
  final LedgerLeader leader;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a dot or a dash at a time; a rule (or none) a dot's step.
    final pitch = switch (leader.style) {
      LedgerLeaderStyle.dots || LedgerLeaderStyle.dashes => leader.pitch,
      _ => LedgerChromeMetrics.leaderPitch,
    };
    final dots = (size.width / pitch).floor();
    final shown = drawn >= 1 ? dots : (drawn * (dots + 1)).floor();
    if (shown <= 0) return;
    canvas.save();
    if (rtl) {
      // The dots stand on the leader's right, flush to the words.
      canvas
        ..translate(size.width - dots * pitch, 0)
        ..clipRect(
          Rect.fromLTWH((dots - shown) * pitch, 0, shown * pitch, size.height),
        );
    } else {
      canvas.clipRect(Rect.fromLTWH(0, 0, shown * pitch, size.height));
    }
    LedgerLeaderPainter(
      color,
      leader,
    ).paint(canvas, Size(dots * pitch, size.height));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DrawnLeader old) =>
      old.drawn != drawn ||
      old.color != color ||
      old.leader != leader ||
      old.rtl != rtl;
}
