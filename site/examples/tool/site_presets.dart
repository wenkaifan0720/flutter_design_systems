// What each preset changes, read from its theme beside its look's own when the
// site is built, so that a preset's page can't drift from its code.
// site/tool/build.sh runs it before generating the pages:
//
//   flutter test tool/site_presets.dart --dart-define=presets=<file>
//
// A theme tells its settings by name (Diagnosticable). [_facts] picks those
// worth telling a reader and says them in a word or two; a page shows six that
// differ. What the page also offers under Adjust is always among them, said as
// the setting there does ([_Fact.setting]). It fails when something of the list
// is in no preset's changes, as after a rename.
import 'dart:convert';
import 'dart:io';

import 'package:ant_design_ui/ant_design_ui.dart' show AntThemeData;
import 'package:design_system_examples/look_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart' show GlossPageTexture, GlossThemeData;
import 'package:hologram_ui/hologram_ui.dart' show HologramThemeData;
import 'package:lacquer_ui/lacquer_ui.dart' show LacquerThemeData;
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart'
    show GlassStyle;
import 'package:minimal_ui/minimal_ui.dart'
    show
        MinimalCardTreatment,
        MinimalComponentThemes,
        MinimalStyle,
        MinimalThemeData;
import 'package:nothing_ui/nothing_ui.dart' show NothingThemeData;
import 'package:spectrum_ui/spectrum_ui.dart'
    show SpectrumButtonVariant, SpectrumThemeData;
import 'package:stint_ant_design/design/theme.dart' as ant;
import 'package:stint_appliance/design/theme.dart' as appliance;
import 'package:stint_brutal/design/theme.dart' as brutal;
import 'package:stint_carbon/design/theme.dart' as carbon;
import 'package:stint_civic/design/theme.dart' as civic;
import 'package:stint_clay/design/theme.dart' as clay;
import 'package:stint_comic/design/theme.dart' as comic;
import 'package:stint_cyberdeck/design/theme.dart' as cyberdeck;
import 'package:stint_fluent2_design/design/theme.dart' as fluent2;
import 'package:stint_frosted/design/theme.dart' as frosted;
import 'package:stint_gloss/design/theme.dart' as gloss;
import 'package:stint_hologram/design/theme.dart' as hologram;
import 'package:stint_hyper_design/design/theme.dart' as hyper;
import 'package:stint_keycap/design/theme.dart' as keycap;
import 'package:stint_lacquer/design/theme.dart' as lacquer;
import 'package:stint_ledger/design/theme.dart' as ledger;
import 'package:stint_liquid_glass_design/design/theme.dart' as liquid_glass;
import 'package:stint_material_expressive/design/theme.dart'
    as material_expressive;
import 'package:stint_minimal/design/theme.dart' as minimal;
import 'package:stint_neumorphism/design/theme.dart' as neumorphism;
import 'package:stint_northern_lights/design/theme.dart' as northern_lights;
import 'package:stint_nothing/design/theme.dart' as nothing;
import 'package:stint_one_design/design/theme.dart' as one_ui;
import 'package:stint_mac_os_9/design/theme.dart' as mac_os_9;
import 'package:stint_pixel_art/design/theme.dart' as pixel_art;
import 'package:stint_polariscope/design/theme.dart' as polariscope;
import 'package:stint_retro_desktop/design/theme.dart' as retro_desktop;
import 'package:stint_sketch/design/theme.dart' as sketch;
import 'package:stint_spectrum/design/theme.dart' as spectrum;
import 'package:stint_streamline/design/theme.dart' as streamline;
import 'package:stint_studio/design/theme.dart' as studio;
import 'package:stint_terminal/design/theme.dart' as terminal;
import 'package:stint_windows_95/design/theme.dart' as windows_95;

enum _As {
  word,
  px,
  percent,
  number,
  density,
  font,
  colour,
  onOff,
  motion,
  pill,
  expressive,
}

/// A setting by its [path] in the theme, its [name] on the page, how its value
/// is said, its own [words] for some values, and what stands for none.
class _Fact {
  const _Fact(
    this.path,
    this.name, {
    this.as = _As.word,
    this.words = const {},
    this.or,
  }) : adjusts = false;

  /// One that the page offers under Adjust too, by its id: its name and its
  /// value are the setting's, word for word.
  const _Fact.setting(this.path)
    : name = '',
      as = _As.word,
      words = const {},
      or = null,
      adjusts = true;

  final String path;
  final String name;
  final _As as;
  final Map<String, String> words;
  final String? or;
  final bool adjusts;
}

