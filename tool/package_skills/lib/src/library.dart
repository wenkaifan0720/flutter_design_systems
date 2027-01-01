import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/file_system/overlay_file_system.dart';
import 'package:analyzer/file_system/physical_file_system.dart';
import 'package:path/path.dart' as p;

import 'comments.dart';
import 'workspace.dart';

/// What the documentation says of parameters by name: its own words in place of
/// a comment, and those for what no comment explains, a function's.
typedef ParameterNotes = ({
  Map<String, String> own,
  Map<String, String> functions,
});

/// A package's public names, as the analyzer resolves them.
class PackageLibrary {
  PackageLibrary._(
    this.package,
    this._docsPackages,
    this._folder,
    this._files,
    this._contexts,
  );

  /// Opens [package] of [workspace].
  static Future<PackageLibrary> open(
    Workspace workspace,
    String package,
  ) async {
    final folder = p.join(workspace.root, 'packages', package);
    final files = OverlayResourceProvider(PhysicalResourceProvider.INSTANCE);
    final contexts = AnalysisContextCollection(
      includedPaths: [folder],
      resourceProvider: files,
      sdkPath: workspace.dartSdk,
    );
    final library = PackageLibrary._(
      package,
      workspace.docsPackages,
      folder,
      files,
      contexts,
    );
    final result = await contexts
        .contextFor(folder)
        .currentSession
        .getLibraryByUri('package:$package/$package.dart');
    if (result is! LibraryElementResult) {
      throw StateError('$package does not resolve: $result');
    }
    library._names = result.element.exportNamespace.definedNames2;
    final widgets = await contexts
        .contextFor(folder)
        .currentSession
        .getLibraryByUri('package:flutter/widgets.dart');
    if (widgets is! LibraryElementResult) {
      throw StateError("Flutter's widgets do not resolve: $widgets");
    }
    library._widgets = widgets.element.exportNamespace.definedNames2;
    final core = await contexts
        .contextFor(folder)
        .currentSession
        .getLibraryByUri('package:ui_core/ui_core.dart');
    if (core is! LibraryElementResult) {
      throw StateError('ui_core does not resolve: $core');
    }
    library._core = core.element.exportNamespace.definedNames2;
    return library;
  }

  /// The package.
  final String package;

  final Set<String> _docsPackages;
  final String _folder;
  final OverlayResourceProvider _files;
  final AnalysisContextCollection _contexts;
  late final Map<String, Element> _names;
  late final Map<String, Element> _widgets;
  late final Map<String, Element> _core;
  int _count = 0;

  /// What the package calls [name], or null.
  Element? operator [](String name) => _names[name];

  /// Whether [name], the package's, Flutter's or ui_core's, or one of its
  /// constructors and static functions, takes a parameter called [parameter].
  bool takes(String name, String parameter) {
    final element = this[name] ?? _widgets[name] ?? _core[name];
    return [
      if (element is TopLevelFunctionElement) element,
      if (element is InterfaceElement) ...[
        ...element.constructors.where(_isPublic),
        ...element.methods.where((m) => m.isStatic && _isPublic(m)),
      ],
    ].any((maker) => maker.formalParameters.any((q) => q.name == parameter));
  }

  /// The class of the value that [type] has as [field], or null.
  String? classOf(String type, String field) => switch (this[type]) {
    final InterfaceElement element =>
      element.getGetter(field)?.returnType.element?.name,
    _ => null,
  };

  /// What [name] takes: the arguments written without a name, the named ones it
  /// needs, and the others.
  (List<String> first, List<String> needs, List<String> takes) parameters(
    String name,
  ) {
    final [type, ...rest] = name.split('.');
    final element = this[type];
    final maker = switch (element) {
      TopLevelFunctionElement() => element,
      InterfaceElement() when rest.isNotEmpty => namedMember(
        element,
        rest.single,
      ),
      InterfaceElement() =>
        element.constructors.where(_isPublic).firstOrNull ??
            element.methods.where(_shows).firstOrNull,
      _ => null,
    };
    if (maker == null) return (const [], const [], const []);
    const everywhere = {'focusNode', 'autofocus', 'semanticLabel'};
    final all = [
      for (final q in _shown(maker))
        if (!everywhere.contains(q.name)) q,
    ];
    return (
      [
        for (final q in all)
          if (q.isPositional) q.name!,
      ],
      [
        for (final q in all)
          if (q.isNamed && q.isRequired) q.name!,
      ],
      [
        for (final q in all)
          if (q.isNamed && !q.isRequired) q.name!,
      ],
    );
  }

