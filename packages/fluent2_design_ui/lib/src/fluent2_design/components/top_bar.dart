import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../icons.dart';
import '../localizations.dart';
import '../parts/measure.dart';
import '../theme.dart';
import 'account.dart';
import 'avatar/avatar.dart';
import 'button/button.dart';
import 'menu/menu.dart';
import 'pressable/pressable.dart';
import 'screen.dart';
import 'sheet.dart';
import 'sheet_page.dart';

import '../styled.dart';
import 'icon/icon.dart';
import '../parts/words.dart';

/// The way back off a pushed page, or the close of a sheet or a cover, as
/// the route's bar draws it: on a phone the subtle icon button with the
/// back arrow (the dismiss glyph to close), saying "Back to [label]"; at
/// desktop width the crumb over the title: the chevron and [label] in
/// body1, a link in the second text colour. [label] names where back goes;
/// unset, the bar's `backLabel` names it.
///
/// ```dart
/// Fluent2Back(label: Text('Files'), onPressed: () => Navigator.of(context).maybePop())
/// ```
class Fluent2Back extends StatelessWidget {
  /// The way back, calling [onPressed].
  const Fluent2Back({
    required this.onPressed,
    this.label,
    this.close = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// Called when it is pressed: pop the route, or close the sheet.
  final VoidCallback? onPressed;

  /// Where back goes.
  final Widget? label;

  /// Draws the close rather than the way back.
  final bool close;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.appBar]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.appBar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final where =
        label ??
        switch (_BackLabel.of(context)) {
          final back? => Text(back),
          null => null,
        };
    final words = Fluent2Localizations.of(context);
    final spoken = close
        ? RawWidgetsLocalizations.of(context).closeButtonLabel
        : switch (fluent2PlainText(where)) {
            final back? => words.backTo(back),
            null => RawWidgetsLocalizations.of(context).backButtonTooltip,
          };
    if (close ||
        !Fluent2Layout.isWide(context) ||
        Fluent2SheetShell.around(context)) {
      return Fluent2IconButton(
        Fluent2Icon(close ? Fluent2Icons.dismiss : Fluent2Icons.arrowLeft),
        semanticLabel: spoken,
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
      );
    }
    return Fluent2Pressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      semanticLabel: spoken,
      role: Fluent2PressRole.link,
      builder: (context, states) {
        final press = states.press;
        final ink = press.pick(
          t.colors.neutralForeground2,
          t.colors.neutralForeground2BrandHover,
          t.colors.neutralForeground2BrandPressed,
        );
        return Padding(
          padding: EdgeInsets.symmetric(vertical: t.spacing.xxs),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Fluent2ChromeMetrics.crumbGap,
            children: [
              Icon(
                Fluent2Icons.chevronLeft16,
                size: Fluent2ChromeMetrics.crumbGlyph,
                color: ink,
              ),
              Flexible(
                child: fluent2Text(
                  where ??
                      Text(
                        RawWidgetsLocalizations.of(context).backButtonTooltip,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.body1.c(ink),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(fluent2WidgetProperty('label', label, defaultValue: null))
      ..add(FlagProperty('close', value: close, ifTrue: 'close'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// Publishes the bar's `backLabel` to a [Fluent2Back] inside it.
class _BackLabel extends InheritedWidget {
  const _BackLabel({required this.label, required super.child});

  final String? label;

  static String? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_BackLabel>()?.label;

  @override
  bool updateShouldNotify(_BackLabel oldWidget) => label != oldWidget.label;
}

/// The head of a page, in the register its route earns
/// (`RawRoutePresentation.of`):
///
/// - a tab's root: on a phone, the account's avatar at the start (it opens
///   the profile), the page's [title] in subtitle1 with its [caption] over
///   it in caption1, the page's [actions] and the bell at the end, 56
///   tall; on the desktop the caption over the title set in title2, the
///   actions and the account's bell and avatar at the end;
/// - a pushed page: on a phone the back arrow, then the [title] in
///   subtitle1 and the actions; on the desktop the crumb naming where back
///   goes ([backLabel]) over the title in title2;
/// - a sheet's card: its head, the [title] in subtitle1 and the close at
///   its end.
///
/// On a phone the bar is pinned over the page on the acrylic with a hairline
/// under it, and the page scrolls under it; on the desktop it stands in
/// the page and scrolls away with it. Leave [leading] unset: the route's
/// own exit appears ([autoLeading]); a page never authors its own back or
/// close. The bell and avatar come from the app's [Fluent2AccountScope].
/// Commands are [Fluent2IconButton]s (subtle), at most three.
///
/// ```dart
/// Fluent2AppBar(title: Text('Files'), caption: Text('Northwind'), actions: [Fluent2IconButton(Fluent2Icon(Fluent2Icons.search), semanticLabel: 'Search', onPressed: search)])
/// ```
///
/// ```dart
/// Fluent2AppBar(title: Text('Q3 plan.docx'), backLabel: 'Files')
/// ```
class Fluent2AppBar extends StatelessWidget {
  /// A page's top bar titled [title].
  const Fluent2AppBar({
    this.style,
    super.key,
    this.title,
    this.caption,
    this.leading,
    this.backLabel,
    this.actions = const [],
    this.bellKey,
    this.avatarKey,
  });

  /// The page's name (a tab's), or what the page is (a pushed page's).
  final Widget? title;

  /// The quiet line over a root's title (the workspace, the month).
  final Widget? caption;

  /// Replaces the route's own exit; leave null.
  final Widget? leading;

  /// Where back goes, as the crumb and the back button name it.
  final String? backLabel;

  /// The page's own commands, at the bar's end before the account's (at
  /// most three).
  final List<Widget> actions;

  /// The walkthrough keys set on the account's bell and avatar.
  final Key? bellKey;

  /// The account avatar's key, for tests and tours.
  final Key? avatarKey;

  /// The explicit "no bar" for a page whose route would otherwise derive
  /// one (`Fluent2Scaffold(topBar: Fluent2AppBar.none)`).
  static const Widget none = SizedBox.shrink(
    key: ValueKey<String>('fluent2:top-bar:none'),
  );

  /// The route's exit when it can pop: the way back on a pushed page, the
  /// close on a sheet or a cover (the way back on a sheet that closes back,
  /// [Fluent2SheetPage.back]); nothing on a root.
  static Widget? autoLeading(BuildContext context, {Key? key, String? label}) {
    final register = RawRoutePresentation.of(context);
    if (register == RawRoutePresentation.root) return null;
    final close =
        register == RawRoutePresentation.sheet &&
        !Fluent2SheetPage.closesBack(context);
    return Fluent2Back(
      key: key,
      label: label == null ? null : Text(label),
      close: close,
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.appBar]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.appBar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    assert(
      actions.length <= 3,
      'A top bar carries at most three commands; put the rest in a menu.',
    );
    final t = context.fluent2Theme;
    final wide = Fluent2Layout.isWide(context);
    final register = RawRoutePresentation.of(context);
    final account = Fluent2AccountScope.maybeOf(context);

    if (register == RawRoutePresentation.sheet &&
        Fluent2SheetShell.around(context)) {
      final exit = leading ?? autoLeading(context);
      final back = Fluent2SheetPage.closesBack(context);
      return _BackLabel(
        label: backLabel,
        child: Fluent2SheetHead(
          title: title ?? const Text(''),
          leading: back ? exit : null,
          close: back ? null : exit,
          actions: actions,
        ),
      );
    }

    Widget? avatar() {
      if (account == null) return null;
      final open = account.onProfile;
      return Fluent2Avatar(
        key: avatarKey,
        name: account.name,
        initials: account.initials,
        image: account.image,
        color: Fluent2AvatarColor.colorful,
        semanticLabel: Fluent2Localizations.of(context).profileAndSettings,
        onPressed: open == null ? null : () => open(context),
      );
    }

    Widget? bell() => account == null || account.onNotifications == null
        ? null
        : KeyedSubtree(
            key: bellKey,
            child: Fluent2Bell(account: account),
          );

    Widget? end(List<Widget?> parts) {
      final shown = [...parts.nonNulls];
      return shown.isEmpty
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: t.spacing.xs,
              children: shown,
            );
    }

    Widget heading(Widget words, TextStyle style, {int lines = 1}) =>
        fluent2Text(
          words,
          maxLines: lines,
          overflow: TextOverflow.ellipsis,
          style: style,
        );

    final root = register == RawRoutePresentation.root;
    final lead = root ? null : (leading ?? autoLeading(context));

    if (wide) {
      final words = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Fluent2ChromeMetrics.captionGap,
        children: [
          if (root && caption != null)
            heading(caption!, t.body1.c(t.textSecondary)),
          if (!root) ?lead,
          if (title != null)
            Semantics(header: true, child: heading(title!, t.title2, lines: 2)),
        ],
      );
      return _BackLabel(
        label: backLabel,
        child: Padding(
          padding: const EdgeInsets.only(
            top: Fluent2ChromeMetrics.barTopWide,
            bottom: Fluent2ChromeMetrics.barBottomWide,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: t.spacing.l,
            children: [
              Expanded(child: words),
              ?end([...actions, bell(), avatar()]),
            ],
          ),
        ),
      );
    }

    final Widget? start = root ? avatar() : lead;
    final ends = [..._folded(this, context, t), if (root) bell()].nonNulls;
    // A page's name on a phone stays whole: it grows with the reader's text
    // only while it fits on one line (iOS keeps a bar's title at its size),
    // a name too long for one line at its own size runs on to a second, and
    // one too long for two shrinks whole until it fits them. Measured where
    // it is drawn ([at]), in the style it inherits there.
    Widget whole(BuildContext at, Widget words, TextStyle style, double room) {
      final plain = fluent2PlainText(words);
      return fluent2Text(
        words,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        // A widget of the app's own lays out as given.
        textScaler: plain == null
            ? null
            : TextScaler.linear(fluent2WrapScale(at, plain, style, room)),
        style: style,
      );
    }

    final words = LayoutBuilder(
      builder: (context, box) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (root && caption != null)
            whole(
              context,
              caption!,
              t.caption1.c(t.textSecondary),
              box.maxWidth,
            ),
          Semantics(
            header: true,
            child: whole(
              context,
              title ?? const Text(''),
              t.subtitle1,
              box.maxWidth,
            ),
          ),
        ],
      ),
    );
    Widget row = Row(
      spacing: t.spacing.m,
      children: [
        ?start,
        // Room above and below the name: within the 56 bar at the reader's
        // usual size, the bar's own edge room once a large text size runs
        // it to a second line.
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: t.spacing.s),
            child: words,
          ),
        ),
        ?end(ends.toList()),
      ],
    );
    // In a screen, each end stands the page's gutter in less the room its
    // part keeps round what it shows: the back arrow, the avatar's
    // face and the last glyph on the keylines the page's words use, every
    // target whole.
    final gutter = Fluent2BarGutter.maybeOf(context);
    if (gutter != null) {
      row = Padding(
        padding: EdgeInsetsDirectional.only(
          start: math.max(0, gutter.start - _roomOf(context, start)),
          end: math.max(0, gutter.end - _roomOf(context, ends.lastOrNull)),
        ),
        child: row,
      );
    }
    return _BackLabel(
      label: backLabel,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: Fluent2ChromeMetrics.barHeight,
        ),
        child: row,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('title', title, defaultValue: null))
      ..add(fluent2WidgetProperty('caption', caption, defaultValue: null))
      ..add(StringProperty('backLabel', backLabel, defaultValue: null))
      ..add(DiagnosticsProperty<Key>('bellKey', bellKey, defaultValue: null))
      ..add(
        DiagnosticsProperty<Key>('avatarKey', avatarKey, defaultValue: null),
      );
  }
}

/// [bar]'s actions on a phone: as given while the page's name
/// stands whole on one line at the reader's size beside them; else two
/// or more glyph commands fold into one More menu first, so the name
/// keeps its line before it runs on or shrinks.
List<Widget> _folded(
  Fluent2AppBar bar,
  BuildContext context,
  Fluent2ThemeData t,
) {
  final words = fluent2PlainText(bar.title);
  final glyphs = [
    for (final a in bar.actions)
      if (a is Fluent2IconButton) a,
  ];
  if (words == null || glyphs.length < 2) return bar.actions;
  // Each part at a bar's end takes a target's width, a gutter at either
  // side, and the avatar or back before the name.
  final target = Fluent2Layout.rowOf(context);
  final parts = bar.actions.length + 2;
  final room =
      MediaQuery.sizeOf(context).width -
      2 * Fluent2ChromeMetrics.gutter -
      parts * target -
      (parts - 1) * t.spacing.m;
  if (fluent2TextWidth(context, [words], t.subtitle1) <= room) {
    return bar.actions;
  }
  return [
    for (final a in bar.actions)
      if (a is! Fluent2IconButton) a,
    _MoreCommands(glyphs),
  ];
}

/// The commands a phone's top bar folded: one More button opening them as
/// a menu, each with its glyph and words.
class _MoreCommands extends StatelessWidget {
  const _MoreCommands(this.glyphs);

  final List<Fluent2IconButton> glyphs;

  @override
  Widget build(BuildContext context) => Fluent2IconButton(
    const Fluent2Icon(Fluent2Icons.moreHorizontal),
    semanticLabel: RawWidgetsLocalizations.of(context).moreButtonTooltip,
    onPressed: () async {
      final picked = await Fluent2Menu.show<int>(
        context,
        items: [
          for (final (i, b) in glyphs.indexed)
            Fluent2MenuItem(
              i,
              b.semanticLabel,
              icon: b.icon,
              enabled: b.onPressed != null,
            ),
        ],
      );
      if (picked != null) glyphs[picked].onPressed?.call();
    },
  );
}

/// The space [part] keeps round what it shows at a bar's end: a glyph-only
/// button's round its glyph (half its typeface less its glyph), a pressable
/// avatar's round its surface where a finger reaches it (its target, the base);
/// none round words or any other part.
double _roomOf(BuildContext context, Widget? part) {
  final shown = part is KeyedSubtree ? part.child : part;
  final touch = Fluent2Layout.padded(context);
  double glyph([Fluent2IconButton? b]) {
    final look = Fluent2ButtonLook(
      context.fluent2Theme,
      touch: touch,
      appearance: b?.appearance ?? Fluent2ButtonAppearance.subtle,
      size: b?.size ?? Fluent2ButtonSize.medium,
      style: b?.style,
      shape: b?.shape,
      icon: true,
    );
    return (look.minWidth(const {}, look.height) - look.glyph(const {})) / 2;
  }

  return switch (shown) {
    final Fluent2IconButton b => glyph(b),
    Fluent2Bell() || Fluent2Back() || _MoreCommands() => glyph(),
    final Fluent2Avatar a when touch && a.onPressed != null => math.max(
      0.0,
      (Fluent2Layout.hitTargetOf(context) - a.size) / 2,
    ),
    _ => 0,
  };
}