const _facts = <String, List<_Fact>>{
  'ant': [
    _Fact('pen', 'Outline', as: _As.px),
    _Fact('shadow', 'Card shadow'),
    _Fact.setting('corner'),
    _Fact.setting('height'),
    _Fact.setting('text'),
    _Fact(
      'desktop.textTheme.typeface.family',
      'Typeface',
      as: _As.font,
      or: 'the system’s',
    ),
    _Fact('desktop.colors.layout', 'Page colour', as: _As.colour),
  ],
  'appliance': [
    _Fact.setting('corner'),
    _Fact('density.vertical', 'Control size', as: _As.density),
    _Fact.setting('surface'),
    _Fact('lamp.form', 'Lamps'),
    _Fact(
      'display',
      'Display',
      words: {'lcd': 'LCD', 'eInk': 'e-ink', 'vfd': 'fluorescent'},
    ),
    _Fact('knob.form', 'Knobs'),
    _Fact('moulding.travel', 'Button travel', as: _As.px),
  ],
  'brutal': [
    _Fact.setting('corner'),
    _Fact.setting('outline'),
    _Fact.setting('shadow'),
    _Fact('shadow.fill', 'Shadow fill'),
    _Fact(
      'press',
      'Pressed',
      words: {'sink': 'sinks', 'lift': 'lifts', 'none': 'stays'},
    ),
    _Fact(
      'lettering',
      'Lettering',
      words: {'upper': 'capitals', 'asWritten': 'as written'},
    ),
    _Fact('controlHeight', 'Button height', as: _As.px),
  ],
  'carbon': [
    _Fact('colors.background', 'Page colour', as: _As.colour),
    _Fact('colors.layer01', 'Card colour', as: _As.colour),
    _Fact('colors.textPrimary', 'Text colour', as: _As.colour),
    _Fact('colors.interactive', 'Accent colour', as: _As.colour),
  ],
  'civic': [
    _Fact.setting('corner'),
    _Fact('density.vertical', 'Control size', as: _As.density),
    _Fact.setting('edge'),
    _Fact.setting('outline'),
    _Fact('typeface.family', 'Typeface', as: _As.font),
    _Fact('underline.thickness', 'Link underline', as: _As.px),
    _Fact('tabForm', 'Tabs'),
    _Fact('tagForm', 'Tags'),
    _Fact('noticeRule', 'Notice line', as: _As.px),
    _Fact('measure', 'Text width', as: _As.px),
  ],
  'clay': [
    _Fact.setting('corner'),
    _Fact.setting('puff'),
    _Fact.setting('shadow'),
    _Fact('sheen.kind', 'Surface', words: {'gloss': 'glossy'}),
    _Fact(
      'press',
      'Pressed',
      words: {'sink': 'sinks', 'squash': 'squashes', 'none': 'stays'},
    ),
    _Fact(
      'light.direction',
      'Light from',
      words: {
        'AlignmentDirectional.topStart': 'the corner',
        'Alignment.topCenter': 'the top',
      },
    ),
    _Fact('density.vertical', 'Control size', as: _As.density),
  ],
  'comic': [
    _Fact.setting('corner'),
    _Fact.setting('outline'),
    _Fact('pen.kind', 'Pen'),
    _Fact('screen.pitch', 'Dot spacing', as: _As.px),
    _Fact.setting('shadow'),
    _Fact('typeface.display.family', 'Title typeface', as: _As.font),
    _Fact('focusForm', 'Focus'),
    _Fact('density.vertical', 'Control size', as: _As.density),
  ],
  'cyberdeck': [
    _Fact.setting('cut'),
    _Fact('effects.grid.kind', 'Grid'),
    _Fact('lineStyle', 'Line style'),
    _Fact.setting('width'),
    _Fact.setting('decoration'),
    _Fact(
      'selection',
      'Selected',
      words: {
        'invert': 'filled',
        'underline': 'underlined',
        'bracket': 'in brackets',
      },
    ),
    _Fact('focusIndicator', 'Focus'),
    _Fact('effects.hazardStripes', 'Hazard stripes', as: _As.onOff),
    _Fact('density.vertical', 'Control size', as: _As.density),
  ],
  'fluent2': [
    _Fact.setting('corner'),
    _Fact('density.vertical', 'Control size', as: _As.density),
    _Fact('strokes.thin', 'Outline', as: _As.px),
    _Fact('iconFill', 'Filled icons', words: {'interactive': 'when selected'}),
    _Fact('typeface.family', 'Typeface', as: _As.font),
    _Fact('motion.durations', 'Motion', as: _As.motion),
    _Fact(
      'device',
      'Based on',
      words: {'web': 'Fluent on the web', 'windows': 'Windows'},
    ),
  ],
  'frosted': [
    _Fact.setting('corner'),
    _Fact.setting('glass'),
    _Fact.setting('behind'),
    _Fact('density.vertical', 'Control size', as: _As.density),
    _Fact('displayTypeface.family', 'Heading typeface', as: _As.font),
    _Fact('typeface.family', 'Typeface', as: _As.font),
    _Fact('grain.amount', 'Grain', as: _As.percent),
    _Fact('rim.strength', 'Rim', as: _As.percent),
    _Fact(
      'opaqueMaterials',
      'Panels',
      words: {'false': 'clear', 'opaque materials': 'solid'},
    ),
  ],
  'gloss': [
    _Fact.setting('corner'),
    _Fact('controlHeight', 'Button height', as: _As.px),
    _Fact.setting('shine'),
    _Fact('pageTexture', 'Page texture'),
    _Fact.setting('depth'),
    _Fact(
      'weight',
      'Text weight',
      words: {
        'w500': 'medium',
        'w600': 'semibold',
        'w700': 'bold',
        'w800': 'heavy',
      },
    ),
    _Fact('family', 'Typeface', as: _As.font),
  ],
  'hologram': [
    _Fact('type', 'Typeface', as: _As.font),
    _Fact.setting('corner'),
    _Fact.setting('lines'),
    _Fact('raster', 'Line strength', as: _As.percent),
    _Fact.setting('glow'),
    _Fact('effects.depth', 'Depth', as: _As.percent),
    _Fact('effects.instability', 'Flicker', as: _As.percent),
    _Fact('effects.rise', 'Light at the lower edge', as: _As.percent),
  ],
  'hyper': [
    _Fact('feel.corners', 'Corner radius', as: _As.percent),
    _Fact('density.vertical', 'Control size', as: _As.density),
    _Fact('bar', 'Navigation bar'),
    _Fact('feel.glass.tint', 'Glass', words: {'1': 'clear', '100': 'solid'}),
    _Fact(
      'feel.give',
      'Pressed',
      words: {'both': 'sinks and tilts', 'none': 'stays'},
    ),
  ],
  'keycap': [
    _Fact.setting('shape'),
    _Fact.setting('corner'),
    _Fact(
      'profile.dish',
      'Top of the keys',
      words: {'cylindrical': 'hollow', 'spherical': 'dished'},
    ),
    _Fact(
      'backlight.mode',
      'Light',
      words: {'accent': 'around the key', 'legends': 'through the letters'},
    ),
    _Fact(
      'legend',
      'Label position',
      words: {'centred': 'centred', 'topStart': 'in the corner'},
    ),
    _Fact('finish.grain', 'Grain', as: _As.percent),
    _Fact('finish.sheen', 'Sheen', as: _As.percent),
    _Fact('density.vertical', 'Control size', as: _As.density),
  ],
  'lacquer': [
    _Fact.setting('corner'),
    _Fact('headings', 'Heading typeface', as: _As.font),
    _Fact('type', 'Typeface', as: _As.font),
    _Fact('metrics.controlHeight', 'Button height', as: _As.px),
    _Fact.setting('frame'),
    _Fact('shapeScheme.stroke', 'Line width', as: _As.px),
    _Fact('ornament.step', 'Corner shape'),
    _Fact(
      'ornament.rule',
      'After a title',
      words: {'speedLines': 'speed lines'},
    ),
    _Fact('metrics.checkbox', 'Checkbox size', as: _As.px),
    _Fact('ornament.polish', 'Polish', as: _As.percent),
  ],
  'ledger': [
    _Fact('shapeScheme.corners.medium', 'Corner radius', as: _As.px),
    _Fact('typeface.sans.family', 'Typeface', as: _As.font),
    _Fact('typeface.serif.family', 'Heading typeface', as: _As.font),
    _Fact.setting('paper'),
    _Fact.setting('margin'),
    _Fact('marks.slipEdge', 'Slip edge'),
    _Fact.setting('leaders'),
    _Fact('marks.stamp.shape', 'Stamp'),
    _Fact('density.vertical', 'Control size', as: _As.density),
  ],
  'liquid_glass': [
    _Fact('thickness', 'Bends the page', as: _As.percent),
    _Fact('frost', 'Blurs the page', as: _As.percent),
    _Fact('milk', 'Milkiness', as: _As.percent),
    _Fact('shadow', 'Shadow', as: _As.percent),
    _Fact('rim', 'Rim'),
    _Fact('touch', 'Under a finger'),
  ],
  'material_expressive': [
    _Fact.setting('variant'),
    _Fact.setting('contrast'),
    _Fact('shapeScheme.corners.medium', 'Corner radius', as: _As.px),
    _Fact('density.vertical', 'Control size', as: _As.density),
    _Fact.setting('motion'),
    _Fact('type.display.family', 'Heading typeface', as: _As.font),
    _Fact('type.text.family', 'Typeface', as: _As.font),
    _Fact('avatarTheme.shape', 'Avatars', as: _As.expressive, or: ''),
  ],
  'minimal': [
    _Fact('hairline', 'Divider lines', as: _As.px),
    _Fact('cards', 'Cards', words: {'inset': 'set in'}),
    _Fact.setting('corner'),
    _Fact.setting('shadow'),
    _Fact('mainButton', 'Main button'),
    _Fact('deleteButton', 'Delete button'),
    _Fact(
      'components.primaryButton.corners',
      'Button shape',
      as: _As.pill,
      or: '',
    ),
    _Fact('components.tag.corners', 'Tag shape', as: _As.pill, or: ''),
    _Fact('typeface.sans.family', 'Typeface', as: _As.font),
    _Fact('headings', 'Heading typeface', as: _As.font),
    _Fact('density.vertical', 'Control size', as: _As.density, or: '0'),
    _Fact(
      'dividers.ruled',
      'Between rows',
      words: {'rules': 'a line', 'none': 'space'},
    ),
    _Fact('iconStroke', 'Icon line width', as: _As.px),
  ],
  'neumorphism': [
    _Fact.setting('corner'),
    _Fact('density.vertical', 'Control size', as: _As.density, or: '0'),
    _Fact.setting('depth'),
    _Fact('relief.form', 'Surface', or: 'as each component has it'),
    _Fact.setting('softness'),
    _Fact('relief.intensity', 'Shadow strength', as: _As.percent),
  ],
  'northern_lights': [
    _Fact.setting('light'),
    _Fact('effects.reach', 'Reach', as: _As.percent),
    _Fact.setting('height'),
    _Fact('effects.curtain', 'Curtains', as: _As.percent),
    _Fact.setting('drift'),
  ],
  'nothing': [
    _Fact('titles', 'Titles', words: {'dots': 'in dots'}),
    _Fact('figures', 'Numbers', words: {'dots': 'in dots'}),
    _Fact(
      'corners.control',
      'Button corners',
      words: {'4': '4 px', 'Infinity': 'round'},
    ),
    _Fact('corners.card', 'Card corners', as: _As.px),
    _Fact('corners.field', 'Field corners', as: _As.px),
    _Fact('corners.dialog', 'Dialog corners', as: _As.px),
  ],
  'one_ui': [
    _Fact('feel.corners', 'Corner radius', as: _As.percent, or: '1'),
    _Fact('feel.headroom', 'Space above a title', as: _As.percent, or: '1'),
    _Fact('bar', 'Navigation bar'),
  ],
  // It has one style.
  'mac_os_9': [],
  'pixel_art': [
    _Fact('pixelSize', 'Pixel size', as: _As.px),
    _Fact.setting('keys'),
    _Fact.setting('cards'),
    _Fact.setting('shading'),
    _Fact('colors.background', 'Page colour', as: _As.colour),
    _Fact('colors.fill.face', 'Main colour', as: _As.colour),
  ],
  'polariscope': [
    _Fact.setting('colour'),
    _Fact.setting('dye'),
    _Fact('effects.bands.cover', 'Coloured area', as: _As.percent),
    _Fact('effects.orders', 'Rainbows when pressed', as: _As.number),
    _Fact('effects.bands.drift', 'Movement', as: _As.percent),
    _Fact('colors.key', 'Main colour', as: _As.colour),
  ],
  'retro_desktop': [
    _Fact.setting('title'),
    _Fact(
      'titleBar.centerTitle',
      'Title position',
      words: {'centred': 'centred'},
    ),
    _Fact('titleBar.controls', 'Window buttons'),
    _Fact.setting('bevel'),
    _Fact('bevel.depth', 'Bevel width', as: _As.px),
    _Fact('scrollArrows', 'Scroll arrows'),
    _Fact('strokes.heavy', 'Thick lines', as: _As.px),
  ],
  'sketch': [
    _Fact('shapes.corners.medium', 'Corner radius', as: _As.px),
    _Fact.setting('line'),
    _Fact.setting('wobble'),
    _Fact.setting('curve'),
    _Fact(
      'effects.hatch.pattern',
      'Fill',
      words: {
        'hachure': 'hatched',
        'solid': 'flat',
        'crossHatch': 'cross-hatched',
      },
    ),
    _Fact('paper.kind', 'Paper'),
    _Fact('metrics.buttonHeight', 'Button height', as: _As.px),
    _Fact('effects.overshoot', 'Lines past a corner', as: _As.percent),
  ],
  'spectrum': [
    _Fact('corners.control', 'Corner radius', as: _As.px),
    _Fact('corners.panel', 'Panel corners', as: _As.px),
    _Fact('otherButtons', 'Other buttons'),
    _Fact('colors.layer1', 'Frame colour', as: _As.colour),
    _Fact('colors.base', 'Page colour', as: _As.colour),
    _Fact('colors.accent', 'Accent colour', as: _As.colour),
  ],
  'streamline': [
    _Fact.setting('corner'),
    _Fact.setting('rim'),
    _Fact('effects.finish', 'Chrome'),
    _Fact('effects.reflection', 'Reflection', as: _As.percent),
    _Fact('effects.lampGlow', 'Lamp glow', as: _As.percent),
    _Fact('effects.ornament', 'Ornament', as: _As.onOff),
    _Fact('colors.accent', 'Main colour', as: _As.colour),
  ],
  'studio': [
    _Fact.setting('display'),
    _Fact.setting('keys'),
    _Fact(
      'panel.grain',
      'Panel',
      words: {'none': 'smooth', 'stipple': 'stippled'},
    ),
    _Fact('legend', 'Labels'),
    _Fact('lamp.shape', 'Lamps'),
    _Fact('knob.pointer', 'Knob mark'),
    _Fact(
      'knob.bar',
      'Knobs',
      words: {'false': 'round', 'chicken-head bar': 'chicken-head'},
    ),
    _Fact(
      'display.figures',
      'Numbers',
      words: {'face': 'typeset', 'segments': 'in segments'},
    ),
    _Fact('key.travel', 'Button travel', as: _As.percent),
    _Fact('density.vertical', 'Control size', as: _As.density),
  ],
  'terminal': [
    _Fact.setting('box'),
    _Fact('cursor.shape', 'Cursor'),
    _Fact.setting('text'),
    _Fact('grid.lineHeight', 'Line height', as: _As.px),
    _Fact.setting('tube'),
  ],
  'windows_95': [
    _Fact(
      'year',
      'Menus, lists and tooltips',
      words: {'y1995': 'open at once', 'y1998': 'slide open'},
    ),
  ],
};

