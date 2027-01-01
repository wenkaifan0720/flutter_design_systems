import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/bar_actions.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/page_measure.dart';
import '../helpers/sheet_header.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../localizations.dart';
import '../theme.dart';
import 'icon_button.dart';
import 'route_chrome.dart';

/// The bar at the top of a page, with its title and [actions]. It has a back
/// button by itself, or a close button in a sheet.
///
/// On a first page the title is large. On any other page it is small and comes
/// after the [parent].
///
/// ```dart
/// MinimalAppBar(title: 'Today', subtitle: 'Fri 28 Aug', actions: [MinimalIconButton(Icon(LucideIcons.search), semanticLabel: 'Search', onPressed: search), MinimalIconButton(Icon(LucideIcons.plus), semanticLabel: 'New habit', variant: MinimalIconButtonVariant.primary, onPressed: add)])
/// ```
class MinimalAppBar extends StatelessWidget {
  /// A bar titled [title].
  const MinimalAppBar({
    super.key,
    this.title,
    this.subtitle,
    this.parent,
    this.leading,
    this.actions = const <Widget>[],
    this.large,
    this.titleTrailing,
    this.style,
  });

  /// The title.
  final String? title;

  /// A second text, such as a date or an id.
  final String? subtitle;

  /// The page this one was opened from, shown before the title. A first page
  /// and a sheet don't show it.
  final String? parent;

  /// What stands before the title, in place of the back or close button.
  /// Usually leave it null.
  final Widget? leading;

  /// Buttons at the end.
  final List<Widget> actions;

  /// Whether the title is large; when null, on a first page only.
  final bool? large;

  /// Something after a large title, such as a menu button.
  final Widget? titleTrailing;

