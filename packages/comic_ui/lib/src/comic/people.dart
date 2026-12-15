// People: initials or a caller-supplied portrait, a compact row and a cast standing in a line.
import 'package:flutter/foundation.dart';

import 'component_themes.dart';
import 'parts/style_guard.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show upperCaseFor;

import 'parts/picture.dart';

import 'layout.dart';
import 'press.dart' show ComicScreened;
import 'theme.dart';
import 'knobs.dart' show ComicSpace;

class _RingPainter extends CustomPainter {
  _RingPainter(this.color, this.width, this.dashed);
  final Color color;
  final double width;
  final bool dashed;
  @override
  void paint(Canvas canvas, Size s) {
    final r = s.shortestSide / 2 - width / 2;
    final c = s.center(Offset.zero);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    if (!dashed) {
      canvas.drawCircle(c, r, p);
      return;
    }
    final n = math.max(8, (2 * math.pi * r / (width * 3)).round());
    final sweep = 2 * math.pi / n;
    final box = Rect.fromCircle(center: c, radius: r);
    for (var i = 0; i < n; i++) {
      canvas.drawArc(box, i * sweep, sweep * .6, false, p);
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) =>
      o.color != color || o.width != width || o.dashed != dashed;
}

/// A person in a ring: their picture ([image]) if you have one, a portrait widget if you supply one, or else their initials. Any
/// name goes in [semanticLabel], for a screen reader. [isCurrentUser] is the viewer, marked in the act colour. [out] is someone who isn't coming: a dashed ghost.
/// It keeps its size at its column's start, grown with the reader's text as the name beside it is ([sizeIn]).
/// Use `ComicPerson.seeded('Sam Doe')` to derive the initials from a name.
///
/// ```dart
/// ComicPerson(initials: 'AB', size: 36)
/// ```
class ComicPerson extends StatelessWidget {
  /// Creates a [ComicPerson].
  const ComicPerson({
    super.key,
    this.style,
    this.initials,
    this.portrait,
    this.image,
    this.isCurrentUser = false,
    this.out = false,
    this.size = 36,
    this.semanticLabel,
    this.fillIndex = 0,
  });

  /// This person's style, over [ComicComponentThemes.avatarStyle]: fill (the head), side or edge (the ring), text style and foreground (the initials).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `padding` and
  /// `textStyle`.
  final ComicStyle? style;

  /// Uses the first letters of the name as a monogram.
  factory ComicPerson.seeded(
    String name, {
    Key? key,
    bool isCurrentUser = false,
    bool out = false,
    double size = 36,
  }) => ComicPerson(
    key: key,
    initials: name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part.characters.first)
        .join(),
    isCurrentUser: isCurrentUser,
    out: out,
    size: size,
    semanticLabel: name,
  );

  /// Letters shown when no portrait is supplied.
  final String? initials;

  /// The person's picture, such as an `AssetImage` or a `NetworkImage`; their initials show until it loads, and if it
  /// never does.
  final ImageProvider? image;

  /// The person's name, for a screen reader; the ring draws only their picture or initials.
  final String? semanticLabel;

  /// An optional caller-supplied portrait widget.
  final Widget? portrait;

  /// Marks content that belongs to the current viewer.
  final bool isCurrentUser;

  /// Marks a person as unavailable with a dashed ring.
  final bool out;

  /// Its size at the reader's usual text size, in logical pixels; [sizeIn] is the size it draws.
  final double size;

