import '../../core/utils/chapter_patterns.dart';
import '../import/markdown_text.dart';

/// 从一份大纲文档里解析出来的一章。
///
/// 只保留「能落进章纲」的字段，解析不出来的自由文字会被塞进 [note]，
/// 导入时不会丢信息。
class OutlineChapterDraft {
  const OutlineChapterDraft({
    this.number,
    this.title = '',
    this.goal = '',
    this.conflict = '',
    this.hook = '',
    this.payoff = '',
    this.pov = '',
    this.summary = '',
    this.note = '',
    this.wordBudget = 0,
  });

  /// 文档里显式写的章号（第 12 章 → 12）；没写时为空，按出现顺序对齐
  final int? number;
  final String title;
  final String goal;
  final String conflict;
  final String hook;
  final String payoff;
  final String pov;
  final String summary;
  final String note;
  final int wordBudget;

  String get displayTitle {
    if (title.trim().isNotEmpty) return title.trim();
    if (number != null) return '第 $number 章';
    return '未命名章节';
  }

  /// 除了标题以外还有没有实质内容
  bool get hasContent =>
      goal.trim().isNotEmpty ||
      conflict.trim().isNotEmpty ||
      hook.trim().isNotEmpty ||
      payoff.trim().isNotEmpty ||
      summary.trim().isNotEmpty ||
      note.trim().isNotEmpty;

  OutlineChapterDraft copyWith({String? title}) => OutlineChapterDraft(
        number: number,
        title: title ?? this.title,
        goal: goal,
        conflict: conflict,
        hook: hook,
        payoff: payoff,
        pov: pov,
        summary: summary,
        note: note,
        wordBudget: wordBudget,
      );
}

/// 一次解析的结果。
class OutlineParseResult {
  const OutlineParseResult({
    this.chapters = const [],
    this.preamble = '',
    this.warnings = const [],
  });

  final List<OutlineChapterDraft> chapters;

  /// 第一个章节标题之前的文字（书名、总简介之类），导入时可并进首章笔记
  final String preamble;

  /// 需要提示作者的东西：没归章的文字、重复章号……
  final List<String> warnings;

  bool get isEmpty => chapters.isEmpty;

  /// 有实质内容的章数（只写标题的不算）
  int get detailedCount => chapters.where((c) => c.hasContent).length;
}

/// 大纲文档解析器：把「作者本来写在 Word / Markdown 里的那份大纲」变成章纲草稿。
///
/// 支持的写法（混着写也行）：
/// - 章节标题：`第12章 雪夜`、`## 第 12 章 雪夜`、`Chapter 12 Snow`、`12. 雪夜`、
///   `序章`/`楔子`/`番外`
/// - 字段行：`目标：……`、`冲突: ……`、`钩子：……`、`伏笔：……`、`字数：2200`
///   （中英文冒号都行，前面带 `-`/`*`/`**` 也认）
/// - 字段续行：缩进的行会接在上一个字段后面
/// - Markdown 表格：`| 章 | 标题 | 目标 | 冲突 | 字数 |` 一行一章
/// - 其余文字进这一章的笔记，不会丢
abstract final class OutlineParser {
  static const Map<String, _Field> _fieldAliases = {
    '目标': _Field.goal,
    '本章目标': _Field.goal,
    '目的': _Field.goal,
    '主线': _Field.goal,
    '主旨': _Field.goal,
    '剧情': _Field.goal,
    'goal': _Field.goal,
    'aim': _Field.goal,
    '冲突': _Field.conflict,
    '矛盾': _Field.conflict,
    '阻碍': _Field.conflict,
    '困难': _Field.conflict,
    '危机': _Field.conflict,
    'conflict': _Field.conflict,
    '钩子': _Field.hook,
    '悬念': _Field.hook,
    '章末钩子': _Field.hook,
    '断章': _Field.hook,
    '爽点': _Field.hook,
    '结尾': _Field.hook,
    'hook': _Field.hook,
    'cliffhanger': _Field.hook,
    'twist': _Field.hook,
    '伏笔': _Field.payoff,
    '回收': _Field.payoff,
    '兑现': _Field.payoff,
    '呼应': _Field.payoff,
    'payoff': _Field.payoff,
    'foreshadow': _Field.payoff,
    '视角': _Field.pov,
    '视点': _Field.pov,
    'pov': _Field.pov,
    '字数': _Field.budget,
    '预算': _Field.budget,
    '字数预算': _Field.budget,
    '篇幅': _Field.budget,
    '目标字数': _Field.budget,
    'wordcount': _Field.budget,
    'words': _Field.budget,
    'length': _Field.budget,
    '概要': _Field.summary,
    '简介': _Field.summary,
    '梗概': _Field.summary,
    '摘要': _Field.summary,
    '小结': _Field.summary,
    'summary': _Field.summary,
    'synopsis': _Field.summary,
    'brief': _Field.summary,
    '备注': _Field.note,
    '笔记': _Field.note,
    '说明': _Field.note,
    '其他': _Field.note,
    'note': _Field.note,
    'notes': _Field.note,
    'remark': _Field.note,
  };