  /// Its style, over [MinimalComponentThemes.appBar]. `foregroundColor` and
  /// `textStyle` are the title's, `side` the line below. A sheet doesn't use
  /// it.
  ///
  /// Doesn't use `iconSize`, `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  /// The button that leaves the page around [context]: back, or close in a
  /// sheet. Null on a first page. A [MinimalAppBar] adds it by itself.
  static Widget? autoLeading(BuildContext context, {Key? key}) {
    void onPressed() => Navigator.of(context).maybePop();
    return switch (MinimalRouteChrome.of(context)) {
      MinimalRouteChrome.root => null,
      MinimalRouteChrome.pushed => MinimalIconButton(
        const MinimalGlyph(RawGlyph.back),
        key: key,
        semanticLabel: MinimalLocalizations.of(context).back,
        variant: MinimalIconButtonVariant.outline,
        onPressed: onPressed,
      ),
      MinimalRouteChrome.sheet => MinimalIconButton(
        const MinimalGlyph(RawGlyph.close),
        key: key,
        semanticLabel: MinimalLocalizations.of(context).close,
        variant: MinimalIconButtonVariant.ghost,
        onPressed: onPressed,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final register = MinimalRouteChrome.of(context);
    final exit = autoLeading(context);
    // An icon button among the actions wears the bar's bordered square
    // unless it names a variant of its own.
    final barActions = [
      for (final action in actions) MinimalBarActions(child: action),
    ];

    if (register == MinimalRouteChrome.sheet) {
      return MinimalSheetHeader(
        title: switch (title) {
          final words? => Text(words),
          null => null,
        },
        scope: switch (subtitle) {
          final words? => Text(words),
          null => null,
        },
        actions: barActions,
        close: leading ?? exit,
      );
    }

    final lead = leading ?? exit;
    final isLarge = large ?? register == MinimalRouteChrome.root;
    final so = RawStyleOf([style, t.components.appBar], const {});
    // A bar icon button's target is the tap floor round its face; on the
    // keylines the target grows inward (as the calendar's chevrons do), so
    // the faces stand on the gutter as the page's words do, and the air to
    // the breadcrumb is measured from the back button's face.
    final reach = math.max(
      0.0,
      minimalTapTargetHeight(context) -
          t.density.height(MinimalChromeMetrics.barControl),
    );
    final crumbGap = lead is MinimalIconButton
        ? math.max(0.0, MinimalChromeMetrics.barCrumbGap - reach)
        : MinimalChromeMetrics.barCrumbGap;
    // On a page held to a measure (MinimalScaffold.maxWidth) the title and
    // the actions stand in its column; the hairline still spans the page.
    final row = Row(
      children: [
        if (lead != null) ...[
          MinimalTapAlignment(
            alignment: AlignmentDirectional.centerStart,
            child: lead,
          ),
          SizedBox(width: crumbGap),
        ],
        Expanded(
          child: isLarge
              ? _RootTitle(
                  title: title,
                  meta: subtitle,
                  trailing: titleTrailing,
                  so: so,
                )
              : _CompactTitle(
                  parent: register == MinimalRouteChrome.root ? null : parent,
                  title: title,
                  meta: subtitle,
                  so: so,
                ),
        ),
        for (final (i, action) in barActions.indexed) ...[
          SizedBox(
            width: i == 0
                ? MinimalSpacing.s8
                : MinimalChromeMetrics.barActionGap,
          ),
          MinimalTapAlignment(
            alignment: AlignmentDirectional.centerEnd,
            child: action,
          ),
        ],
      ],
    );
    final room =
        so.paddingIn(context) ??
        const EdgeInsetsDirectional.only(
          start: MinimalChromeMetrics.barInsetStart,
          end: MinimalChromeMetrics.barInsetEnd,
        ).resolve(Directionality.of(context));
    final fill = so.backgroundColor ?? t.background;
    final rule = so.rule(t.rule);
    final shaped =
        so.shape != null || so.borderRadius != null || so.corners != null;
    return Container(
      constraints: so.boxConstraints(
        const BoxConstraints.tightFor(height: MinimalChromeMetrics.barHeight),
      ),
      padding: room,
      decoration: shaped
          ? minimalFrame(
              so.outline(t, RawCorner.none),
              fill: fill,
              side: so.side ?? so.borderSide(null, t.hairline),
              shadows: so.lift(t, null),
            )
          : RawBoxDecoration(
              color: fill,
              border: Border(bottom: rule),
              boxShadow: so.lift(t, null),
            ),
      child: MinimalPageMeasure.hold(
        row,
        maxWidth: MinimalPageMeasure.maybeOf(context),
        inset: room.horizontal,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(StringProperty('subtitle', subtitle, defaultValue: null))
      ..add(StringProperty('parent', parent, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('large', large, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The text style of the title.
TextStyle _barWords(RawStyleOf so, TextStyle own, Color ink) =>
    so.text(own, so.foregroundColor ?? own.color ?? ink);

/// The title of a first page.
class _RootTitle extends StatelessWidget {
  const _RootTitle({
    required this.title,
    required this.meta,
    required this.so,
    this.trailing,
  });

  final String? title;
  final String? meta;
  final Widget? trailing;
  final RawStyleOf so;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final meta = this.meta;
    final trailing = this.trailing;
    final titleText = Text(
      title ?? '',
      style: _barWords(
        so,
        t.h2.copyWith(fontSize: MinimalChromeMetrics.barTitle),
        t.foreground,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final metaText = meta == null
        ? null
        : Text(
            meta,
            style: t.mono.c(t.mutedForeground),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
    // The meta alone (a record's id over its page) starts where a title
    // would: on the bar's inset, the content's keyline, with no gap before it.
    if ((title ?? '').isEmpty && trailing == null && metaText != null) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: minimalCapLabel(metaText),
      );
    }
    if (trailing != null) {
      // A control beside the title: centred on the band rather than on a
      // baseline, and whole — the title and then the meta yield first.
      return Row(
        children: [
          Flexible(flex: 2, child: minimalCapLabel(titleText)),
          const SizedBox(width: MinimalChromeMetrics.barTitleGap),
          trailing,
          if (metaText != null) ...[
            const SizedBox(width: MinimalChromeMetrics.barTitleGap),
            Flexible(child: minimalCapLabel(metaText)),
          ],
        ],
      );
    }
    // The title alone is centred on the band by its capitals; beside its
    // meta the two share a baseline, which the pair keeps.
    if (metaText == null) return minimalCapLabel(titleText);
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: constraints.maxWidth - MinimalChromeMetrics.barTitleGap,
            ),
            child: titleText,
          ),
          const SizedBox(width: MinimalChromeMetrics.barTitleGap),
          Flexible(child: metaText),
        ],
      ),
    );
  }
}

/// The title of any other page: [parent], [title] and [meta] on one line.
class _CompactTitle extends StatelessWidget {
  const _CompactTitle({
    required this.parent,
    required this.title,
    required this.meta,
    required this.so,
  });

  final String? parent;
  final String? title;
  final String? meta;
  final RawStyleOf so;

  /// A letter of a script that is written from right to left.
  static final RegExp _rtlScript = RegExp(
    '[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]',
  );

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final parent = this.parent;
    final title = this.title;
    final meta = this.meta;
    // A first-strong isolate round each piece: to the line around it a
    // piece is neutral, so the pieces stand in the line's order, while each
    // reads its own way inside (`HAB-4` stays left to right). Only where it
    // matters: the marks would otherwise ride along in the line's plain text
    // and in the header a screen reader names the route by.
    final isolate =
        Directionality.of(context) == TextDirection.rtl ||
        [parent, title, meta].any((s) => s != null && _rtlScript.hasMatch(s));
    String piece(String text) =>
        isolate ? '${Unicode.FSI}$text${Unicode.PDI}' : text;
    return Text.rich(
      TextSpan(
        children: [
          if (parent != null) ...[
            TextSpan(
              text: piece(parent),
              style: t.bodySmall.c(t.mutedForeground),
            ),
            if (title != null || meta != null)
              TextSpan(text: '  /  ', style: t.bodySmall.c(t.textTertiary)),
          ],
          if (title != null)
            TextSpan(
              text: piece(title),
              style: _barWords(so, t.body.medium, t.foreground),
            ),
          if (meta != null) ...[
            if (title != null) TextSpan(text: '  ', style: t.body),
            TextSpan(text: piece(meta), style: t.mono.c(t.mutedForeground)),
          ],
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
