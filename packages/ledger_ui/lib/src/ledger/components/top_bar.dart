import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../chrome_metrics.dart';
import '../parts/bar_slot.dart';
import '../parts/cap_center.dart';
import '../parts/corners.dart';
import '../parts/end_glyph.dart';
import '../parts/side_inset.dart';
import '../theme.dart';
import 'avatar/avatar.dart';
import 'brand/brand.dart';
import 'icon-button/icon_button.dart';
import 'pressable/pressable.dart';
import 'sheet.dart';
import 'sheet_page.dart';
import '../localizations.dart';
import '../parts/content.dart';

import '../style.dart';
import '../parts/styled.dart';

/// Who is signed in, for the avatar, the bell and the search of the app bars
/// and the sidebar.
///
/// Give it to the app with a [LedgerAccountScope].
///
/// ```dart
/// LedgerAccount(name: 'Maren Holt', initials: 'MH', meta: 'Since Mar 2023', unread: 2, onProfilePressed: (context) => open('/profile'))
/// ```
@immutable
class LedgerAccount {
  /// The account of [name].
  const LedgerAccount({
    required this.name,
    required this.initials,
    this.meta,
    this.unread = 0,
    this.onProfilePressed,
    this.onNotificationsPressed,
    this.profileLocation,
    this.notificationsLocation,
    this.searchHint,
    this.onSearchPressed,
  });

  /// The person's name.
  final String name;

  /// One or two letters for the avatar.
  final String initials;

  /// A short text below the name, in the sidebar.
  final String? meta;

  /// How many notifications are unread; the bell has a dot if there are any.
  final int unread;

  /// Opens the profile, with the context of the button.
  final void Function(BuildContext context)? onProfilePressed;

  /// Opens the notifications, with the context of the button.
  final void Function(BuildContext context)? onNotificationsPressed;

  /// The address of the profile, so that the sidebar can select it. A segment
  /// such as `:root` stands for any one.
  final String? profileLocation;

  /// The address of the notifications, where the sidebar selects no
  /// destination. A segment such as `:root` stands for any one.
  final String? notificationsLocation;

  /// The hint of the search field in the page header of a desktop.
  final String? searchHint;

  /// Opens the search; null shows no search field.
  final void Function(BuildContext context)? onSearchPressed;

  /// Whether [path] is the profile or a page below it.
  bool showsProfile(String path) => _shows(profileLocation, path);

  /// Whether [path] is the notifications or a page below them.
  bool showsNotifications(String path) => _shows(notificationsLocation, path);

  static bool _shows(String? at, String path) {
    if (at == null) return false;
    if (!at.contains('/:')) {
      return path == at || path.startsWith(at.endsWith('/') ? at : '$at/');
    }
    List<String> parts(String p) => [
      for (final s in p.split('/'))
        if (s.isNotEmpty) s,
    ];
    final want = parts(at);
    final have = parts(path);
    if (have.length < want.length) return false;
    for (var i = 0; i < want.length; i++) {
      if (!want[i].startsWith(':') && want[i] != have[i]) return false;
    }
    return true;
  }
}

/// Gives a [LedgerAccount] to the app bars and the sidebar. Put it above the
/// router.
///
/// ```dart
/// LedgerAccountScope(account: account, child: child)
/// ```
class LedgerAccountScope extends InheritedWidget {
  /// Gives [account] to what is below it.
  const LedgerAccountScope({
    required this.account,
    required super.child,
    super.key,
  });

  /// Who is signed in.
  final LedgerAccount account;

  /// The account at [context]; null without a [LedgerAccountScope], and then
  /// there is no bell and no avatar.
  static LedgerAccount? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LedgerAccountScope>()?.account;

  @override
  bool updateShouldNotify(LedgerAccountScope oldWidget) =>
      account != oldWidget.account;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Object?>('account', account));
  }
}

/// The bell and the avatar of an account. A [LedgerTopBar] shows them already.
///
/// ```dart
/// LedgerAccountMarks(account: account)
/// ```
class LedgerAccountMarks extends StatelessWidget {
  /// The bell and the avatar of [account].
  const LedgerAccountMarks({
    required this.account,
    this.showBell = true,
    this.showAvatar = true,
    this.bellKey,
    this.avatarKey,
    super.key,
  });

