import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawMentionOption,
        RawMentionTrigger,
        RawMentions,
        RawMentionsController,
        RawSearchError,
        RawWidgetsLocalizations;

import 'change.dart' show ReadGlass;
import 'fields.dart' show GlassTextField;
import 'float.dart' show MenuChevron;
import 'glass.dart';
import 'hover.dart' show presentsAsDesktop;
import 'progress.dart' show GlassSpinner, GlassSpinnerSize;
import 'sizes.dart';
import 'tones.dart';
import 'squircle.dart';

// A Mac's as the suggestions under a field there: rows 22 high at 13 points, 36 with a second line of 11, 6 in from the panel's sides, 5 more to the
// words, corners of 5; the panel's corners 10. A phone's and an iPad's rows are as high as a menu's of glass, 44 and 60, and four and a half of
// them show, so that it is seen to scroll.
const double _macRow = 22, _macTwo = 36, _row = 44, _two = 60;
const double _macWide = 240, _wide = 270;

const _white = Color(0xFFFFFFFF);
const _second = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);

/// People after an @, commands after a /, tags after a #: a sign typed in the text field in [child] opens a list at that line, and what is
/// chosen stands in the text as one piece, in the accent.
///
/// ```dart
/// final note = RawMentionsController();
///
/// GlassMentions(
///   triggers: [
///     RawMentionTrigger('@', label: 'People', options: [
///       for (final person in people) RawMentionOption('@${person.name}', title: person.name, subtitle: person.team, value: person.id),
///     ]),
///   ],
///   child: GlassTextField(controller: note, hintText: 'Note', maxLines: null),
/// )
/// ```
///
/// The list is a menu of glass, under the line or, where there is no room, over it: on a phone and an iPad rows for a finger, of which four
/// and a half show, and with a Mac's sizes ([GlassSizes]) those of the suggestions under a Mac's field, the one Return would take on the
/// accent. Typing narrows it; the arrows go through it, Return, Tab or a tap takes a row, and Escape closes it and leaves the text. A
/// [RawMentionTrigger.search] may answer later: the list turns a spinner until it does, and offers to try again where it fails.
///
/// A piece is coloured words, as a tag is in Apple's notes, with nothing behind them. It is copied and read as text, but stays whole: the
/// caret goes past it in one step, and Delete takes all of it. [RawMentionsController.mentions] has the pieces, with what each stands for.
///
/// The field is a [GlassTextField] or a `GlassComposer` with a [RawMentionsController].
class GlassMentions extends StatelessWidget {
  /// Mentions of [triggers] in the text field in [child].
  const GlassMentions({
    super.key,
    required this.triggers,
    required this.child,
    this.brightness,
  });

  /// The signs, and what each finds.
  final List<RawMentionTrigger> triggers;

  /// What holds the text field.
  final Widget child;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('triggers', [
          for (final trigger in triggers) trigger.sign,
        ]),
      )
      ..add(EnumProperty('brightness', brightness, defaultValue: null));
  }

  @override
  Widget build(BuildContext context) {
    final desk = GlassSizes.isDesktopOf(context),
        scaler = MediaQuery.textScalerOf(context),
        size = Sizes.of(context).body,
        grown = scaler.scale(size) - size;
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) {
        final accent = accentTone(context, dark, strong);
        return RawMentions(
          triggers: triggers,
          highlightFollowsPointer: presentsAsDesktop(context),
          maxHeight: desk ? 300 : 4.5 * (_row + grown),
          gap: desk ? 4 : 8,
          pieceStyle: (_) => TextStyle(color: accent),
          optionBuilder: (context, option, states) =>
              _Row(option: option, states: states, brightness: brightness),
          headerBuilder: (context, label) =>
              _Heading(label, brightness: brightness),
          loadingBuilder: (context) => SizedBox(
            height: desk ? _macTwo : _two,
            child: Center(
              child: GlassSpinner(
                size: desk ? GlassSpinnerSize.small : GlassSpinnerSize.regular,
                brightness: brightness,
              ),
            ),
          ),
          errorBuilder: (context, error) =>
              _Failed(error, brightness: brightness),
          surfaceBuilder: (context, list) =>
              _Panel(brightness: brightness, child: list),
          child: child,
        );
      },
    );
  }
}

class _Panel extends StatefulWidget {
  const _Panel({required this.brightness, required this.child});

  final Brightness? brightness;
  final Widget child;

  @override
  State<_Panel> createState() => _PanelState();
}

class _PanelState extends State<_Panel> {
  // Whether there are more rows than show: the last one is cut at the panel's own foot then.
  bool _more = false;