typedef _Theme = Object Function(String? style, Brightness brightness);

final _looks = <String, ({Map<String, String> styles, _Theme theme})>{
  'ant': (
    styles: ant.siteStyles,
    theme: (style, brightness) => ant.siteTheme(style, null, brightness),
  ),
  'appliance': (
    styles: appliance.siteStyles,
    theme: (style, brightness) => appliance.siteTheme(style, null, brightness),
  ),
  'brutal': (
    styles: brutal.siteStyles,
    theme: (style, brightness) => brutal.siteTheme(style, null, brightness),
  ),
  'carbon': (
    styles: carbon.siteStyles,
    theme: (style, brightness) => carbon.siteTheme(style, null, brightness),
  ),
  'mac_os_9': (
    styles: mac_os_9.siteStyles,
    theme: (style, brightness) => mac_os_9.siteTheme(style, null, brightness),
  ),
  'pixel_art': (
    styles: pixel_art.siteStyles,
    theme: (style, brightness) => pixel_art.siteTheme(style, null, brightness),
  ),
  'northern_lights': (
    styles: northern_lights.siteStyles,
    theme: (style, brightness) =>
        northern_lights.siteTheme(style, null, brightness),
  ),
  'nothing': (
    styles: nothing.siteStyles,
    theme: (style, brightness) => nothing.siteTheme(style, null, brightness),
  ),
  'one_ui': (
    styles: one_ui.siteStyles,
    theme: (style, brightness) => one_ui.siteTheme(style, null, brightness),
  ),
  'polariscope': (
    styles: polariscope.siteStyles,
    theme: (style, brightness) =>
        polariscope.siteTheme(style, null, brightness),
  ),
  'civic': (
    styles: civic.siteStyles,
    theme: (style, brightness) => civic.siteTheme(style, null, brightness),
  ),
  'clay': (
    styles: clay.siteStyles,
    theme: (style, brightness) => clay.siteTheme(style, null, brightness),
  ),
  'comic': (
    styles: comic.siteStyles,
    theme: (style, brightness) => comic.siteTheme(style, null, brightness),
  ),
  'cyberdeck': (
    styles: cyberdeck.siteStyles,
    theme: (style, brightness) => cyberdeck.siteTheme(style, null, brightness),
  ),
  'fluent2': (
    styles: fluent2.siteStyles,
    theme: (style, brightness) => fluent2.siteTheme(style, null, brightness),
  ),
  'frosted': (
    styles: frosted.siteStyles,
    theme: (style, brightness) => frosted.siteTheme(style, null, brightness),
  ),
  'gloss': (
    styles: gloss.siteStyles,
    theme: (style, brightness) => gloss.siteTheme(style, null, brightness),
  ),
  'hyper': (
    styles: hyper.siteStyles,
    theme: (style, brightness) => hyper.siteTheme(style, null, brightness),
  ),
  'hologram': (
    styles: hologram.siteStyles,
    theme: (style, brightness) => hologram.siteTheme(style, null, brightness),
  ),
  'keycap': (
    styles: keycap.siteStyles,
    theme: (style, brightness) => keycap.siteTheme(style, null, brightness),
  ),
  'lacquer': (
    styles: lacquer.siteStyles,
    theme: (style, brightness) => lacquer.siteTheme(style, null, brightness),
  ),
  'ledger': (
    styles: ledger.siteStyles,
    theme: (style, brightness) => ledger.siteTheme(style, null, brightness),
  ),
  'liquid_glass': (
    styles: liquid_glass.siteStyles,
    theme: (style, _) => liquid_glass.siteGlassStyle(style),
  ),
  'material_expressive': (
    styles: material_expressive.siteStyles,
    theme: (style, brightness) =>
        material_expressive.siteTheme(style, null, brightness),
  ),
  'minimal': (
    styles: minimal.siteStyles,
    theme: (style, brightness) => minimal.siteTheme(style, null, brightness),
  ),
  'neumorphism': (
    styles: neumorphism.siteStyles,
    theme: (style, brightness) =>
        neumorphism.siteTheme(style, null, brightness),
  ),
  'retro_desktop': (
    styles: retro_desktop.siteStyles,
    theme: (style, brightness) =>
        retro_desktop.siteTheme(style, null, brightness),
  ),
  'sketch': (
    styles: sketch.siteStyles,
    theme: (style, brightness) => sketch.siteTheme(style, null, brightness),
  ),
  'spectrum': (
    styles: spectrum.siteStyles,
    theme: (style, brightness) => spectrum.siteTheme(style, null, brightness),
  ),
  'streamline': (
    styles: streamline.siteStyles,
    theme: (style, brightness) => streamline.siteTheme(style, null, brightness),
  ),
  'studio': (
    styles: studio.siteStyles,
    theme: (style, brightness) => studio.siteTheme(style, null, brightness),
  ),
  'terminal': (
    styles: terminal.siteStyles,
    theme: (style, brightness) => terminal.siteTheme(style, null, brightness),
  ),
  'windows_95': (
    styles: windows_95.siteStyles,
    theme: (style, brightness) => windows_95.siteTheme(style, null, brightness),
  ),
};

