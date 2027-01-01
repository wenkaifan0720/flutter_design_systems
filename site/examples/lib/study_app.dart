import 'dart:async';
import 'dart:js_interop';
import 'dart:ui' as ui;
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show BrowserContextMenu, SystemChannels;
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart' show RawTapTargets;
import 'package:web/web.dart' as web;

import 'generated/studies.dart' as studies;
import 'modal_focus.dart';
import 'page_ground_web.dart';
import 'phone.dart';
import 'preview_platform.dart';

void runStudy(String look) {
  setUrlStrategy(null);
  WidgetsFlutterBinding.ensureInitialized();
  // Stint's fields open the design system's own menu on a right click or a
  // long press, as the app would, instead of the browser's.
  if (kIsWeb) BrowserContextMenu.disableContextMenu().ignore();
  answerModalFocus();
  final launch = StintLaunch.fromUri(
    Uri.base,
    renamed: studies.renamedStyles[look] ?? const {},
  );
  final fragment = Uri.tryParse(Uri.base.fragment);
  final asked = {...Uri.base.queryParameters, ...?fragment?.queryParameters};
  final phone = StudyPhone(asked, const _PhonePage());
  runWidget(
    View(
      view: phone.view,
      child: onPage(
        _Study(
          look: look,
          launch: launch,
          host: _Host(asked, android: studies.android.contains(look)),
          phone: phone,
        ),
      ),
    ),
  );
}

/// The page round the app, which draws the phone (site/tool/phone.js). It is
/// told in the same frame, by an event, and not by a message, which would reach
/// it a frame later: the keyboard and the app over it move as one.
class _PhonePage implements PhonePage {
  const _PhonePage();

  // The frame says which of a page's phones speaks.
  void _tell(Map<String, Object?> news) =>
      (web.window.frameElement ?? web.window).dispatchEvent(
        web.CustomEvent(
          'stint-phone',
          web.CustomEventInit(detail: news.jsify(), bubbles: true),
        ),
      );

  @override
  void bars(Brightness? ink) => _tell({'bars': ink?.name});

  @override
  void island(bool grown) => _tell({'island': grown});

  @override
  void field(PhoneField? field) => _tell({
    'field': field == null
        ? null
        : {
            'keys': field.keys,
            'action': field.action,
            'capital': field.capital,
          },
  });

  @override
  void up(bool up) => _tell({'up': up});

  @override
  void rise(double height) => _tell({'rise': height});
}

/// What the documentation page changes beside the app's own settings: the
/// device it is drawn for, two preferences a device would pass in, and two
/// overlays drawn over the app.
///
/// The page sends {type: 'stint-options', params} with any of theme (day,
/// night), scale (1 to 2), lang (en, ar, zh, es), density (standard,
/// compact), accent (one of the edition's palettes, by id), adjust (the design
/// system's changed settings: [LookAdjustments.parse]), device (phone,
/// tablet, desktop: [previewPlatform]), motion (reduce, full), bold, targets
/// and reader (1, 0); the app answers each change, its
/// own Settings page's included, with {type: 'stint-settings', params} in
/// the same words, with palettes: the edition's, the look's own first, each
/// {id, name, swatch}, which the page's accent menu lists; and with page, the
/// app's open page as its address names it, which another look opens on.
///
/// phone (1, 0) and keyboard (1, 0, none) go to the [StudyPhone], and {type: 'stint-key',
/// key} is a key pressed on the phone's keyboard, or {type: 'stint-key', held}
/// whether the keys have the browser's focus.
class _Host extends ChangeNotifier {
  _Host(Map<String, String> p, {required this.android})
    : device = p['device'],
      reduceMotion = _flag(p['motion'], on: 'reduce', off: 'full'),
      bold = _flag(p['bold']),
      targets = p['targets'] == '1',
      reader = p['reader'] == '1',
      adjust = p['adjust'] ?? '';

  /// Whether the look's phone is an Android one.
  final bool android;

  /// The device the page shows the app on. Null: the reader's own.
  String? device;

  /// The platform in force for the app.
  TargetPlatform get platform =>
      previewPlatform({'device': ?device}, android: android);

  /// Null: the device's own preference.
  bool? reduceMotion, bold;
  bool targets, reader;