  /// The errors in [code], read as a file of the package's tests. Nothing is
  /// written to disk.
  ///
  /// Code may use a package that only the documentation has, such as a text
  /// editor. The documentation compiles it; here its errors are those in the
  /// names of this package, which start with [prefix], and of ui_core.
  Future<List<CodeError>> errors(String code, {required String prefix}) async {
    final path = p.join(_folder, 'test', 'skill_code_${_count++}.dart');
    _files.setOverlay(path, content: code, modificationStamp: _count);
    final context = _contexts.contextFor(_folder)..changeFile(path);
    await context.applyPendingFileChanges();
    final result = await context.currentSession.getResolvedUnit(path);
    if (result is! ResolvedUnitResult) {
      throw StateError('The code does not resolve: $result');
    }
    final errors = [
      for (final diagnostic in result.diagnostics)
        CodeError(
          diagnostic.diagnosticCode.lowerCaseName,
          diagnostic.message,
          result.lineInfo.getLocation(diagnostic.offset).lineNumber,
          diagnostic.severity.name.toLowerCase() == 'error',
        ),
    ];
    // Whether it is that the workspace lacks a package the documentation has.
    bool lacks(CodeError error) =>
        error.code == 'uri_does_not_exist' &&
        _docsPackages.contains(
          RegExp(r'package:(\w+)/').firstMatch(error.message)?[1],
        );
    if (!errors.any(lacks)) return errors;
    final own = RegExp("'(?:show)?(?:$prefix|Raw)[A-Z]");
    return [
      for (final error in errors)
        if (const {
              'undefined_named_parameter',
              'missing_required_argument',
              'uri_does_not_exist',
            }.contains(error.code) ||
            own.hasMatch(error.message))
          if (!lacks(error)) error,
    ];
  }

  /// [name] as a reference entry: how it is made, with every parameter, and
  /// what it is where it has to be [introduced]. [notes] are what the
  /// documentation says of some parameters.
  String describe(
    String name, {
    ParameterNotes notes = (own: const {}, functions: const {}),
    bool introduced = false,
  }) {
    final [type, ...rest] = name.split('.');
    final element = this[type];
    if (element == null) throw StateError('$package has no $type');
    if (element is TopLevelFunctionElement) {
      return _signature(element, element.name!, notes);
    }
    if (element is EnumElement) return _enumLine(element);
    if (element is! InterfaceElement) return '`$type`';
    if (rest.isNotEmpty) {
      final maker = namedMember(element, rest.single);
      if (maker == null) throw StateError('$type has no ${rest.single}');
      return _signature(maker, name, notes);
    }
    final makers = [
      if (element is! ClassElement || !element.isAbstract)
        ...element.constructors.where(_isPublic),
    ];
    final show = element.methods.where(_shows);
    final out = StringBuffer();
    Map<String, FormalParameterElement>? first;
    var held = const <String>[];
    for (final maker in makers) {
      final typed = _typed(element);
      final called = maker.name == 'new' ? typed : '$typed.${maker.name}';
      final named = {for (final q in _shown(maker)) q.name!: q};
      if (first == null) {
        first = named;
        held = _asserts(maker);
        out.writeln(
          _signature(
            maker,
            called,
            notes,
            about: introduced ? firstSentence(element) : '',
          ),
        );
      } else {
        final before = first;
        final more = [
          for (final MapEntry(key: name, value: q) in named.entries)
            if (!before.containsKey(name)) q,
        ];
        final needed = [
          for (final MapEntry(key: name, value: q) in named.entries)
            if (q.isRequiredNamed && before[name]?.isRequiredNamed == false)
              name,
        ];
        final less = before.keys.where((name) => !named.containsKey(name));
        final asserts = _asserts(maker).where((a) => !held.contains(a));
        out.writeln(
          [
            '`$called(…)`: ${firstSentence(maker)}',
            if (more.isNotEmpty)
              'Also takes ${more.map((q) => '`${_short(q)}`').join(', ')}.',
            if (needed.isNotEmpty)
              'Needs ${needed.map((n) => '`$n`').join(', ')}.',
            if (less.isNotEmpty)
              'Without ${less.map((n) => '`$n`').join(', ')}.',
            if (asserts.isNotEmpty) _held(asserts),
          ].join(' ').replaceAll('  ', ' '),
        );
      }
      out.writeln();
    }
    for (final method in show) {
      out
        ..writeln(_signature(method, '$type.${method.name}', notes))
        ..writeln();
    }
    return out.toString().trim();
  }