/// What a theme leaves out of its own description.
Map<String, Object?> _untold(Object theme) => switch (theme) {
  AntThemeData(:final cardStyle) => {
    'pen': cardStyle?.side?.resolve(const {})?.width ?? 1,
    'shadow': (cardStyle?.shadows?.resolve(const {}) ?? const []).isEmpty
        ? 'none'
        : 'hard',
  },
  GlossThemeData() => {
    'pageTexture': switch (theme.pageTexture) {
      GlossPageTexture.plain => 'plain',
      GlossPageTexture.brushed => 'brushed metal',
      GlossPageTexture.linen => 'linen',
      _ => 'pinstripes',
    },
    'weight': 'w${theme.textTheme.label.fontWeight?.value}',
    'family': theme.textTheme.body.fontFamily,
  },
  SpectrumThemeData(:final outlinedButtons) => {
    'otherButtons': outlinedButtons.contains(SpectrumButtonVariant.secondary)
        ? 'outlined'
        : 'filled',
  },
  NothingThemeData(:final textTheme) => {
    'titles': textTheme.headline.fontFamily == textTheme.body.fontFamily
        ? 'plain'
        : 'slab serif',
    'figures': textTheme.figure.fontFamily == textTheme.body.fontFamily
        ? 'plain'
        : 'dots',
  },
  HologramThemeData(:final textTheme, :final effects) => {
    'type': textTheme.body.fontFamily,
    // How strong the lines are, where there are any.
    'raster': effects.raster == 0 ? null : effects.raster,
  },
  // Glass has a style in place of a theme.
  GlassStyle(:final optics, :final feel) => {
    'thickness': optics.thickness,
    'frost': optics.frost,
    'milk': optics.milk,
    'shadow': optics.shadow,
    'rim': optics.rimFilm > 0
        ? 'a film’s colours when pressed'
        : optics.rimSoftness > .5
        ? 'a soft glow'
        : 'a fine bright line',
    'touch': feel.growth == 0
        ? 'keeps its shape'
        : feel.bounciness > 1
        ? 'swings past its place, once'
        : 'stretches',
  },
  LacquerThemeData(:final textTheme) => {
    'headings': textTheme.displayTypeface.family,
    'type': textTheme.typeface.family,
  },
  MinimalThemeData(:final colors, :final components) => {
    'headings': theme.text.h1.fontFamily,
    // A raised card shows what its style and the shadows make of it.
    'cards': switch (theme.cardTreatment) {
      MinimalCardTreatment.raised => switch (components.card) {
        MinimalStyle(:final side?)
            when (side.resolve(const {})?.width ?? 0) > 0 =>
          'outlined',
        final card
            when (card?.shadows?.resolve(const {}) ?? theme.shadowSm).isEmpty =>
          'filled',
        _ => 'raised',
      },
      final its => its.name,
    },
    'mainButton':
        colors.success != colors.foreground &&
            components.primaryButton?.backgroundColor?.resolve(const {}) ==
                colors.success
        ? 'green'
        : 'the accent',
    'deleteButton':
        components.destructiveButton?.backgroundColor?.resolve(const {}) ==
            colors.muted
        ? 'red text'
        : 'red',
  },
  _ => const {},
};