  /// The size it draws in [context]: [size] grown with the reader's text, as the name beside it grows, to twice at
  /// most.
  double sizeIn(BuildContext context) =>
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 2).scale(size);

  /// With initials: which of three fills (lamp, shade's tint, you).
  final int fillIndex;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.avatarStyle], const {});
    final c = t.colors;
    // The ring's weight goes by the size asked for; the head grows with the reader's text.
    final ring = this.size <= 30 ? t.rule(2) : t.borderWidth(2.5);
    final size = sizeIn(context);
    final fill =
        look.backgroundColor ?? (isCurrentUser ? c.currentUserHead : c.head);
    final monoFill =
        look.backgroundColor ??
        switch (fillIndex % 3) {
          0 => c.caption,
          1 => c.monogramSecondary,
          _ => c.monogramTertiary,
        };
    // The letters keep inside the square the round head holds, so large text shrinks them there rather than over
    // the ring.
    final monogram = Center(
      child: Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            EdgeInsets.fromLTRB(
              size * .15,
              size * .15 + 1,
              size * .15,
              size * .15,
            ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            // Each letter on its own: initials are not a word.
            initials == null
                ? '?'
                : [
                    for (final letter in initials!.characters)
                      upperCaseFor(
                        letter,
                        Localizations.maybeLocaleOf(context),
                      ),
                  ].join(),
            maxLines: 1,
            // The head has grown with the reader's text already; its letters keep their share of it.
            textScaler: TextScaler.noScaling,
            style: comicTextStyle(
              t.type.letter(
                size * .44,
                lineHeight: 1,
                color: c.onCaption,
                tracking: .04,
              ),
              look,
            ),
          ),
        ),
      ),
    );
    final picture = image;
    final Widget inside = picture != null
        ? comicPicture(
            picture,
            placeholder: ColoredBox(color: monoFill, child: monogram),
          )
        : portrait != null
        ? ColoredBox(color: fill, child: portrait!)
        : ColoredBox(color: monoFill, child: monogram);
    final ringInk =
        look.sideColor ??
        look.side?.color ??
        (isCurrentUser ? c.currentUserHeadRing : c.headRing);
    final head = CustomPaint(
      foregroundPainter: _RingPainter(ringInk, ring, out),
      child: ClipOval(child: inside),
    );
    return comicOwnSize(
      width: size,
      height: size,
      // A screen reader hears the name, not the letters in capitals as well.
      child: Semantics(
        image: true,
        label: semanticLabel ?? initials,
        excludeSemantics: true,
        child: ComicScreened(
          on: out,
          amount: c.dark ? .28 : .45,
          // Out of the set, not disabled: the face screened back as it is.
          muteFill: false,
          child: head,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('initials', initials, defaultValue: null))
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'isCurrentUser',
          value: isCurrentUser,
          ifTrue: 'isCurrentUser',
          defaultValue: false,
        ),
      )
      ..add(FlagProperty('out', value: out, ifTrue: 'out', defaultValue: false))
      ..add(DoubleProperty('size', size, defaultValue: 36))
      ..add(IntProperty('fillIndex', fillIndex, defaultValue: 0));
  }
}

/// A row of people, tightly. Past [max] it counts the rest as a small "+3". An empty list draws nothing. [overlap] is the
/// group's stack. It stays on one line, at its column's start.
///
/// ```dart
/// ComicPeople(const [ComicPerson(initials: 'AB', size: 28), ComicPerson(initials: 'CD', size: 28)])
/// ```
class ComicPeople extends StatelessWidget {
  /// Creates a [ComicPeople].
  const ComicPeople(
    this.people, {
    super.key,
    this.style,
    this.max = 5,
    this.overlap = false,
  }) : assert(max > 0, 'a row of people shows at least one');

  /// This people's style, over [ComicComponentThemes.avatarStyle]: text style and foreground (the count of the rest).
  ///
  /// `padding` doesn't apply: its surfaces overlap in a row, with no space of the row's own.
  ///
  /// Reads only `foreground` and `textStyle`.
  final ComicStyle? style;

  /// People displayed beside this content.
  final List<ComicPerson> people;

  /// The greatest number of people shown before a remaining-count label.
  final int max;

  /// Overlaps neighboring portraits.
  final bool overlap;
  @override
  Widget build(BuildContext context) {
    if (people.isEmpty) return const SizedBox.shrink();
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.avatarStyle], const {});
    final shown = people.take(max).toList();
    final more = people.length - shown.length;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < shown.length; i++)
            overlap && i > 0
                ? Align(
                    widthFactor: .75,
                    alignment: AlignmentDirectional.centerEnd,
                    child: shown[i],
                  )
                : Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: i == 0 ? 0 : ComicSpace.nib,
                    ),
                    child: shown[i],
                  ),
          if (more > 0)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: ComicSpace.tight,
              ),
              child: Text(
                '+$more',
                style: comicTextStyle(
                  t.type.text(12, 1, weight: FontWeight.w800, tracking: .04),
                  look,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<ComicPerson>('people', people))
      ..add(IntProperty('max', max, defaultValue: 5))
      ..add(
        FlagProperty(
          'overlap',
          value: overlap,
          ifTrue: 'overlap',
          defaultValue: false,
        ),
      );
  }
}

/// One of a lineup: a name, a portrait widget or a picture, and whether it's you.
class ComicCast {
  /// Creates a [ComicCast].
  const ComicCast(
    this.name, {
    this.portrait,
    this.image,
    this.isCurrentUser = false,
  });