  static final RegExp _mdHeading = RegExp(r'^(#{1,6})\s+(.*)$');
  static final RegExp _enChapter = RegExp(
    r'^(?:chapter|ch\.?|part)\s*([0-9]{1,4})(?:[\s:：.\-—]+(.*))?$',
    caseSensitive: false,
  );
  static final RegExp _specialChapter =
      RegExp(r'^(序章|序言|序|楔子|引子|终章|尾声|后记|番外|外传)(?:[\s　:：、.．\-—]+(.*))?$');
  static final RegExp _numberedItem =
      RegExp(r'^([0-9]{1,4})[.、．)）]\s+(.{1,60})$');
  static final RegExp _tableSeparator = RegExp(r'^:?-{2,}:?$');
  static const List<String> _defaultHeaderCells = [
    '章',
    '标题',
    '目标',
    '冲突',
    '钩子',
    '字数',
    '概要',
    '备注',
  ];

  /// 解析整份文档。空文档返回空结果（不抛异常，UI 自己提示）。
  static OutlineParseResult parse(String raw) {
    final text = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    if (text.trim().isEmpty) return const OutlineParseResult();

    final lines = text.split('\n');
    final builders = <_Builder>[];
    final warnings = <String>[];
    final preambleLines = <String>[];
    _Builder? current;
    _Field? lastField;
    var seenHeading = false;

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final trimmed = line.trim();
      final lineNo = i + 1;

      if (trimmed.isEmpty) {
        lastField = null;
        continue;
      }

      // 表格块
      if (_isTableRow(trimmed)) {
        final block = <String>[];
        while (i < lines.length && _isTableRow(lines[i].trim())) {
          block.add(lines[i].trim());
          i++;
        }
        i--; // 外层 for 还会 +1
        final drafts = _parseTable(block, lineNo, warnings);
        for (final draft in drafts) {
          builders.add(_Builder.fromDraft(draft));
        }
        current = builders.isEmpty ? current : builders.last;
        lastField = null;
        seenHeading = true;
        continue;
      }

      final heading = _parseHeading(trimmed);
      if (heading != null) {
        current = _Builder(number: heading.number, title: heading.title);
        builders.add(current);
        lastField = null;
        seenHeading = true;
        continue;
      }

      // 「第一卷」这类卷标题：不建章节，也不当正文
      if (volumeHeadingPattern.hasMatch(_stripHeading(trimmed))) {
        lastField = null;
        continue;
      }

      final fieldLine = _parseField(trimmed);
      if (fieldLine != null) {
        if (current == null) {
          if (!seenHeading) {
            // 整份文档没写章节标题、直接上字段：当作第一章
            current = _Builder();
            builders.add(current);
          } else {
            warnings.add('第 $lineNo 行「${_short(trimmed)}」没有所属章节，已忽略');
            continue;
          }
        }
        current.set(fieldLine.field, fieldLine.value);
        lastField = fieldLine.value.isEmpty ? fieldLine.field : fieldLine.field;
        continue;
      }

      if (current == null) {
        preambleLines.add(trimmed);
        continue;
      }

      // 缩进的行跟着上一个字段走；否则进笔记
      final indented = line.isNotEmpty &&
          (line.startsWith(' ') ||
              line.startsWith('\t') ||
              line.startsWith('　'));
      if (lastField != null && indented) {
        current.append(lastField, trimmed);
      } else {
        current.appendNote(trimmed);
        lastField = null;
      }
    }

