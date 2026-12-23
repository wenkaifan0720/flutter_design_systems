import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'actions.dart' show HologramLink;
import 'common.dart';

/// A small count or status: a pill of light in its tone. Alone it is a
/// status (New, 12, Beta); round a [child] it pins to the child's top end
/// corner (a bell's unread count), and with no [label] it is a dot.
///
/// ```dart
/// HologramBadge(label: '3', semanticLabel: '3 unread', child: const Icon(LucideIcons.bell))
/// ```
///
/// {@category Display}
class HologramBadge extends StatelessWidget {
  /// A badge reading [label], or a dot.
  const HologramBadge({
    super.key,
    this.label,
    this.child,
    this.tone = HologramTone.danger,
    this.icon,
    this.semanticLabel,
    this.style,
  });

  /// Its words or count; null for a dot.
  final String? label;

  /// What it is pinned to.
  final Widget? child;

  /// Its light; null for the palette's own.
  final HologramTone? tone;

  /// A glyph before the words.
  final Widget? icon;

  /// What a screen reader hears; the [label] when null.
  final String? semanticLabel;

  /// Its style over [HologramThemeData.badgeStyle]: `sideColor` (its
  /// light), `foregroundColor` (its words).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.badgeStyle], const {});
    final words = label;
    final scale = MediaQuery.textScalerOf(context);
    // On a glyph it stands over it: the glyph's strokes stop at its edge.
    final over = child != null;
    final Widget tag;
    if (words == null) {
      tag = SizedBox.square(
        dimension: 8,
        child: HologramSurface(
          kind: HologramSurfaceKind.indicator,
          states: const {WidgetState.selected},
          tone: tone,
          color: look.sideColor,
          radius: 4,
          raised: over,
        ),
      );
    } else {
      final mark = icon;
      tag = HologramSurface(
        kind: HologramSurfaceKind.indicator,
        tone: tone,
        color: look.sideColor,
        radius: 999,
        raised: over,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: scale.scale(18),
            minHeight: scale.scale(18),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (mark != null) ...[
                  IconTheme.merge(
                    data: IconThemeData(
                      color: look.foregroundColor ?? c.ink,
                      size: hologramGlyphSize(context, 12),
                    ),
                    child: mark,
                  ),
                  const SizedBox(width: 4),
                ],
                Text(
                  words,
                  maxLines: 1,
                  style: theme.textTheme.labelSmall.copyWith(
                    color: look.foregroundColor ?? c.ink,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final said = semanticLabel ?? words;
    final shown = Semantics(
      label: said,
      container: said != null,
      child: ExcludeSemantics(child: tag),
    );
    final host = child;
    if (host == null) return shown;
    // Centred on the host's top end corner, so a longer count grows away
    // from the host rather than over it.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        host,
        PositionedDirectional(
          top: words == null ? 2 : 0,
          end: words == null ? 2 : 0,
          child: FractionalTranslation(
            translation: Offset(rtl ? -0.5 : 0.5, -0.5),
            child: shown,
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(EnumProperty<HologramTone?>('tone', tone, defaultValue: null));
  }
}

/// A round avatar: [initials] in a disc of light, or a [child] (a
/// picture) cut to the disc. The disc blanks what is behind it, so
/// overlapping avatars never add their light up.
///
/// ```dart
/// const HologramAvatar(initials: 'AK', semanticLabel: 'Ana Kova')
/// ```
///
/// {@category Display}
class HologramAvatar extends StatelessWidget {
  /// An avatar of [initials] or a [child].
  const HologramAvatar({
    super.key,
    this.initials,
    this.child,
    this.size = 40,
    this.color,
    this.semanticLabel,
    this.style,
  }) : assert(initials != null || child != null);

  /// One or two letters.
  final String? initials;

  /// A picture, cut to the disc.
  final Widget? child;

  /// Its diameter.
  final double size;

  /// Its light; the palette's when null.
  final Color? color;

  /// What a screen reader hears: the person's name.
  final String? semanticLabel;

  /// Its style over [HologramThemeData.avatarStyle]: `sideColor` (its
  /// light), `foregroundColor` (the initials).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.avatarStyle], const {});
    final picture = child;
    final letters = initials;
    final face = picture != null
        ? ClipOval(
            child: SizedBox.square(dimension: size, child: picture),
          )
        : HologramSurface(
            kind: HologramSurfaceKind.control,
            color: color ?? look.sideColor,
            radius: size / 2,
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(size * 0.14),
                // The initials keep inside the disc at any text size.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    letters!,
                    maxLines: 1,
                    textScaler: TextScaler.noScaling,
                    style: theme.textTheme.bodyStrong.copyWith(
                      fontSize: size * 0.38,
                      height: 1,
                      color: look.foregroundColor ?? c.ink,
                    ),
                  ),
                ),
              ),
            ),
          );
    return Semantics(
      label: semanticLabel ?? letters,
      image: picture != null,
      container: true,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: ClipOval(
            child: ColoredBox(color: c.room, child: face),
          ),
        ),
      ),
    );
  }
}