  /// Who is signed in.
  final LedgerAccount account;

  /// Whether there is a bell.
  final bool showBell;

  /// Whether there is an avatar.
  final bool showAvatar;

  /// The key of the bell.
  final Key? bellKey;

  /// The key of the avatar.
  final Key? avatarKey;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<LedgerAccount>('account', account))
      ..add(FlagProperty('showBell', value: showBell, ifTrue: 'showBell'))
      ..add(FlagProperty('showAvatar', value: showAvatar, ifTrue: 'showAvatar'))
      ..add(DiagnosticsProperty<Key>('bellKey', bellKey, defaultValue: null))
      ..add(
        DiagnosticsProperty<Key>('avatarKey', avatarKey, defaultValue: null),
      );
  }

  @override
  Widget build(BuildContext context) {
    // Each laid out at the tap floor, its face on the bar's end edge and its
    // target growing toward the start: the last face stands on the keyline,
    // and the room the avatar's target takes before its disc already parts
    // the two, so their targets meet rather than reach into each other.
    final floor = RawTapTargets.of(context).sizeOn().width;
    final room = showAvatar && showBell
        ? math.max(0.0, floor - LedgerChromeMetrics.avatar)
        : 0.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: math.max(0.0, LedgerChromeMetrics.toolsGap - room),
      children: [
        if (showBell) _bellOf(context, account, key: bellKey),
        if (showAvatar) _avatarOf(context, account, key: avatarKey),
      ],
    );
  }
}

/// The bell of [account].
Widget _bellOf(
  BuildContext context,
  LedgerAccount account, {
  Key? key,
  bool ringed = false,
}) {
  final open = account.onNotificationsPressed;
  final onPressed = open == null ? null : () => open(context);
  return ringed
      ? LedgerBell.outlined(
          key: key,
          unread: account.unread,
          onPressed: onPressed,
          tapAlignment: AlignmentDirectional.centerEnd,
        )
      : LedgerBell(
          key: key,
          unread: account.unread,
          onPressed: onPressed,
          tapAlignment: AlignmentDirectional.centerEnd,
        );
}

/// The avatar of [account].
Widget _avatarOf(BuildContext context, LedgerAccount account, {Key? key}) {
  final open = account.onProfilePressed;
  return LedgerAvatar(
    key: key,
    initials: account.initials,
    semanticLabel: LedgerLocalizations.of(context).profileAndSettings,
    onTap: open == null ? null : () => open(context),
    tapAlignment: AlignmentDirectional.centerEnd,
  );
}

