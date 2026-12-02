import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../glyphs.dart';

import '../chrome_metrics.dart';
import '../localizations.dart';
import '../parts/cap.dart';
import '../parts/hit_slop.dart';
import '../theme.dart';
import 'account.dart';
import 'icon-button/round_button.dart';
import 'pressable/pressable.dart';
import 'sheet.dart';
import 'sheet_page.dart';
import '../parts/styled.dart';
import '../parts/words.dart';

/// The way back off a pushed page, or the close of a cover or a sheet, as
/// the route's bar draws it. On a phone it is the round glass button with
/// the chevron (the cross to close), saying "Back to [label]"; at desktop
/// width the crumb over the title: the small chevron and [label] in the
/// caption type; on a sheet's card the small round cross. [label] names
/// where back goes (Home, Activity); unset, the bar's `backLabel` names it.
///
/// ```dart
/// FrostedBack(label: 'Activity', onPressed: () => Navigator.of(context).maybePop())
/// ```
class FrostedBack extends StatelessWidget {
  /// Creates a [FrostedBack].
  const FrostedBack({
    required this.onPressed,
    this.label,
    this.close = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// What a press does: pop the route.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Where back goes.
  final String? label;

  /// Draws the close (a cover's, a sheet's) rather than the way back.
  final bool close;

  /// This part's style, over the theme's `components.appBar`: a plate
  /// round the part, its words and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.appBar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final where = label ?? _BackLabel.of(context);
    final spoken = close
        ? RawWidgetsLocalizations.of(context).closeButtonLabel
        : where == null
        ? RawWidgetsLocalizations.of(context).backButtonTooltip
        : FrostedLocalizations.of(context).backTo(where);
    if (FrostedSheetShell.around(context)) {
      return FrostedIconButton(
        focusNode: focusNode,
        autofocus: autofocus,
        FrostedGlyph(close ? RawGlyph.close : RawGlyph.back),
        semanticLabel: spoken,
        size: FrostedIconButtonSize.small,
        onPressed: onPressed,
      );
    }
    if (!FrostedBreakpoints.isWide(context)) {
      return FrostedIconButton(
        focusNode: focusNode,
        autofocus: autofocus,
        FrostedGlyph(close ? RawGlyph.close : RawGlyph.back),
        semanticLabel: spoken,
        onPressed: onPressed,
      );
    }
    // The crumb: its chevron 2 from its word, the whole pulled 3 into the
    // gutter (a row keeps no negative gap, so the pull is the row's).
    final pull = Directionality.of(context) == TextDirection.rtl
        ? FrostedChromeMetrics.crumbPull
        : -FrostedChromeMetrics.crumbPull;
    final crumb = Transform.translate(
      offset: Offset(pull, 0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: FrostedChromeMetrics.crumbGap,
        children: [
          FrostedGlyph(
            close ? RawGlyph.close : RawGlyph.back,
            size: FrostedChromeMetrics.crumbGlyph,
            color: t.colorScheme.textTertiary,
          ),
          frostedCapCentred(
            Text(
              close
                  ? RawWidgetsLocalizations.of(context).closeButtonLabel
                  : where ??
                        RawWidgetsLocalizations.of(context).backButtonTooltip,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
    return FrostedPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      semanticLabel: spoken,
      role: FrostedPressRole.link,
      child: crumb,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(FlagProperty('close', value: close, ifTrue: 'close'));
  }
}

/// Publishes the bar's `backLabel` to a [FrostedBack] inside it.
class _BackLabel extends InheritedWidget {
  const _BackLabel({required this.label, required super.child});

  final String? label;

  static String? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_BackLabel>()?.label;

  @override
  bool updateShouldNotify(_BackLabel oldWidget) => label != oldWidget.label;
}

/// The head of a page, in the register its route earns (`RawRoutePresentation.of`)
/// its three:
///
/// - a tab's root: the [caption] in the quiet caption type ("October
///   2026") 2 over the page's [title] in the h1 type, the page's own
///   [actions], the bell and the avatar at its end; Home's greeting is the
///   same bar with the day for its caption ([FrostedAppBar.greeting]); on the
///   desktop the title is set large, 6 under its caption, and the bar
///   stands 32 under the window's top;
/// - a pushed page: the round back button, the [title]
///   (what the page is: Account, Transaction) centred in the h2 type, and a
///   balancing space; on the desktop the crumb naming where back goes
///   ([backLabel]) 6 over the title set large, the bell and avatar at the
///   end;
/// - a sheet's card: its head, the [title] in the sheet's type and the
///   small round close at its end (a full-screen cover is drawn as a pushed
///   page with the close).
///
/// On a phone the bar is pinned over the page on its frost, 10 over and
/// under its parts, and the page scrolls under it; on the desktop it stands
/// in the page and scrolls away with it. Leave [leading] unset: the route's
/// own exit appears ([autoLeading]). A page never authors its own back or
/// close. The bell and avatar come from the app's [FrostedAccountScope].
///
/// ```dart
/// FrostedAppBar(title: Text('Spending'), caption: Text('October 2026'))
/// ```
///
/// ```dart
/// FrostedAppBar(title: Text('Account'), backLabel: 'Home')
/// ```
class FrostedAppBar extends StatelessWidget {
  /// Creates a [FrostedAppBar].
  const FrostedAppBar({
    this.style,
    super.key,
    this.title,
    this.caption,
    this.leading,
    this.backLabel,
    this.actions = const [],
    this.bellKey,
    this.avatarKey,
  }) : _greeting = false;

  /// Home's greeting: [title] is the greeting ("Good evening, Maren"),
  /// [subtitle] the day over it ("Wednesday, October 28").
  ///
  /// ```dart
  /// FrostedAppBar.greeting(title: Text('Good evening, Maren'), subtitle: Text('Wednesday, October 28'))
  /// ```
  const FrostedAppBar.greeting({
    required Widget this.title,
    Widget? subtitle,
    this.actions = const [],
    this.bellKey,
    this.avatarKey,
    this.style,
    super.key,
  }) : caption = subtitle,
       leading = null,
       backLabel = null,
       _greeting = true;

  /// The page's name (a tab's), or what the page is (a pushed page's).
  final Widget? title;

  /// The quiet line over a root's title: the month, the day.
  final Widget? caption;

  /// Replaces the route's own exit; leave null.
  final Widget? leading;

  /// Where back goes, as the crumb and the back button name it (Home,
  /// Spending).
  final String? backLabel;

  /// The page's own controls, at the bar's end before the account's (at
  /// most two).
  final List<Widget> actions;

  /// The walkthrough keys set on the account's bell and avatar where the
  /// bar draws them.
  final Key? bellKey;

  /// A key for the avatar.
  final Key? avatarKey;

  final bool _greeting;

  /// Home's greeting's quiet line, as [FrostedAppBar.greeting] names it.
  Widget? get subtitle => _greeting ? caption : null;

  /// The explicit "no bar" for a page whose route would otherwise derive one
  /// (`FrostedScaffold(topBar: FrostedAppBar.none)`).
  static const Widget none = SizedBox.shrink(
    key: ValueKey<String>('frosted:top-bar:none'),
  );

  /// The route's exit when it can pop: the way back on a pushed page, the
  /// close on a sheet or a cover (the way back on a sheet that closes back,
  /// [FrostedSheetPage.back]), each popping the route; nothing on a root.
  /// This is the only back or close a Frosted page has.
  static Widget? autoLeading(BuildContext context, {Key? key, String? label}) {
    // The page's own route, not its navigator: a root stays exitless while a
    // sheet or a page stands over it.
    final register = RawRoutePresentation.of(context);
    if (register == RawRoutePresentation.root) return null;
    final close =
        register == RawRoutePresentation.sheet &&
        !FrostedSheetPage.closesBack(context);
    return FrostedBack(
      key: key,
      label: label,
      close: close,
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }

  /// This part's style, over the theme's `components.appBar`: a plate
  /// round the part, its words and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.appBar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    assert(
      actions.length <= 2,
      'A top bar carries at most two actions; a third has no place in it.',
    );
    final t = context.frostedTheme;
    final wide = FrostedBreakpoints.isWide(context);
    final register = RawRoutePresentation.of(context);
    final account = FrostedAccountScope.maybeOf(context);

    if (register == RawRoutePresentation.sheet &&
        FrostedSheetShell.around(context)) {
      final exit = leading ?? autoLeading(context);
      final back = FrostedSheetPage.closesBack(context);
      return _BackLabel(
        label: backLabel,
        child: FrostedSheetHead(
          title: title ?? const SizedBox.shrink(),
          leading: back ? exit : null,
          close: back ? null : exit,
          actions: actions,
        ),
      );
    }

    Widget frame(Widget child) => Padding(
      padding: wide
          ? const EdgeInsets.only(
              top: FrostedChromeMetrics.barTopWide,
              bottom: FrostedChromeMetrics.barBottomWide,
            )
          : const EdgeInsets.symmetric(vertical: FrostedChromeMetrics.barInset),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: FrostedChromeMetrics.barControl,
        ),
        child: child,
      ),
    );

    // The last act's face stands on the trailing keyline, its target growing
    // inward (a 36 face centred in its target stood inside the line); the
    // account's marks place their own.
    Widget? end(List<Widget> parts) => parts.isEmpty
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: FrostedChromeMetrics.barEndGap,
            children: [
              ...parts.take(parts.length - 1),
              if (parts.last is FrostedAccountMarks)
                parts.last
              else
                FrostedTargetSide(
                  alignment: AlignmentDirectional.centerEnd,
                  child: parts.last,
                ),
            ],
          );

    if (register == RawRoutePresentation.root) {
      final words = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: wide
            ? FrostedChromeMetrics.captionGapWide
            : FrostedChromeMetrics.captionGap,
        children: [
          if (caption != null)
            frostedWords(
              context,
              caption!,
              t.textTheme.labelMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          Semantics(
            header: true,
            child: frostedWords(
              context,
              title ?? const SizedBox.shrink(),
              wide ? t.textTheme.headlineMedium : t.textTheme.headlineSmall,
              maxLines: _greeting ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              cap: true,
            ),
          ),
        ],
      );
      return frame(
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: FrostedChromeMetrics.barGap,
          children: [
            Expanded(child: words),
            ?end([
              ...actions,
              if (account != null)
                FrostedAccountMarks(
                  account: account,
                  bellKey: bellKey,
                  avatarKey: avatarKey,
                ),
            ]),
          ],
        ),
      );
    }

    // A pushed page, or a full-screen cover.
    final lead = leading ?? autoLeading(context);
    if (wide) {
      return _BackLabel(
        label: backLabel,
        child: frame(
          Row(
            spacing: FrostedChromeMetrics.barGap,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: FrostedChromeMetrics.crumbTitleGap,
                  children: [
                    ?lead,
                    if (title != null)
                      Semantics(
                        header: true,
                        child: frostedWords(
                          context,
                          title!,
                          t.textTheme.headlineMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          cap: true,
                        ),
                      ),
                  ],
                ),
              ),
              ?end([
                ...actions,
                if (account != null)
                  FrostedAccountMarks(
                    account: account,
                    bellKey: bellKey,
                    avatarKey: avatarKey,
                  ),
              ]),
            ],
          ),
        ),
      );
    }
    // The title stays centred between the back button and a space as wide
    // (`.top--detail`: 40, the title, 40); the page's actions take that
    // space when it has any.
    final trailing = end(actions);
    // The back's column, and the balancing one, are at least its touch
    // target wide (the floor, 40), so the back stands in its whole
    // target.
    final column = math.max(
      FrostedChromeMetrics.detailColumn,
      FrostedBreakpoints.hitTargetOf(context),
    );
    return _BackLabel(
      label: backLabel,
      child: frame(
        Row(
          spacing: FrostedChromeMetrics.barGap,
          children: [
            // The back's face stands on the leading keyline, its target
            // growing toward the title.
            SizedBox(
              width: column,
              child: lead == null
                  ? null
                  : FrostedTargetSide(
                      alignment: AlignmentDirectional.centerStart,
                      child: Center(child: lead),
                    ),
            ),
            Expanded(
              child: title == null
                  ? const SizedBox.shrink()
                  : Semantics(
                      header: true,
                      child: frostedWords(
                        context,
                        title!,
                        t.textTheme.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        cap: true,
                      ),
                    ),
            ),
            if (trailing == null)
              SizedBox(width: column)
            else
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: FrostedChromeMetrics.detailColumn,
                ),
                child: trailing,
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('caption', caption))
      ..add(StringProperty('backLabel', backLabel))
      ..add(DiagnosticsProperty<Key>('bellKey', bellKey, defaultValue: null))
      ..add(
        DiagnosticsProperty<Key>('avatarKey', avatarKey, defaultValue: null),
      );
  }
}