Map<String, Object?> _settings(Object? value, [String at = '', int depth = 0]) {
  if (value is! Diagnosticable || value is TextStyle || depth > 5) {
    return {at: value};
  }
  return {
    for (final property in value.toDiagnosticsNode().getProperties())
      ..._settings(
        property.value is Diagnosticable
            ? property.value
            : _Told(property.value, property.toDescription()),
        at.isEmpty ? property.name! : '$at.${property.name}',
        depth + 1,
      ),
  };
}

/// A value, and the words its theme has for it.
class _Told {
  const _Told(this.value, this.words);
  final Object? value;
  final String words;
}

/// The settings of [look] in [style] by path, each by its name and told as the
/// look's list says.
Map<String, (String name, String? said)> _told(
  String look,
  String style,
  Brightness brightness,
) {
  final theme = _looks[look]!.theme(style, brightness);
  final settings = {..._settings(theme), ..._untold(theme)};
  final adjust = lookSettings[look];
  final light = adjust?.values(style, brightness: Brightness.light);
  final dark = adjust?.values(style, brightness: Brightness.dark);
  (String, String?) row(_Fact fact) {
    if (!fact.adjusts) return (fact.name, _say(fact, settings[fact.path]));
    final its = adjust!.settings.all.firstWhere((s) => s.id == fact.path);
    final (day, night) = (light![its.id]!, dark![its.id]!);
    return (
      its.name,
      day == night ? its.words(day) : '${its.words(night)} in dark mode',
    );
  }

  return {for (final fact in _facts[look]!) fact.path: row(fact)};
}

