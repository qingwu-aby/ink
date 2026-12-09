import '../import/markdown_text.dart';
import '../taxonomy.dart';

/// 一份「设定文档」解析出来的东西：世界观整段 + 设定条目 + 条目间关系。
///
/// 和 [ChapterSplitter] / [OutlineParser] 的分工：那两个是「正文 / 章纲」，
/// 这里只认人物、地点、势力、物品、设定这些**知识库条目**，不产出任何章节。
class LoreDocument {
  const LoreDocument({
    this.entries = const [],
    this.relations = const [],
    this.worldview = '',
    this.source = '',
  });

  final List<LoreEntry> entries;
  final List<LoreEntryRelation> relations;

  /// 世界观正文（散落在「世界观 / 背景 / 历史 / 力量体系」这些段落里的散文）。
  final String worldview;
  final String source;

  bool get isEmpty =>
      entries.isEmpty && relations.isEmpty && worldview.trim().isEmpty;

  int get entryCount => entries.length;
  int get relationCount => relations.length;
  int get worldviewLength => worldview.replaceAll(RegExp(r'\s'), '').length;

  LoreDocument copyWith({
    List<LoreEntry>? entries,
    List<LoreEntryRelation>? relations,
    String? worldview,
    String? source,
  }) =>
      LoreDocument(
        entries: entries ?? this.entries,
        relations: relations ?? this.relations,
        worldview: worldview ?? this.worldview,
        source: source ?? this.source,
      );
}

/// 一条设定（人物 / 地点 / 势力 / 物品 / 事件 / 设定概念）。
class LoreEntry {
  const LoreEntry({
    required this.name,
    required this.kind,
    this.summary = '',
    this.aliases = const [],
    this.section = '',
  });

  final String name;
  final EntityKind kind;
  final String summary;
  final List<String> aliases;

  /// 来自哪个小节标题，预览时用来分组提示。
  final String section;

  LoreEntry copyWith({
    EntityKind? kind,
    String? summary,
    List<String>? aliases,
  }) =>
      LoreEntry(
        name: name,
        kind: kind ?? this.kind,
        summary: summary ?? this.summary,
        aliases: aliases ?? this.aliases,
        section: section,
      );

  /// 别名列表 + 名字，用于和现有实体对号。
  Iterable<String> get allNames sync* {
    yield name;
    yield* aliases;
  }
}

/// 一条关系。`kind` 用 [RelationKind] 的 key（parent / mentor / enemy …）。
class LoreEntryRelation {
  const LoreEntryRelation({
    required this.from,
    required this.to,
    this.kind = 'other',
    this.note = '',
  });

  final String from;
  final String to;
  final String kind;
  final String note;

  bool get isSelfLoop => from == to;

  LoreEntryRelation copyWith({String? kind, String? note}) => LoreEntryRelation(
        from: from,
        to: to,
        kind: kind ?? this.kind,
        note: note ?? this.note,
      );
}

/// 设定文档解析器（纯 Dart，不依赖模型）。
///
/// 能吃的写法：
/// - Markdown 标题 `# 世界观` / `## 人物` / `### 势力`，也认 `【人物】`、
///   `一、人物`、单独一行 `人物：`
/// - 条目列表 `- 沈砚之（别名：沈捕头）：北镇抚司捕快`
/// - 表格 `| 名字 | 类型 | 描述 |`
/// - 关系 `沈砚之 → 苏鸢：青梅竹马`、`苏鸢 是 沈砚之 的师妹`
///
/// 认不出来的段落不丢：归到世界观正文里，预览页可以再改。
abstract final class LoreParser {
  static LoreDocument parse(String text, {String source = ''}) {
    final entries = <LoreEntry>[];
    final relations = <LoreEntryRelation>[];
    final world = <String>[];
    var section = const _Section(title: '前言', worldview: true);
    var lastEntry = -1;
    var lastWasBlank = false;

    final lines = text
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll('\u3000', ' ')
        .split('\n');

    for (final raw in lines) {
      final line = raw.trimRight();
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        if (world.isNotEmpty && !lastWasBlank) world.add('');
        lastWasBlank = true;
        continue;
      }
      lastWasBlank = false;

      final heading = _headingTitle(trimmed);
      if (heading != null) {
        section = _classify(heading);
        lastEntry = -1;
        if (section.worldview && section.title != '前言') {
          if (world.isNotEmpty) world.add('');
          world.add('## ${section.title}');
        }
        continue;
      }

      final bullet = _bulletContent(trimmed);
      final body = bullet ?? trimmed;

      // 关系优先：一条关系不该同时被当成一条人物。
      final relation = _parseRelation(body);
      if (relation != null) {
        relations.add(relation);
        continue;
      }
      // 关系小节里的散文（"同门之间常有争执"）不硬塞成条目。
      if (section.relationOnly) continue;

      if (bullet != null || _looksLikeEntry(body)) {
        final entry = _parseEntry(body, section);
        if (entry != null) {
          final existing = _findByName(entries, entry.name);
          if (existing >= 0) {
            final merged = _merge(entries[existing], entry);
            entries[existing] = merged;
            lastEntry = existing;
          } else {
            entries.add(entry);
            lastEntry = entries.length - 1;
          }
          continue;
        }
      }

      if (section.worldview) {
        world.add(trimmed);
      } else if (lastEntry >= 0 && lastEntry < entries.length && trimmed.length <= 200) {
        final prev = entries[lastEntry];
        final joined = prev.summary.isEmpty ? trimmed : '${prev.summary}\n$trimmed';
        entries[lastEntry] = prev.copyWith(summary: joined);
      } else {
        world.add(trimmed);
      }
    }

