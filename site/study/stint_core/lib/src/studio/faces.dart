import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPalette, RawWorkState;

import '../../stint_core.dart';
import '../ends_in_action.dart';
import 'kit.dart';
import 'studio.dart';

/// The people and agents of the studio, by ID.
final everybody = [
  for (final person in team) person.id,
  for (final agent in agents) agent.id,
];

/// Whom Maya can write to, the agents first.
final everybodyElse = [
  for (final agent in agents) agent.id,
  for (final person in team)
    if (person.id != 'maya') person.id,
];

/// A person's initials: the first letters of their first two names.
String initialsOf(String name) => name
    .split(' ')
    .where((part) => part.isNotEmpty)
    .take(2)
    .map((part) => String.fromCharCode(part.runes.first).toUpperCase())
    .join();

/// The colour for a person's initials on [ground]: white, or [dark] where white
/// can't be read on it.
Color lettersOn(Color ground, {required Color dark}) {
  const white = Color(0xFFFFFFFF);
  return RawPalette.contrastRatio(white, ground) < 3 ? dark : white;
}

/// A talk's picture: its project's sign, the face it is with, or two faces. It
/// stands at the talk's title, which a screen reader says; it says nothing
/// itself.
class TalkFace extends StatelessWidget {
  const TalkFace(this.talk, {super.key, this.size = 36});

  final Talk talk;
  final double size;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit;
    return ExcludeSemantics(
      child: switch (talk) {
        Talk(:final project?) => kit.projectMark(context, project),
        Talk(only: final who?) => kit.face(context, who, size: size),
        Talk(:final members) when members.length < 2 => kit.face(
          context,
          'maya',
          size: size,
        ),
        _ => kit.faces(context, talk.members, size: size),
      },
    );
  }
}

/// [text] with the teammates named in it set apart, an agent in the colour
/// [colorOf] gives it.
InlineSpan namedIn(
  String text, {
  required TextStyle style,
  required Color? Function(String who) colorOf,
}) {
  // A name counts in each language: what was typed stays as it was.
  final ids = {
    for (final p in team)
      for (final language in StintLanguage.values)
        StintWords(language).firstName(p.name.inLanguage(language)): p.id,
    for (final a in agents) a.name: a.id,
  };
  final names = RegExp('@(${ids.keys.map(RegExp.escape).join('|')})');
  final spans = <InlineSpan>[];
  var from = 0;
  for (final m in names.allMatches(text)) {
    if (m.start > from) {
      spans.add(TextSpan(text: text.substring(from, m.start)));
    }
    spans.add(
      TextSpan(
        text: m[0],
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: colorOf(ids[m[1]]!),
        ),
      ),
    );
    from = m.end;
  }
  spans.add(TextSpan(text: text.substring(from)));
  return TextSpan(style: style, children: spans);
}

/// A quiet line of facts, one after the other.
class Facts extends StatelessWidget {
  const Facts(this.facts, {super.key, this.maxLines});

  final List<String> facts;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => KitText(
    facts.where((f) => f.isNotEmpty).join(context.words.dot),
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    style: context.kit.text(context).quiet,
  );
}

/// What was settled, after its mark, with the way back.
class Settled extends StatelessWidget {
  const Settled(this.text, {super.key, this.onUndo});

  final String text;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit;
    final words = KitText(text, style: kit.text(context).quiet);
    final mark = kit.state(RawWorkState.done, size: 18);
    if (onUndo == null) {
      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: kit.down(32)),
        child: Row(
          spacing: kit.along(8),
          children: [
            mark,
            Flexible(child: words),
          ],
        ),
      );
    }
    return EndsInAction(
      mark: mark,
      spacing: kit.along(8),
      minHeight: kit.down(32),
      frame: kit.actionFrame,
      action: kit.button(
        context,
        context.words.undo,
        onUndo,
        act: StudioAct.quiet,
        small: true,
      ),
      child: words,
    );
  }
}

/// Lines under each other with a rule between them.
class Lines extends StatelessWidget {
  const Lines(this.lines, {super.key});

  final List<Widget> lines;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, line) in lines.indexed) ...[
        if (i > 0) ?context.kit.rule(context),
        line,
      ],
    ],
  );
}

/// The steps an agent took, one under the other.
class StepLine extends StatelessWidget {
  const StepLine(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit;
    return Row(
      spacing: kit.along(8),
      children: [
        kit.sign(StudioSign.check, size: 14, color: kit.text(context).faint),
        Expanded(child: KitText(text, style: style)),
      ],
    );
  }
}

/// A column in the middle of the page, no wider than is easy to read.
class Measured extends StatelessWidget {
  const Measured({super.key, this.width = 760, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );
}

/// Two columns where the page is wide enough, else one.
class TwoColumns extends StatelessWidget {
  const TwoColumns(this.first, this.second, {super.key});

