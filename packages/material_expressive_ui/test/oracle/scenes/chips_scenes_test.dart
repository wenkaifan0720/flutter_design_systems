/// Reference scenes for assist, filter, input and suggestion chips across
/// elevations and interaction states.
library;

import 'package:material_expressive_ui/material_expressive_ui.dart';

import '../harness/oracle.dart';
import 'selection_scenes_test.dart' show VisualTag;

/// Chips in a row 8 dp apart, centred.
Widget _row(List<Widget> children) =>
    Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: children);

void _none() {}

void _ignore() {}

final OracleGroup chipsScenes = OracleGroup(
  id: 'chips',
  frame: (context, scene) => ExpressiveHost(
    theme: context.expressiveTheme,
    darkTheme: context.expressiveTheme,
    brightness: context.expressiveTheme.brightness,
    child: scene,
  ),
  scenes: [
    OracleScene(
      key: 'chips/assist',
      size: const Size(256, 64),
      build: (context) => _row(const [
        VisualTag(
          'assist-flat',
          child: ExpressiveChip.assist(Text('Share'), onPressed: _none),
        ),
        VisualTag(
          'assist-elevated',
          child: ExpressiveChip.assist(
            Text('Share'),
            elevated: true,
            onPressed: _none,
          ),
        ),
      ]),
    ),
    OracleScene(
      key: 'chips/filter',
      size: const Size(336, 64),
      build: (context) => _row(const [
        VisualTag(
          'filter-off',
          child: ExpressiveChip.filter(
            Text('Jazz'),
            selected: false,
            onPressed: _ignore,
          ),
        ),
        VisualTag(
          'filter-on',
          child: ExpressiveChip.filter(
            Text('Soul'),
            selected: true,
            onPressed: _ignore,
          ),
        ),
        VisualTag(
          'filter-elevated-on',
          child: ExpressiveChip.filter(
            Text('Folk'),
            selected: true,
            elevated: true,
            onPressed: _ignore,
          ),
        ),
      ]),
    ),
    OracleScene(
      key: 'chips/input',
      size: const Size(256, 64),
      build: (context) => _row(const [
        VisualTag(
          'input-off',
          child: ExpressiveChip.input(Text('Lisbon'), onPressed: _none),
        ),
        VisualTag(
          'input-on',
          child: ExpressiveChip.input(
            Text('Porto'),
            selected: true,
            onPressed: _none,
          ),
        ),
      ]),
    ),
    OracleScene(
      key: 'chips/suggestion',
      size: const Size(256, 64),
      build: (context) => _row(const [
        VisualTag(
          'suggestion-flat',
          child: ExpressiveChip.suggestion(Text('Reply'), onPressed: _none),
        ),
        VisualTag(
          'suggestion-elevated',
          child: ExpressiveChip.suggestion(
            Text('Reply'),
            elevated: true,
            onPressed: _none,
          ),
        ),
      ]),
    ),
    OracleScene(
      key: 'chips/disabled',
      size: const Size(336, 64),
      build: (context) => _row(const [
        VisualTag(
          'assist',
          child: ExpressiveChip.assist(Text('Share'), enabled: false),
        ),
        VisualTag(
          'filter-on',
          child: ExpressiveChip.filter(
            Text('Soul'),
            selected: true,
            enabled: false,
          ),
        ),
        VisualTag(
          'suggestion-elevated',
          child: ExpressiveChip.suggestion(
            Text('Reply'),
            elevated: true,
            enabled: false,
          ),
        ),
      ]),
    ),
    OracleScene(
      key: 'chips/filter/morph',
      size: const Size(256, 64),
      build: (context) => _row(const [
        VisualTag(
          'filter-off',
          child: ExpressiveChip.filter(
            Text('Jazz'),
            selected: false,
            morph: true,
            onPressed: _ignore,
          ),
        ),
        VisualTag(
          'filter-on',
          child: ExpressiveChip.filter(
            Text('Soul'),
            selected: true,
            morph: true,
            onPressed: _ignore,
          ),
        ),
      ]),
    ),
    OracleScene(
      key: 'chips/filter/morph/pressed',
      size: const Size(160, 64),
      interaction: const OraclePress('filter'),
      build: (context) => const VisualTag(
        'filter',
        child: ExpressiveChip.filter(
          Text('Jazz'),
          selected: false,
          morph: true,
          onPressed: _ignore,
        ),
      ),
    ),
  ],
);

void main() => runOracleGroup(chipsScenes);
