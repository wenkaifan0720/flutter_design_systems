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

/// Who the app belongs to, as its chrome shows them: the [initials] in the
/// avatar, the [name] and the quiet [meta] line ("Member since 2023") at the
/// sidebar's foot, the [unread] count the bell wears, and where the avatar
/// ([onProfilePressed]) and the bell ([onNotificationsPressed]) lead. The app
/// mounts one [LedgerAccountScope] above its router; the top bars and the
/// sidebar read it, so no page passes the person around. [profileLocation] is
/// the profile page's path: the sidebar's foot is current there (a `:name`
/// segment stands for any one, so '/:root/profile' is the profile pushed on any
/// root). [notificationsLocation] is the bell's page, where the sidebar marks
/// nothing current, as Ledger's notifications do. [searchHint] and
/// [onSearchPressed] are the app's search, which the desktop's masthead offers
/// beside the bell.
///
/// ```dart
/// LedgerAccount(name: 'Maren Holt', initials: 'MH', meta: 'Since Mar 2023', unread: 2, onProfilePressed: (context) => open('/profile'))
/// ```
@immutable
class LedgerAccount {
  /// The signed-in person named [name].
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

  /// The person's name, as the sidebar's foot prints it.
  final String name;

  /// One or two letters, the avatar's surface.
  final String initials;

  /// The quiet line under the name.
  final String? meta;

  /// How many notifications are unread: the bell wears its dot while more
  /// than none.
  final int unread;

  /// Opens the profile; run with the tapped control's context (under the
  /// router).
  final void Function(BuildContext context)? onProfilePressed;

  /// Opens the notifications.
  final void Function(BuildContext context)? onNotificationsPressed;

  /// The profile page's path, where the sidebar's foot is current: read as
  /// written ('/home/profile'), or with go_router's `:name` segments
  /// standing for any one segment ('/:root/profile', the profile pushed on
  /// any root, as a router that nests it under every branch has it).
  final String? profileLocation;

  /// The notifications page's path, read as [profileLocation] is
  /// ('/:root/notifications'): while it is shown the sidebar marks no
  /// destination current, as Ledger's notifications light none.
  final String? notificationsLocation;

  /// The text the desktop masthead's search pill shows ("Search activity");
  /// with [onSearchPressed], every desktop masthead carries the pill.
  final String? searchHint;

  /// Opens the app's search; null draws no pill.
  final void Function(BuildContext context)? onSearchPressed;

  /// Whether the page at [path] is the profile, or a page under it, by
  /// [profileLocation].
  bool showsProfile(String path) => _shows(profileLocation, path);

  /// Whether the page at [path] is the notifications, or a page under it,
  /// by [notificationsLocation].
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

/// Publishes the app's [LedgerAccount] to its chrome: mount one above the
/// router (around the host's child), rebuilt when the person or the unread
/// count changes.
///
/// ```dart
/// LedgerAccountScope(account: account, child: child)
/// ```
class LedgerAccountScope extends InheritedWidget {
  /// Publishes [account] to the chrome under it.
  const LedgerAccountScope({
    required this.account,
    required super.child,
    super.key,
  });

  /// The signed-in person.
  final LedgerAccount account;

  /// The account in force at [context]; null when the app publishes none,
  /// and the bars then draw no bell or avatar.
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

/// The bell, then the avatar, of [account]: what the phone's top bar wears
/// at its end on a tab's page, 4 apart. The desktop's masthead wears the
/// bell alone (ringed), the avatar standing at the sidebar's foot.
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

  /// The signed-in person.
  final LedgerAccount account;

  /// Whether the bell stands.
  final bool showBell;

  /// Whether the avatar stands.
  final bool showAvatar;

  /// The walkthrough keys set on the bell's and the avatar's hit targets.
  final Key? bellKey;