  bool _measured(ScrollMetricsNotification it) {
    final more = it.metrics.maxScrollExtent > 0;
    if (more != _more) setState(() => _more = more);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final desk = GlassSizes.isDesktopOf(context),
        round = desk ? 10.0 : 26.0,
            // Wider with larger words, and never wider than the screen.
            grown =
            MediaQuery.textScalerOf(context).scale(10) / 10;
    return SizedBox(
      width: math.min(
        (desk ? _macWide : _wide) * math.min(grown, 1.6),
        MediaQuery.sizeOf(context).width - 16,
      ),
      // Dark enough in dark mode for its words over a white page or a photograph, as a menu's.
      child: ReadGlass(
        child: Glass(
          shape: GlassShape.rounded(round),
          brightness: widget.brightness,
          child: GlassClipRSuperellipse(
            borderRadius: BorderRadius.circular(round),
            child: Padding(
              padding: EdgeInsets.only(
                top: desk ? 6 : 8,
                bottom: _more ? 0 : (desk ? 6 : 8),
              ),
              child: NotificationListener<ScrollMetricsNotification>(
                onNotification: _measured,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

TextStyle _words(double size, Color color, {FontWeight? weight}) => TextStyle(
  fontSize: size,
  height: 1.2,
  leadingDistribution: TextLeadingDistribution.even,
  color: color,
  fontWeight: weight ?? FontWeight.w400,
  decoration: TextDecoration.none,
);

class _Heading extends StatelessWidget {
  const _Heading(this.label, {required this.brightness});

  final String label;
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final desk = GlassSizes.isDesktopOf(context);
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) => Padding(
        padding: desk
            ? const EdgeInsets.fromLTRB(11, 2, 11, 4)
            : const EdgeInsets.fromLTRB(20, 6, 20, 4),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _words(
            desk ? 11 : 13,
            _second.at(dark, strong),
            weight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.option,
    required this.states,
    required this.brightness,
  });

  final RawMentionOption option;
  final Set<WidgetState> states;
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: brightness,
    builder: (context, dark, strong) {
      final desk = GlassSizes.isDesktopOf(context),
          scaler = MediaQuery.textScalerOf(context),
          size = Sizes.of(context).body,
          two = option.subtitle != null;
      // On a phone and an iPad the row Return takes is marked once keys are used: a list a finger opened marks none.
      final keys =
              desk ||
              FocusManager.instance.highlightMode ==
                  FocusHighlightMode.traditional,
          marked =
              keys && states.contains(WidgetState.focused) ||
              states.contains(WidgetState.pressed),
          full = fullInk.at(dark, strong),
          white = desk && marked,
          ink = white ? _white : (desk ? macInk.at(dark, strong) : full),
          quiet = white ? _white : _second.at(dark, strong);
      final least = desk ? (two ? _macTwo : _macRow) : (two ? _two : _row),
          grown = scaler.scale(size) - size;
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: desk ? 6 : 8),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: !marked
                  ? null
                  : desk
                  ? accentRow(context, dark, strong)
                  : full.withValues(alpha: .1),
              shape: GlassRoundedSuperellipseBorder(
                borderRadius: BorderRadius.circular(desk ? 5 : 18),
              ),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: least + (two ? 1.8 : 1) * grown,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: desk ? 5 : 12,
                  vertical: desk ? 2 : 4,
                ),
                child: Row(
                  spacing: desk ? 6 : 12,
                  children: [
                    if (option.leading case final leading?)
                      IconTheme.merge(
                        data: IconThemeData(
                          size: desk ? 16 : 22,
                          color: ink,
                          applyTextScaling: true,
                        ),
                        child: leading,
                      ),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: desk ? 1 : 2,
                        children: [
                          Text(
                            option.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _words(size, ink),
                          ),
                          if (option.subtitle case final subtitle?)
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _words(desk ? 11 : 13, quiet),
                            ),
                        ],
                      ),
                    ),
                    if (option.isList)
                      MenuChevron(
                        way: AxisDirection.right,
                        color: quiet,
                        height: desk ? 7 : 11,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

// What stands in the list where a search failed: that it did, and the row that tries again.
class _Failed extends StatelessWidget {
  const _Failed(this.error, {required this.brightness});

  final RawSearchError error;
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(words.searchFailedMessage, brightness: brightness),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: error.retry,
          child: Semantics(
            button: true,
            child: _Row(
              option: RawMentionOption(words.retryButtonLabel),
              states: {if (error.focused) WidgetState.focused},
              brightness: brightness,
            ),
          ),
        ),
      ],
    );
  }
}
