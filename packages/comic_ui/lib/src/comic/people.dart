// People: initials or a caller-supplied portrait, a compact row and a cast standing in a line.
import 'package:flutter/foundation.dart';

import 'component_themes.dart';
import 'parts/style_guard.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawWidgetsLocalizations, upperCaseFor;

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

/// A person as a round picture, or their initials.
///
/// Give [semanticLabel] their name. [ComicPerson.seeded] makes the initials
/// from it.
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

  /// Its style, over [ComicComponentThemes.avatarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `side`,
  /// `padding` and `textStyle`.
  final ComicStyle? style;

  /// The initials of [name], which is also the name for a screen reader.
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

  /// The initials, without a picture.
  final String? initials;

  /// The picture. The initials show until it has loaded.
  final ImageProvider? image;

  /// The person's name for a screen reader.
  final String? semanticLabel;

  /// A drawing of the person, when there is no [image].
  final Widget? portrait;

  /// Whether it is the current user.
  final bool isCurrentUser;

  /// Whether the person isn't there, such as somebody who declined. It is
  /// paler, with a broken ring.
  final bool out;

  /// The width and height, before the user's text size.
  final double size;

  /// The width and height with the user's text size, at most twice [size].
  double sizeIn(BuildContext context) =>
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 2).scale(size);

  /// Which of three backgrounds the initials have, from 0.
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
                    for (final letter in initials!.characters.toList())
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

/// Several people in a row, with a number for those who don't fit.
///
/// ```dart
/// ComicPeople(const [ComicPerson(initials: 'AB', size: 28), ComicPerson(initials: 'CD', size: 28)])
/// ```
class ComicPeople extends StatelessWidget {
  /// A row with [people].
  const ComicPeople(
    this.people, {
    super.key,
    this.style,
    this.max = 5,
    this.overlap = false,
  }) : assert(max > 0, 'a row of people shows at least one');

  /// Its style, over [ComicComponentThemes.avatarStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`.
  final ComicStyle? style;

  /// The people.
  final List<ComicPerson> people;

  /// The most people to show.
  final int max;

  /// Whether they overlap.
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
                '+${RawWidgetsLocalizations.of(context).formatDecimal(more)}',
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

/// A person in a [ComicLineup].
class ComicCast {
  /// A person called [name].
  const ComicCast(
    this.name, {
    this.portrait,
    this.image,
    this.isCurrentUser = false,
  });

  /// The name.
  final String name;

  /// A drawing of the person.
  final Widget? portrait;

  /// A picture of the person, in place of [portrait].
  final ImageProvider? image;

  /// Whether it is the current user.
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

/// People side by side, each with their name below, as on the cover of a comic.
///
/// ```dart
/// ComicLineup(const [ComicCast('Sam', isCurrentUser: true), ComicCast('Alex')])
/// ```
class ComicLineup extends StatelessWidget {
  /// A row with [cast].
  const ComicLineup(this.cast, {super.key, this.style});

  /// Its style, over [ComicComponentThemes.cardStyle].
  ///
  /// Doesn't use `shape`, `borderRadius` and `corners`.
  final ComicStyle? style;

  /// The people, in order.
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