    // 收集时不能判断重复章号，这里补一条提示
    final numbers = <int>{};
    for (final b in builders) {
      final n = b.number;
      if (n == null) continue;
      if (!numbers.add(n)) warnings.add('第 $n 章在文档里出现了不止一次');
    }

    final chapters = builders
        .map((b) => b.build())
        .where((d) =>
            d.title.trim().isNotEmpty || d.number != null || d.hasContent)
        .toList();

    return OutlineParseResult(
      chapters: chapters,
      preamble: preambleLines.join('\n').trim(),
      warnings: warnings,
    );
  }

  // ── 章节标题 ─────────────────────────────────────────────

  static _Heading? _parseHeading(String line) {
    var text = line;
    var level = 0;
    final md = _mdHeading.firstMatch(text);
    if (md != null) {
      level = md.group(1)!.length;
      text = md.group(2)!.trim();
    }
    text = MarkdownText.toPlain(text).trim();
    if (text.isEmpty) return null;

    // 卷/部/篇、Part：不是章节
    if (volumeHeadingPattern.hasMatch(text)) return null;

    final cn = chapterHeadingPattern.firstMatch(text);
    if (cn != null) {
      final rawNumber = cn.group(1)!;
      final number = chapterNumberFromText(rawNumber);
      if (number != null && number > 0) {
        return _Heading(number: number, title: (cn.group(2) ?? '').trim());
      }
    }

    final en = _enChapter.firstMatch(text);
    if (en != null) {
      // Part 3 当卷处理
      if (text.toLowerCase().startsWith('part')) return null;
      final number = int.tryParse(en.group(1)!);
      if (number != null && number > 0) {
        return _Heading(number: number, title: (en.group(2) ?? '').trim());
      }
    }

    final special = _specialChapter.firstMatch(text);
    if (special != null) {
      return _Heading(number: null, title: text);
    }

    final item = _numberedItem.firstMatch(text);
    if (item != null) {
      final number = int.tryParse(item.group(1)!);
      if (number != null && number > 0) {
        return _Heading(number: number, title: item.group(2)!.trim());
      }
    }

    // 其余 Markdown 标题：# 书名 / ## 第 1 卷 之类已排除，剩下的当章节名
    if (level >= 1) return _Heading(number: null, title: text);
    return null;
  }

  static String _stripHeading(String text) =>
      text.replaceFirst(_mdHeading, '').trim();

  // ── 字段行 ───────────────────────────────────────────────

  static _FieldLine? _parseField(String line) {
    var text = line.replaceFirst(RegExp(r'^[-*+•]\s+'), '');
    text = text.replaceAll('**', '').replaceAll('__', '').replaceAll('`', '');
    final match = RegExp(r'^([^:：]{1,12})[:：]\s*(.*)$').firstMatch(text);
    if (match == null) return null;
    final key = _normalizeKey(match.group(1)!);
    final field = _fieldAliases[key];
    if (field == null) return null;
    return _FieldLine(field, match.group(2)!.trim());
  }

  static String _normalizeKey(String raw) =>
      raw.toLowerCase().replaceAll(RegExp(r'[\s\u3000（）()\[\]【】]'), '').trim();

  // ── 表格 ─────────────────────────────────────────────────

  static bool _isTableRow(String line) =>
      line.startsWith('|') && line.length > 2 && line.contains('|', 1);

  static List<OutlineChapterDraft> _parseTable(
    List<String> rows,
    int lineNo,
    List<String> warnings,
  ) {
    final cells = rows.map(_splitRow).toList();
    if (cells.length < 2) return const [];

    var headerIndex = 0;
    var hasHeader = false;
    // 头行：包含已知列名才认；否则视为无表头的「章 | 标题 | 目标 | 冲突 | 钩子」简表
    for (var i = 0; i < cells.length && i < 3; i++) {
      if (cells[i].any(_isHeaderCell) &&
          !cells[i].every((c) => RegExp(r'^[0-9]+$').hasMatch(c))) {
        headerIndex = i;
        hasHeader = true;
        break;
      }
    }
    // 没表头时按固定列序理解（Word 里画的大纲表通常没有表头行）
    final headerCells =
        hasHeader ? _splitRow(rows[headerIndex]) : _defaultHeaderCells;
    final header = headerCells.map(_columnKind).toList();

    final drafts = <OutlineChapterDraft>[];
    for (var i = hasHeader ? headerIndex + 1 : 0; i < cells.length; i++) {
      final row = cells[i];
      if (row.every((c) => _tableSeparator.hasMatch(c.trim()))) continue;
      if (row.every((c) => c.trim().isEmpty)) continue;

      int? number;
      var title = '';
      final fields = <_Field, String>{};
      for (var c = 0; c < row.length; c++) {
        final value = row[c].trim();
        if (value.isEmpty) continue;
        final kind = c < header.length ? header[c] : null;
        switch (kind) {
          case _Column.number:
            number = _parseNumberCell(value);
          case _Column.title:
            title = title.isEmpty ? value : '$title $value';
          case _Column.field:
            final field = _fieldAliases[_normalizeKey(headerCells[c])];
            if (field != null) fields[field] = value;
          case _Column.ignore || null:
            break;
        }
      }
      if (number == null && title.isEmpty && fields.isEmpty) continue;
      drafts.add(
        OutlineChapterDraft(
          number: number,
          title: title,
          goal: fields[_Field.goal] ?? '',
          conflict: fields[_Field.conflict] ?? '',
          hook: fields[_Field.hook] ?? '',
          payoff: fields[_Field.payoff] ?? '',
          pov: fields[_Field.pov] ?? '',
          summary: fields[_Field.summary] ?? '',
          note: fields[_Field.note] ?? '',
          wordBudget: _parseBudget(fields[_Field.budget] ?? ''),
        ),
      );
    }
    if (drafts.isEmpty) {
      warnings.add(
        '第 $lineNo 行起的表格没解析出章节（表头可含「章 / 标题 / 目标」；'
        '没有表头时按 章|标题|目标|冲突|钩子|字数|概要|备注 的列序读）',
      );
    }
    return drafts;
  }

  /// 只有真正的「列名」才算表头：数据行里的普通文字（人名、句子）不算，
  /// 否则整张没有表头的表会把自己的第一行数据当成表头吃掉。
  static bool _isHeaderCell(String cell) {
    final kind = _columnKind(cell);
    return kind == _Column.number ||
        kind == _Column.title ||
        kind == _Column.field;
  }

  static List<String> _splitRow(String line) {
    var text = line.trim();
    if (text.startsWith('|')) text = text.substring(1);
    if (text.endsWith('|')) text = text.substring(0, text.length - 1);
    return text.split('|').map((c) => c.trim()).toList();
  }

  static _Column? _columnKind(String cell) {
    final key = _normalizeKey(cell);
    if (key.isEmpty) return null;
    const numberKeys = {
      '章',
      '章号',
      '序号',
      '章节',
      '章节号',
      'chapter',
      'no',
      'no.',
      'number',
      '#'
    };
    const titleKeys = {'标题', '章名', '章标题', '名称', '题目', 'title', 'name'};
    if (numberKeys.contains(key)) return _Column.number;
    if (titleKeys.contains(key)) return _Column.title;
    if (_fieldAliases.containsKey(key)) return _Column.field;
    return _Column.ignore;
  }

  static int? _parseNumberCell(String value) {
    final cn = chapterHeadingPattern.firstMatch(value);
    if (cn != null) {
      return chapterNumberFromText(cn.group(1)!);
    }
    final digits = RegExp(r'^[0-9]{1,4}$').firstMatch(value.trim());
    if (digits != null) return int.tryParse(value.trim());
    return null;
  }

  static int _parseBudget(String raw) {
    final match = RegExp(r'([0-9]+(?:\.[0-9]+)?)\s*([kK千])?').firstMatch(raw);
    if (match == null) return 0;
    final value = double.tryParse(match.group(1)!) ?? 0;
    final unit = match.group(2) ?? '';
    if (unit == 'k' || unit == 'K' || unit == '千')
      return (value * 1000).round();
    return value.round();
  }

  static String _short(String text) =>
      text.length <= 16 ? text : '${text.substring(0, 16)}…';
}