/// Avatars overlapping in a row, the first on top; past [max], a disc that
/// counts the rest.
///
/// ```dart
/// HologramAvatarGroup(max: 3, semanticLabel: 'Five people', children: const [
///   HologramAvatar(initials: 'AK'), HologramAvatar(initials: 'KO'),
/// ])
/// ```
///
/// {@category Display}
class HologramAvatarGroup extends StatelessWidget {
  /// A row of [children].
  const HologramAvatarGroup({
    super.key,
    required this.children,
    this.max,
    this.overlap = 10,
    this.size = 40,
    this.semanticLabel,
    this.style,
  });

  /// The avatars, each [size] across.
  final List<Widget> children;

  /// The most shown; the rest are counted.
  final int? max;

  /// How far each overlaps the one before, at most: less where it would
  /// reach a face's initials.
  final double overlap;

  /// Each avatar's diameter.
  final double size;

  /// What a screen reader hears for the group; null reads each avatar.
  final String? semanticLabel;

  /// The count's style, as [HologramAvatar.style].
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final most = max;
    final shown = most == null || children.length <= most
        ? children
        : children.sublist(0, most);
    final rest = children.length - shown.length;
    final words = RawWidgetsLocalizations.of(context);
    final items = [
      ...shown,
      if (rest > 0)
        HologramAvatar(
          initials: '+${words.formatDecimal(rest)}',
          size: size,
          style: style,
        ),
    ];
    final theme = HologramTheme.of(context);
    final room = theme.colors.room;
    // The first on top: the ring cut round each face covers [overlap] and
    // two more of the next. The faces overlap less where that would reach
    // a face's initials, so both letters stay whole.
    var reach = overlap;
    for (final item in items.skip(1)) {
      if (item is! HologramAvatar || item.child != null) continue;
      final letters = item.initials;
      if (letters == null) continue;
      final painter = TextPainter(
        text: TextSpan(
          text: letters,
          style: theme.textTheme.bodyStrong.copyWith(
            fontSize: item.size * 0.38,
            height: 1,
          ),
        ),
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout();
      // The initials scale down to the disc less 14% a side.
      final across = math.min(painter.width, size * 0.72);
      painter.dispose();
      reach = math.min(reach, (size - across) / 2 - 3);
    }
    final step = size - math.max(0.0, reach);
    return Semantics(
      label: semanticLabel,
      container: true,
      child: ExcludeSemantics(
        excluding: semanticLabel != null,
        child: SizedBox(
          width: size + step * (items.length - 1),
          height: size,
          child: Stack(
            children: [
              // Last first, so the first paints on top.
              for (final (i, item) in items.indexed.toList().reversed)
                PositionedDirectional(
                  start: step * i,
                  top: 0,
                  width: size,
                  height: size,
                  // A ring of the room round each cuts it from the one it
                  // covers, so their discs and letters never touch.
                  child: CustomPaint(painter: _Cutout(room), child: item),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(IntProperty('max', max, defaultValue: null));
  }
}

class _Cutout extends CustomPainter {
  const _Cutout(this.room);

  final Color room;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawCircle(
    size.center(Offset.zero),
    size.shortestSide / 2 + 2,
    Paint()..color = room,
  );

  @override
  bool shouldRepaint(_Cutout old) => old.room != room;
}

/// A picture in a frame of light, cut to its corners, with a caption under
/// it. With no [child] it is a placeholder plane with a glyph (the picture
/// is still loading, or there is none).
///
/// ```dart
/// HologramMedia(aspectRatio: 4 / 3, caption: const Text('The studio, May'), semanticLabel: 'A desk by a window', child: photo)
/// ```
///
/// {@category Display}
class HologramMedia extends StatelessWidget {
  /// A frame round [child].
  const HologramMedia({
    super.key,
    this.child,
    this.aspectRatio,
    this.caption,
    this.placeholderIcon,
    this.semanticLabel,
    this.style,
  });

  /// The picture.
  final Widget? child;

  /// Its width over its height; the child's own when null.
  final double? aspectRatio;

  /// Words under it.
  final Widget? caption;

  /// The placeholder's glyph; a picture's when null.
  final Widget? placeholderIcon;

  /// What a screen reader hears of the picture.
  final String? semanticLabel;

  /// Its style over [HologramThemeData.mediaStyle]: `sideColor` (its
  /// light).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.mediaStyle], const {});
    final radius = theme.panelRadius;
    final picture = child;
    Widget frame = picture == null
        ? HologramSurface(
            kind: HologramSurfaceKind.plane,
            color: look.sideColor,
            radius: radius,
            child: Center(
              child: IconTheme.merge(
                data: IconThemeData(
                  color: c.inkFaint,
                  size: hologramGlyphSize(context, 28),
                ),
                child: placeholderIcon ?? const Icon(LucideIcons.image),
              ),
            ),
          )
        : Stack(
            fit: StackFit.passthrough,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: picture,
              ),
              // The frame's edge of light over the picture.
              Positioned.fill(
                child: IgnorePointer(
                  child: HologramSurface(
                    kind: HologramSurfaceKind.control,
                    color: look.sideColor,
                    radius: radius,
                    light: HologramLight.of(
                      HologramSurfaceKind.control,
                      const {},
                      colors: c,
                      effects: theme.effects,
                    ).copyWith(fill: 0, bloom: 0),
                  ),
                ),
              ),
            ],
          );
    final ratio = aspectRatio;
    if (ratio != null) frame = AspectRatio(aspectRatio: ratio, child: frame);
    if (picture == null && ratio == null) {
      frame = SizedBox(height: 160, child: frame);
    }
    frame = Semantics(
      label: semanticLabel,
      image: true,
      container: true,
      child: ExcludeSemantics(child: frame),
    );
    final words = caption;
    if (words == null) return frame;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        frame,
        const SizedBox(height: 8),
        DefaultTextStyle(
          style: theme.textTheme.caption.copyWith(color: c.inkMuted),
          child: words,
        ),
      ],
    );
  }
}

/// A thin rule of light across its box ([space] tall, the rule in the
/// middle), [indent] in from the start and [endIndent] from the end; or,
/// [HologramDivider.vertical], down its box.
///
/// {@category Display}
class HologramDivider extends StatelessWidget {
  /// A rule across.
  const HologramDivider({
    super.key,
    this.space = 16,
    this.indent = 0,
    this.endIndent = 0,
    this.style,
  }) : axis = Axis.horizontal;

