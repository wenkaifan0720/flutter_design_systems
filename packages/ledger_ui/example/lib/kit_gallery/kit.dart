/// Shared host for the Ledger gallery's demo screens and specimens,
/// and the sample bank's owner, tabs and figures they show.
///
/// Every demo renders inside the environment a Ledger page gets live: a
/// [LedgerApp], themed by the preset the lab applied
/// (theme.dart's [kitPreset]), with the appearance pinned explicitly because
/// the preview host ignores the shell's simulated platform brightness, and
/// the owner's account ([kitMaren]) above the navigator as an app mounts it.
///
/// The words and figures are the sample data's: the owner, the moment
/// (Wednesday, October 28, 7:40 PM), the accounts and their balances.
///
/// Demos import ONLY the Ledger barrel, this file, Flutter and the
/// packages Ledger depends on.
library;

import 'package:flutter/rendering.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'gallery_words.dart';
import 'wren.dart';
import 'theme.dart';

export 'wren.dart';

/// The sample bank's moment: `now` in the sample data.
final DateTime kitNow = DateTime(2026, 10, 28, 19, 40);

/// A demo screen: a scrolling nav root titled [title], with labelled
/// sections, one per variant or state. [footer] pins a widget under the
/// scroll (an action bar); [body] replaces the sections for demos that own
/// their layout. No date eyebrow: a part page is pushed in Quill, where its
/// crumb stands in the eyebrow's place.
Widget kitScreen({
  required Brightness brightness,
  required String title,
  List<Widget> sections = const [],
  Widget? body,
  Widget? footer,
}) {
  assert(body == null || sections.isEmpty, 'sections or body, not both');
  return _kitApp(
    brightness: brightness,
    home: LedgerScreen(
      topBar: LedgerTopBar(title: Text(title)),
      footer: footer,
      body:
          body ??
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final section in sections) ...[
                section,
                const SizedBox.square(dimension: LedgerSpacing.s32),
              ],
            ],
          ),
    ),
  );
}

/// A demo that is its own whole surface (a route stack): the themed app
/// around exactly the widget the demo builds.
Widget kitSurface({required Brightness brightness, required Widget child}) =>
    _kitApp(brightness: brightness, home: child);

/// The density every gallery page is set at; null keeps the preset's (the
/// platform's). A test sets it to read each page under each density.
LedgerDensity? kitDensity;

LedgerThemeData _atKitDensity(LedgerThemeData t) {
  final density = kitDensity;
  return density == null || t.density == density
      ? t
      : t.copyWith(density: density);
}

/// The gallery's light and dark themes, for every demo and for demos that
/// mount their own host (a [LedgerPreview]).
LedgerThemeData kitTheme(Brightness brightness) => _atKitDensity(
  brightness == Brightness.dark
      ? LedgerThemeData.dark()
      : LedgerThemeData.light(),
);

/// [kitTheme] at the density of the page it stands on, for a host a demo
/// mounts inside the gallery (a [LedgerPreview], a nested host, the shell's
/// routed app): it keeps the gallery's density, as every other part on the
/// page does, where [kitTheme] alone takes the platform's (compact under a
/// pointer, so a phone's preview on a desktop drew a pointer's buttons).
LedgerThemeData kitThemeHere(BuildContext context, Brightness brightness) {
  final t = kitTheme(brightness);
  final density = LedgerTheme.maybeOf(context)?.density;
  return density == null || density == t.density
      ? t
      : t.copyWith(density: density);
}

Widget _kitApp({required Brightness brightness, required Widget home}) =>
    Builder(
      builder: (context) => LedgerTheme.maybeOf(context) != null
          // A page opened inside an app that already hosts the look (Quill's
          // index of parts) is one of its pages: that app's host, navigator
          // and density, so a sheet or a dialog it raises covers the whole
          // window, the side bar too, not only the frame's body.
          ? LedgerAccountScope(account: kitMaren, child: home)
          // A semantics container of its own, so an app this one stands in
          // keeps what it painted before it (a route's barrier hides that).
          : Semantics(
              container: true,
              child: LedgerApp(
                currency: 'USD',
                debugShowCheckedModeBanner: false,
                title: 'Wren',
                theme: kitTheme(Brightness.light),
                darkTheme: kitTheme(Brightness.dark),
                brightness: brightness,
                // ui_core's words in the 30 languages it speaks.
                localizationsDelegates: galleryDelegates,
                supportedLocales: RawWidgetsLocalizations.supportedLocales,
                builder: (context, child) => LedgerAccountScope(
                  account: kitMaren,
                  child: child ?? const SizedBox.shrink(),
                ),
                home: home,
              ),
            ),
    );