/// A back button, or a close button with [LedgerBack.close].
///
/// A [LedgerTopBar] shows the right one by itself.
///
/// ```dart
/// LedgerBack(label: Text('Activity'), onPressed: () => Navigator.of(context).maybePop())
/// ```
///
/// ```dart
/// LedgerBack.close(onPressed: () => Navigator.of(context).maybePop())
/// ```
class LedgerBack extends StatelessWidget {
  /// A back button.
  const LedgerBack({
    required this.onPressed,
    this.label,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : _close = false;

  /// A close button.
  const LedgerBack.close({
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : label = null,
       _close = true;

  /// Called when pressed, usually to pop the route.
  final VoidCallback? onPressed;

  /// Where back leads, such as "Home"; null takes [LedgerTopBar.backLabel].
  final Widget? label;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  final bool _close;

  /// Its style, over [LedgerComponentThemes.topBar].
  ///
  /// Also uses `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(ledgerSlotProperty('label', label, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final where =
        label ??
        switch (_BackLabel.of(context)) {
          final words? => Text(words),
          null => null,
        };
    final close = _close;
    final words = RawWidgetsLocalizations.of(context);
    final spoken = close
        ? words.closeButtonLabel
        : ledgerTextOf(where) == null
        ? words.backButtonTooltip
        : LedgerLocalizations.of(context).backTo(ledgerTextOf(where)!);
    // The icon button turns its chevron with the page itself; the crumb's
    // bare glyph is turned here.
    final glyph = close ? LucideIcons.x : LucideIcons.chevronLeft;
    final so = LedgerStyleOf([style, t.components.topBar], const {});
    if (close ||
        LedgerSheetShell.around(context) ||
        (!LedgerLayout.isWide(context) && !LedgerSideInset.besideOf(context))) {
      return LedgerIconButton.outlined(
        LedgerRoleGlyph(close ? RawGlyph.close : RawGlyph.back, glyph),
        style: style,
        semanticLabel: spoken,
        size: LedgerIconButtonSize.small,
        // In a sheet's head it stands at the end.
        tapAlignment: LedgerSheetShell.around(context)
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.center,
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
      );
    }
    final crumb = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: LedgerChromeMetrics.crumbGap,
      children: [
        LedgerRoleGlyph(
          close ? RawGlyph.close : RawGlyph.back,
          glyph,
          size: so.iconSize ?? LedgerChromeMetrics.crumbGlyph,
          color: so.foregroundColor ?? t.textSecondary,
        ),
        Flexible(
          child: ledgerCapCenter(
            t.meta,
            ledgerText(
              where ?? Text(words.backButtonTooltip),
              upper: true,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: so.textStyleIn(
                t.meta,
                so.foregroundColor ?? t.textSecondary,
              ),
            ),
          ),
        ),
      ],
    );
    const hang = LedgerChromeMetrics.crumbHang;
    return RawTapTargetPadding(
      // The words on the crumb's line at the top of its reach.
      alignment: AlignmentDirectional.topStart,
      minSize: so.tapTargetSize,
      child: LedgerPressable(
        onTap: onPressed,
        semanticLabel: spoken,
        role: LedgerPressRole.link,
        focusNode: focusNode,
        autofocus: autofocus,
        // The ring follows the paint, hung with it.
        ringInsets: const EdgeInsetsDirectional.only(start: -hang, end: hang),
        child: Transform.translate(
          // Hung into the gutter at the reading start: its paint only, so
          // the press stays inside the masthead, where a tap reaches it.
          offset: Offset(
            Directionality.of(context) == TextDirection.rtl ? hang : -hang,
            0,
          ),
          child: switch (so.padding(Directionality.of(context))) {
            final room? => Padding(padding: room, child: crumb),
            null => crumb,
          },
        ),
      ),
    );
  }
}

/// Hands [LedgerTopBar.backLabel] to the [LedgerBack] inside.
class _BackLabel extends InheritedWidget {
  const _BackLabel({required this.label, required super.child});

  final String? label;

  static String? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_BackLabel>()?.label;

  @override
  bool updateShouldNotify(_BackLabel oldWidget) => label != oldWidget.label;
}

/// The app bar of a [LedgerScreen]: a bar at the top of a phone, a page header
/// from 1024 wide, and the title of a sheet.
///
/// A back or a close button appears by itself. The bell, the avatar and the
/// search come from the [LedgerAccountScope], the app's name from the app's
/// title.
///
/// ```dart
/// LedgerTopBar(title: Text('Good evening,'), titleItalic: Text('Maren'), meta: Text('Wednesday, October 28 · 7:40 PM'))
/// ```
class LedgerTopBar extends StatelessWidget {
  /// An app bar with [title].
  const LedgerTopBar({
    this.style,
    super.key,
    this.title,
    this.titleItalic,
    this.meta,
    this.leading,
    this.backLabel,
    this.actions = const [],
    this.bellKey,
    this.avatarKey,
    this.heading,
  });

  /// The title of the page.
  final Widget? title;

  /// A word after [title], in italics.
  final Widget? titleItalic;

  /// The line above the title, such as a date; it is shown in capitals.
  final Widget? meta;

  /// What is in place of the back button; null shows the right one.
  final Widget? leading;

  /// Where back leads, for the back button.
  final String? backLabel;

  /// The page's own buttons, two at most.
  final List<Widget> actions;

  /// The key of the bell.
  final Key? bellKey;

  /// The key of the avatar.
  final Key? avatarKey;

  /// What is in place of [title] in the page header, such as a button that
  /// picks a month.
  ///
  /// Give [title] all the same: a phone shows it once a page is pushed.
  final Widget? heading;

  /// No app bar, for `LedgerScreen(topBar: LedgerTopBar.none)`.
  static const Widget none = SizedBox.shrink(
    key: ValueKey<String>('quire:top-bar:none'),
  );

  /// The back or close button of the route at [context]; null if it is the
  /// first page.
  static Widget? autoLeading(BuildContext context, {Key? key, String? label}) {
    // The page's own route, not its navigator: a root stays exitless while a
    // sheet or a page stands over it.
    final register = RawRoutePresentation.of(context);
    if (register == RawRoutePresentation.root) return null;
    final close =
        register == RawRoutePresentation.sheet &&
        !LedgerSheetPage.closesBack(context);
    void pop() => Navigator.of(context).maybePop();
    return close
        ? LedgerBack.close(key: key, onPressed: pop)
        : LedgerBack(
            key: key,
            label: label == null ? null : Text(label),
            onPressed: pop,
          );
  }

  /// Its style, over [LedgerComponentThemes.topBar].
  ///
  /// Doesn't use `overlayColor` and `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('title', title, defaultValue: null))
      ..add(ledgerSlotProperty('titleItalic', titleItalic, defaultValue: null))
      ..add(ledgerSlotProperty('meta', meta, defaultValue: null))
      ..add(StringProperty('backLabel', backLabel, defaultValue: null))
      ..add(DiagnosticsProperty<Key>('bellKey', bellKey, defaultValue: null))
      ..add(
        DiagnosticsProperty<Key>('avatarKey', avatarKey, defaultValue: null),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final exit = leading ?? autoLeading(context, label: backLabel);
    final Widget head;
    if (LedgerSheetShell.around(context)) {
      head = LedgerSheetHead(title: title ?? const Text(''), close: exit);
    } else {
      final wide = LedgerLayout.isWide(context);
      final slot =
          LedgerBarSlotScope.of(context) ??
          (wide ? LedgerBarSlot.masthead : LedgerBarSlot.strip);
      head = switch (slot) {
        LedgerBarSlot.strip =>
          wide ? const SizedBox.shrink() : _strip(context, exit),
        LedgerBarSlot.masthead => _masthead(context, exit, wide),
      };
    }
    return _BackLabel(label: backLabel, child: head);
  }

  /// The bar at the top of a phone.
  Widget _strip(BuildContext context, Widget? exit) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.topBar], const {});
    final side =
        so.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(horizontal: LedgerChromeMetrics.topBarSide);
    final account = LedgerAccountScope.maybeOf(context);
    final Widget row;
    if (exit == null) {
      final name = LedgerWordmark.nameOf(context);
      row = Padding(
        padding: side,
        child: Row(
          children: [
            if (name != null) LedgerWordmark(Text(name)),
            const Spacer(),
            ...actions,
            if (account != null)
              LedgerAccountMarks(
                account: account,
                bellKey: bellKey,
                avatarKey: avatarKey,
              ),
          ],
        ),
      );
    } else {
      row = Padding(
        padding: side,
        child: NavigationToolbar(
          // The toolbar holds its leading to the bar's whole height; the
          // way back keeps its own 36 circle in the middle of it.
          leading: Center(widthFactor: 1, child: exit),
          middle: title == null
              ? null
              : Semantics(
                  header: true,
                  child: ledgerCapCenter(
                    t.barTitle,
                    ledgerText(
                      title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: so.textStyleOver(t.barTitle),
                    ),
                  ),
                ),
          trailing: actions.isEmpty
              ? null
              : Row(mainAxisSize: MainAxisSize.min, children: actions),
          middleSpacing: LedgerChromeMetrics.toolsGap,
        ),
      );
    }
    final top = MediaQuery.paddingOf(context).top;
    return Semantics(
      container: true,
      // The page's paper, opaque: a page that scrolls under glass would
      // smear through it (no glass, no glow). 60 in
      // all, the hairline drawn over its foot: CSS's border-box leaves 59
      // over the hairline, which centres the 40 avatar and the 28 wordmark
      // on half pixels; on the whole 60 they stand on whole pixels (10 and
      // 16 down), as the browser's snapped paint shows them.
      child: Container(
        decoration: RawBoxDecoration(
          color: so.backgroundColor ?? t.topBarFill,
          borderRadius: ledgerGivesCorners(so)
              ? ledgerRadius(t, so, RawCorner.none)
              : null,
          boxShadow: so.lift(null),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: ledgerGivesCorners(so)
              ? ledgerRadius(t, so, RawCorner.none)
              : null,
          border: Border(
            bottom: so.side ?? BorderSide(color: so.sideColor ?? t.hairline),
          ),
        ),
        padding: EdgeInsets.only(top: top),
        // A region for the keyline check: the bar's faces on the page's
        // gutter.
        child: ConstrainedBox(
          constraints: so.sized(
            const BoxConstraints.tightFor(
              height: LedgerChromeMetrics.topBarHeight,
            ),
          ),
          child: row,
        ),
      ),
    );
  }

  /// The space above [heading] on a desktop.
  static const double _headingGapWide = 10;

  // A pointer's floor (ui_core's 24), the crumb's least reach.
  static const double _pointerReach = 24;

  /// The page header.
  Widget _masthead(BuildContext context, Widget? exit, bool wide) {
    final t = context.ledgerTheme;
    final pushed = exit != null;
    if (!wide && pushed && !LedgerSideInset.besideOf(context)) {
      return const SizedBox.shrink();
    }
    final account = LedgerAccountScope.maybeOf(context);
    final titleStyle = LedgerStyleOf([style, t.components.topBar], const {})
        .textStyleOver(
          wide ? t.title.sized(LedgerChromeMetrics.titleWide) : t.title,
        );
    final words = heading != null
        ? SizedBox(width: double.infinity, child: heading)
        : title == null && titleItalic == null
        ? null
        : Semantics(
            header: true,
            child: _MastheadTitle(
              title: title,
              italic: titleItalic,
              style: titleStyle,
            ),
          );
    // One page frame: at desktop width, and beside a tablet's rail (a
    // pushed page there has no phone bar to hold its way back), a pushed
    // page's crumb stands in the eyebrow's own line (the meta's 16, the title 8 under it), so its
    // title, search and bell stand where a tab's do. A meta it has too sets
    // on that line after the crumb.
    final eyebrow =
        (MediaQuery.textScalerOf(context).scale(t.meta.fontSize!) *
                t.meta.height!)
            .roundToDouble();
    // The crumb's line is the meta's, its reach the pointer's floor: the
    // words keep the line at its top and the gap under it gives up the rest.
    final reach = math.max(eyebrow, _pointerReach);
    final crumb = pushed
        ? SizedBox(
            height: reach,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: LedgerChromeMetrics.crumbToMeta,
              children: [
                exit,
                if (meta != null) ...[
                  SizedBox(
                    height: eyebrow,
                    child: Center(
                      child: Text('·', style: t.meta.colored(t.textFaint)),
                    ),
                  ),
                  Flexible(
                    child: SizedBox(
                      height: eyebrow,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: ledgerText(
                          meta!,
                          upper: true,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: t.meta,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          )
        : null;
    final lead = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (crumb != null)
          crumb
        else if (meta != null)
          ledgerText(meta!, upper: true, style: t.meta),
        if (words != null) ...[
          SizedBox(
            height: meta != null || crumb != null
                ? math.max(
                    0.0,
                    (heading != null
                            // `.monthbar`: 10 under the desktop's meta (or
                            // its crumb), none on a phone.
                            ? (wide || crumb != null ? _headingGapWide : 0)
                            : wide || crumb != null
                            ? LedgerChromeMetrics.titleGapWide
                            : LedgerChromeMetrics.titleGap) -
                        // What the crumb's reach took of the gap, and no
                        // more than the gap: under a small text scale the
                        // meta's line is shorter than the reach.
                        (crumb == null ? 0 : reach - eyebrow),
                  )
                : 0,
          ),
          words,
        ],
      ],
    );
    if (!wide) {
      return Padding(
        padding: const EdgeInsets.only(top: LedgerChromeMetrics.mastTop),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: lead),
            ...actions,
          ],
        ),
      );
    }
    final search = account?.onSearchPressed;
    return Padding(
      padding: const EdgeInsets.only(bottom: LedgerChromeMetrics.mastFootWide),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: LedgerChromeMetrics.mastToolsGap,
        children: [
          Expanded(child: lead),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: LedgerChromeMetrics.deskToolsGap,
            children: [
              ...actions,
              if (account != null && search != null)
                _SearchPill(
                  hint:
                      account.searchHint ??
                      RawWidgetsLocalizations.of(context).searchFieldLabel,
                  onTap: () => search(context),
                ),
              if (account != null)
                _bellOf(context, account, key: bellKey, ringed: true),
            ],
          ),
        ],
      ),
    );
  }
}