enum _Field { goal, conflict, hook, payoff, pov, budget, summary, note }

enum _Column { number, title, field, ignore }

class _Heading {
  const _Heading({required this.number, required this.title});
  final int? number;
  final String title;
}

class _FieldLine {
  const _FieldLine(this.field, this.value);
  final _Field field;
  final String value;
}

class _Builder {
  _Builder({this.number, this.title = ''});

  factory _Builder.fromDraft(OutlineChapterDraft draft) {
    final builder = _Builder(number: draft.number, title: draft.title);
    builder.goal = draft.goal;
    builder.conflict = draft.conflict;
    builder.hook = draft.hook;
    builder.payoff = draft.payoff;
    builder.pov = draft.pov;
    builder.summary = draft.summary;
    builder.note = draft.note;
    builder.wordBudget = draft.wordBudget;
    return builder;
  }

  final int? number;
  String title;
  String goal = '';
  String conflict = '';
  String hook = '';
  String payoff = '';
  String pov = '';
  String summary = '';
  String note = '';
  int wordBudget = 0;

  void set(_Field field, String value) {
    if (field == _Field.budget) {
      if (value.isNotEmpty) wordBudget = _parseBudgetValue(value);
      return;
    }
    final current = _read(field);
    if (current.isEmpty) {
      _write(field, value);
    } else if (value.isNotEmpty) {
      _write(field, '$current\n$value');
    }
  }