/// One labelled variant band inside a demo screen: its name in the label's
/// capitals over the ink rule, as the source heads a section.
Widget kitSection(String label, {required List<Widget> children}) => Builder(
  builder: (context) {
    final t = context.ledgerTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: t.headRule)),
          ),
          child: Padding(
            padding: const EdgeInsets.only(top: LedgerSpacing.s10),
            child: Text(label.toUpperCase(), style: t.label),
          ),
        ),
        const SizedBox.square(dimension: LedgerSpacing.s16),
        // Keyed by its label, so a test can find the section's parts.
        KeyedSubtree(
          key: ValueKey<String>('kit-section:$label'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: LedgerSpacing.s16,
            children: children,
          ),
        ),
        const SizedBox.square(dimension: LedgerSpacing.s16),
      ],
    );
  },
);

/// A row of demo children that wraps instead of overflowing the phone.
Widget kitRow(List<Widget> children) => Wrap(
  spacing: LedgerSpacing.s12,
  runSpacing: LedgerSpacing.s12,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: children,
);

/// A demo that is its own routed app (a shell over a go_router): the themed
/// app around [router], the owner's account above it.
Widget kitRouterApp({
  required Brightness brightness,
  required RouterConfig<Object> router,
}) => Builder(
  builder: (context) => LedgerApp.router(
    currency: 'USD',
    debugShowCheckedModeBanner: false,
    title: 'Wren',
    theme: kitThemeHere(context, Brightness.light),
    darkTheme: kitThemeHere(context, Brightness.dark),
    brightness: brightness,
    routerConfig: router,
    builder: (context, child) => LedgerAccountScope(
      account: kitMaren,
      child: child ?? const SizedBox.shrink(),
    ),
  ),
);

/// [child] as a route of [register] draws it (a pushed page's bar, a sheet
/// page's head), for a still that stands on no route of its own.
Widget kitInRegister(RawRoutePresentation register, Widget child) =>
    RawRoutePresentationScope(presentation: register, child: child);

/// Wren's five root tabs (the source's NAV), Move in the middle drawn as
/// the green disc; the sidebar's green act says its act, Move money, as the
/// source's does.
const List<LedgerNavItem> wrenTabs = [
  LedgerNavItem(Icon(LucideIcons.house), 'Home'),
  LedgerNavItem(Icon(LucideIcons.chartPie), 'Spending'),
  LedgerNavItem.action(
    Icon(LucideIcons.arrowRightLeft),
    'Move',
    actionLabel: 'Move money',
  ),
  LedgerNavItem(Icon(LucideIcons.target), 'Goals'),
  LedgerNavItem(Icon(LucideIcons.creditCard), 'Cards'),
];

/// The owner, as the sample bank's chrome draws her (the sample data's person; one
/// notification unread). Her profile, notifications and search are pages
/// the gallery doesn't have, so they open nothing; they're still given, as
/// an app gives them, so the avatar, the bell and the search pill draw live.
const kitMaren = LedgerAccount(
  name: 'Maren Holt',
  initials: 'MH',
  meta: 'Since Mar 2023',
  unread: 1,
  onProfilePressed: _openNothing,
  onNotificationsPressed: _openNothing,
  searchHint: 'Search activity',
  onSearchPressed: _openNothing,
);

void _openNothing(BuildContext context) {}

/// How wide a part stands on the source's 1440 desktop: its board is 12
/// columns, 24 apart, across the 1080 the sidebar leaves (`.board`): the
/// main block on 8 (712), a half of it on 4 (344), the ruled margin's 4
/// less its 32 inset (312), or the whole board (1080).
enum KitSpan {
  main(712),
  half(344),
  margin(312),
  full(1080);

  const KitSpan(this.desk);

  /// The width from 1024 wide, in logical px.
  final double desk;
}

/// [child] at the width the source's desktop board gives it ([span]), set
/// at the start, from 1024 wide; across the column on a phone. The gallery
/// draws each part at the source's own width so its desktop shots compare
/// one to one.
Widget kitSpan(KitSpan span, Widget child) => Builder(
  builder: (context) => LedgerLayout.isWide(context)
      ? Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(width: span.desk, child: child),
        )
      : child,
);

/// A fact of the sample bank's as the ledger states it: a sum in its dollars and
/// cents, or its words.
LedgerFact kitFact(KitFact f) {
  final tone = f.green
      ? LedgerTone.moneyIn
      : f.over
      ? LedgerTone.over
      : LedgerTone.plain;
  return switch (f.amount) {
    final amount? => LedgerFact.money(
      f.label,
      amount,
      note: f.note,
      showSign: f.sign,
      showCents: f.cents != null,
      tone: tone,
    ),
    null => LedgerFact(f.label, f.value, note: f.note, tone: tone),
  };
}

/// A count in words as the source writes one: "no" to
/// "ten", the digits beyond; [cap] capitalizes it ("Three goals").
String kitWord(int n, {bool cap = false}) {
  const words = [
    'no', 'one', 'two', 'three', 'four', 'five', //
    'six', 'seven', 'eight', 'nine', 'ten',
  ];
  final w = n >= 0 && n < words.length ? words[n] : '$n';
  return cap ? '${w[0].toUpperCase()}${w.substring(1)}' : w;
}

