import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../icons.dart';
import '../localizations.dart';
import '../parts/measure.dart';
import '../parts/mobile.dart';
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

/// The back button of a page, or with [close] its close button. On the desktop
/// it is a small link with [label] above the title. [Fluent2AppBar] adds one by
/// itself.
///
/// ```dart
/// Fluent2Back(label: Text('Files'), onPressed: () => Navigator.of(context).maybePop())
/// ```
class Fluent2Back extends StatelessWidget {
  /// A back button that calls [onPressed].
  const Fluent2Back({
    required this.onPressed,
    this.label,
    this.close = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// Called when pressed; it should close the page. Null disables it.
  final VoidCallback? onPressed;

  /// The name of the page it goes back to, shown on the desktop; when null, the
  /// bar's [Fluent2AppBar.backLabel].
  final Widget? label;

  /// Whether it is a close button.
  final bool close;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// Its style, over [Fluent2ComponentThemes.appBar], around the whole
  /// component; see [Fluent2Styled].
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

/// Hands the bar's `backLabel` to the [Fluent2Back] inside it.
class _BackLabel extends InheritedWidget {
  const _BackLabel({required this.label, required super.child});

  final String? label;

  static String? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_BackLabel>()?.label;

  @override
  bool updateShouldNotify(_BackLabel oldWidget) => label != oldWidget.label;
}

/// The bar at the top of a page, usually given to [Fluent2Scaffold.topBar].
/// What it shows depends on the page:
///
/// - on the first page of a destination: [caption], [title], [actions], and the
///   avatar and notifications from [Fluent2AccountScope];
/// - on a pushed page: a back button, [title] and [actions];
/// - on a sheet: [title], [actions] and a close button.
///
/// On a phone, icon buttons move into a More menu when the title needs the
/// room.
///
/// ```dart
/// Fluent2AppBar(title: Text('Files'), caption: Text('Northwind'), actions: [Fluent2IconButton(Fluent2Icon(Fluent2Icons.search), semanticLabel: 'Search', onPressed: search)])
/// ```
///
/// ```dart
/// Fluent2AppBar(title: Text('Q3 plan.docx'), backLabel: 'Files')
/// ```
class Fluent2AppBar extends StatelessWidget {
  /// A top bar with [title].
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

  /// The title.
  final Widget? title;

  /// A small line above the title, only on the first page of a destination.
  final Widget? caption;

  /// Replaces the back or close button, which appears by itself. Not used on
  /// the first page of a destination.
  final Widget? leading;

  /// The name of the page that back goes to, for the back button.
  final String? backLabel;

  /// Buttons at the end, at most three, usually [Fluent2IconButton]s.
  final List<Widget> actions;

  /// The key of the notifications button, for tests and tours.
  final Key? bellKey;

  /// The key of the account's avatar, for tests and tours.
  final Key? avatarKey;

  /// No bar at all: `Fluent2Scaffold(topBar: Fluent2AppBar.none)`.
  static const Widget none = SizedBox.shrink(
    key: ValueKey<String>('fluent2:top-bar:none'),
  );

  /// The back or close button for the current route; null on the first page of
  /// a destination.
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

  /// Its style, over [Fluent2ComponentThemes.appBar], around the whole
  /// component; see [Fluent2Styled].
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
              Fluent2Mobile.topBarTitle(t, first: root),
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
            padding: EdgeInsets.symmetric(
              vertical: fluent2OnMobile(t) ? t.spacing.xs : t.spacing.s,
            ),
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
        constraints: BoxConstraints(
          minHeight: Fluent2Mobile.topBar(t, first: root),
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

/// The bar's actions on a phone: as given while the title fits beside them, or
/// else the icon buttons in one More menu.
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
  final type = Fluent2Mobile.topBarTitle(
    t,
    first: RawRoutePresentation.of(context) == RawRoutePresentation.root,
  );
  if (fluent2TextWidth(context, [words], type) <= room) {
    return bar.actions;
  }
  return [
    for (final a in bar.actions)
      if (a is! Fluent2IconButton) a,
    _MoreCommands(glyphs),
  ];
}

/// The More button with the icon buttons that didn't fit.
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

/// The empty space inside [part] at a bar's end, between its edge and its icon.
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