  /// The design system's settings that the page has changed, as an address
  /// writes them ([LookAdjustments.parse]).
  String adjust;

  static bool? _flag(String? value, {String on = '1', String off = '0'}) =>
      value == on ? true : (value == off ? false : null);

  void apply(Map<String, String> p) {
    var changed = false;
    if (p['device'] case final v?) {
      device = v;
      changed = true;
    }
    if (p.containsKey('motion')) {
      reduceMotion = _flag(p['motion'], on: 'reduce', off: 'full');
      changed = true;
    }
    if (p.containsKey('bold')) {
      bold = _flag(p['bold']);
      changed = true;
    }
    if (p['targets'] case final v?) {
      targets = v == '1';
      changed = true;
    }
    if (p['reader'] case final v?) {
      reader = v == '1';
      changed = true;
    }
    if (p['adjust'] case final v?) {
      adjust = v;
      changed = true;
    }
    if (changed) notifyListeners();
  }

  /// The settings in effect, in the page's words.
  Map<String, String> effective(StintSettings s) {
    final device = WidgetsBinding.instance.platformDispatcher;
    final night = switch (s.appearance) {
      Appearance.light => false,
      Appearance.dark => true,
      Appearance.system => device.platformBrightness == Brightness.dark,
    };
    final features = device.accessibilityFeatures;
    return {
      'theme': night ? 'night' : 'day',
      'scale': '${s.scale ?? device.textScaleFactor}',
      'lang': s.language.name,
      'density': s.compact ? 'compact' : 'standard',
      'preset': s.preset ?? 'default',
      'accent':
          (s.preset != null &&
              s.preset != 'default' &&
              (s.accent == null ||
                  s.accent == 'preset' ||
                  !s.palettes.any((p) => p.id == s.accent)))
          ? 'preset'
          : s.palette?.id ?? s.accent ?? 'look',
      'motion': (reduceMotion ?? features.disableAnimations)
          ? 'reduce'
          : 'full',
      'bold': (bold ?? features.boldText) ? '1' : '0',
      'targets': targets ? '1' : '0',
      'reader': reader ? '1' : '0',
      'adjust': adjust,
      // What reaches the controls here and the floor in effect for it,
      // against which the tap-target overlay judges them, the touch floor
      // beside it, the look's own touch floor (its height too, where the two
      // differ), and whether the app raised it.
      'input': s.targets.inputOn(platform).name,
      'floor': '${s.targets.sizeOn(platform).width.round()}',
      'touchFloor': '${s.targets.touch.width.round()}',
      'lookTouchFloor':
          '${(s.lookTargets ?? RawTapTargets.fallback).touch.width.round()}',
      'lookTouchFloorHeight':
          '${(s.lookTargets ?? RawTapTargets.fallback).touch.height.round()}',
      'raised': s.raisesTargets ? '1' : '0',
    };
  }

  /// The edition's palettes in the page's words: each id, name and swatch
  /// (#rrggbb).
  static List<Map<String, String>> palettes(StintSettings s) => [
    for (final p in s.palettes)
      {
        'id': p.id,
        'name': p.name,
        'swatch':
            '#${(p.swatch.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}',
      },
  ];
}

class _Study extends StatefulWidget {
  const _Study({
    required this.look,
    required this.launch,
    required this.host,
    required this.phone,
  });
  final String look;
  final StintLaunch launch;
  final _Host host;
  final StudyPhone phone;

  @override
  State<_Study> createState() => _StudyState();
}

class _StudyState extends State<_Study> {
  /// Held while the page asks for semantics (?a11y=1, the site's Screen
  /// reader mode) or an overlay reads the tree (tap targets, screen reader).
  /// Otherwise the app runs as a Flutter web app does until a screen reader
  /// turns semantics on.
  SemanticsHandle? _semantics;

  void _holdSemantics() {
    final host = widget.host;
    if (widget.launch.semantics || host.targets || host.reader) {
      _semantics ??= SemanticsBinding.instance.ensureSemantics();
    } else if (_semantics case final handle?) {
      _semantics = null;
      // Once the overlay that read the tree has gone.
      WidgetsBinding.instance.addPostFrameCallback((_) => handle.dispose());
    }
  }

