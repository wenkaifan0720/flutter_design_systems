// An experiment for the proof alone: gives Flutter's elements on a Mac what Flutter keeps from a screen reader, by documented functions of
// AppKit. given: whether a part is chosen and whether it is open each by its own attribute, a box that is mixed and the value of a part that
// has a name as the words of its value. words: all of it as the words of the value.
import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/rendering.dart' hide Size;
import 'package:flutter/widgets.dart' hide Size;
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/src/internal/mac_elements.dart';
import 'package:ui_core/src/internal/mac_elements_native.dart';

typedef _Id = Pointer<Void>;
typedef _Text = Pointer<Uint8>;

final _app = DynamicLibrary.process();
final _mark = _app
    .lookupFunction<
      Void Function(_Id, _Id, Bool),
      void Function(_Id, _Id, bool)
    >('objc_msgSend');
final _give = _app
    .lookupFunction<Void Function(_Id, _Id, _Id), void Function(_Id, _Id, _Id)>(
      'objc_msgSend',
    );
final _make = _app
    .lookupFunction<
      _Id Function(_Id, _Id, _Text),
      _Id Function(_Id, _Id, _Text)
    >('objc_msgSend');
final _post = _app
    .lookupFunction<Void Function(_Id, _Id), void Function(_Id, _Id)>(
      'NSAccessibilityPostNotification',
    );
final _malloc = _app.lookupFunction<_Text Function(Size), _Text Function(int)>(
  'malloc',
);
final _free = _app.lookupFunction<Void Function(_Text), void Function(_Text)>(
  'free',
);
final _class = _app.lookupFunction<_Id Function(_Text), _Id Function(_Text)>(
  'objc_getClass',
);
final _selector = _app.lookupFunction<_Id Function(_Text), _Id Function(_Text)>(
  'sel_registerName',
);

T _with<T>(String text, T Function(_Text text) use) {
  final bytes = utf8.encode(text);
  final at = _malloc(bytes.length + 1);
  at.asTypedList(bytes.length + 1)
    ..setAll(0, bytes)
    ..[bytes.length] = 0;
  try {
    return use(at);
  } finally {
    _free(at);
  }
}

_Id _sel(String name) => _with(name, _selector);
_Id _words(String text) => text.isEmpty
    ? nullptr
    : _with(
        text,
        (at) =>
            _make(_with('NSString', _class), _sel('stringWithUTF8String:'), at),
      );

/// Gives the elements of the page what they lack, in the way named [how], and again after each change.
void tellStates(String how, void Function(String line) say) {
  final mac = macElements();
  if (mac == null) return say('NO MAC');
  final told = <String, String>{};
  Timer? next;
  void tell() {
    final said = <String, SemanticsData>{};
    void look(SemanticsNode node) {
      final data = node.getSemanticsData();
      if (data.label.isNotEmpty) said.putIfAbsent(data.label, () => data);
      if (node.mergeAllDescendantsIntoThisNode) return;
      node.visitChildren((child) {
        look(child);
        return true;
      });
    }

    for (final view in RendererBinding.instance.renderViews) {
      if (view.owner?.semanticsOwner?.rootSemanticsNode case final root?) {
        look(root);
      }
    }
    void walk(Object element) {
      if (said[mac.nameOf(element)] case final data?) {
        final state = _tellOf(element as _Id, data, how);
        final before = told[data.label];
        if (state != before) {
          say('GIVEN ${data.label}: $state');
          told[data.label] = state;
          if (before != null) {
            _post(
              element,
              _app.lookup<_Id>('NSAccessibilityValueChangedNotification').value,
            );
          }
        }
      }
      mac.childrenOf(element).forEach(walk);
    }

    mac.pages.forEach(walk);
  }

  void later() {
    next?.cancel();
    next = Timer(const Duration(milliseconds: 60), tell);
  }

  for (final view in RendererBinding.instance.renderViews) {
    view.owner?.semanticsOwner?.addListener(later);
  }
  later();
}

