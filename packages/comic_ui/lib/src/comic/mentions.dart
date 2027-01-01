/// Mentions and commands in a text field.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'balloons.dart';
import 'component_themes.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/pop.dart';
import 'parts/content.dart';
import 'parts/corners.dart';
import 'parts/glyph.dart';
import 'parts/lettering.dart';
import 'parts/style_guard.dart';
import 'raised.dart';
import 'styled.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Shows a list in a text field when the user types a sign such as "@" or "/",
/// to insert a name or something else.
///
/// Give the text field in [child] a [RawMentionsController]; its `mentions` has
/// what was inserted. One Backspace deletes an inserted name.
///
/// ```dart
/// ComicMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: ComicTextField(labelText: 'Comment', controller: comment))
/// ```
class ComicMentions extends StatelessWidget {
  /// Lists for the text field in [child].
  const ComicMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// The background colour of a mention; the yellow of captions when null.
  final Color Function(RawMention mention)? colorOf;

  /// The widget with the text field.
  final Widget child;

  /// Its style, over [ComicComponentThemes.mentionsStyle], then
  /// [ComicComponentThemes.menuStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `side`,
  /// `shape`, `borderRadius`, `corners` and `textStyle`. The balloon has one
  /// radius: that of the top left corner.
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final layers = [style, t.components.mentionsStyle, t.components.menuStyle];
    final look = comicStyleOf(layers, const {});
    Color marker(RawMention mention) => colorOf?.call(mention) ?? c.caption;
    return RawMentions(
      triggers: triggers,
      pieceStyle: (mention) => TextStyle(
        color: comicColorOn(marker(mention), c.onCaption, [c.onPaper, c.paper]),
      ),
      pieceDecoration: (mention) => BoxDecoration(
        color: marker(mention),
        borderRadius: const BorderRadius.all(Radius.circular(3)),
      ),
      highlightFollowsPointer: true,
      gap: 0,
      motion: comicListMotion,
      surfaceBuilder: (context, list) => ComicListPop(
        child: _Balloon(look: look, child: list),
      ),
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          ComicSpace.near,
          ComicSpace.close,
          ComicSpace.near,
          ComicSpace.tight,
        ),
        child: Text(
          comicUpper(label, Localizations.maybeLocaleOf(context)),
          semanticsLabel: label,
          style: t.type.text(
            12,
            1.2,
            weight: FontWeight.w800,
            color: c.textSecondary,
            tracking: .06,
          ),
        ),
      ),
      loadingBuilder: (context) => comicSearchNote(
        context,
        RawWidgetsLocalizations.of(context).loadingLabel,
        style,
      ),
      errorBuilder: (context, error) =>
          comicSearchFailed(context, error, style),
      optionBuilder: (context, option, states) =>
          _Line(option: option, states: states, layers: layers),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('triggers', [
          for (final trigger in triggers) trigger.sign,
        ]),
      )
      ..add(
        ObjectFlagProperty<Color Function(RawMention mention)>.has(
          'colorOf',
          colorOf,
        ),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

// How wide the list is at the reader's normal text size.
const double _width = 300;

// The list's balloon, its tail at the sign that was typed: over the balloon where
// it hangs below the line, under it where it stands above.
class _Balloon extends StatelessWidget {
  const _Balloon({required this.look, required this.child});

  final RawStyleOf look;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final place = RawMentions.placeOf(context);
    final below = place?.side != RawPopoverSide.above;
    final width = math.min(
      MediaQuery.textScalerOf(context).scale(_width),
      MediaQuery.sizeOf(context).width - 2 * ComicSpace.gap,
    );
    final side = comicBorderSide(t, look, c.darkModeLine, 3);
    final own = comicPartShape(
      t,
      look,
      RawCorner.medium,
      own: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    );
    final shape = switch (own) {
      ComicBalloonBorder() => own,
      RoundedRectangleBorder(:final borderRadius) => ComicBalloonBorder(
        radius: borderRadius.resolve(Directionality.of(context)).topLeft.x,
      ),
      _ => const ComicBalloonBorder(radius: 16),
    }.copyWith(side: side, tail: below ? ComicTail.top : ComicTail.bottomStart);
    return SizedBox(
      width: width,
      child: CustomPaint(
        painter: _BalloonPainter(
          shape: shape,
          color: look.backgroundColor ?? c.card,
          place: place,
          direction: Directionality.of(context),
        ),
        child: Padding(
          padding: shape.dimensions.add(const EdgeInsets.all(ComicSpace.tight)),
          child: child,
        ),
      ),
    );
  }
}

// The balloon, its tail where the sign is once the list has its place.
class _BalloonPainter extends CustomPainter {
  _BalloonPainter({
    required this.shape,
    required this.color,
    required this.place,
    required this.direction,
  }) : super(repaint: place?.surfaceRect);

  final ComicBalloonBorder shape;
  final Color color;
  final RawPopoverInfo? place;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final box = place?.surfaceRect.value;
    // The sign's middle along the list's edge, from the reading start.
    final from = box == null ? null : place!.anchorRect.center.dx - box.left;
    final at = from == null
        ? null
        : (direction == TextDirection.rtl ? size.width - from : from) /
              size.width;
    final painter = ShapeDecoration(
      color: color,
      shape: shape.copyWith(tailAt: at?.clamp(0.0, 1.0)),
    ).createBoxPainter(() {});
    painter.paint(
      canvas,
      Offset.zero,
      ImageConfiguration(size: size, textDirection: direction),
    );
    painter.dispose();
  }

  @override
  bool? hitTest(Offset position) => null;

  @override
  bool shouldRepaint(_BalloonPainter old) =>
      old.shape != shape ||
      old.color != color ||
      old.place != place ||
      old.direction != direction;
}

// A line of the list as a menu's row: what leads it, its name, what is said under
// it, and a chevron where it opens a list of its own.
class _Line extends StatelessWidget {
  const _Line({
    required this.option,
    required this.states,
    required this.layers,
  });

  final RawMentionOption option;
  final Set<WidgetState> states;
  final List<ComicStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf(layers, states);
    final note = option.subtitle;
    return ComicMenuRowBox(
      states: states,
      shape: t.shapes.small,
      foreground: look.foregroundColor,
      textStyle: look.textStyle,
      icon: option.leading,
      iconSize: 30,
      label: Text(option.title),
      note: note == null ? null : Text(note),
      trailing: option.isList ? const ComicGlyph(RawGlyph.chevronEnd) : null,
    );
  }
}