  /// How the theme [theme] hands out a [type], one for each number, as
  /// `hue(i)`; null where an app makes its own.
  String? handedOut(String type, String theme) {
    if (this[theme] case final InterfaceElement element) {
      for (final method in element.methods) {
        if (!method.isStatic &&
            _isPublic(method) &&
            method.returnType.element == this[type] &&
            method.formalParameters.length == 1 &&
            method.formalParameters.single.type.isDartCoreInt) {
          return '${method.name}(i)';
        }
      }
    }
    return null;
  }

  /// The classes of the look and of ui_core that [names] take as parameters, and
  /// the look's own in [code], each once, without the [except]ed.
  List<String> related(
    Iterable<String> names, {
    required String prefix,
    String code = '',
    Set<String> except = const {},
  }) {
    final found = <String>{};
    void take(DartType type) {
      if (type is InterfaceType) {
        final name = type.element.name!;
        if (name.startsWith(prefix) || name.startsWith('Raw')) found.add(name);
        type.typeArguments.forEach(take);
      } else if (type is FunctionType) {
        take(type.returnType);
        for (final q in type.formalParameters) {
          take(q.type);
        }
      }
    }

    for (final name in names) {
      final [type, ...rest] = name.split('.');
      final element = this[type];
      final makers = <ExecutableElement>[
        if (element is TopLevelFunctionElement) element,
        if (element is InterfaceElement && rest.isEmpty) ...[
          ...element.constructors.where(_isPublic),
          ...element.methods.where(_shows),
        ],
        if (element is InterfaceElement && rest.isNotEmpty)
          ?element.getMethod(rest.single),
      ];
      for (final maker in makers) {
        _shown(maker).map((q) => q.type).forEach(take);
      }
    }
    for (final match in RegExp('\\b$prefix\\w+').allMatches(code)) {
      found.add(match[0]!);
    }
    return [
      for (final name in found)
        if (!except.contains(name) &&
            !names.any((n) => n.split('.').first == name) &&
            _usable(this[name]))
          name,
    ]..sort();
  }

  static bool _usable(Element? element) =>
      element != null &&
      _isPublic(element) &&
      (element is EnumElement ||
          element is TopLevelFunctionElement ||
          element is ClassElement &&
              (!element.isAbstract || element.methods.any(_shows)));

  // Whether [method] opens what its class makes, as `FrostedDialog.show`.
  static bool _shows(MethodElement method) =>
      method.isStatic && method.name!.startsWith('show') && _isPublic(method);