String? _say(_Fact fact, Object? setting) {
  final (value, told) = setting is _Told
      ? (setting.value, setting.words)
      : (setting, '$setting');
  final none = value == null || told == 'null';
  if (none && fact.or == null) return null;
  final raw = none ? fact.or! : told.replaceAll('"', '');
  // A description rounds: 0.85 is 0.8 there.
  final number = value is num ? value.toDouble() : double.tryParse(raw);
  String plain(double n) =>
      n == n.roundToDouble() ? '${n.round()}' : '${(n * 10).round() / 10}';
  // A corner of 16.8 px is 17 to the eye; a line of 1.75 px is not 2.
  String px(double n) => n >= 4 || n == n.roundToDouble()
      ? '${n.round()} px'
      : '${(n * 100).round() / 100} px';
  if (fact.words[raw] ?? (number == null ? null : fact.words[plain(number)])
      case final word?) {
    return _capital(word);
  }
  final said = switch (fact.as) {
    _As.px when value is Offset => px(value.dy),
    _As.px when number == 0 && fact.name.contains('orner') => 'square',
    _As.px when number == 0 => 'none',
    _As.px when number != null => px(number),
    _As.percent when number != null => '${(number * 100).round()}%',
    _As.number when number != null => plain(number),
    _As.density => switch (number) {
      null || 0 => 'standard',
      <= -2 => 'compact',
      < 0 => 'a little closer',
      >= 2 => 'large',
      _ => 'roomy',
    },
    _As.font => _font(raw),
    _As.colour when value is Color =>
      '#${(value.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}',
    _As.onOff => value == true ? 'on' : 'off',
    _As.motion => raw.startsWith('0:00:00.000000') ? 'none' : 'on',
    _As.pill => raw.contains('full') ? 'pills' : 'rounded',
    _As.expressive => none ? 'round' : 'shaped',
    _As.word => _words(raw),
    _ => null,
  };
  return said == null ? null : _capital(said);
}