    final worldview = _cleanWorld(world);
    final dedupedRelations = <String, LoreEntryRelation>{};
    for (final relation in relations) {
      if (relation.isSelfLoop) continue;
      dedupedRelations.putIfAbsent(
        '${relation.from}\u0000${relation.to}\u0000${relation.kind}',
        () => relation,
      );
    }

    return LoreDocument(
      entries: entries,
      relations: dedupedRelations.values.toList(growable: false),
      worldview: worldview,
      source: source,
    );
  }

  // ───────────────────────────── 小节 ─────────────────────────────

  static const _kindKeywords = <EntityKind, List<String>>{
    EntityKind.character: ['人物', '角色', '登场', '主角', '配角', '人设', '人物表'],
    EntityKind.location: ['地点', '地理', '地图', '场景', '地域', '城池', '场所', '疆域'],
    EntityKind.faction: [
      '势力', '组织', '门派', '宗门', '家族', '阵营', '帮派',
      '国家', '朝廷', '学院', '军团', '联盟', '教会', '商会',
    ],
    EntityKind.item: ['物品', '道具', '法宝', '法器', '武器', '宝物', '丹药', '装备', '灵材', '材料', '资源'],
    EntityKind.event: ['事件', '大事', '年表', '时间线', '事件表'],
  };

  static const _worldKeywords = [
    '世界观', '世界设定', '背景', '设定', '时代', '历史', '风土', '文化',
    '信仰', '力量', '体系', '等级', '规则', '术语', '名词', '种族', '血脉',
    '职业', '货币', '度量', '科技', '语言', '宗教', '设定集', '序', '简介', '概述',
  ];

  static const _relationHeadingKeywords = ['关系', '人际', '亲属', '人物关系'];

  static _Section _classify(String title) {
    final t = title.replaceAll(RegExp(r'\s'), '');
    bool any(List<String> words) => words.any(t.contains);

    if (any(_relationHeadingKeywords)) {
      return _Section(title: title, relationOnly: true);
    }
    for (final entry in _kindKeywords.entries) {
      if (any(entry.value)) return _Section(title: title, kind: entry.key);
    }
    return _Section(title: title, kind: EntityKind.concept, worldview: true);
  }

  static bool _looksLikeSectionName(String text) {
    if (text.length > 12) return false;
    final t = text.replaceAll(RegExp(r'\s'), '').replaceAll(RegExp(r'[:：]$'), '');
    if (t.isEmpty) return false;
    return _kindKeywords.values.any((words) => words.any(t.contains)) ||
        _worldKeywords.any(t.contains) ||
        _relationHeadingKeywords.any(t.contains);
  }

  static String? _headingTitle(String line) {
    final md = RegExp(r'^#{1,6}\s+(.+?)\s*#*\s*$').firstMatch(line);
    if (md != null) {
      final title = MarkdownText.toPlain(md.group(1)!).trim();
      return title.isEmpty ? null : title;
    }
    final bracket = RegExp(r'^【\s*(.+?)\s*】\s*[:：]?\s*$').firstMatch(line);
    if (bracket != null) {
      final title = bracket.group(1)!.trim();
      return title.isEmpty ? null : title;
    }
    final cn = RegExp(r'^[一二三四五六七八九十]{1,3}\s*[、.．]\s*(.+)$').firstMatch(line);
    if (cn != null) {
      final title = cn.group(1)!.trim().replaceAll(RegExp(r'[:：]$'), '');
      if (_looksLikeSectionName(title)) return title;
    }
    final plain = line.replaceAll(RegExp(r'[:：]$'), '').trim();
    if (plain == line || line.endsWith('：') || line.endsWith(':')) {
      if (_looksLikeSectionName(plain)) return plain;
    }
    if (plain.length <= 12 && _looksLikeSectionName(plain)) return plain;
    return null;
  }

  // ───────────────────────────── 条目 ─────────────────────────────

  /// 这些名字应该归到世界观正文，而不是建一个叫「世界观」的实体。
  static const _proseNames = {
    '世界观', '背景', '简介', '概述', '时代', '前言', '序', '设定说明',
  };

  static const _metaNames = {
    '名字', '名称', '序号', '编号', '类型', '类别', '描述', '说明', '简介',
    '备注', '内容', '条目', '设定', '身份', '出场', '首次登场',
  };

  static bool _looksLikeEntry(String body) {
    if (body.startsWith('|')) return true;
    final colon = _colonIndex(body);
    if (colon <= 0) return false;
    final left = body.substring(0, colon).trim();
    if (left.isEmpty || left.length > 16) return false;
    if (left.contains(RegExp(r'\s'))) return false;
    return true;
  }

  static LoreEntry? _parseEntry(String body, _Section section) {
    if (body.startsWith('|')) return _parseTableRow(body, section);

    int split = _colonIndex(body);
    String left;
    String rest;
    if (split > 0) {
      left = body.substring(0, split);
      rest = body.substring(split + 1);
    } else {
      final dash = body.indexOf('——');
      final single = dash < 0 ? body.indexOf('—') : dash;
      if (single > 0) {
        left = body.substring(0, single);
        rest = body.substring(single + (dash < 0 ? 1 : 2));
      } else if (body.length <= 16 && !body.contains(RegExp(r'[，。！？；]'))) {
        left = body;
        rest = '';
      } else {
        return null;
      }
    }

    final parsedName = _splitAliases(left);
    final name = parsedName.name;
    if (name.isEmpty) return null;
    if (_metaNames.contains(name) || _proseNames.contains(name)) return null;
    if (name.length > 16) return null;

    return LoreEntry(
      name: name,
      kind: section.kind,
      summary: _cleanSummary(rest),
      aliases: parsedName.aliases,
      section: section.title,
    );
  }

  static LoreEntry? _parseTableRow(String body, _Section section) {
    final cells = body
        .split('|')
        .map((c) => c.trim())
        .toList(growable: false);
    // 首尾是空的（行首行尾的竖线），去掉。
    final trimmed = cells.toList();
    while (trimmed.isNotEmpty && trimmed.first.isEmpty) {
      trimmed.removeAt(0);
    }
    while (trimmed.isNotEmpty && trimmed.last.isEmpty) {
      trimmed.removeLast();
    }
    if (trimmed.isEmpty) return null;
    final looksLikeSeparator = trimmed.every(
      (c) => c.isEmpty || RegExp(r'^[-:—\s]+$').hasMatch(c),
    );
    if (looksLikeSeparator) return null;

    final headerish = trimmed.length >= 2 &&
        _metaNames.contains(trimmed.first) &&
        trimmed.any((c) => const {'描述', '说明', '简介', '内容', '设定'}.contains(c));
    if (headerish) return null;

    final name = trimmed.first;
    if (name.isEmpty || _metaNames.contains(name)) return null;
    var kind = section.kind;
    var rest = <String>[];
    for (var i = 1; i < trimmed.length; i++) {
      final cell = trimmed[i];
      if (cell.isEmpty) continue;
      final cellKind = _kindOfLabel(cell);
      if (cellKind != null && i == 1 && rest.isEmpty) {
        kind = cellKind;
        continue;
      }
      rest.add(cell);
    }
    return LoreEntry(
      name: name,
      kind: kind,
      summary: _cleanSummary(rest.join(' · ')),
      section: section.title,
    );
  }

  static EntityKind? _kindOfLabel(String raw) {
    final t = raw.trim();
    for (final entry in _kindKeywords.entries) {
      if (entry.value.any(t.contains)) return entry.key;
    }
    return null;
  }

  // ───────────────────────────── 关系 ─────────────────────────────

  static const _relationLabels = <String, String>{
    '师父': 'mentor', '师傅': 'mentor', '老师': 'mentor', '恩师': 'mentor',
    '弟子': 'mentor', '徒弟': 'mentor', '学生': 'mentor', '门下': 'mentor',
    '父亲': 'parent', '母亲': 'parent', '爹': 'parent', '娘': 'parent',
    '儿子': 'parent', '女儿': 'parent', '子嗣': 'parent', '亲生': 'parent',
    '兄长': 'sibling', '弟弟': 'sibling', '妹妹': 'sibling', '姐姐': 'sibling',
    '兄弟': 'sibling', '姐妹': 'sibling', '手足': 'sibling', '胞': 'sibling',
    '夫妻': 'spouse', '丈夫': 'spouse', '妻子': 'spouse', '夫君': 'spouse',
    '夫人': 'spouse', '未婚妻': 'spouse', '未婚夫': 'spouse',
    '同门': 'peer', '师兄': 'peer', '师弟': 'peer', '师姐': 'peer',
    '师妹': 'peer', '同窗': 'peer', '师兄弟': 'peer',
    '朋友': 'friend', '好友': 'friend', '挚友': 'friend', '故交': 'friend', '知己': 'friend',
    '主上': 'liege', '主公': 'liege', '属下': 'liege', '部下': 'liege',
    '效忠': 'liege', '臣属': 'liege',
    '盟友': 'ally', '同盟': 'ally', '结盟': 'ally',
    '敌人': 'enemy', '仇人': 'enemy', '死敌': 'enemy', '仇敌': 'enemy',
    '对手': 'rival', '宿敌': 'rival', '竞争': 'rival',
    '恋人': 'crush', '情人': 'crush', '心上人': 'crush', '倾心': 'crush', '暗恋': 'crush',
    '宗亲': 'clan', '族亲': 'clan', '同族': 'clan', '血脉': 'clan',
    '相识': 'knows', '认识': 'knows', '旧识': 'knows',
  };

  static const _arrows = ['→', '->', '=>', '——>', '—>', '＞'];

  static LoreEntryRelation? _parseRelation(String body) {
    final text = body.trim();
    if (text.isEmpty || text.startsWith('|')) return null;

    for (final arrow in _arrows) {
      final index = text.indexOf(arrow);
      if (index <= 0) continue;
      var left = text.substring(0, index).trim();
      var right = text.substring(index + arrow.length).trim();
      left = left.replaceFirst(RegExp(r'^[-*•·+]\s*'), '').trim();
      if (left.isEmpty || right.isEmpty) return null;

      String? kindLabel;
      final paren = RegExp(r'[（(]([^）)]*)[）)]').firstMatch(right);
      if (paren != null) {
        kindLabel = paren.group(1);
        right = right.replaceRange(paren.start, paren.end, '').trim();
      }
      var note = '';
      final colon = _colonIndex(right);
      if (colon > 0) {
        note = right.substring(colon + 1).trim();
        right = right.substring(0, colon).trim();
      }
      if (left.isEmpty || right.isEmpty || left == right) return null;
      // 名字都很短；太长的一半是叙述里的箭头，不当关系。
      if (left.length > 30 || right.length > 30) return null;
      return LoreEntryRelation(
        from: left,
        to: right,
        kind: _relationKind(kindLabel, note),
        note: note.isEmpty ? (kindLabel ?? '') : note,
      );
    }

    final isPattern = RegExp(
      r'^\s*(?:[-*•·+]\s*)?([^\s，。：:（(]{1,12})\s*(?:是|乃|为)\s*([^\s，。：:（(]{1,12})\s*的\s*([^\s，。：:（(]{1,6})\s*[。;；,，]?\s*(.*)$',
    ).firstMatch(text);
    if (isPattern != null) {
      final from = isPattern.group(1)!.trim();
      final to = isPattern.group(2)!.trim();
      final label = isPattern.group(3)!.trim();
      final note = isPattern.group(4)!.trim();
      if (from.isEmpty || to.isEmpty || from == to) return null;
      return LoreEntryRelation(
        from: from,
        to: to,
        kind: _relationKind(label, note),
        note: note.isEmpty ? label : note,
      );
    }
    return null;
  }

  static String _relationKind(String? label, String note) {
    final text = '${label ?? ''} $note';
    for (final entry in _relationLabels.entries) {
      if (text.contains(entry.key)) return entry.value;
    }
    if (label != null && RelationKind.all.any((k) => k.key == label.trim())) {
      return label.trim();
    }
    return 'other';
  }

  // ───────────────────────────── 小工具 ─────────────────────────────

  /// 找第一个**括号外**的冒号：`沈砚之（别名：沈捕头）：捕快` 里的冒号在括号内，
  /// 不能当条目名和描述的分隔符。
  static int _colonIndex(String text) {
    var depth = 0;
    for (var i = 0; i < text.length; i++) {
      final ch = text[i];
      if (ch == '（' || ch == '(' || ch == '【' || ch == '[') {
        depth++;
      } else if (ch == '）' || ch == ')' || ch == '】' || ch == ']') {
        if (depth > 0) depth--;
      } else if ((ch == '：' || ch == ':') && depth == 0) {
        return i;
      }
    }
    return -1;
  }

  static String? _bulletContent(String line) {
    final match = RegExp(r'^(?:[-*•·+]\s+|\d{1,2}\s*[.、．)]\s+)(.+)$').firstMatch(line);
    if (match == null) return null;
    final content = match.group(1)!.trim();
    return content.isEmpty ? null : content;
  }

  static ({String name, List<String> aliases}) _splitAliases(String left) {
    var base = MarkdownText.toPlain(left).trim();
    final aliases = <String>[];
    final parens = RegExp(r'[（(]([^）)]*)[）)]').allMatches(base).toList();
    for (final match in parens) {
      final inner = match.group(1)!.trim();
      if (inner.isEmpty) continue;
      for (final part in inner.split(RegExp(r'[、,，/|;；]'))) {
        final alias = MarkdownText.toPlain(part)
            .trim()
            .replaceFirst(RegExp(r'^(?:别名|又名|别称|外号|绰号|本名|原名|化名|字|号|小名|俗称)\s*[:：]?'), '')
            .replaceAll(RegExp(r'^[：:、]+|[：:、]+$'), '')
            .trim();
        if (alias.isNotEmpty && alias.length <= 12 && alias != base) {
          aliases.add(alias);
        }
      }
    }
    for (final match in parens.reversed) {
      base = base.replaceRange(match.start, match.end, '');
    }
    base = base.replaceAll(RegExp(r'^[（(]+|[）)]+$'), '').trim();
    return (name: base, aliases: aliases);
  }

  static String _cleanSummary(String raw) {
    return MarkdownText.toPlain(raw)
        .replaceFirst(RegExp(r'^[\s:：\-—·、]+'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static int _findByName(List<LoreEntry> entries, String name) {
    for (var i = 0; i < entries.length; i++) {
      if (entries[i].name == name) return i;
    }
    return -1;
  }

  static LoreEntry _merge(LoreEntry existing, LoreEntry incoming) {
    final aliases = <String>[...existing.aliases];
    for (final alias in incoming.aliases) {
      if (alias != existing.name && !aliases.contains(alias)) aliases.add(alias);
    }
    final summary = incoming.summary.length > existing.summary.length
        ? incoming.summary
        : existing.summary;
    return existing.copyWith(summary: summary, aliases: aliases);
  }

  /// 世界观段落：去掉多余空行、压缩连续空白，但保留 `##` 小节标题。
  static String _cleanWorld(List<String> lines) {
    final out = <String>[];
    for (final line in lines) {
      final text = line.trimRight();
      if (text.trim().isEmpty) {
        if (out.isEmpty || out.last.isEmpty) continue;
        out.add('');
        continue;
      }
      out.add(text);
    }
    while (out.isNotEmpty && out.last.isEmpty) {
      out.removeLast();
    }
    return out.join('\n').trim();
  }
}

class _Section {
  const _Section({
    required this.title,
    this.kind = EntityKind.concept,
    this.worldview = false,
    this.relationOnly = false,
  });

  final String title;
  final EntityKind kind;
  final bool worldview;
  final bool relationOnly;
}
