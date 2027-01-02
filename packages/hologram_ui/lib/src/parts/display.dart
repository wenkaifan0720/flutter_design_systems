import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'actions.dart' show HologramLink;
import 'common.dart';

/// A small label for a number or a status.
///
/// Alone it stands beside other things, as "New". With a [child] it is at the
/// top end corner of it, as the number of new messages on a bell. Without a
/// [label] it is a dot.
///
/// ```dart
/// HologramBadge(label: '3', semanticLabel: '3 unread', child: const Icon(LucideIcons.bell))
/// ```
///
/// {@category Display}
class HologramBadge extends StatelessWidget {
  /// A badge with a [label], or a dot.
  const HologramBadge({
    super.key,
    this.label,
    this.child,
    this.tone = HologramTone.danger,
    this.icon,
    this.semanticLabel,
    this.style,
  });

  /// The text; null shows a dot.
  final String? label;

  /// What it is on, such as an icon.
  final Widget? child;

  /// The status whose colour it has: danger by default. Null uses the accent
  /// colour.
  final HologramTone? tone;

  /// An icon before the text.
  final Widget? icon;

  /// What a screen reader says; null uses [label].
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.badgeStyle].
  ///
  /// Uses `sideColor` for the surface and `foregroundColor` for the text.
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
          effects: look.effects,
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
        effects: look.effects,
        radius: hologramRoundEnd(theme),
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

/// A round picture of a person, or their initials.
///
/// ```dart
/// const HologramAvatar(initials: 'AK', semanticLabel: 'Ana Kova')
/// ```
///
/// {@category Display}
class HologramAvatar extends StatelessWidget {
  /// An avatar with [initials] or a [child].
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

  /// A picture, cut to a circle.
  final Widget? child;

  /// The width.
  final double size;

  /// The colour; null uses that of the style, or the accent colour.
  final Color? color;

  /// The name of the person for a screen reader; null uses the initials.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.avatarStyle].
  ///
  /// Uses `sideColor` for the circle and `foregroundColor` for the initials.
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
            effects: look.effects,
            radius: size / 2,
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(size * 0.14),
                // The initials keep inside the disc at any text size.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    letters!,
                    // A count reads "+2" in either direction.
                    textDirection: letters.startsWith('+')
                        ? TextDirection.ltr
                        : null,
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

/// Avatars in a row that overlap, with the first in front. With more than
/// [max], the last one shows how many are left.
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

  /// The avatars, each [size] wide.
  final List<Widget> children;

  /// The most avatars to show; null shows all.
  final int? max;

  /// How far they overlap. It is less where the initials would be covered.
  final double overlap;

  /// The width of each avatar.
  final double size;

  /// The name of the group for a screen reader; null reads each avatar.
  final String? semanticLabel;

  /// The style of the last one with the number, as [HologramAvatar.style].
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

/// A picture in a frame, with a caption below it.
///
/// Without a [child] it shows an icon, as while the picture loads.
///
/// ```dart
/// HologramMedia(aspectRatio: 4 / 3, caption: const Text('The studio, May'), semanticLabel: 'A desk by a window', child: photo)
/// ```
///
/// {@category Display}
class HologramMedia extends StatelessWidget {
  /// A frame for [child].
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

  /// The width divided by the height; null uses that of the picture.
  final double? aspectRatio;

  /// The text below it.
  final Widget? caption;

  /// The icon while there is no picture; null uses that of a picture.
  final Widget? placeholderIcon;