  /// The walkthrough key set on the avatar.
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

/// The bell that opens [account]'s notifications, carrying [key].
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

/// The bar's avatar that opens [account]'s profile, carrying [key].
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

/// The way back off a pushed page, or the close of a cover or a sheet, as
/// the route's bar draws it: on a phone the 36 ringed button with the
/// chevron (the cross to close) saying "Back to [label]"; at desktop width,
/// and beside a tablet's rail (where no phone bar stands), the crumb over
/// the title, the 15 chevron and [label] in the mono
/// capitals, hung 4 into the gutter; on a sheet's card the ringed close.
/// [label] names where back goes (Home, Activity); unset, the bar's
/// `backLabel` names it.
///
/// ```dart
/// LedgerBack(label: Text('Activity'), onPressed: () => Navigator.of(context).maybePop())
/// ```
///
/// ```dart
/// LedgerBack.close(onPressed: () => Navigator.of(context).maybePop())
/// ```
class LedgerBack extends StatelessWidget {
  /// The way back.
  const LedgerBack({
    required this.onPressed,
    this.label,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : _close = false;

  /// The close of a cover or a sheet: the ringed cross, saying "Close".
  const LedgerBack.close({
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : label = null,
       _close = true;

  /// What a press does: pop the route.
  final VoidCallback? onPressed;

  /// Where back goes.
  final Widget? label;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  final bool _close;

  /// Its look, over `components.topBar`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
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
    // "Back to Home" is Ledger's words; with none of the app's, another
    // language says ui_core's Back.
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

/// Publishes the bar's `backLabel` to a [LedgerBack] inside it.
class _BackLabel extends InheritedWidget {
  const _BackLabel({required this.label, required super.child});

  final String? label;

  static String? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_BackLabel>()?.label;

  @override
  bool updateShouldNotify(_BackLabel oldWidget) => label != oldWidget.label;
}

/// The head of a page, in the register its route earns
/// (`RawRoutePresentation.of`), as Ledger's shell draws it. A screen stands
/// the one bar in two places:
///
/// - the phone's top bar, 60 tall, opaque paper pinned over the page: on
///   a tab's page the wordmark, then the bell and the avatar; on a pushed
///   page the ringed way back, what the page is ([title]: Account,
///   Transaction) in the serif, centred, and an empty 36 to balance it
///   (the page's [actions] stand there instead when it has one);
/// - the masthead, at the top of the page: on a tab's page the [meta] line
///   in the mono capitals over the [title] in the serif (30, 40 on the
///   desktop), [titleItalic] after it in the italic ("Good evening,
///   *Maren*", "Move *money*"); on the desktop every page's masthead, a
///   pushed page's with the crumb naming where back goes ([backLabel]) over
///   its title, and the search pill and the ringed bell at its end. A
///   [heading] (Spending's month bar) stands in the title's place. A
///   pushed page on a phone has no masthead: its bar names it.
///
/// On a sheet's card it is the sheet's head: the [title] in the serif over
/// the dark rule, the ringed close at its end. Leave [leading] unset: the
/// route's own exit appears ([autoLeading]); a page never authors its own
/// back or close. The bell, avatar and search come from the app's
/// [LedgerAccountScope], the wordmark's name from the app's title.
///
/// ```dart
/// LedgerTopBar(title: Text('Good evening,'), titleItalic: Text('Maren'), meta: Text('Wednesday, October 28 · 7:40 PM'))
/// ```
class LedgerTopBar extends StatelessWidget {
  /// A page's head, titled [title] on a pushed page.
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

  /// The page's name (a tab's), or what the page is (a pushed page's).
  final Widget? title;

  /// Text set in the italic after the [title], a space between.
  final Widget? titleItalic;

  /// The masthead's line over the title (a tab's date), set in capitals.
  final Widget? meta;

  /// Replaces the route's own exit; leave null.
  final Widget? leading;

  /// Where back goes, as the crumb and the back button name it (Home,
  /// Spending).
  final String? backLabel;

  /// The page's own controls (at most two): at the masthead's end, or a
  /// pushed page's bar's on a phone.
  final List<Widget> actions;

  /// The walkthrough keys set on the account's bell and avatar where the
  /// bar draws them (the phone's top bar on a tab's page; the desktop's
  /// masthead draws the bell).
  final Key? bellKey;

  /// The walkthrough key set on the avatar.
  final Key? avatarKey;

  /// A control standing in the masthead's title place, in place of the
  /// [title]'s text: Spending's month bar (`.monthbar`, the way to earlier
  /// months, the month opening its menu, the way to the next), the page's own
  /// part. It stands at the masthead's top on a phone (24), 10
  /// under the [meta] on the desktop. The
  /// source's phone bar carries its own date line, so a page passes [meta] for
  /// the desktop only (`meta_desk`). The phone's strip and a pushed page's bar
  /// still read [title].
  final Widget? heading;

  /// The explicit "no bar" for a page whose route would otherwise derive one
  /// (`LedgerScreen(topBar: LedgerTopBar.none)`).
  static const Widget none = SizedBox.shrink(
    key: ValueKey<String>('quire:top-bar:none'),
  );

  /// The route's exit when it can pop: the way back on a pushed page, the
  /// close on a sheet or a cover (the way back on a sheet that closes back,
  /// [LedgerSheetPage.back]), each popping the route; nothing on a root.
  /// This is the only back or close a Ledger page has.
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

  /// Its look, over `components.topBar`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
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

  /// The phone's top bar, opaque paper.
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
        decoration: BoxDecoration(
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

  /// `.monthbar { margin-top: 10px }`: a [heading] under the
  /// desktop's meta.
  static const double _headingGapWide = 10;

  // A pointer's floor (ui_core's 24), the crumb's least reach.
  static const double _pointerReach = 24;

  /// The masthead: on a phone a tab's meta over its title; on the desktop
  /// every page's, with the crumb, the search pill and the bell.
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

/// The desktop masthead's search: a 264 by 40 pill of raised paper ringed
/// in the rule, its glyph and its hint, opening the app's search. A search
/// field's surface: its paper, rule, corners and size follow
/// `components.textField`, as [LedgerSearchEntry]'s do.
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

/// The masthead's title, which breaks no word. It wraps between its text;
/// where its longest word is wider than the space (a record's title on a
/// page beside a list), it sets smaller, by what that word needs, down to
/// three quarters of its size (the desktop's 40 to the phone's 30); a word
/// wider still stands on one line cut with an ellipsis, as Material's
/// headline does. Flutter would break that word between two letters.
class _MastheadTitle extends StatelessWidget {
  const _MastheadTitle({this.title, this.italic, required this.style});

  final Widget? title;

  /// Text set in the italic after [title], a space between.
  final Widget? italic;

  final TextStyle style;

  /// The least the title sets at, of its own size.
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

  /// The width of the longest word [face] sets.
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