  /// A rule down.
  const HologramDivider.vertical({
    super.key,
    this.space = 16,
    this.indent = 0,
    this.endIndent = 0,
    this.style,
  }) : axis = Axis.vertical;

  /// Which way it runs.
  final Axis axis;

  /// The room it takes across its rule.
  final double space;

  /// How far in from the start (the top, down) it begins.
  final double indent;

  /// How far in from the end (the bottom, down) it stops.
  final double endIndent;

  /// Its style over [HologramThemeData.dividerStyle]: `sideColor`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final look = RawStyleOf([style, theme.dividerStyle], const {});
    final rule = ColoredBox(color: look.sideColor ?? theme.colors.rule);
    final across = axis == Axis.horizontal;
    return SizedBox(
      width: across ? null : space,
      height: across ? space : null,
      child: Center(
        child: Padding(
          padding: across
              ? EdgeInsetsDirectional.only(start: indent, end: endIndent)
              : EdgeInsets.only(top: indent, bottom: endIndent),
          child: SizedBox(
            width: across ? double.infinity : 1,
            height: across ? 1 : double.infinity,
            child: rule,
          ),
        ),
      ),
    );
  }
}

/// A term and what it comes to, for a [HologramDescriptionList].
///
/// {@category Display}
@immutable
class HologramDescription {
  /// [term] and its [details].
  const HologramDescription(this.term, this.details);

