import 'dart:math' as math;

import 'package:flutter/scheduler.dart' show timeDilation;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'bars.dart' show menuOnly;
import 'glass_words.dart';
import 'joins.dart';
import 'search.dart';

/// Where glass runs together, parts, or turns into something else. Each has a page of its own, from buttons, words and signs to bars,
/// search and the controls under a finger. The list has the glass's style, light or dark, and how much slower than life everything runs.
class MergingPage extends StatefulWidget {
  /// The list, light or dark at first as asked, in [style] where that is one of [joinStyles].
  const MergingPage({super.key, this.brightness, this.style, this.onClose});

  /// Whether the app was opened at the page's own address, `#/merging`, or at one of its pages', such as `#/merging/album`.
  static bool get addressed => Uri.base.fragment.startsWith('/merging');

  /// Light or dark at first; the platform's when null.
  final Brightness? brightness;

  /// The style at first; Default where it is none of [joinStyles].
  final GlassStyle? style;

  /// Called by the back button.
  final VoidCallback? onClose;

  @override
  State<MergingPage> createState() => _MergingPageState();
}

class _MergingPageState extends State<MergingPage> {
  late bool _dark =
      (widget.brightness ??
          WidgetsBinding.instance.platformDispatcher.platformBrightness) ==
      Brightness.dark;
  late String _style = joinStyles.entries
      .firstWhere(
        (e) => e.value == widget.style,
        orElse: () => joinStyles.entries.first,
      )
      .key;
  double _slower = 1;

  @override
  void dispose() {
    timeDilation = 1;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Look(
    dark: _dark,
    style: _style,
    slower: _slower,
    onDark: (dark) => setState(() => _dark = dark),
    onStyle: (style) => setState(() => _style = style),
    onSlower: (slower) => setState(() => timeDilation = _slower = slower),
    child: GlassHost(
      brightness: _dark ? Brightness.dark : Brightness.light,
      style: joinStyles[_style],
      pageColor: _dark ? const Color(0xFF000000) : const Color(0xFFF2F2F7),
      textStyle: const TextStyle(fontFamily: 'Plex', height: 1.3),
      child: Navigator(
        onGenerateInitialRoutes: (_, _) {
          final asked = Uri.base.fragment.split('/').last;
          return [
            GlassPageRoute<void>(
              builder: (_) => _Themes(onClose: widget.onClose),
            ),
            if (MergingPage.addressed)
              for (final theme in _themes)
                if (theme.name == asked)
                  GlassPageRoute<void>(builder: theme.page),
          ];
        },
      ),
    ),
  );
}

// What the list's settings are, for its pages.
class _Look extends InheritedWidget {
  const _Look({
    required this.dark,
    required this.style,
    required this.slower,
    required this.onDark,
    required this.onStyle,
    required this.onSlower,
    required super.child,
  });

  final bool dark;
  final String style;
  final double slower;
  final ValueChanged<bool> onDark;
  final ValueChanged<String> onStyle;
  final ValueChanged<double> onSlower;

  static _Look of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Look>()!;

  @override
  bool updateShouldNotify(_Look old) =>
      old.dark != dark || old.style != style || old.slower != slower;
}

typedef _Theme = ({
  String name,
  String title,
  String about,
  WidgetBuilder page,
});

final _themes = <_Theme>[
  (
    name: 'buttons',
    title: 'Buttons out of buttons',
    about: 'One comes out of another, two run together, three become one.',
    page: (context) {
      final look = _Look.of(context);
      return JoinsPage(
        brightness: look.dark ? Brightness.dark : Brightness.light,
        style: joinStyles[look.style],
        slower: look.slower,
        onClose: () => Navigator.pop(context),
      );
    },
  ),
  (
    name: 'words',
    title: 'Glass words',
    about: 'Stop the clock and tap a word to see it flow into the next.',
    page: (context) {
      final look = _Look.of(context);
      return GlassWordsPage(
        brightness: look.dark ? Brightness.dark : Brightness.light,
        style: joinStyles[look.style],
        onClose: () => Navigator.pop(context),
      );
    },
  ),
  (
    name: 'album',
    title: 'What a button opens',
    about: 'A menu, a question, a sheet and a page grow out of what you tap.',
    page: (_) => const _Album(),
  ),
  (
    name: 'pages',
    title: 'Bars from page to page',
    about: 'Open a tree, then Edit: the buttons turn into the next page’s.',
    page: (context) => SearchPage(
      brightness: _Look.of(context).dark ? Brightness.dark : Brightness.light,
      onClose: () => Navigator.pop(context),
    ),
  ),
  (
    name: 'search',
    title: 'A search button that opens',
    about: 'It becomes a field over the keyboard, with a button beside it.',
    page: (context) => SearchPage(
      brightness: _Look.of(context).dark ? Brightness.dark : Brightness.light,
      button: true,
      onClose: () => Navigator.pop(context),
    ),
  ),
  (
    name: 'tabs',
    title: 'The tab bar',
    about: 'It draws in as the page scrolls. Press what is playing over it.',
    page: (_) => const _Tabs(),
  ),
  (
    name: 'finger',
    title: 'Under your finger',
    about: 'Hold and pull a switch, a slider, a segment. Choose some words.',
    page: (_) => const _Finger(),
  ),
];

class _Themes extends StatefulWidget {
  const _Themes({this.onClose});