/// A specimen whose field holds words ([text]): it owns the controller it
/// hands [builder], as a page's state would.
class KitTyped extends StatefulWidget {
  const KitTyped(this.text, this.builder, {super.key});

  final String text;
  final Widget Function(TextEditingController controller) builder;

  @override
  State<KitTyped> createState() => _KitTypedState();
}

class _KitTypedState extends State<KitTyped> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_controller);
}

/// A specimen whose one choice ([initial] at first) keeps what a press or
/// the arrows choose, as a page's state would: [builder] gets the choice
/// and the way to change it.
class KitChosen<T> extends StatefulWidget {
  const KitChosen(this.initial, this.builder, {super.key});

  final T initial;
  final Widget Function(T value, ValueChanged<T> choose) builder;

  @override
  State<KitChosen<T>> createState() => _KitChosenState<T>();
}

class _KitChosenState<T> extends State<KitChosen<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(_value, (v) => setState(() => _value = v));
}

/// Where a specimen sits on its stage (the specimen's `frame` in
/// metadata.yaml names the same band): the bottom or top edge, a band across
/// the middle, or the whole phone.
class KitFrame {
  const KitFrame.bottom(double this.height) : _place = _KitPlace.bottom;
  const KitFrame.top(double this.height) : _place = _KitPlace.top;
  const KitFrame.band(double this.height) : _place = _KitPlace.band;
  const KitFrame.screen() : height = null, _place = _KitPlace.screen;

  /// The band's height in logical px; null for the whole phone.
  final double? height;
  final _KitPlace _place;
}

enum _KitPlace { bottom, top, band, screen }

/// The stage a specimen renders on: the host themed by [style] (a
/// preset resolved at runtime, so one compile draws every preset) in
/// [brightness], on the page ground, the owner's account above it, with
/// [child] placed by [frame]. A specimen builder never names a style: the
/// stage decides it.
Widget kitSpecimenStage({
  required String style,
  required Brightness brightness,
  required KitFrame frame,
  required Widget child,
}) => Semantics(
  // A semantics container of its own, so a page the specimen stands on keeps
  // what it painted before it (a route's barrier hides that).
  container: true,
  child: LedgerApp(
    currency: 'USD',
    debugShowCheckedModeBanner: false,
    title: 'Wren',
    theme: kitTheme(Brightness.light),
    darkTheme: kitTheme(Brightness.dark),
    brightness: brightness,
    // ui_core's words in the 30 languages it speaks.
    localizationsDelegates: galleryDelegates,
    supportedLocales: RawWidgetsLocalizations.supportedLocales,
    builder: (context, home) => LedgerAccountScope(
      account: kitMaren,
      child: home ?? const SizedBox.shrink(),
    ),
    home: _KitStage(frame: frame, child: child),
  ),
);

class _KitStage extends StatelessWidget {
  const _KitStage({required this.frame, required this.child});

  final KitFrame frame;
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.ledgerTheme.background,
    child: switch (frame._place) {
      _KitPlace.bottom => Stack(
        fit: StackFit.expand,
        children: [Positioned(left: 0, right: 0, bottom: 0, child: child)],
      ),
      _KitPlace.top => Stack(
        fit: StackFit.expand,
        children: [Positioned(left: 0, right: 0, top: 0, child: child)],
      ),
      // A band sits on the page's own gutter, as it would in a body.
      _KitPlace.band => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: LedgerChromeMetrics.gutter,
          ),
          child: child,
        ),
      ),
      _KitPlace.screen => child,
    },
  );
}

/// Lays [child] out [by] wider at each side than the room it is given and
/// centred on it, so what it clips (a list, a band) reaches into the page's
/// gutter and a shadow at the column's edge falls whole. Its own size is
/// the room's; a tap reaches only inside it.
class KitBleed extends SingleChildRenderObjectWidget {
  /// [child], [by] wider at each side.
  const KitBleed({required this.by, required super.child, super.key});

  /// How far past the room at each side.
  final double by;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBleed(by);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderBleed).by = by;
}

class _RenderBleed extends RenderShiftedBox {
  _RenderBleed(this._by) : super(null);

  double _by;
  set by(double value) {
    if (value == _by) return;
    _by = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final c = child!;
    final width = constraints.maxWidth + 2 * _by;
    c.layout(
      BoxConstraints.tightFor(width: width).copyWith(
        minHeight: constraints.minHeight,
        maxHeight: constraints.maxHeight,
      ),
      parentUsesSize: true,
    );
    (c.parentData! as BoxParentData).offset = Offset(-_by, 0);
    size = constraints.constrain(Size(constraints.maxWidth, c.size.height));
  }
}