  /// The term: Status, Owner.
  final String term;

  /// What it comes to.
  final Widget details;
}

/// Terms and what they come to (Status: Open; Owner: Ana), a rule of light
/// between the pairs: side by side while there is room, the term over its
/// details when [stacked] or when the list is narrow. A screen reader
/// hears each pair as one.
///
/// ```dart
/// HologramDescriptionList(items: const [
///   HologramDescription('Status', Text('Open')),
///   HologramDescription('Owner', Text('Ana Kova')),
/// ])
/// ```
///
/// {@category Display}
class HologramDescriptionList extends StatelessWidget {
  /// A list of [items].
  const HologramDescriptionList({
    super.key,
    required this.items,
    this.stacked,
    this.termFlex = 2,
    this.detailsFlex = 3,
    this.style,
  });

  /// The pairs.
  final List<HologramDescription> items;

  /// Whether each term stands over its details; null decides by width.
  final bool? stacked;

  /// The term's share of a line, beside its details.
  final int termFlex;

  /// The details' share of a line.
  final int detailsFlex;

  /// Its style over [HologramThemeData.descriptionListStyle]: `sideColor`
  /// (its rules), `textStyle` (the details).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.descriptionListStyle], const {});
    final termStyle = theme.textTheme.label.copyWith(color: c.inkMuted);
    final detailStyle = theme.textTheme.body
        .merge(look.textStyle)
        .copyWith(color: c.ink);
    return LayoutBuilder(
      builder: (context, box) {
        final em = MediaQuery.textScalerOf(context)
            .scale(theme.textTheme.body.fontSize ?? 15);
        final over = stacked ?? box.maxWidth < 22 * em;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, item) in items.indexed) ...[
              if (i > 0)
                SizedBox(
                  height: 1,
                  child: ColoredBox(color: look.sideColor ?? c.rule),
                ),
              MergeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: over
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.term, style: termStyle),
                            const SizedBox(height: 2),
                            DefaultTextStyle(
                              style: detailStyle,
                              child: item.details,
                            ),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Expanded(
                              flex: termFlex,
                              child: Text(item.term, style: termStyle),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: detailsFlex,
                              child: DefaultTextStyle(
                                style: detailStyle,
                                child: item.details,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('items', items.length));
  }
}

/// The heading over a section of a page or a list: small words in the
/// muted ink over a rule of light, a key or a count at its end. A screen
/// reader hears it as a heading.
///
/// ```dart
/// const HologramSectionHeader(Text('Today'))
/// ```
///
/// {@category Display}
class HologramSectionHeader extends StatelessWidget {
  /// A heading of [text].
  const HologramSectionHeader(
    this.text, {
    super.key,
    this.trailing,
    this.ruled = true,
    this.style,
  });

  /// Its words.
  final Widget text;

  /// What stands at its end: a key, a count.
  final Widget? trailing;

  /// Whether a rule runs under it.
  final bool ruled;

  /// Its style over [HologramThemeData.sectionHeaderStyle]:
  /// `foregroundColor`, `sideColor` (the rule), `textStyle`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.sectionHeaderStyle], const {});
    final end = trailing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: DefaultTextStyle(
                    style: theme.textTheme.label
                        .merge(look.textStyle)
                        .copyWith(color: look.foregroundColor ?? c.inkMuted),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    child: text,
                  ),
                ),
              ),
              if (end != null) ...[const SizedBox(width: 12), end],
            ],
          ),
        ),
        if (ruled)
          SizedBox(
            height: 1,
            child: ColoredBox(color: look.sideColor ?? c.rule),
          ),
      ],
    );
  }
}