  late final _settings = StintSettings(widget.launch);
  late Future<Widget?> _app = _open();
  late final JSFunction _listener = _receive.toJS;
  var _posting = false;
  var _announcedFrame = false;

  void _announceFrame() {
    if (_announcedFrame) return;
    _announcedFrame = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      web.window.parent?.postMessage(
        {'type': 'stint-ready', 'href': web.window.location.href}.jsify(),
        web.window.location.origin.toJS,
      );
    });
  }

  Future<Widget?> _open() {
    final app = studies.openStudy(
      widget.look,
      widget.launch.sharing(_settings),
    );
    app.then((_) => _post(), onError: (_) {});
    return app;
  }

  @override
  void initState() {
    super.initState();
    _settings.largerTargets = widget.host.targets;
    web.window.addEventListener('message', _listener);
    _settings.addListener(_post);
    _settings.page.addListener(_post);
    widget.host.addListener(_post);
    widget.host.addListener(_holdSemantics);
    _holdSemantics();
    PaintingBinding.instance.systemFonts.addListener(_fontsArrived);
  }

  /// Chinese draws with a fallback font fetched on first use. Text already
  /// laid out takes it on its own, but a builder that measured a word
  /// before it arrived ("does 15 小时 45 分钟 fit?") chose with the wrong width,
  /// so every part of the app builds again, keeping its state.
  void _fontsArrived() {
    void again(Element element) {
      element.markNeedsBuild();
      element.visitChildren(again);
    }

    if (mounted) (context as Element).visitChildren(again);
    if (!_settling && _settings.language == StintLanguage.zh) {
      _settle?.cancel();
      _settle = Timer(const Duration(milliseconds: 500), _settleFonts);
    }
  }

  /// The engine fetches Chinese in a dozen pieces and lays text out again
  /// as each lands, yet now and then a word keeps an empty box until the
  /// next layout (a window resize clears it). Half a second after the last
  /// piece, the app takes the fonts once more, as the engine announces them.
  Timer? _settle;
  var _settling = false;

  Future<void> _settleFonts() async {
    _settling = true;
    final done = Completer<void>();
    ui.channelBuffers.push(
      SystemChannels.system.name,
      SystemChannels.system.codec.encodeMessage(const {'type': 'fontsChange'}),
      (_) => done.complete(),
    );
    await done.future;
    _settling = false;
  }

  @override
  void dispose() {
    web.window.removeEventListener('message', _listener);
    _settings.removeListener(_post);
    _settings.page.removeListener(_post);
    widget.host.removeListener(_post);
    widget.host.removeListener(_holdSemantics);
    PaintingBinding.instance.systemFonts.removeListener(_fontsArrived);
    _settle?.cancel();
    _semantics?.dispose();
    super.dispose();
  }

  void _receive(web.MessageEvent event) {
    if (event.origin != web.window.location.origin) return;
    final data = event.data.dartify();
    if (data is! Map) return;
    if (data['type'] == 'stint-key') {
      if (data['key'] case final String key) widget.phone.type(key);
      if (data['held'] case final bool held) widget.phone.held = held;
      return;
    }
    if (data['type'] != 'stint-options') return;
    final params = data['params'];
    if (params is! Map) return;
    final p = <String, String>{
      for (final MapEntry(:key, :value) in params.entries)
        if (key is String && (value is String || value is num)) key: '$value',
    };
    _ask(p);
  }

  /// What the page asked for while the typefaces of its style were on their way.
  Map<String, String>? _coming;

  /// Takes [p] once the typefaces of its style are loaded, so that no letters
  /// jump: with what the page asks for until then.
  void _ask(Map<String, String> p) {
    final all = _coming = {...?_coming, ...p};
    void take() {
      // More came, and waits for its own.
      if (!mounted || !identical(all, _coming)) return;
      _coming = null;
      _take(all);
    }

    final fonts = _settings.styleFonts;
    if (fonts == null || fonts.has(all['preset'])) return take();
    // Without them the style is drawn in a typeface of the browser's.
    fonts.load(all['preset']).then((_) => take(), onError: (_) => take());
  }

  void _take(Map<String, String> p) {
    final scale = double.tryParse(p['scale'] ?? '');
    final language = StintLanguage.values.asNameMap()[p['lang']];
    final theme = switch (p['theme']) {
      'day' => Appearance.light,
      'night' => Appearance.dark,
      _ => null,
    };
    final density = switch (p['density']) {
      'compact' => true,
      'standard' => false,
      _ => null,
    };
    // An id the edition doesn't offer keeps the look's own colours.
    final accent = p['palette'] ?? p['accent'];
    final preset = p['preset'];
    if (theme != null ||
        language != null ||
        density != null ||
        accent != null ||
        preset != null ||
        (scale != null && scale.isFinite)) {
      _settings.update(() {
        if (theme != null) _settings.appearance = theme;
        if (language != null) _settings.language = language;
        if (density != null) _settings.compact = density;
        if (accent != null) _settings.accent = accent;
        if (preset != null) _settings.preset = preset;
        if (scale != null && scale.isFinite) {
          _settings.scale = scale.clamp(1, 2).toDouble();
        }
      });
    }
    widget.host.apply(p);
    widget.phone.apply(p);
    // The tap-target toggle is the app asking for larger targets.
    _settings.largerTargets = widget.host.targets;
    // A change the app already had still answers, so the page's buttons
    // always show what is in effect.
    _post();
  }

  /// Tells the page the settings in effect and the app's open page, once per
  /// batch of changes.
  void _post() {
    if (_posting) return;
    _posting = true;
    scheduleMicrotask(() {
      _posting = false;
      web.window.parent?.postMessage(
        {
          'type': 'stint-settings',
          'params': widget.host.effective(_settings),
          'palettes': _Host.palettes(_settings),
          'page': ?_settings.page.value,
        }.jsify(),
        web.window.location.origin.toJS,
      );
    });
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Widget?>(
    future: _app,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.done) _announceFrame();
      if (snapshot.data case final app?) {
        return _Frame(
          host: widget.host,
          settings: _settings,
          child: PhoneFrame(phone: widget.phone, child: app),
        );
      }
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: Text(
              'Opening Stint…',
              style: TextStyle(color: Color(0xff808488), fontSize: 16),
            ),
          ),
        );
      }
      return MaterialApp(
        title: 'Stint',
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  snapshot.hasError
                      ? 'Stint could not open.'
                      : 'This edition of Stint is unavailable.',
                ),
                if (snapshot.hasError)
                  TextButton(
                    onPressed: () => setState(() => _app = _open()),
                    child: const Text('Try again'),
                  ),
                TextButton(
                  onPressed: () => web.window.location.assign('../stint/'),
                  child: const Text('Explore Stint editions'),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// The app on the device the page shows it on, with the host's preferences
/// passed in as that would (the apps never make a MediaQuery of their own, so
/// theirs reads this one), and the overlays over it.
class _Frame extends StatelessWidget {
  const _Frame({
    required this.host,
    required this.settings,
    required this.child,
  });
  final _Host host;
  final StintSettings settings;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([host, settings]),
    builder: (context, _) {
      final media = MediaQuery.of(context);
      return PreviewPlatform(
        platform: host.platform,
        child: MediaQuery(
          data: media.copyWith(
            disableAnimations: host.reduceMotion ?? media.disableAnimations,
            boldText: host.bold ?? media.boldText,
          ),
          child: ScrollConfiguration(
            behavior: const ScrollBehavior().copyWith(platform: host.platform),
            child: Stack(
              alignment: Alignment.topLeft,
              fit: StackFit.expand,
              children: [
                LookAdjustments(
                  values: LookAdjustments.parse(host.adjust),
                  child: child,
                ),
                if (host.targets || host.reader)
                  _Overlay(
                    targets: host.targets,
                    reader: host.reader,
                    floor: settings.targets.sizeOn(host.platform).width,
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Draws what the semantics tree holds over the app: each control's tap
/// area against the floor, or what a screen reader announces for each
/// stop. It reads the tree the app already builds and changes nothing.
class _Overlay extends StatefulWidget {
  const _Overlay({
    required this.targets,
    required this.reader,
    required this.floor,
  });
  final bool targets, reader;

  /// The floor in effect for what reaches the controls: the look's own, or
  /// the raised one while the app asks for larger targets.
  final double floor;

  @override
  State<_Overlay> createState() => _OverlayState();
}

class _OverlayState extends State<_Overlay> {
  SemanticsOwner? _owner;
  final _version = ValueNotifier(0);

  void _changed() => _version.value++;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _attach();
  }

  void _attach() {
    final owner = View.pipelineOwnerOf(context).semanticsOwner;
    if (owner == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _attach();
      });
      return;
    }
    if (owner == _owner) return;
    _owner?.removeListener(_changed);
    _owner = owner..addListener(_changed);
    _changed();
  }

  @override
  void dispose() {
    _owner?.removeListener(_changed);
    _version.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: CustomPaint(
        painter: _SemanticsPainter(
          owner: _owner,
          version: _version,
          ratio: View.of(context).devicePixelRatio,
          floor: widget.floor,
          targets: widget.targets,
          reader: widget.reader,
        ),
      ),
    ),
  );
}

class _Stop {
  _Stop(this.node, this.data, this.rect, this.clip);
  final SemanticsNode node;
  final SemanticsData data;
  final Rect rect;

  /// Whether the rect meets the clip of a scrolling list or a panel, so its
  /// size there is not the control's own.
  final bool clip;

  bool get actionable =>
      data.hasAction(SemanticsAction.tap) ||
      data.hasAction(SemanticsAction.longPress) ||
      data.hasAction(SemanticsAction.increase) ||
      data.hasAction(SemanticsAction.decrease) ||
      data.flagsCollection.isTextField ||
      data.flagsCollection.isSlider;

  /// What a screen reader says at this stop: its name, then its role, then
  /// its state, as VoiceOver and TalkBack order them.
  String? get announcement {
    final f = data.flagsCollection;
    final role = f.isTextField
        ? 'text field'
        : f.isSlider
        ? 'slider'
        : f.isToggled != Tristate.none
        ? 'switch'
        : f.isChecked != CheckedState.none
        ? (f.isInMutuallyExclusiveGroup ? 'radio button' : 'checkbox')
        : f.isLink
        ? 'link'
        : f.isButton
        ? 'button'
        : f.isHeader
        ? 'heading'
        : f.isImage
        ? 'image'
        : switch (data.role) {
            SemanticsRole.none => null,
            final r => r.name.replaceAllMapped(
              RegExp('[A-Z]'),
              (m) => ' ${m[0]!.toLowerCase()}',
            ),
          };
    final state = [
      if (f.isChecked == CheckedState.isTrue) 'checked',
      if (f.isChecked == CheckedState.isFalse) 'not checked',
      if (f.isChecked == CheckedState.mixed) 'mixed',
      if (f.isToggled == Tristate.isTrue) 'on',
      if (f.isToggled == Tristate.isFalse) 'off',
      if (f.isSelected == Tristate.isTrue) 'selected',
      if (f.isExpanded == Tristate.isTrue) 'expanded',
      if (f.isExpanded == Tristate.isFalse) 'collapsed',
      if (f.isRequired == Tristate.isTrue) 'required',
      if (f.isEnabled == Tristate.isFalse) 'dimmed',
    ];
    final name = [
      data.label,
      if (!f.isObscured) data.value,
    ].where((s) => s.trim().isNotEmpty).join(', ');
    // A container with no name (a table's rows and cells, a list) is not a
    // stop a screen reader dwells on; a control or a landmark is.
    if (name.isEmpty &&
        (role == null ||
            const {
              'table',
              'row',
              'cell',
              'column header',
              'list',
              'list item',
              'region',
              'complementary',
              'content info',
            }.contains(role))) {
      return null;
    }
    return [
      if (name.isNotEmpty) name.replaceAll('\n', ' '),
      ?role,
      ...state,
    ].join(', ');
  }
}

class _SemanticsPainter extends CustomPainter {
  _SemanticsPainter({
    required this.owner,
    required Listenable version,
    required this.ratio,
    required this.floor,
    required this.targets,
    required this.reader,
  }) : super(repaint: version);

  final SemanticsOwner? owner;
  final double ratio, floor;
  final bool targets, reader;

  static const _pass = Color(0xff13803a);
  static const _fail = Color(0xffd0242f);
  static const _unjudged = Color(0xff6b7280);
  static const _stop = Color(0xff5a46d6);

  /// Under this many pixels across, a target's visible box is a sliver.
  static const _sliver = 4.0;

  List<_Stop> _stops() {
    final stops = <_Stop>[];
    void visit(SemanticsNode node, Matrix4 parent) {
      final transform = node.transform;
      final m = transform == null ? parent : parent.multiplied(transform);
      final data = node.getSemanticsData();
      if (!node.isInvisible && !data.flagsCollection.isHidden) {
        final clip = node.parentPaintClipRect;
        final r = node.rect;
        final clipped =
            clip != null &&
            ((r.left - clip.left).abs() < 0.5 ||
                (r.top - clip.top).abs() < 0.5 ||
                (r.right - clip.right).abs() < 0.5 ||
                (r.bottom - clip.bottom).abs() < 0.5);
        stops.add(_Stop(node, data, MatrixUtils.transformRect(m, r), clipped));
      }
      if (!node.mergeAllDescendantsIntoThisNode) {
        node.visitChildren((child) {
          visit(child, m);
          return true;
        });
      }
    }

    if (owner?.rootSemanticsNode case final root?) {
      visit(root, Matrix4.diagonal3Values(1 / ratio, 1 / ratio, 1));
    }
    return stops;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final stops = _stops();
    final taken = <Rect>[];
    if (reader) {
      final announced = [
        for (final s in stops)
          if (s.announcement case final a?) (s, a),
      ];
      // Controls first, then the smallest: their words matter most where
      // labels would overlap.
      announced.sort((a, b) {
        if (a.$1.actionable != b.$1.actionable) {
          return a.$1.actionable ? -1 : 1;
        }
        return (a.$1.rect.width * a.$1.rect.height).compareTo(
          b.$1.rect.width * b.$1.rect.height,
        );
      });
      final outline = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = _stop;
      for (final (s, _) in announced) {
        canvas.drawRect(s.rect.deflate(0.75), outline);
      }
      for (final (s, words) in announced) {
        _chip(canvas, size, s.rect, words, _stop, taken, top: true);
      }
    }
    if (targets) {
      for (final s in stops) {
        if (!s.actionable || s.rect.isEmpty) continue;
        final w = s.rect.width, h = s.rect.height;
        final meets = w >= floor - 0.5 && h >= floor - 0.5;
        final color = meets ? _pass : (s.clip ? _unjudged : _fail);
        canvas.drawRect(
          s.rect,
          Paint()..color = color.withValues(alpha: meets ? 0.1 : 0.22),
        );
        canvas.drawRect(
          s.rect.deflate(1),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = color,
        );
        // A target its list or panel cuts to a sliver keeps its outline but
        // no label: a chip on a box a few pixels across would sit over the
        // content beside it.
        if (w < _sliver || h < _sliver) continue;
        _chip(
          canvas,
          size,
          s.rect,
          '${w.round()}×${h.round()}',
          color,
          taken,
          top: false,
        );
      }
    }
  }

  /// A label at the top start (or bottom end) of [rect], moved down past
  /// labels already drawn; dropped when no place is free.
  void _chip(
    Canvas canvas,
    Size size,
    Rect rect,
    String text,
    Color color,
    List<Rect> taken, {
    required bool top,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Color(0xffffffff),
          fontSize: 11,
          height: 1.2,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: rect.width.clamp(48, 260).toDouble() - 8);
    final chip = Size(painter.width + 8, painter.height + 4);
    for (var i = 0; i < 4; i++) {
      final origin = top
          ? Offset(rect.left, rect.top + i * chip.height)
          : Offset(
              rect.right - chip.width,
              rect.bottom - chip.height - i * chip.height,
            );
      final box = (origin & chip).shift(
        Offset(
          origin.dx + chip.width > size.width
              ? size.width - origin.dx - chip.width
              : (origin.dx < 0 ? -origin.dx : 0),
          origin.dy < 0 ? -origin.dy : 0,
        ),
      );
      if (taken.any((t) => t.overlaps(box))) continue;
      taken.add(box);
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(3)),
        Paint()..color = color.withValues(alpha: 0.94),
      );
      painter.paint(canvas, box.topLeft + const Offset(4, 2));
      break;
    }
    painter.dispose();
  }

  @override
  bool shouldRepaint(_SemanticsPainter old) =>
      old.owner != owner ||
      old.ratio != ratio ||
      old.floor != floor ||
      old.targets != targets ||
      old.reader != reader;
}