String _capital(String said) => said[0].toUpperCase() + said.substring(1);

/// A typeface's name as a person writes it: "Geist Mono" for GeistMono.
String _font(String family) => family
    .replaceAll(RegExp(r'^packages/\w+/'), '')
    .replaceAllMapped(
      RegExp(r'(?<=[a-z])(?=[A-Z])|(?<=[A-Z])(?=[A-Z][a-z])'),
      (_) => ' ',
    );

/// An option's name in words: "top start" for topStart.
String _words(String raw) => raw
    .split('.')
    .last
    .replaceAllMapped(
      RegExp('(?<=[a-z])[A-Z]'),
      (m) => ' ${m[0]!.toLowerCase()}',
    );

void main() {
  test('writes what each preset changes', () {
    final used = <String>{};
    final changes = <String, Map<String, List<List<String>>>>{};
    for (final MapEntry(key: look, value: entry) in _looks.entries) {
      final own = _told(look, entry.styles.keys.first, Brightness.light);
      for (final style in entry.styles.keys.skip(1)) {
        // Carbon's two dark themes are themselves in dark mode only.
        final dark = look == 'carbon' && style != 'g10';
        final its = _told(
          look,
          style,
          dark ? Brightness.dark : Brightness.light,
        );
        final differ = [
          for (final fact in _facts[look]!)
            if ((own[fact.path], its[fact.path])
                case ((final name, final a?), (_, final b?)) when a != b)
              (fact, [name, a, b]),
        ];
        used.addAll([for (final (fact, _) in differ) '$look: ${fact.path}']);
        // Every setting, and of the others the first, up to six in all.
        var others = 6 - differ.where((row) => row.$1.adjusts).length;
        (changes[look] ??= {})[style] = [
          for (final (fact, line) in differ)
            if (fact.adjusts || others-- > 0) line,
        ];
      }
    }
    final all = jsonDecode(File('../looks.json').readAsStringSync()) as Map;
    expect(
      [
        for (final MapEntry(key: look, value: its) in all.entries)
          if ((its as Map)['styleFonts'] case final Map fonts)
            for (final MapEntry(key: style, value: list) in fonts.entries)
              for (final font in list as List)
                if (!changes[look]![style]!.any(
                  (line) => line.last == (font as Map)['family'],
                ))
                  '$look, $style: ${(font as Map)['family']}',
      ],
      isEmpty,
      reason: 'a style names the typeface it brings among what it changes',
    );
    // What a page says of a preset is what its picture shows.
    expect(
      [
        for (final MapEntry(key: look, value: its) in changes.entries)
          for (final MapEntry(key: style, value: lines) in its.entries)
            if (lines.any((line) => line.last == 'Its own')) '$look, $style',
      ],
      isEmpty,
      reason: '"Its own" says nothing',
    );
    for (final MapEntry(key: style, value: lines)
        in changes['minimal']!.entries) {
      final theme =
          _looks['minimal']!.theme(style, Brightness.light) as MinimalThemeData;
      final MinimalComponentThemes(:card, :primaryButton) = theme.components;
      if (lines.any((line) => line.last == 'Green')) {
        final key = primaryButton!.backgroundColor!.resolve(const {})!;
        expect(
          HSVColor.fromColor(key).saturation,
          greaterThan(.3),
          reason: style,
        );
      }
      if (lines.any((line) => line.first == 'Cards' && line.last == 'Raised')) {
        expect(card?.side?.resolve(const {})?.width ?? 0, 0, reason: style);
      }
    }
    expect(
      [
        for (final MapEntry(key: look, value: facts) in _facts.entries)
          for (final fact in facts)
            if (!used.contains('$look: ${fact.path}')) '$look: ${fact.path}',
      ],
      isEmpty,
      reason: 'no preset changes these',
    );
    bool changed(String look, String setting) =>
        {
          for (final style in _looks[look]!.styles.keys)
            for (final brightness in Brightness.values)
              lookSettings[look]!.values(
                style,
                brightness: brightness,
              )[setting],
        }.length >
        1;
    expect(
      [
        for (final MapEntry(key: look, value: adjust) in lookSettings.entries)
          for (final setting in adjust.settings.all)
            if (changed(look, setting.id) &&
                !_facts[look]!.any((f) => f.adjusts && f.path == setting.id))
              '$look: ${setting.id}',
      ],
      isEmpty,
      reason: 'a preset changes these settings, and its table has no row',
    );
    expect(
      [
        for (final MapEntry(key: look, value: facts) in _facts.entries)
          for (final fact in facts)
            if (!fact.adjusts &&
                (lookSettings[look]?.settings.all ?? const []).any(
                  (setting) =>
                      setting.name.toLowerCase() == fact.name.toLowerCase(),
                ))
              '$look: ${fact.name}',
      ],
      isEmpty,
      reason: 'a row says what the setting of its name does (_Fact.setting)',
    );
    const out = String.fromEnvironment('presets');
    if (out.isNotEmpty) File(out).writeAsStringSync(jsonEncode(changes));
  });
}