  final List<Widget> first, second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final kit = context.kit;
      Widget column(List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: kit.apart(context.isPhone ? 14 : 20),
        children: children,
      );
      if (box.maxWidth / StintTextSize.of(context) < 760) {
        return column([...first, ...second]);
      }
      return kit.beside(column(first), column(second));
    },
  );
}

/// A part of a page that is heard as a whole, and gone through with Tab as a
/// whole, before what stands beside it.
class PagePart extends StatelessWidget {
  const PagePart({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: StintGroup(child: child),
  );
}

/// How wide the widest of [words] is in [style], but no less than [least] at
/// the reader's text size: the width of a column of days or hours. [gap] is
/// the room after it.
double widestOf(
  BuildContext context,
  Iterable<String> words,
  TextStyle style, {
  required double least,
  double gap = 0,
}) {
  return [
    MediaQuery.textScalerOf(context).scale(least),
    for (final word in words)
      textWidth(context, word, style).ceilToDouble() + gap,
  ].reduce(math.max);
}

/// How wide a card for one of [figures] is at least, for the longest to stand on
/// one line in [style]: at the text's own size, as [StintColumns] takes it.
/// [around] is the room beside it, both sides together.
double widestFigure(
  BuildContext context,
  List<StudioFigure> figures,
  TextStyle style, {
  required double around,
}) =>
    widestOf(
          context,
          [
            for (final figure in figures)
              figure.value ?? context.words.duration(figure.minutes!),
          ],
          style,
          least: 0,
        ) /
        MediaQuery.textScalerOf(context).scale(1) +
    around;

/// How wide [spans] are one after the other in [style], at the reader's text
/// size.
double widthOfAll(
  BuildContext context,
  Iterable<InlineSpan> spans,
  TextStyle style,
) => spans.fold(
  0,
  (sum, span) =>
      sum +
      TextPainter.computeWidth(
        text: TextSpan(style: style, children: [span]),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      ),
);

/// How wide a timer gets in [style], in the reader's digits: Arabic ones are
/// wider than Latin ones in many faces.
double widthOfTimer(BuildContext context, TextStyle style) => [
  for (var digit = 0; digit < 10; digit++)
    widthOfAll(context, [
      TextSpan(
        text: context.words.elapsed(
          Duration(
            hours: 11 * digit,
            minutes: 11 * math.min(digit, 5),
            seconds: 11 * math.min(digit, 5),
          ),
        ),
      ),
    ], style),
].reduce(math.max);

/// Names that share a row, each with as much room as the others. Where one has
/// too little, all of them are set smaller, not that one alone.
class StintEvenly extends StatelessWidget {
  const StintEvenly({
    super.key,
    required this.names,
    required this.style,
    required this.room,
    this.beside = const {},
    required this.child,
  });

  final List<String> names;

  /// As the widest of them is drawn.
  final TextStyle style;

  /// For each name, with what stands beside it.
  final double room;

  /// How wide what stands beside some of them is, such as how many wait there.
  final Map<int, double> beside;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final least = [
      for (final (i, name) in names.indexed)
        (room - (beside[i] ?? 0)) /
            widthOfAll(context, [TextSpan(text: name)], style),
    ].fold(1.0, math.min);
    if (least >= 1) return child;
    final now = MediaQuery.textScalerOf(context).scale(14) / 14;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: math.max(.5, now * least),
      child: child,
    );
  }
}

/// Whether in each of several cards beside each other, [room] wide inside, the
/// words have room for what ends their line, [spacing] between the two. Were each
/// card to decide for itself, one would have it under its words and the next one
/// beside them.
bool besideInAll(
  BuildContext context, {
  required double room,
  required double spacing,
  required Iterable<({List<(String, TextStyle)> words, double end})> cards,
}) => cards.every(
  (card) =>
      [
            for (final (words, style) in card.words)
              widthOfAll(context, [TextSpan(text: words)], style),
          ].fold(0.0, math.max) +
          spacing +
          card.end <
      room,
);

/// The name a drop-down shows. In a [PickColumn] all have room for the widest of
/// the column, and begin on one edge.
class PickName extends StatelessWidget {
  const PickName(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;
    final widest = [
      for (final name in PickColumn._of(context))
        widthOfAll(context, [TextSpan(text: name)], style),
    ].fold(0.0, math.max);
    return SizedBox(
      width: widest > 0 ? widest.ceilToDouble() : null,
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.start,
      ),
    );
  }
}

/// Drop-downs under each other, all as wide as the widest of [names].
class PickColumn extends InheritedWidget {
  const PickColumn({super.key, required this.names, required super.child});

  final List<String> names;

  static List<String> _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PickColumn>()?.names ??
      const [];

  @override
  bool updateShouldNotify(PickColumn oldWidget) =>
      !listEquals(names, oldWidget.names);
}