  final VoidCallback? onClose;

  @override
  State<_Themes> createState() => _ThemesState();
}

class _ThemesState extends State<_Themes> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = _Look.of(context);
    return _Page(
      title: 'Glass that merges',
      large: MediaQuery.sizeOf(context).width < 760,
      scroll: _scroll,
      onBack: widget.onClose,
      children: [
        GlassListSection(
          children: [
            for (final theme in _themes)
              GlassListRow(
                title: Text(theme.title),
                subtitle: Text(theme.about),
                accessory: GlassRowAccessory.chevron,
                onTap: () => Navigator.push(
                  context,
                  GlassPageRoute<void>(builder: theme.page),
                ),
              ),
          ],
        ),
        GlassListSection(
          header: const Text('How much slower'),
          footer: const Text(
            'Everything on these pages, to see how one piece becomes another.',
          ),
          children: [
            _Whole(
              GlassSegmentedControl<double>(
                value: look.slower,
                onChanged: look.onSlower,
                semanticLabel: 'How much slower',
                children: {
                  1: const Text('As in life'),
                  for (final times in const [2.0, 5.0, 10.0])
                    times: Text('${times.round()} ×'),
                },
              ),
            ),
          ],
        ),
        GlassListSection(
          header: const Text('Glass'),
          children: [
            _Whole(
              GlassSegmentedControl<String>(
                value: look.style,
                onChanged: look.onStyle,
                semanticLabel: 'Glass style',
                children: {
                  for (final name in joinStyles.keys) name: Text(name),
                },
              ),
            ),
            GlassListRow(
              title: const Text('Dark'),
              trailing: GlassSwitch(value: look.dark, onChanged: look.onDark),
            ),
          ],
        ),
      ],
    );
  }
}

// A row that is one control, as wide as the section.
class _Whole extends StatelessWidget {
  const _Whole(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: child,
  );
}

Color _ground(BuildContext context) =>
    _Look.of(context).dark ? const Color(0xFF000000) : const Color(0xFFF2F2F7);

// A page of sections under a bar, at most 760 wide.
class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    this.large = false,
    required this.scroll,
    this.onBack,
    required this.children,
  });

  final String title;
  final bool large;
  final ScrollController scroll;
  final VoidCallback? onBack;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: _ground(context),
    child: GlassBarRoom(
      bar: GlassNavigationBar(
        title: Text(title),
        large: large,
        controller: scroll,
        scrollEdgeColor: _ground(context),
        leading: [
          if (onBack case final back?)
            GlassButtonGroup(items: [GlassBarItem.back(onPressed: back)]),
        ],
      ),
      builder: (context, top) => LayoutBuilder(
        builder: (context, box) => ListView(
          controller: scroll,
          padding: EdgeInsets.fromLTRB(
            math.max(0, (box.maxWidth - 760) / 2),
            top + 10,
            math.max(0, (box.maxWidth - 760) / 2),
            MediaQuery.viewPaddingOf(context).bottom + 30,
          ),
          children: children,
        ),
      ),
    ),
  );
}

// An album: each of its bar's buttons opens something out of itself, and each photograph its own page.
class _Album extends StatefulWidget {
  const _Album();

  @override
  State<_Album> createState() => _AlbumState();
}

class _AlbumState extends State<_Album> {
  static const _add = ValueKey('add');