  /// The public values of [name], each with the first sentence written of it:
  /// those of the class itself where [reach], the way code gets to one, names
  /// the class (`FrostedSpacing.s16`), and an object's otherwise
  /// (`theme.colorScheme.outline`).
  List<(String name, String about)> values(String name, String reach) {
    final element = this[name];
    if (element is EnumElement) {
      return [
        for (final value in element.constants)
          if (_isPublic(value)) (value.name!, firstSentence(value)),
      ];
    }
    if (element is! InterfaceElement) {
      throw StateError('$package has no $name to list');
    }
    final statics = RegExp('\\b$name\\.').hasMatch(reach);
    final getters = [
      for (final getter in element.getters)
        if (getter.isStatic == statics && _listed(getter)) getter,
    ];
    return [
      for (final getter in getters)
        (
          getter.name!,
          firstSentence(
            getter.documentationComment == null ? getter.variable : getter,
          ),
        ),
      for (final method in element.methods)
        if (method.isStatic == statics && _isPublic(method))
          if (statics || _measures(method))
            (
              '${method.name}(${[for (final q in method.formalParameters)
                if (q.isPositional) q.name].join(', ')})',
              firstSentence(method),
            ),
    ];
  }

  // Whether an object's [method] gives a length or a number of something, as a
  // grid's `cols(12)`.
  static bool _measures(MethodElement method) =>
      !method.isOperator &&
      method.formalParameters.every(
        (q) =>
            q.type.isDartCoreNum ||
            q.type.isDartCoreInt ||
            q.type.isDartCoreDouble,
      ) &&
      method.formalParameters.isNotEmpty &&
      (method.returnType.isDartCoreInt || method.returnType.isDartCoreDouble);

  // Whether [element] is there for an app: neither private, nor deprecated, nor
  // marked `@internal`.
  static bool _isPublic(Element element) =>
      !element.name!.startsWith('_') &&
      element.metadata.annotations.every(
        (a) => !a.isDeprecated && !a.isInternal,
      );

  static bool _listed(GetterElement getter) =>
      _isPublic(getter) &&
      getter.returnType.element?.name != 'Map' &&
      !const {'hashCode', 'runtimeType'}.contains(getter.name);

  // Parameters every part has and no screen needs explained. A style that is one of a few, an enum's, is a choice of
  // the part's own, and one that is required is most of what the part is.
  static const _common = {'key', 'style', 'restorationId'};

  static List<FormalParameterElement> _shown(ExecutableElement element) => [
    for (final parameter in element.formalParameters)
      if ((!_common.contains(parameter.name) ||
              parameter.isRequired ||
              parameter.type.element is EnumElement) &&
          _isPublic(parameter) &&
          _isPublic(documentedBy(parameter) ?? parameter))
        parameter,
  ];

  static String _typed(InterfaceElement element) {
    final types = element.typeParameters.map((t) => t.name).join(', ');
    return types.isEmpty ? element.name! : '${element.name}<$types>';
  }

  String _signature(
    ExecutableElement element,
    String called,
    ParameterNotes notes, {
    String about = '',
  }) {
    final positional = [
      for (final q in _shown(element))
        if (q.isPositional) q.name,
    ].join(', ');
    final returns = element is ConstructorElement
        ? ''
        : ' gives `${_type(element.returnType)}`';
    final generic = element is ConstructorElement
        ? ''
        : element.typeParameters.isEmpty
        ? ''
        : '<${element.typeParameters.map((t) => t.name).join(', ')}>';
    final said = element is ConstructorElement ? about : firstSentence(element);
    final asserts = _asserts(element);
    final own = <String>[];
    // What another class explains, by the name of that class.
    final alike = <String, List<String>>{};
    for (final q in _shown(element)) {
      final note = _note(q, notes, said: said);
      if (_alike(q, note) case final type?) {
        (alike[type] ??= []).add('`${q.name}`');
      } else {
        own.add('- `${_short(q)}`${note.isEmpty ? '' : ': $note'}');
      }
    }
    return [
      '`$called$generic($positional${_shown(element).any((q) => q.isNamed)
              ? positional.isEmpty
                    ? '…'
                    : ', …'
              : ''})`'
          '$returns${said.isEmpty ? '' : ': $said'}',
      '',
      ...own,
      for (final MapEntry(key: type, value: names) in alike.entries)
        '- As in `$type`: ${names.join(', ')}.',
      if (asserts.isNotEmpty) '\n${_held(asserts)}',
    ].join('\n').trim();
  }

  /// What the asserts of [maker] hold its parameters to, as code. An assert on
  /// something else, such as where the widget stands, gives its message instead.
  static List<String> _asserts(ExecutableElement maker) {
    final library = maker.session?.getParsedLibraryByElement(maker.library);
    if (library is! ParsedLibraryResult) return const [];
    final node = library.getFragmentDeclaration(maker.firstFragment)?.node;
    final body = switch (node) {
      ConstructorDeclaration() => node.body,
      MethodDeclaration() => node.body,
      FunctionDeclaration() => node.functionExpression.body,
      _ => null,
    };
    final parameters = {for (final q in maker.formalParameters) q.name};
    return [
      for (final Assertion assertion in [
        if (node is ConstructorDeclaration)
          ...node.initializers.whereType<AssertInitializer>(),
        if (body is BlockFunctionBody)
          ...body.block.statements.whereType<AssertStatement>(),
      ])
        if (_named
            .allMatches('${assertion.condition}')
            .every((name) => parameters.contains(name[0])))
          '`${assertion.condition}`'
        else if (assertion.message case StringLiteral(stringValue: final said?))
          said.replaceFirst(RegExp(r'\.$'), ''),
    ];
  }

  // The names a condition starts from: `value` in `value.length > 0`.
  static final _named = RegExp(
    r'(?<![.\w$])(?!(?:null|true|false|is|const)\b)[A-Za-z_$][\w$]*',
  );

  static String _held(Iterable<String> asserts) {
    final code = asserts.where((a) => a.startsWith('`'));
    return [
      if (code.isNotEmpty) 'Has to be true: ${code.join('; ')}.',
      for (final said in asserts)
        if (!said.startsWith('`')) '$said.',
    ].join(' ');
  }

  static String _short(FormalParameterElement q) {
    final value = q.defaultValueCode;
    return [
      if (q.isRequiredNamed) 'required ',
      _type(q.type),
      ' ',
      q.name,
      if (value != null &&
          value != 'null' &&
          value.length <= 48 &&
          !RegExp(r'\b_').hasMatch(value))
        ' = $value',
    ].join();
  }

  /// What [parameter] is for: in the documentation's words, those of its own
  /// comment, or a sentence on it in the comment of what takes it. Nothing where
  /// that is only what is [said] of the whole.
  static String _note(
    FormalParameterElement parameter,
    ParameterNotes notes, {
    String said = '',
  }) {
    final name = parameter.name!;
    final maker = parameter.enclosingElement;
    String mentioned(Element element) => sentenceOn(
      element,
      name,
      others: [
        for (final q in (maker! as ExecutableElement).formalParameters)
          if (q.name != name) q.name!,
      ],
    );
    final words = [
      notes.own[name] ?? '',
      firstSentence(documentedBy(parameter)),
      notes.functions[name] ?? '',
      if (maker is ExecutableElement) mentioned(maker),
      if (maker is ConstructorElement) mentioned(maker.enclosingElement),
      _everywhere[name] ?? '',
    ];
    return words.firstWhere((w) => w.isNotEmpty && w != said, orElse: () => '');
  }

  // Parameters that mean the same wherever they are.
  static const _everywhere = {
    'context': 'A context inside the app.',
    'focusNode': 'The focus node; null uses its own.',
    'autofocus': 'Whether it gets the focus when it first appears.',
    'onFieldSubmitted': 'Called with the text at Enter.',
    'semanticLabel': 'The name for a screen reader.',
    'initialValue': 'The value at first.',
    'initialMonth': 'The month that is shown at first.',
    'initialDate': 'The day that is chosen at first.',
    'firstDate': 'The first day that can be chosen.',
    'lastDate': 'The last day that can be chosen.',
    'currentDate': "Today; null takes the device's date.",
    'selectableDayPredicate': 'Whether a day can be chosen; null allows all.',
    'expanded': 'What is open at first.',
    'rowKey': 'What tells a row from the others; null takes the row itself.',
    'dialogFrom':
        'The width of the window from which it is in the middle; null keeps it '
        'at the bottom.',
    'builder': 'Builds what it shows.',
    'footerBuilder': 'Builds what stays below the content.',
    'title': 'The title.',
    'message': 'The text below the title.',
    'actions': 'The actions.',
    'confirmLabel': 'The label of the confirming button.',
    'cancelLabel': 'The label of the button that cancels.',
    'isDestructiveAction': 'Whether it deletes something, which makes it red.',
    'barrierDismissible': 'Whether a press outside closes it.',
    'isAlert': 'Whether a screen reader reads it as a warning.',
    'useRootNavigator': 'Whether it is over the whole app, not only over the nearest navigator.',
  };

  /// The class where [parameter] is the same: the one its [note] points to, or
  /// where it has none, Flutter's `WidgetsApp` for an app and the field that a
  /// form field shows.
  String? _alike(FormalParameterElement parameter, String note) {
    final name = parameter.name!;
    if (RegExp(r'^As `(\w+)\.(\w+)`\.$').firstMatch(note) case final match?) {
      return match[2] == name ? match[1] : null;
    }
    if (note.isNotEmpty || parameter.isRequired) return null;
    final type = parameter.enclosingElement?.enclosingElement?.name ?? '';
    final other = type.endsWith('App')
        ? 'WidgetsApp'
        : type.endsWith('FormField')
        ? type.replaceFirst(RegExp(r'FormField$'), 'Field')
        : null;
    return other != null && takes(other, name) ? other : null;
  }

  static String _type(DartType type) {
    final alias = type.alias;
    if (alias == null) return type.getDisplayString();
    final arguments = alias.typeArguments.map(_type).join(', ');
    final suffix = type.getDisplayString().endsWith('?') ? '?' : '';
    return '${alias.element.name}${arguments.isEmpty ? '' : '<$arguments>'}$suffix';
  }

  static String _enumLine(EnumElement element) =>
      '`${element.name}`: '
      '${element.constants.where(_isPublic).map((c) => '`${c.name}`').join(', ')}';
}

/// One thing the analyzer says of a piece of code.
class CodeError {
  /// [message], filed under [code], at [line].
  const CodeError(this.code, this.message, this.line, this.isError);

  /// The analyzer's name for it, such as undefined_named_parameter.
  final String code;

  /// What is wrong.
  final String message;

  /// The line, from 1.
  final int line;

  /// Whether it is an error, not a warning or a hint.
  final bool isError;

  /// Whether the code uses a name that does not exist.
  bool get isUnknownName =>
      code.startsWith('undefined_') ||
      code.contains('_undefined_') ||
      const {
        'not_a_type',
        'creation_with_non_type',
        'const_with_non_type',
        'new_with_non_type',
        'non_type_as_type_argument',
        'uri_does_not_exist',
        'invocation_of_non_function',
        'extra_positional_arguments',
        'extra_positional_arguments_could_be_named',
      }.contains(code);

  @override
  String toString() => 'line $line: $message ($code)';
}