/// The search field of the page header. Its style is
/// [LedgerComponentThemes.textField].
class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.hint, required this.onTap});

  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([t.components.textField], const {});
    final corners = ledgerRadius(t, so, RawCorner.full);
    return LedgerPressable(
      onTap: onTap,
      semanticLabel: hint,
      role: LedgerPressRole.link,
      borderRadius: corners,
      child: Container(
        constraints: so.sized(
          BoxConstraints.tightFor(
            width: LedgerChromeMetrics.deskSearchWidth,
            // 40 at standard, 4 off each density step: the bell beside it
            // (an icon button) steps the same.
            height: t.density.height(
              LedgerChromeMetrics.deskSearchHeight,
              least: LedgerChromeMetrics.minimumControlHeight,
            ),
          ),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: LedgerChromeMetrics.searchPad,
        ),
        decoration: so.paper(
          BoxDecoration(
            color: t.surface,
            borderRadius: corners,
            border: Border.all(color: t.border),
          ),
        ),
        child: Row(
          spacing: LedgerChromeMetrics.searchGap,
          children: [
            LedgerRoleGlyph(
              RawGlyph.search,
              LucideIcons.search,
              size: LedgerChromeMetrics.searchGlyph,
              color: t.textSecondary,
            ),
            Expanded(
              child: ledgerCapCenter(
                t.search,
                Text(
                  hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.search.sized(LedgerChromeMetrics.deskSearchText),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The title of the page header, which gets smaller before a word is cut.
class _MastheadTitle extends StatelessWidget {
  const _MastheadTitle({this.title, this.italic, required this.style});

  final Widget? title;

  /// A word after [title], in italics.
  final Widget? italic;

  final TextStyle style;

  /// The least size of the title, as a share of its own.
  static const double _leastScale = .75;

  TextSpan _span(TextStyle face) => TextSpan(
    style: face,
    children: [
      if (title case final words?) ledgerSpanOf(words),
      if (title != null && italic != null) const TextSpan(text: ' '),
      if (italic case final words?)
        TextSpan(style: face.italic, children: [ledgerSpanOf(words)]),
    ],
  );

  /// The width of the longest word.
  double _longestWord(BuildContext context, TextStyle face) {
    // A widget in the title has no words a painter can read: it sets at
    // its size.
    if (ledgerSpanHoldsWidget(_span(face))) return 0;
    final painter = TextPainter(
      text: _span(face),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout();
    final width = painter.minIntrinsicWidth;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final room = constraints.maxWidth;
      var face = style;
      var cut = false;
      if (room.isFinite) {
        final longest = _longestWord(context, style);
        if (longest > room) {
          final size = style.fontSize!;
          var scale = math.max(_leastScale, room / longest);
          face = style.sized(size * scale);
          // A face set smaller is not narrower in exact proportion.
          final set = _longestWord(context, face);
          if (set > room && scale > _leastScale) {
            scale = math.max(_leastScale, scale * room / set);
            face = style.sized(size * scale);
          }
          cut = _longestWord(context, face) > room;
        }
      }
      return Text.rich(
        _span(face),
        maxLines: cut ? 1 : null,
        softWrap: !cut,
        overflow: cut ? TextOverflow.ellipsis : null,
      );
    },
  );
}
