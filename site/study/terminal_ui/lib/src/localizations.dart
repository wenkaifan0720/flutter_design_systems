part of '../stint_terminal.dart';

/// Terminal speaks English, Arabic and German; its controls' Chinese and
/// Spanish are Stint's.
class _StintControls extends LocalizationsDelegate<TermLocalizations> {
  const _StintControls();
  @override
  bool isSupported(Locale locale) => ['zh', 'es'].contains(locale.languageCode);
  @override
  Future<TermLocalizations> load(Locale locale) => SynchronousFuture(
    locale.languageCode == 'zh'
        ? const _ChineseTerminal()
        : const _SpanishTerminal(),
  );
  @override
  bool shouldReload(_StintControls old) => false;
}

class _ChineseTerminal extends DefaultTermLocalizations {
  const _ChineseTerminal();
  @override
  String avatarGroupLabel(List<String> names) =>
      '${names.length} 人：${names.join('、')}';
  @override
  String removeLabel(String label) => '移除“$label”';
  @override
  String get confirmPrompt => '要继续吗？';
  @override
  String get confirmPromptLabel => '要继续吗？是或否，默认为否';
  @override
  String get cancelLabel => '取消';
  @override
  String get noLabel => '否';
  @override
  String get cancelKeyHint => 'esc 取消';
  @override
  String get closeKeyHint => 'esc 关闭';
  @override
  String get pullToRefreshLabel => '下拉刷新';
  @override
  String get releaseToRefreshLabel => '松开刷新';
  @override
  String get refreshingLabel => '正在刷新';
  @override
  String get refreshedLabel => '已刷新';
  @override
  String get loadingLabel => '正在加载';
  @override
  String get retryLabel => '重试';
  @override
  String get searchingLabel => '正在搜索';
  @override
  String get searchFailedLabel => '搜索失败';
  @override
  String get noMatchLabel => '没有匹配项';
  @override
  String get commandsLabel => '命令';
  @override
  String get commandHint => '输入命令';
  @override
  String get noCommandLabel => '没有匹配的命令';
  @override
  String get paletteKeysHint => '↑↓ 移动 · ⏎ 运行 · esc 关闭';
  @override
  String get paginationLabel => '分页';
  @override
  String get previousPageLabel => '上一页';
  @override
  String get nextPageLabel => '下一页';
  @override
  String pageLabel(int page) => '第 $page 页';
  @override
  String pagePositionLabel(int page, int count) => '第 $page 页，共 $count 页';
  @override
  String get selectPageLabel => '选择页面';
  @override
  String get browseLabel => '浏览';
  @override
  String get noFileLabel => '未选择文件';
  @override
  String get breadcrumbLabel => '导航路径';
  @override
  String sparklineLabel(String first, String last, String least, String most) =>
      '从 $first 到 $last，最低 $least，最高 $most';
  @override
  String get noValuesLabel => '没有数值';
  @override
  String stepLabel(int step, int count, String label, String state) =>
      '${RawWidgetsLocalizations.forLocale(const Locale('zh')).tourStepLabel(step, count)}，$label，$state';
  @override
  String get stepUpcomingLabel => '未开始';
  @override
  String get stepCurrentLabel => '进行中';
  @override
  String get stepDoneLabel => '已完成';
  @override
  String get stepFailedLabel => '失败';
}

class _SpanishTerminal extends DefaultTermLocalizations {
  const _SpanishTerminal();
  @override
  String avatarGroupLabel(List<String> names) =>
      '${names.length == 1 ? '1 persona' : '${names.length} personas'}: ${names.join(', ')}';
  @override
  String removeLabel(String label) => 'quitar $label';
  @override
  String get confirmPrompt => '¿continuar?';
  @override
  String get confirmPromptLabel => '¿continuar? sí o no; por defecto, no';
  @override
  String get cancelLabel => 'cancelar';
  @override
  String get noLabel => 'no';
  @override
  String get cancelKeyHint => 'esc cancelar';
  @override
  String get closeKeyHint => 'esc cerrar';
  @override
  String get pullToRefreshLabel => 'desliza para actualizar';
  @override
  String get releaseToRefreshLabel => 'suelta para actualizar';
  @override
  String get refreshingLabel => 'actualizando';
  @override
  String get refreshedLabel => 'actualizado';
  @override
  String get loadingLabel => 'cargando';
  @override
  String get retryLabel => 'reintentar';
  @override
  String get searchingLabel => 'buscando';
  @override
  String get searchFailedLabel => 'no se pudo buscar';
  @override
  String get noMatchLabel => 'sin coincidencias';
  @override
  String get commandsLabel => 'comandos';
  @override
  String get commandHint => 'escribe un comando';
  @override
  String get noCommandLabel => 'ningún comando coincide';
  @override
  String get paletteKeysHint => '↑↓ mover · ⏎ ejecutar · esc cerrar';
  @override
  String get paginationLabel => 'páginas';
  @override
  String get previousPageLabel => 'página anterior';
  @override
  String get nextPageLabel => 'página siguiente';
  @override
  String pageLabel(int page) => 'página $page';
  @override
  String pagePositionLabel(int page, int count) => 'página $page de $count';
  @override
  String get selectPageLabel => 'elegir página';
  @override
  String get browseLabel => 'explorar';
  @override
  String get noFileLabel => 'ningún archivo elegido';
  @override
  String get breadcrumbLabel => 'ruta de navegación';
  @override
  String sparklineLabel(String first, String last, String least, String most) =>
      'de $first a $last, mínimo $least, máximo $most';
  @override
  String get noValuesLabel => 'sin valores';
  @override
  String stepLabel(int step, int count, String label, String state) =>
      '${RawWidgetsLocalizations.forLocale(const Locale('es')).tourStepLabel(step, count)}, $label, $state';
  @override
  String get stepUpcomingLabel => 'pendiente';
  @override
  String get stepCurrentLabel => 'en curso';
  @override
  String get stepDoneLabel => 'completada';
  @override
  String get stepFailedLabel => 'fallida';
}