  /// What a screen reader says for the picture.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.mediaStyle].
  ///
  /// Uses `sideColor` for the frame.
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
            effects: look.effects,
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
                    effects: look.effects,
                    radius: radius,
                    light: HologramLight.of(
                      HologramSurfaceKind.control,
                      const {},
                      colors: c,
                      effects: look.effects ?? theme.effects,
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

/// A thin line between things, across or, with [HologramDivider.vertical],
/// down.
///
/// {@category Display}
class HologramDivider extends StatelessWidget {
  /// A line across.
  const HologramDivider({
    super.key,
    this.space = 16,
    this.indent = 0,
    this.endIndent = 0,
    this.style,
  }) : axis = Axis.horizontal;

  /// A line down.
  const HologramDivider.vertical({
    super.key,
    this.space = 16,
    this.indent = 0,
    this.endIndent = 0,
    this.style,
  }) : axis = Axis.vertical;

  /// The direction of the line.
  final Axis axis;

  /// The space it takes, with the line in the middle.
  final double space;

  /// The space before the line at the start, or at the top of a vertical one.
  final double indent;

  /// The space after the line at the end, or at the bottom of a vertical one.
  final double endIndent;

  /// Its style, over [HologramThemeData.dividerStyle].
  ///
  /// Uses `sideColor`.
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

/// A name and its value, for a [HologramDescriptionList].
///
/// {@category Display}
@immutable
class HologramDescription {
  /// A [term] with its [details].
  const HologramDescription(this.term, this.details);

  /// The name, such as "Status".
  final String term;

  /// The value.
  final Widget details;
}

/// A list of names and values, with lines between them.
///
/// They are side by side, or one above the other when the list is narrow or
/// [stacked]. A screen reader reads each pair as one.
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

  /// The names and values.
  final List<HologramDescription> items;

  /// Whether the values are below the names; null decides by the width.
  final bool? stacked;

  /// How much of a line the name takes, compared with [detailsFlex].
  final int termFlex;

  /// How much of a line the value takes, compared with [termFlex].
  final int detailsFlex;

  /// Its style, over [HologramThemeData.descriptionListStyle].
  ///
  /// Uses `sideColor` for the lines and `textStyle` for the values.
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

/// A small heading above a section of a page or a list, with a line below it.
///
/// A screen reader says that it is a heading.
///
/// ```dart
/// const HologramSectionHeader(Text('Today'))
/// ```
///
/// {@category Display}
class HologramSectionHeader extends StatelessWidget {
  /// A heading with [text].
  const HologramSectionHeader(
    this.text, {
    super.key,
    this.trailing,
    this.ruled = true,
    this.style,
  });

  /// The text.
  final Widget text;

  /// What is at the end, such as a button or a number.
  final Widget? trailing;

  /// Whether there is a line below it.
  final bool ruled;

  /// Its style, over [HologramThemeData.sectionHeaderStyle].
  ///
  /// Uses `foregroundColor` and `textStyle` for the text and `sideColor` for
  /// the line.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.sectionHeaderStyle], const {});
    final end = trailing;
    return hologramHeading(
      text,
      Column(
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
      ),
    );
  }
}

/// A floating button for the main action of a page: round with an icon, or with
/// a label too as [HologramFloatingButton.extended].
///
/// Its [semanticLabel] is also shown as a tooltip.
///
/// ```dart
/// HologramFloatingButton(icon: const Icon(LucideIcons.plus), semanticLabel: 'New task', onPressed: add)
/// ```
///
/// {@category Actions}
class HologramFloatingButton extends StatelessWidget {
  /// A round button with an [icon].
  const HologramFloatingButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.focusNode,
    this.style,
  }) : label = null;

  /// A button with an [icon] and a [label].
  const HologramFloatingButton.extended({
    super.key,
    required this.icon,
    required Widget this.label,
    required this.onPressed,
    this.focusNode,
    this.style,
  }) : semanticLabel = null;

  /// The icon.
  final Widget icon;

  /// The label beside the icon.
  final Widget? label;

  /// The name for a screen reader, for a button without a label.
  final String? semanticLabel;

  /// Called on a tap; null disables the button.
  final VoidCallback? onPressed;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [HologramThemeData.fabStyle].
  ///
  /// Uses `sideColor` for the surface, `minimumSize` for the height, and
  /// `mouseCursor`.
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
          final ink = c.isDark ? c.ink : c.onSolid;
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
            effects: look.effects,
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

/// Whether a chat message was sent or received.
///
/// {@category Display}
typedef HologramChatSide = RawChatSide;

/// The position of a [HologramChatBubble] among several messages of one person.
///
/// {@category Display}
typedef HologramChatRunPosition = RawChatRunPosition;

/// Whether a message is being sent, was sent, was read or failed.
///
/// {@category Display}
typedef HologramChatStatus = RawChatStatus;

/// A message in a chat, at the end when it was sent and at the start when it
/// was received.
///
/// The last of several messages also shows its time and its status. A message
/// that failed has the danger colour and a button to try again.
///
/// ```dart
/// HologramChatBubble(side: HologramChatSide.outgoing, text: 'On my way', time: sent, status: HologramChatStatus.read)
/// ```
///
/// {@category Display}
class HologramChatBubble extends StatelessWidget {
  /// A message with [text].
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

  /// Whether it was sent or received.
  final HologramChatSide side;

  /// The text.
  final String text;

  /// Its position among several messages of the same person.
  final HologramChatRunPosition position;

  /// The name of the person, shown above the first of several received
  /// messages.
  final String? sender;

  /// When it was sent.
  final DateTime? time;

  /// The status of a sent message.
  final HologramChatStatus? status;

  /// Called by the button to try again, for a message that failed.
  final VoidCallback? onRetry;

  /// Whether the time has 24 hours; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// Its style, over [HologramThemeData.chatBubbleStyle], with
  /// [WidgetState.selected] for a sent message.
  ///
  /// Uses `sideColor` for the surface, `foregroundColor` and `padding`.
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
        // In dark mode a sent bubble is denser light than a received one, as in
        // light mode it is the vivid body: the two sides tell apart at a
        // glance.
        final sent = out && c.isDark
            ? HologramLight.of(
                HologramSurfaceKind.segment,
                states,
                colors: c,
                effects: look.effects ?? theme.effects,
                radius: hologramCorner(theme, 16),
              )
            : null;
        final bubble = HologramSurface(
          kind: out ? HologramSurfaceKind.segment : HologramSurfaceKind.control,
          states: states,
          color: look.sideColor,
          effects: look.effects,
          light: sent?.copyWith(
            light: d.isFailed ? null : look.sideColor,
            fill: sent.fill * 2.2,
            bloom: sent.bloom + 0.08,
          ),
          radius: hologramCorner(theme, 16),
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
                                leadingDistribution:
                                    TextLeadingDistribution.even,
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