  final _scroll = ScrollController();
  final _chosen = <int>{}, _liked = <int>{};
  List<int> _photos = [for (var i = 0; i < 10; i++) i];
  bool _adding = false, _asking = false, _sharing = false, _choosing = false;
  bool _newestFirst = false, _places = true, _large = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _choose(bool on) => setState(() {
    _choosing = on;
    _chosen.clear();
  });

  void _open(int photo) => _choosing
      ? setState(
          () => _chosen.contains(photo)
              ? _chosen.remove(photo)
              : _chosen.add(photo),
        )
      : Navigator.push(
          context,
          GlassPageRoute<void>(
            from: ValueKey(photo),
            builder: (_) => _Photo(
              photo: photo,
              liked: _liked.contains(photo),
              onLiked: (on) =>
                  setState(() => on ? _liked.add(photo) : _liked.remove(photo)),
            ),
          ),
        );

  @override
  Widget build(BuildContext context) {
    final what = _choosing ? _chosen.length : _photos.length;
    return GlassSheet(
      open: _adding,
      onOpenChanged: (open) => setState(() => _adding = open),
      from: _add,
      heights: const [.5, 1],
      semanticLabel: 'Add photographs',
      content: (_) => _More(onDone: () => setState(() => _adding = false)),
      child: ColoredBox(
        color: _ground(context),
        child: Stack(
          children: [
            Positioned.fill(
              child: GlassBarRoom(
                bar: GlassNavigationBar(
                  title: const Text('Coast'),
                  controller: _scroll,
                  scrollEdgeColor: _ground(context),
                  leading: [
                    GlassButtonGroup(
                      items: [
                        GlassBarItem.back(
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ],
                  trailing: [
                    if (!_choosing)
                      GlassButtonGroup(
                        key: _add,
                        items: [
                          GlassBarItem(
                            icon: const _Icon(_Sign.plus),
                            semanticLabel: 'Add photographs',
                            onPressed: () => setState(() => _adding = true),
                          ),
                        ],
                      ),
                    GlassButtonGroup(
                      items: [
                        GlassBarItem(
                          label: Text(_choosing ? 'Done' : 'Select'),
                          onPressed: () => _choose(!_choosing),
                        ),
                        if (!_choosing)
                          GlassBarItem.menu(
                            icon: const _Icon(_Sign.dots),
                            semanticLabel: 'More',
                            menu: [
                              GlassMenuItem(
                                label: 'Oldest first',
                                checked: !_newestFirst,
                                onPressed: () => _sort(newestFirst: false),
                              ),
                              GlassMenuItem(
                                label: 'Newest first',
                                checked: _newestFirst,
                                onPressed: () => _sort(newestFirst: true),
                              ),
                              const GlassMenuItem.divider(),
                              GlassMenuItem.submenu(
                                label: 'Move all to',
                                items: [
                                  for (final album in const [
                                    'Holidays',
                                    'Family',
                                    'Work',
                                  ])
                                    GlassMenuItem(
                                      label: album,
                                      onPressed: () {},
                                    ),
                                ],
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
                builder: (context, top) => GridView.builder(
                  controller: _scroll,
                  padding: EdgeInsets.fromLTRB(
                    16,
                    top + 10,
                    16,
                    MediaQuery.viewPaddingOf(context).bottom + 90,
                  ),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 240,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: _photos.length,
                  itemBuilder: (context, i) => _square(_photos[i]),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: GlassToolbar(
                semanticLabel: 'Coast',
                children: [
                  GlassPopover(
                    open: _sharing,
                    onOpenChanged: (open) => setState(() => _sharing = open),
                    semanticLabel: 'Share',
                    content: (_) => _Share(
                      places: _places,
                      large: _large,
                      onPlaces: (on) => setState(() => _places = on),
                      onLarge: (on) => setState(() => _large = on),
                    ),
                    child: GlassButtonGroup(
                      items: [
                        GlassBarItem(
                          icon: const _Icon(_Sign.share),
                          semanticLabel: 'Share',
                          onPressed: () => setState(() => _sharing = true),
                        ),
                        // While photographs are being chosen, a second one on the same glass.
                        if (_choosing)
                          GlassBarItem(
                            icon: const _Icon(_Sign.heart),
                            semanticLabel: 'Like',
                            onPressed: _chosen.isEmpty
                                ? null
                                : () => setState(() => _liked.addAll(_chosen)),
                          ),
                      ],
                    ),
                  ),
                  const GlassBarSpacer(),
                  // As much room round the words as a button's have.
                  GlassBarStatus(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 11),
                      child: Text(
                        _choosing
                            ? '$what chosen'
                            : what == 1
                            ? '1 photograph'
                            : '$what photographs',
                      ),
                    ),
                  ),
                  const GlassBarSpacer(),
                  GlassConfirmationDialog(
                    open: _asking,
                    onOpenChanged: (open) => setState(() => _asking = open),
                    title: _choosing
                        ? 'Remove what you have chosen?'
                        : 'Remove the last photograph?',
                    actions: [
                      GlassAlertAction(
                        label: 'Remove',
                        isDestructiveAction: true,
                        onPressed: _remove,
                      ),
                      GlassAlertAction(
                        label: 'Cancel',
                        cancel: true,
                        onPressed: () {},
                      ),
                    ],
                    child: GlassButtonGroup(
                      items: [
                        GlassBarItem(
                          icon: const _Icon(_Sign.bin),
                          semanticLabel: 'Remove',
                          onPressed: what == 0
                              ? null
                              : () => setState(() => _asking = true),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _sort({required bool newestFirst}) => setState(() {
    _newestFirst = newestFirst;
    _photos = [..._photos]..sort((a, b) => newestFirst ? b - a : a - b);
  });

  void _remove() => setState(() {
    _photos = _choosing
        ? [
            for (final photo in _photos)
              if (!_chosen.contains(photo)) photo,
          ]
        : _photos.sublist(0, _photos.length - 1);
    _chosen.clear();
    _choosing = false;
  });

  Widget _square(int photo) {
    const shape = GlassShape.rounded(18);
    return GlassSource(
      key: ValueKey(photo),
      shape: shape,
      child: GlassCard(
        padding: EdgeInsets.zero,
        shape: shape,
        semanticLabel: 'Photograph ${photo + 1}',
        onPressed: () => _open(photo),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _Picture(photo),
            if (_choosing || _liked.contains(photo))
              Align(
                alignment: AlignmentDirectional.bottomEnd,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: _choosing
                      // Seen on any photograph by the dark disc behind it.
                      ? Stack(
                          alignment: Alignment.center,
                          children: [
                            const SizedBox.square(
                              dimension: 26,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0x66000000),
                                ),
                              ),
                            ),
                            GlassCheckCircle(
                              value: _chosen.contains(photo),
                              onChanged: (_) => _open(photo),
                              brightness: Brightness.dark,
                              semanticLabel: 'Photograph ${photo + 1}',
                            ),
                          ],
                        )
                      : const _Icon(_Sign.heart, color: Color(0xFFFFFFFF)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// A photograph, a part of one of the three.
class _Picture extends StatelessWidget {
  const _Picture(this.photo, {this.whole = false});

  final int photo;
  final bool whole;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/${const ['cliffs', 'meadow', 'night'][photo % 3]}.jpg',
    fit: BoxFit.cover,
    alignment: whole
        ? Alignment.center
        : Alignment(-1 + 2 * (photo * .37 % 1), -1 + 2 * (photo * .61 % 1)),
    excludeFromSemantics: true,
  );
}

// What the share button opens.
class _Share extends StatelessWidget {
  const _Share({
    required this.places,
    required this.large,
    required this.onPlaces,
    required this.onLarge,
  });

  final bool places, large;
  final ValueChanged<bool> onPlaces, onLarge;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 280,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 18, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 14,
        children: [
          for (final (name, on, change) in [
            ('With their places', places, onPlaces),
            ('In full size', large, onLarge),
          ])
            MergeSemantics(
              child: Row(
                children: [
                  Expanded(child: Text(name)),
                  GlassSwitch(value: on, onChanged: change),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

// The sheet out of the plus button.
class _More extends StatelessWidget {
  const _More({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        const Text(
          'Add photographs',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 22),
        ),
        const Text('Pull the sheet up to the top, or down to put it away.'),
        SizedBox(
          height: 110,
          child: Row(
            spacing: 10,
            children: [
              for (final photo in const [12, 13, 14])
                Expanded(
                  child: GlassClipRSuperellipse(
                    borderRadius: BorderRadius.circular(16),
                    child: _Picture(photo),
                  ),
                ),
            ],
          ),
        ),
        GlassButton(
          onPressed: onDone,
          tint: GlassScope.accentOf(context),
          size: GlassButtonSize.large,
          child: const Text('Add three'),
        ),
      ],
    ),
  );
}

// One photograph on a page of its own.
class _Photo extends StatefulWidget {
  const _Photo({
    required this.photo,
    required this.liked,
    required this.onLiked,
  });

  final int photo;
  final bool liked;
  final ValueChanged<bool> onLiked;

  @override
  State<_Photo> createState() => _PhotoState();
}

class _PhotoState extends State<_Photo> {
  late bool _liked = widget.liked;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: _ground(context),
    child: Stack(
      children: [
        Positioned.fill(child: _Picture(widget.photo, whole: true)),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: GlassNavigationBar(
            leading: [
              GlassButtonGroup(
                items: [
                  GlassBarItem.back(onPressed: () => Navigator.pop(context)),
                ],
              ),
            ],
            trailing: [
              GlassButtonGroup(
                items: [
                  GlassBarItem(
                    icon: const _Icon(_Sign.heart),
                    semanticLabel: 'Like',
                    selected: _liked,
                    onPressed: () {
                      setState(() => _liked = !_liked);
                      widget.onLiked(_liked);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

// A tab bar that draws in as the page under it scrolls, with what is playing over it and a search at its end.
class _Tabs extends StatefulWidget {
  const _Tabs();

  @override
  State<_Tabs> createState() => _TabsState();
}

class _TabsState extends State<_Tabs> {
  static const _names = ['Today', 'Walks', 'Kept'];

  // What stands over the tab bar, which its page grows out of.
  static const _player = ValueKey('player');

  final _scroll = ScrollController(), _playing = ValueNotifier(false);
  int _tab = 0;
  String _words = '';

  @override
  void dispose() {
    _scroll.dispose();
    _playing.dispose();
    super.dispose();
  }

  void _open() => Navigator.push(
    context,
    GlassPageRoute<void>(from: _player, builder: (_) => _Player(_playing)),
  );

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final found = [
      for (var i = 1; i <= 40; i++)
        if ('walk $i'.contains(
          _tab == _names.length ? _words.trim().toLowerCase() : '',
        ))
          i,
    ];
    return ColoredBox(
      color: _ground(context),
      child: Stack(
        children: [
          Positioned.fill(
            child: GlassBarRoom(
              bar: GlassNavigationBar(
                title: Text(_tab == _names.length ? 'Search' : _names[_tab]),
                controller: _scroll,
                scrollEdgeColor: _ground(context),
                leading: [
                  GlassButtonGroup(
                    items: [
                      GlassBarItem.back(
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ],
              ),
              builder: (context, top) => ListView.builder(
                controller: _scroll,
                padding: EdgeInsets.fromLTRB(
                  math.max(0, (width - 760) / 2),
                  top + 10,
                  math.max(0, (width - 760) / 2),
                  180,
                ),
                itemCount: found.length,
                itemBuilder: (context, i) => Padding(
                  padding: GlassListSection.marginOf(context)
                      .copyWith(top: 0, bottom: 12),
                  child: SizedBox(
                    height: 96,
                    child: GlassClipRSuperellipse(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _Picture(found[i] + _tab),
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Align(
                              alignment: AlignmentDirectional.bottomStart,
                              child: Text(
                                'Walk ${found[i]}',
                                style: const TextStyle(
                                  color: Color(0xFFFFFFFF),
                                  fontWeight: FontWeight.w600,
                                  shadows: [
                                    Shadow(
                                      color: Color(0x99000000),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: math.max(21, (width - 440) / 2),
            right: math.max(21, (width - 440) / 2),
            bottom: 21,
            child: GlassTabBar(
              tabs: [
                for (final (i, name) in _names.indexed)
                  GlassTab(
                    label: name,
                    icon: _Icon(const [_Sign.sun, _Sign.path, _Sign.heart][i]),
                  ),
              ],
              index: _tab,
              onChanged: (tab) {
                setState(() => _tab = tab);
                _scroll.jumpTo(0);
              },
              semanticLabel: 'Sections',
              controller: _scroll,
              shrinksOnScroll: true,
              search: GlassSearchTab.field(
                hintText: 'Walks',
                onChanged: (words) => setState(() => _words = words),
              ),
              accessory: Builder(
                key: _player,
                builder: (context) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _Tap(
                          label: 'Coast path, told by the warden',
                          onTap: _open,
                          wide: true,
                          child: ExcludeSemantics(
                            child: Text(
                              GlassTabBar.accessoryPlaceOf(context) ==
                                      GlassAccessoryPlace.inline
                                  ? 'Coast path'
                                  : 'Coast path, told by the warden',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      _PlayKey(_playing),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Starts what is playing, or stops it.
class _PlayKey extends StatelessWidget {
  const _PlayKey(this.playing);

  final ValueNotifier<bool> playing;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: playing,
    builder: (context, on, _) => _Tap(
      label: on ? 'Pause' : 'Play',
      onTap: () => playing.value = !on,
      child: GlassSwap<bool>.symbol(
        value: on,
        builder: (context, on) => _Icon(on ? _Sign.pause : _Sign.play),
      ),
    ),
  );
}

// The page of what is playing.
class _Player extends StatelessWidget {
  const _Player(this.playing);

  final ValueNotifier<bool> playing;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: _ground(context),
    child: Stack(
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 110, 32, 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 24,
                children: [
                  const Flexible(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: GlassClipRSuperellipse(
                        borderRadius: BorderRadius.all(Radius.circular(24)),
                        child: _Picture(0),
                      ),
                    ),
                  ),
                  const Text(
                    'Coast path',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  const Text('Told by the warden'),
                  IconTheme.merge(
                    data: const IconThemeData(size: 36),
                    child: _PlayKey(playing),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: GlassNavigationBar(
            scrollEdge: false,
            leading: [
              GlassButtonGroup(
                items: [
                  GlassBarItem.back(onPressed: () => Navigator.pop(context)),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

// What a finger turns to glass while it holds it, and the menu at chosen words.
class _Finger extends StatefulWidget {
  const _Finger();

  @override
  State<_Finger> createState() => _FingerState();
}

class _FingerState extends State<_Finger> {
  final _scroll = ScrollController(), _words = FocusNode();
  bool _warm = true, _still = false;
  double _light = .6;
  String _size = 'Medium';
  String _sent = 'Nothing sent yet';

  @override
  void dispose() {
    _scroll.dispose();
    _words.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Page(
    title: 'Under your finger',
    scroll: _scroll,
    onBack: () => Navigator.pop(context),
    children: [
      GlassListSection(
        header: const Text('Hold it, pull it, let go beside it'),
        children: [
          GlassListRow(
            title: const Text('Warm light'),
            trailing: GlassSwitch(
              value: _warm,
              onChanged: (on) => setState(() => _warm = on),
            ),
          ),
          GlassListRow(
            title: const Text('Quiet at night'),
            trailing: GlassSwitch(
              value: _still,
              onChanged: (on) => setState(() => _still = on),
            ),
          ),
          _Whole(
            GlassSlider(
              value: _light,
              onChanged: (light) => setState(() => _light = light),
              semanticLabel: 'Light',
            ),
          ),
          _Whole(
            GlassSegmentedControl<String>(
              value: _size,
              onChanged: (size) => setState(() => _size = size),
              semanticLabel: 'Size',
              children: {
                for (final size in const ['Small', 'Medium', 'Large'])
                  size: Text(size),
              },
            ),
          ),
        ],
      ),
      GlassListSection(
        header: const Text('A button and an arrow on one glass'),
        footer: Text(_sent),
        children: [
          _Whole(
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: GlassSplitButton(
                label: const Text('Reply'),
                onPressed: () => setState(() => _sent = 'Replied'),
                items: [
                  for (final (label, sent) in const [
                    ('Reply to all', 'Replied to all'),
                    ('Forward', 'Forwarded'),
                  ])
                    GlassMenuItem(
                      label: label,
                      onPressed: () => setState(() => _sent = sent),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      GlassListSection(
        header: const Text('Hold a word, then the arrow in the menu'),
        children: [
          _Whole(
            SelectableRegion(
              focusNode: _words,
              selectionControls: menuOnly,
              // More than fits beside each other, so that the capsule has the arrow that opens all of them.
              contextMenuBuilder: (context, region) => GlassEditMenu(
                anchors: region.contextMenuAnchors,
                items: [
                  for (final button in region.contextMenuButtonItems)
                    GlassEditMenuItem.button(button),
                  for (final what in const ['Translate', 'Read aloud'])
                    GlassEditMenuItem(
                      label: what,
                      onPressed: region.hideToolbar,
                    ),
                  GlassEditMenuItem.submenu(
                    label: 'Add to',
                    items: [
                      for (final where in const ['A list', 'A letter'])
                        GlassEditMenuItem(
                          label: where,
                          onPressed: region.hideToolbar,
                        ),
                    ],
                  ),
                ],
              ),
              child: const Text(
                'We walked up in the morning while the slope was still in shade. By ten the far ridge had turned from blue to green.',
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

// Something small to tap that isn't glass itself.
class _Tap extends StatelessWidget {
  const _Tap({
    required this.label,
    required this.onTap,
    this.wide = false,
    required this.child,
  });

  // Whether it takes all the room, from its start.
  final bool wide;
  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => FocusableActionDetector(
    actions: {
      ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => onTap()),
    },
    mouseCursor: SystemMouseCursors.click,
    child: Semantics(
      button: true,
      label: label,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: wide ? double.infinity : 40,
          height: 44,
          child: Align(
            alignment: wide
                ? AlignmentDirectional.centerStart
                : Alignment.center,
            child: child,
          ),
        ),
      ),
    ),
  );
}

enum _Sign { dots, plus, share, bin, heart, sun, path, play, pause }

// A sign in the icon's colour, at the icon's size.
class _Icon extends StatelessWidget {
  const _Icon(this.sign, {this.color});

  final _Sign sign;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(theme.size ?? 24),
      painter: _SignPainter(
        sign,
        color ??
            theme.color ??
            DefaultTextStyle.of(context).style.color ??
            const Color(0xFF000000),
      ),
    );
  }
}

class _SignPainter extends CustomPainter {
  const _SignPainter(this.sign, this.color);

  final _Sign sign;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.shortestSide / 24);
    final fill = Paint()..color = color,
        line = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
    void path(List<(double, double)> points) => canvas.drawPath(
      Path()..addPolygon([for (final (x, y) in points) Offset(x, y)], false),
      line,
    );
    switch (sign) {
      case _Sign.dots:
        for (final x in [5.0, 12.0, 19.0]) {
          canvas.drawCircle(Offset(x, 12), 1.8, fill);
        }
      case _Sign.plus:
        path([(12, 4), (12, 20)]);
        path([(4, 12), (20, 12)]);
      case _Sign.share:
        path([(8, 7), (12, 3), (16, 7)]);
        path([(12, 3), (12, 15)]);
        path([(8, 11), (5, 11), (5, 21), (19, 21), (19, 11), (16, 11)]);
      case _Sign.bin:
        path([(4, 6.5), (20, 6.5)]);
        path([(9, 6), (9, 3.5), (15, 3.5), (15, 6)]);
        path([(6, 7), (7, 21), (17, 21), (18, 7)]);
      case _Sign.heart:
        canvas.drawPath(
          Path()
            ..moveTo(12, 20)
            ..cubicTo(3, 14, 2.5, 9.5, 4.5, 7)
            ..cubicTo(6.5, 4.5, 10.5, 5, 12, 8)
            ..cubicTo(13.5, 5, 17.5, 4.5, 19.5, 7)
            ..cubicTo(21.5, 9.5, 21, 14, 12, 20)
            ..close(),
          line,
        );
      case _Sign.sun:
        canvas.drawCircle(const Offset(12, 12), 4, line);
        for (var i = 0; i < 8; i++) {
          final d = Offset.fromDirection(i * math.pi / 4);
          canvas.drawLine(
            const Offset(12, 12) + d * 7.5,
            const Offset(12, 12) + d * 9.5,
            line,
          );
        }
      case _Sign.path:
        canvas.drawPath(
          Path()
            ..moveTo(5, 20)
            ..cubicTo(20, 18, 2, 10, 17, 6),
          line,
        );
        canvas.drawCircle(const Offset(18.5, 5), 2, fill);
      case _Sign.play:
        canvas.drawPath(
          Path()..addPolygon(const [
            Offset(7, 4.5),
            Offset(19.5, 12),
            Offset(7, 19.5),
          ], true),
          fill,
        );
      case _Sign.pause:
        for (final x in [6.0, 14.0]) {
          canvas.drawRRect(
            RRect.fromLTRBR(x, 5, x + 4, 19, const Radius.circular(1.2)),
            fill,
          );
        }
    }
  }

  @override
  bool shouldRepaint(_SignPainter old) =>
      old.sign != sign || old.color != color;
}