/// The screen's main action, floating at its bottom end: a disc of dense
/// light with a glyph, or [HologramFloatingButton.extended] a pill with
/// words. Built on ui_core's `RawButton`; its [semanticLabel] is also its
/// tooltip's words where a pointer rests on it.
///
/// ```dart
/// HologramFloatingButton(icon: const Icon(LucideIcons.plus), semanticLabel: 'New task', onPressed: add)
/// ```
///
/// {@category Actions}
class HologramFloatingButton extends StatelessWidget {
  /// A disc with [icon].
  const HologramFloatingButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.focusNode,
    this.style,
  }) : label = null;

  /// A pill with [icon] and [label].
  const HologramFloatingButton.extended({
    super.key,
    required this.icon,
    required Widget this.label,
    required this.onPressed,
    this.focusNode,
    this.style,
  }) : semanticLabel = null;

  /// Its glyph.
  final Widget icon;

  /// Its words, beside the glyph.
  final Widget? label;

  /// What a screen reader hears, for a glyph alone.
  final String? semanticLabel;

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// The focus node.
  final FocusNode? focusNode;

  /// Its style over [HologramThemeData.fabStyle]: `sideColor` (its light),
  /// `minimumSize` (its height).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.fabStyle];
    final words = label;
    final scale = MediaQuery.textScalerOf(context);
    return RawToasterKeepClear(
      child: RawButton(
        onPressed: onPressed,
        focusNode: focusNode,
        semanticLabel: semanticLabel,
        mouseCursor: hologramCursor(layers),
        builder: (context, states, _) {
          final look = RawStyleOf(layers, states);
          final ink = c.isNight ? c.ink : c.onSolid;
          final side = math.max(
            look.minimumSize?.height ?? 56,
            words == null ? 0.0 : scale.scale(22) + 32,
          );
          final glyph = IconTheme.merge(
            data: IconThemeData(
              color: ink,
              size: hologramGlyphSize(context, 22),
            ),
            child: icon,
          );
          // It floats over the page: nothing under it shows through.
          return HologramSurface(
            kind: HologramSurfaceKind.primary,
            states: states,
            color: look.sideColor,
            radius: words == null ? side / 2 : 18,
            raised: true,
            child: SizedBox(
              height: side,
              width: words == null ? side : null,
              child: words == null
                  ? Center(child: glyph)
                  : Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        18,
                        0,
                        22,
                        0,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          glyph,
                          const SizedBox(width: 10),
                          DefaultTextStyle(
                            style: theme.textTheme.bodyStrong.copyWith(
                              color: ink,
                            ),
                            maxLines: 1,
                            child: words,
                          ),
                        ],
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}

/// Which side a chat message comes from.
///
/// {@category Display}
typedef HologramChatSide = RawChatSide;

/// Where a [HologramChatBubble] stands in a run of one sender's messages.
///
/// {@category Display}
typedef HologramChatRunPosition = RawChatRunPosition;

/// How far a sent message has got.
///
/// {@category Display}
typedef HologramChatStatus = RawChatStatus;

/// A chat message: a bubble at its sender's side, yours lit at the reading
/// end, theirs a faint plane at the start. The last of a run says its time
/// and how far it got; a message that failed speaks in danger, with the
/// glyph, the words and a way to try again. Built on ui_core's
/// `RawChatMessage`, which words it for a screen reader.
///
/// ```dart
/// HologramChatBubble(side: HologramChatSide.outgoing, text: 'On my way', time: sent, status: HologramChatStatus.read)
/// ```
///
/// {@category Display}
class HologramChatBubble extends StatelessWidget {
  /// A message reading [text].
  const HologramChatBubble({
    super.key,
    required this.side,
    required this.text,
    this.position = HologramChatRunPosition.single,
    this.sender,
    this.time,
    this.status,
    this.onRetry,
    this.alwaysUse24HourFormat,
    this.style,
  });

  /// Whose it is.
  final HologramChatSide side;

  /// Its words.
  final String text;

  /// Where it stands in its sender's run.
  final HologramChatRunPosition position;

  /// Who sent it, over the first of their run.
  final String? sender;

  /// When it was sent.
  final DateTime? time;

  /// How far it got.
  final HologramChatStatus? status;

  /// Called by the failed message's try-again key.
  final VoidCallback? onRetry;

  /// Whether its time reads on the 24-hour clock; the platform's when null.
  final bool? alwaysUse24HourFormat;

  /// Its style over [HologramThemeData.chatBubbleStyle] (selected when it
  /// is yours): `sideColor`, `foregroundColor`, `padding`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    return RawChatMessage(
      side: side,
      text: text,
      position: position,
      sender: sender,
      time: time,
      status: status,
      onRetry: onRetry,
      alwaysUse24HourFormat: alwaysUse24HourFormat,
      builder: (context, d) {
        final out = d.isOutgoing;
        final states = {
          if (out) WidgetState.selected,
          if (d.isFailed) WidgetState.error,
        };
        final look = RawStyleOf([style, theme.chatBubbleStyle], states);
        final small = theme.textTheme.caption.copyWith(
          color: d.isFailed ? c.danger : c.inkMuted,
        );
        final who = sender;
        // Drawn as the other looks' receipts are, "15:41 · Read"; a screen reader
        // hears the bubble's own label, joined as a list.
        final meta = [?d.timeLabel, ?d.statusLabel].join(' · ');
        final retry = d.retry;
        // By night a sent bubble is denser light than a received one, as by
        // day it is the vivid body: the two sides tell apart at a glance.
        final sent = out && c.isNight
            ? HologramLight.of(
                HologramSurfaceKind.segment,
                states,
                colors: c,
                effects: theme.effects,
                radius: 16,
              )
            : null;
        final bubble = HologramSurface(
          kind: out ? HologramSurfaceKind.segment : HologramSurfaceKind.control,
          states: states,
          color: look.sideColor,
          light: sent?.copyWith(
            light: d.isFailed ? null : look.sideColor,
            fill: sent.fill * 2.2,
            bloom: sent.bloom + 0.08,
          ),
          radius: 16,
          child: Padding(
            padding:
                look.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Text(
              text,
              style: theme.textTheme.body.copyWith(
                color: look.foregroundColor ?? c.ink,
              ),
            ),
          ),
        );
        return LayoutBuilder(
          builder: (context, box) => Align(
            alignment: d.alignment,
            widthFactor: box.maxWidth.isFinite ? null : 1,
            heightFactor: 1,
            child: ConstrainedBox(
              // A bubble keeps to four fifths of the thread.
              constraints: BoxConstraints(
                maxWidth: box.maxWidth.isFinite ? box.maxWidth * 0.8 : 420,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: out
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  if (!out && d.opensRun && who != null) ...[
                    // On the bubble's edge, as the time under the run: one
                    // edge for the words round a run.
                    Text(
                      who,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.caption.copyWith(
                        color: c.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  bubble,
                  if (d.closesRun && (meta.isNotEmpty || retry != null)) ...[
                    const SizedBox(height: 4),
                    // On the bubble's edge, under its start (its end for one
                    // sent): set in, it lined up with neither the bubble nor
                    // the sender's name.
                    Wrap(
                      alignment: out ? WrapAlignment.end : WrapAlignment.start,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      children: [
                        if (d.isFailed)
                          IconTheme.merge(
                            data: IconThemeData(
                              color: c.danger,
                              size: hologramGlyphSize(context, 14),
                            ),
                            child: HologramTheme.glyph(context, RawGlyph.error),
                          ),
                        if (meta.isNotEmpty) Text(meta, style: small),
                        if (retry != null)
                          // An action, not more of the note: the link's
                          // light, heavier, underlined.
                          HologramLink(
                            Text(
                              l.retryButtonLabel,
                              style: TextStyle(
                                fontSize: small.fontSize,
                                height: small.height,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            onPressed: retry,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