  void append(_Field field, String value) {
    if (field == _Field.budget) return;
    final current = _read(field);
    _write(field, current.isEmpty ? value : '$current\n$value');
  }

  void appendNote(String value) {
    note = note.isEmpty ? value : '$note\n$value';
  }

  String _read(_Field field) => switch (field) {
        _Field.goal => goal,
        _Field.conflict => conflict,
        _Field.hook => hook,
        _Field.payoff => payoff,
        _Field.pov => pov,
        _Field.budget => '',
        _Field.summary => summary,
        _Field.note => note,
      };

  void _write(_Field field, String value) {
    switch (field) {
      case _Field.goal:
        goal = value;
      case _Field.conflict:
        conflict = value;
      case _Field.hook:
        hook = value;
      case _Field.payoff:
        payoff = value;
      case _Field.pov:
        pov = value;
      case _Field.budget:
        break;
      case _Field.summary:
        summary = value;
      case _Field.note:
        note = value;
    }
  }

  static int _parseBudgetValue(String raw) {
    final match = RegExp(r'([0-9]+(?:\.[0-9]+)?)\s*([kK千])?').firstMatch(raw);
    if (match == null) return 0;
    final value = double.tryParse(match.group(1)!) ?? 0;
    final unit = match.group(2) ?? '';
    if (unit == 'k' || unit == 'K' || unit == '千')
      return (value * 1000).round();
    return value.round();
  }

  OutlineChapterDraft build() => OutlineChapterDraft(
        number: number,
        title: _plain(title),
        goal: _plain(goal),
        conflict: _plain(conflict),
        hook: _plain(hook),
        payoff: _plain(payoff),
        pov: _plain(pov),
        summary: _plain(summary),
        note: _plain(note),
        wordBudget: wordBudget,
      );

  /// 表格单元格里也可能带 `**重点**`，落库前统一抹平。
  static String _plain(String raw) => MarkdownText.toPlain(raw).trim();
}