  /// The displayed name of this record or person.
  final String name;

  /// An optional caller-supplied portrait widget.
  final Widget? portrait;

  /// Their picture, such as an `AssetImage` or a `NetworkImage`, in place of [portrait].
  final ImageProvider? image;

  /// Marks content that belongs to the current viewer.
  final bool isCurrentUser;
}

class _Figure extends StatelessWidget {
  const _Figure(this.who);
  final ComicCast who;
  @override
  Widget build(BuildContext context) {
    final picture = who.image;
    if (picture != null) {
      final c = ComicTheme.of(context).colors;
      return comicPicture(picture, placeholder: ColoredBox(color: c.head));
    }
    return who.portrait ??
        Center(
          child: ComicPerson.seeded(
            who.name,
            size: 64,
            isCurrentUser: who.isCurrentUser,
          ),
        );
  }
}

/// A cast standing in a line, shoulder to shoulder, each over a name plate. On a phone their shoulders overlap a little, as a
/// cover's do. An empty list draws nothing. Names scale down to their plate rather than wrap.
///
/// ```dart
/// ComicLineup(const [ComicCast('Sam', isCurrentUser: true), ComicCast('Alex')])
/// ```
class ComicLineup extends StatelessWidget {
  /// Creates a [ComicLineup].
  const ComicLineup(this.cast, {super.key, this.style});

  /// This part's style, over [ComicComponentThemes.cardStyle]: fill (each place but the reader's), side or edge (the rules), text style and foreground (the names).
  ///
  /// `shape`, `borderRadius` and `corners` don't apply: its people stand in a strip between rules, with no outline.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// The people shown in the lineup, in order.
  final List<ComicCast> cast;
  @override
  Widget build(BuildContext context) {
    if (cast.isEmpty) return const SizedBox.shrink();
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.cardStyle], const {});
    final c = t.colors;
    final sized = t.desk ? 20.0 : 16.0;
    final over = t.desk ? 1.0 : 1.16;
    return comicSized(
      look,
      ComicEqualRow(
        flex: List.filled(cast.length, 1),
        children: [
          for (var i = 0; i < cast.length; i++)
            LayoutBuilder(
              builder: (context, box) {
                final w = box.maxWidth;
                final who = cast[i];
                return ComicColumn(
                  children: [
                    const ComicGrow(child: SizedBox.shrink()),
                    comicOwnSize(
                      width: w,
                      height: w * over,
                      child: OverflowBox(
                        maxWidth: w * over,
                        maxHeight: w * over,
                        child: _Figure(who),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: who.isCurrentUser
                            ? c.primary
                            : (look.backgroundColor ?? c.paper),
                        border: BorderDirectional(
                          top:
                              look.side ??
                              BorderSide(
                                color: look.sideColor ?? c.outline,
                                width: t.borderWidth(3),
                              ),
                          start: i == 0
                              ? BorderSide.none
                              : look.side ??
                                    BorderSide(
                                      color: look.sideColor ?? c.outline,
                                      width: t.rule(1.5),
                                    ),
                          end: i == cast.length - 1
                              ? BorderSide.none
                              : look.side ??
                                    BorderSide(
                                      color: look.sideColor ?? c.outline,
                                      width: t.rule(1.5),
                                    ),
                        ),
                      ),
                      child: Padding(
                        padding:
                            look.padding(Directionality.of(context)) ??
                            (t.desk
                                ? const EdgeInsets.fromLTRB(
                                    ComicSpace.fine,
                                    ComicSpace.close,
                                    ComicSpace.fine,
                                    ComicSpace.tight,
                                  )
                                : const EdgeInsets.fromLTRB(
                                    ComicSpace.fine,
                                    ComicSpace.close,
                                    ComicSpace.fine,
                                    ComicSpace.nib,
                                  )),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            upperCaseFor(
                              who.name,
                              Localizations.maybeLocaleOf(context),
                            ),
                            semanticsLabel: who.name,
                            maxLines: 1,
                            style: comicTextStyle(
                              t.type.letter(
                                sized,
                                lineHeight: 1,
                                color: who.isCurrentUser
                                    ? c.onPrimary
                                    : c.onPaper,
                                tracking: .06,
                              ),
                              look,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
    );
    properties.add(IterableProperty<ComicCast>('cast', cast));
  }
}