String _tellOf(_Id element, SemanticsData data, String how) {
  final flags = data.flagsCollection;
  final isChosen = flags.isSelected, isOpen = flags.isExpanded;
  final isMixed = flags.isChecked == CheckedState.mixed;
  // A button, a slider and a field have their value from Flutter.
  final value = flags.isButton || flags.isSlider || flags.isTextField
      ? ''
      : data.value;
  final words = [
    if (how == 'words') ...[
      if (isChosen == Tristate.isTrue) 'selected',
      if (isOpen != Tristate.none)
        isOpen == Tristate.isTrue ? 'expanded' : 'collapsed',
    ],
    if (isMixed) 'mixed',
    if (value.isNotEmpty) value,
  ].join(', ');
  _give(element, _sel('setAccessibilityValueDescription:'), _words(words));
  if (how == 'given') {
    if (isChosen != Tristate.none) {
      _mark(
        element,
        _sel('setAccessibilitySelected:'),
        isChosen == Tristate.isTrue,
      );
    }
    if (isOpen != Tristate.none) {
      _mark(
        element,
        _sel('setAccessibilityExpanded:'),
        isOpen == Tristate.isTrue,
      );
    }
  }
  return 'chosen ${isChosen.name}, open ${isOpen.name}, words "$words"';
}

/// One part for each state that is lost, one under the other, none in a group.
class StatesPage extends StatefulWidget {
  const StatesPage({super.key});

  @override
  State<StatesPage> createState() => _StatesPageState();
}

class _StatesPageState extends State<StatesPage> {
  bool _isOpen = true, _isSent = false;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 380,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        GlassButton(onPressed: () {}, child: const Text('Save')),
        GlassChip(
          label: const Text('Unread'),
          selected: _isOpen,
          onSelected: (on) => setState(() => _isOpen = on),
        ),
        GlassChip(
          label: const Text('Sent'),
          selected: _isSent,
          onSelected: (on) => setState(() => _isSent = on),
        ),
        const GlassDisclosure(
          title: Text('Details'),
          children: [Text('Two pages')],
        ),
        GlassCheckbox(
          tristate: true,
          value: null,
          semanticLabel: 'All photos',
          onChanged: (_) {},
        ),
        const GlassProgressBar(value: .4, semanticLabel: 'Copying'),
        const GlassGauge(value: .7, semanticLabel: 'Charge'),
        const SizedBox(
          height: 120,
          child: GlassBarChart(
            semanticLabel: 'Steps',
            categories: ['Mon', 'Tue'],
            series: [
              GlassChartSeries(label: 'Steps', values: [3, 5]),
            ],
          ),
        ),
        GlassButton(onPressed: () {}, child: const Text('Done')),
      ],
    ),
  );
}

/// A bar, a figure and a chart whose values are in their names, as ui_core has them on a Mac now.
class ValuesPage extends StatelessWidget {
  const ValuesPage({super.key});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      GlassButton(onPressed: () {}, child: const Text('Save')),
      Semantics(
        container: true,
        label: 'Copying, 40%',
        child: const SizedBox(width: 200, height: 20),
      ),
      Semantics(
        container: true,
        label: r'Revenue, $12,400, up 12%, vs last month',
        child: const SizedBox(width: 200, height: 20),
      ),
      Semantics(
        container: true,
        label: 'Steps, 1 series, 2 points, Mon to Tue, lowest 3, highest 5',
        onIncrease: () {},
        onDecrease: () {},
        child: const Focus(child: SizedBox(width: 200, height: 60)),
      ),
      GlassButton(onPressed: () {}, child: const Text('Done')),
    ],
  );
}

/// A box of which some are ticked, with the word in its name: as the box it is, or as a button. A press ticks it, the next one clears it.
class MixedPage extends StatefulWidget {
  const MixedPage({super.key, required this.isButton});

  final bool isButton;

  @override
  State<MixedPage> createState() => _MixedPageState();
}

class _MixedPageState extends State<MixedPage> {
  bool? _all;

  void _press() => setState(() => _all = !(_all ?? false));

  @override
  Widget build(BuildContext context) {
    final name = _all == null ? 'All photos, mixed' : 'All photos';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        GlassButton(onPressed: () {}, child: const Text('Save')),
        if (widget.isButton && _all == null)
          GlassButton(onPressed: _press, child: Text(name))
        else
          GlassCheckbox(
            tristate: true,
            value: _all,
            semanticLabel: name,
            onChanged: (_) => _press(),
          ),
        GlassButton(onPressed: () {}, child: const Text('Done')),
      ],
    );
  }
}
