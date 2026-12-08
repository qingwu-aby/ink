import '../../core/utils/chapter_patterns.dart';
import '../../core/utils/text_utils.dart';
import 'outline_parser.dart';

/// 书级大纲里的「总纲」部分，直接对应 BookPlans 的字段。
///
/// 和 [OutlineChapterDraft] 的区别：那是「一章一张卡」，这是「一整本书的骨架」。
/// 作者的文档可能是书级总纲（卷表 + 群像 + 设定），也可能只是章纲，
/// 所以两者分开解析，谁认得就用谁。
class BookOutlineDraft {
  const BookOutlineDraft({
    this.logline = '',
    this.theme = '',
    this.premise = '',
    this.mainArc = '',
    this.ending = '',
    this.tone = '',
    this.notes = '',
  });

  final String logline;
  final String theme;
  final String premise;
  final String mainArc;
  final String ending;
  final String tone;
  final String notes;

  bool get isEmpty =>
      logline.trim().isEmpty &&
      theme.trim().isEmpty &&
      premise.trim().isEmpty &&
      mainArc.trim().isEmpty &&
      ending.trim().isEmpty &&
      tone.trim().isEmpty &&
      notes.trim().isEmpty;
}

/// 书级大纲里的一卷。
class VolumeOutlineDraft {
  const VolumeOutlineDraft({
    required this.index,
    this.title = '',
    this.goal = '',
    this.summary = '',
    this.expectedChaptersMin = 0,
    this.expectedChaptersMax = 0,
    this.realmSpan = '',
  });

  /// 卷序，从 1 开始
  final int index;
  final String title;

  /// 这一卷要完成什么（破局点/爽点/身份跃迁）
  final String goal;

  /// 卷概要：舞台、冲突、伏笔
  final String summary;

  /// 预期章数区间（0 = 文档里没写）
  final int expectedChaptersMin;
  final int expectedChaptersMax;

  /// 境界跃迁，例：蕴灵 → 铭印
  final String realmSpan;

  bool get hasExpectedChapters =>
      expectedChaptersMin > 0 || expectedChaptersMax > 0;

  /// 占位章数量：区间中点；没写区间就是 0（不猜）。
  int get placeholderCount {
    if (!hasExpectedChapters) return 0;
    final min =
        expectedChaptersMin > 0 ? expectedChaptersMin : expectedChaptersMax;
    final max =
        expectedChaptersMax > 0 ? expectedChaptersMax : expectedChaptersMin;
    final mid = ((min + max) / 2).round();
    return mid.clamp(0, 200);
  }

  bool get isEmpty =>
      title.trim().isEmpty &&
      goal.trim().isEmpty &&
      summary.trim().isEmpty &&
      realmSpan.trim().isEmpty &&
      !hasExpectedChapters;
}

/// 从文档里抽出来的一条实体（人物/地点/势力/设定）。
class EntityOutlineDraft {
  const EntityOutlineDraft({
    required this.name,
    this.kind = 'concept',
    this.aliases = const [],
    this.summary = '',
    this.importance = 3,
  });

  /// 实体名（已去掉【】、序号和分类前缀）
  final String name;

  /// character / location / faction / concept / item / event
  final String kind;
  final List<String> aliases;
  final String summary;

  /// 1–5，5 = 主角级
  final int importance;

  bool get isEmpty => name.trim().isEmpty;
}

/// [BookOutlineParser.parse] 的产物：总纲 + 卷 + 实体 +（可能为空的）章纲。
class BookOutlineParseResult {
  const BookOutlineParseResult({
    this.plan = const BookOutlineDraft(),
    this.volumes = const [],
    this.entities = const [],
    this.chapters = const [],
    this.warnings = const [],
  });

  final BookOutlineDraft plan;
  final List<VolumeOutlineDraft> volumes;
  final List<EntityOutlineDraft> entities;
  final List<OutlineChapterDraft> chapters;
  final List<String> warnings;

  bool get isEmpty =>
      plan.isEmpty && volumes.isEmpty && entities.isEmpty && chapters.isEmpty;

  /// 是不是「书级」文档（有总纲/卷/实体）；没有就退回按章导入。
  bool get hasBookLevel =>
      !plan.isEmpty || volumes.isNotEmpty || entities.isNotEmpty;

  /// 打开「占位章节」开关时一共会建多少章。
  int get placeholderChapterTotal =>
      volumes.fold(0, (sum, volume) => sum + volume.placeholderCount);

  /// 实体按类分组的计数，给预览页展示。
  Map<String, int> get entityCounts {
    final counts = <String, int>{};
    for (final entity in entities) {
      counts[entity.kind] = (counts[entity.kind] ?? 0) + 1;
    }
    return counts;
  }
}

/// 解析「一整本书」的大纲：总纲 → 卷 →（可选）章 + 实体。
///
/// 设计原则：
/// - 不猜。文档里没写区间就不填 0，没写一句话简介就留空；
/// - 不重建表格。表格只用来抽名称和描述，行内容不落库（作者说不需要表格）；
/// - 章是可选的。书级总纲没有「第 N 章」，这时只导总纲/卷/实体，
///   章节由用户显式打开「占位章节」开关才生成。
///
/// 这个类是纯 Dart（不 import Flutter），方便用 `dart run` 对真实文档做验收。
abstract final class BookOutlineParser {
  /// 一行最多保留多少字，防止把整段设定塞进一个字段。
  static const _maxBody = 600;
  static const _maxPremise = 2400;
  static const _maxNotes = 1600;

  /// 一次性喂进来的文本上限（3MB）：再大就不像「大纲」了，
  /// 里面全是正文的话解析也没意义。截断并警告，避免超长输入把界面拖死。
  static const _maxInputChars = 3 * 1024 * 1024;

  static BookOutlineParseResult parse(String text) {
    var source = text;
    final truncated = source.length > _maxInputChars;
    if (truncated) source = source.substring(0, _maxInputChars);
    final lines = _normalize(source);
    if (lines.isEmpty) {
      return const BookOutlineParseResult(
        warnings: ['文档是空的，没东西可导入'],
      );
    }

    final blocks = _toBlocks(lines);
    final warnings = <String>[
      if (truncated) '文档超过 3MB 上限，只解析了前 3MB',
    ];

    // 总纲各字段的零件
    final premiseParts = <String>[];
    final noteParts = <String>[];
    final toneParts = <String>[];
    var ending = '';
    var logline = '';
    var theme = '';

    // 卷：先收表格里的补充信息，再和「卷一小节」合并
    final volumeAccs = <_VolumeAcc>[];
    final tableVolumeInfo = <int, _TableVolumeInfo>{};

    // 实体
    final entities = <EntityOutlineDraft>[];

    var section = '';
    var skippedTableRows = 0;

    // 主角小节：顾识的简介由多个 ● 片段拼成，最后统一落一条实体
    String? protagonistName;
    final protagonistParts = <String>[];

    _VolumeAcc? current;

    void addEntity(
      String rawName, {
      String kind = 'concept',
      String summary = '',
      List<String> aliases = const [],
      int importance = 3,
    }) {
      final name = _cleanName(rawName);
      if (name.isEmpty || name.length > 24) return;
      if (_genericNames.contains(name)) return;
      entities.add(EntityOutlineDraft(
        name: name,
        kind: kind,
        aliases: aliases,
        summary: _cap(summary, _maxBody),
        importance: importance.clamp(1, 5),
      ));
    }

    void flushVolume() {
      final acc = current;
      if (acc == null) return;
      current = null;
      final info = tableVolumeInfo[acc.index];
      if (info != null) {
        if (acc.title.isEmpty) acc.title = info.title;
        if (acc.realm.isEmpty) acc.realm = info.realm;
        if (info.stage.isNotEmpty) acc.summaryParts.add('舞台：${info.stage}');
        if (info.identity.isNotEmpty) {
          acc.goalParts.add('身份跃迁：${info.identity}');
        }
        if (info.flavor.isNotEmpty) toneParts.add(info.flavor);
      }
      if (!acc.isEmpty) volumeAccs.add(acc);
    }

    for (final block in blocks) {
      // ---- 模块 / 大节标题 ----
      final moduleMatch = RegExp(r'^模块([一二三四五六七八九十])[：:]').firstMatch(block);
      if (moduleMatch != null) {
        flushVolume();
        section = '';
        continue;
      }

      final sectionMatch =
          RegExp(r'^([一二三四五六七八九十]+)、\s*(.+)').firstMatch(block);
      if (sectionMatch != null) {
        flushVolume();
        section = _sectionKey(sectionMatch.group(2)!);
        continue;
      }

      // ---- 卷标题：卷X：《…》（约A—B章 | 境界 → 境界） ----
      final volumeHeading = _parseVolumeHeading(block);
      if (volumeHeading != null) {
        flushVolume();
        current = volumeHeading;
        continue;
      }

      // ---- 卷表行：卷X《书名》舞台 / 风味 / 境界 / 身份 ----
      final tableVolume = _parseVolumeTableRow(block);
      if (tableVolume != null) {
        tableVolumeInfo[tableVolume.index] = tableVolume;
        skippedTableRows++;
        continue;
      }

      // ---- 卷表 / 落子表 / 以乱破制表的行：不落库，只计数 ----
      if (RegExp(r'^卷[一二三四五六七八九十百零〇\d]+\s').hasMatch(block) ||
          block.contains('落子阶梯表') ||
          (block.contains('以乱破制') && !block.startsWith('●'))) {
        skippedTableRows++;
        continue;
      }

      // ---- 卷内内容 ----
      if (current != null) {
        final labelMatch =
            RegExp(r'^●\s*([^：:]{1,24})[：:]\s*([\s\S]*)$').firstMatch(block);
        if (labelMatch != null) {
          final label = _labelBase(labelMatch.group(1)!);
          final body = labelMatch.group(2)!.trim();
          if (label.contains('结局')) {
            ending = _cap(body, _maxBody);
          } else if (label.contains('破局') || label.contains('爽点')) {
            current!.goalParts.add(_cap(body, _maxBody));
          } else if (label.contains('伏笔') || label.contains('钩子')) {
            current!.summaryParts.add('钩子：${_cap(body, _maxBody)}');
          } else if (label.contains('心境')) {
            current!.summaryParts.add('心境：${_cap(body, _maxBody)}');
          } else if (label.contains('舞台')) {
            current!.summaryParts.add('舞台：${_cap(body, _maxBody)}');
          } else if (label.contains('冲突')) {
            current!.summaryParts.add('冲突：${_cap(body, _maxBody)}');
          } else {
            current!.summaryParts.add(_cap(body, _maxBody));
          }
          continue;
        }
        if (block.startsWith('●')) {
          current!.summaryParts
              .add(_cap(block.replaceFirst('●', '').trim(), _maxBody));
          continue;
        }
        // 卷小节的散文（PDF 换行拼回来的整段）
        if (!block.startsWith('【')) {
          current!.summaryParts.add(_cap(block, _maxBody));
        }
        continue;
      }

      // ---- 【代号】/【招法】开头的行：心斋八子、顾识的破局实招 ----
      if (block.startsWith('【')) {
        final parsed = _parseBracketRow(block, section: section);
        if (parsed != null) {
          addEntity(
            parsed.name,
            kind: parsed.kind,
            aliases: parsed.aliases,
            summary: parsed.summary,
            importance: parsed.importance,
          );
          continue;
        }
      }

      // ---- 官修七境行：`一境：蕴灵 底层劳力。…` ----
      if (section == '修炼' && cnRealmHeadingPattern.hasMatch(block)) {
        final realmRow =
            RegExp(r'^([一二三四五六七八九十]+境)[：:]\s*([\u4e00-\u9fff]{2,4})')
                .firstMatch(block);
        if (realmRow != null) {
          addEntity(
            realmRow.group(2)!,
            kind: 'concept',
            summary: _cap(block, 300),
            importance: 3,
          );
        }
        skippedTableRows++;
        continue;
      }

      // ---- 地理板块行：`沉渊矿带（底层起点…）…` ----
      if ((section == '地理' || section == '天地格局') &&
          !block.startsWith('●') &&
          !block.startsWith('【')) {
        final geoRow =
            RegExp(r'^([\u4e00-\u9fff]{2,14})（[^）]*）').firstMatch(block);
        if (geoRow != null) {
          addEntity(geoRow.group(1)!,
              kind: 'location', summary: _cap(block, 300), importance: 4);
          skippedTableRows++;
          continue;
        }
      }

      // ---- 其余表格行：只计数，不重建表格 ----
      if (RegExp(r'\S\s{2,}\S').hasMatch(block)) {
        skippedTableRows++;
        continue;
      }

      // ---- 叙事总引擎 ----
      if (block.startsWith('叙事总引擎')) {
        noteParts.add(_cap(block, _maxBody));
        continue;
      }

      // ---- 顶部大节里的 bullet：人物/势力/地点/设定 ----
      if (block.startsWith('●')) {
        // 主角小节里的「人设底色」「三段式心境」片段：并进顾识的简介，不单列实体
        if (section == '主角' &&
            protagonistName != null &&
            !block.contains('【')) {
          final body = block.replaceFirst(RegExp(r'^●\s*'), '').trim();
          if (body.contains('心境') || body.contains('人设')) {
            protagonistParts.add(_cap(body, 400));
            continue;
          }
        }
        final parsed = _parseBulletEntity(block, section: section);
        if (parsed != null) {
          addEntity(
            parsed.name,
            kind: parsed.kind,
            summary: parsed.summary,
            importance: parsed.importance,
          );
          if (section == '天地格局' || section == '地理') {
            premiseParts.add(_cap('${parsed.name}：${parsed.summary}', 400));
          }
          continue;
        }
        if (section == '金手指') {
          noteParts.add(_cap(block.replaceFirst('●', '').trim(), _maxBody));
        }
        continue;
      }

      // ---- 编号小标题：可能带【实体】 ----
      final numbered = RegExp(r'^\d{1,2}[.、．]\s*(.+)$').firstMatch(block);
      if (numbered != null) {
        final body = numbered.group(1)!.trim();
        final bracket = RegExp(r'【([^】]{1,16})】').firstMatch(body);
        if (bracket != null) {
          addEntity(
            bracket.group(1)!,
            kind: 'character',
            summary: _cap(body, _maxBody),
            importance: _guessImportance(body, section),
          );
          continue;
        }
        // 「1. 顾识（主角）与三段式心境弧光」这种小标题
        final head = RegExp(r'^([^（(，,：:]{2,12})[（(]').firstMatch(body);
        if (head != null && section == '主角') {
          protagonistName = head.group(1)!;
          protagonistParts.add(_cap(body, 400));
          continue;
        }
        // 「1. 同心层结构与历史纵深（时间的包浆）」这类无内容的小节标题
        if (body.length <= 30 && !body.contains('。')) continue;
        noteParts.add(_cap(body, _maxBody));
        continue;
      }

      // ---- 大节里的散文：进总纲前提/备注 ----
      final clean = block.trim();
      if (clean.isEmpty) continue;
      // 无句号且很短的整行多半是小节标题，不进备注
      if (clean.length <= 30 && !clean.contains('。')) continue;
      if (section == '天地格局' || section == '地理') {
        premiseParts.add(_cap(clean, 500));
      } else {
        noteParts.add(_cap(clean, _maxBody));
      }
    }
    flushVolume();

    if (protagonistName != null) {
      addEntity(
        protagonistName,
        kind: 'character',
        summary: _cap(protagonistParts.join('\n'), 800),
        importance: 5,
      );
    }

    // ---- 汇总总纲 ----
    final mainArc = _realmChain(volumeAccs);
    final plan = BookOutlineDraft(
      logline: _cap(logline, _maxBody),
      theme: _cap(theme, _maxBody),
      premise: _cap(premiseParts.join('\n'), _maxPremise),
      mainArc: _cap(mainArc, _maxBody),
      ending: _cap(ending, _maxBody),
      tone: _cap(toneParts.toSet().join('；'), _maxBody),
      notes: _cap(noteParts.toSet().join('\n'), _maxNotes),
    );

    final volumes = [
      for (final acc in volumeAccs)
        VolumeOutlineDraft(
          index: acc.index,
          title: acc.title,
          goal: _cap(acc.goalParts.join('\n'), 1200),
          summary: _cap(acc.summaryParts.join('\n'), 1600),
          expectedChaptersMin: acc.min,
          expectedChaptersMax: acc.max,
          realmSpan: acc.realm,
        ),
    ];

    // ---- 章：只有文档里真的出现「第 N 章」才走章纲解析 ----
    var chapters = <OutlineChapterDraft>[];
    if (RegExp(r'第[一二三四五六七八九十百零〇\d]+章').hasMatch(text)) {
      final parsed = OutlineParser.parse(text);
      chapters = parsed.chapters;
    }

    // ---- 提示 ----
    if (volumes.isEmpty) {
      warnings.add('没识别到卷标题（形如「卷一：…」），请检查文档结构');
    }
    if (chapters.isEmpty) {
      warnings.add('文档里没有「第 N 章」标题：按书级总纲导入，只写总纲/卷/实体，不生成章节');
    }
    if (plan.logline.isEmpty) {
      warnings.add('没找到一句话简介（logline），留空待填');
    }
    if (skippedTableRows > 0) {
      warnings.add('跳过了 $skippedTableRows 行表格内容：只抽取了名称与描述，没有重建表格');
    }
    if (entities.isEmpty) {
      warnings.add('没抽到实体（人物/地点/势力/设定）');
    }

    final deduped = _dedupeEntities(entities);
    return BookOutlineParseResult(
      plan: plan,
      volumes: volumes,
      entities: deduped,
      chapters: chapters,
      warnings: warnings,
    );
  }

  // ---------------------------------------------------------------------------
  // 预处理
  // ---------------------------------------------------------------------------

  static List<String> _normalize(String raw) {
    final out = <String>[];
    for (var line in raw.split(RegExp(r'\r\n|\r|\n'))) {
      var l = line.replaceAll('\u3000', ' ').trim();
      l = l.replaceAll('**', '');
      l = l.replaceAll(RegExp(r'^#+\s*'), '');
      if (l.isEmpty) continue;
      if (_noise(l)) continue;
      out.add(l);
    }
    return out;
  }

  /// 页眉页脚、页码、重复表头：这些不是内容。
  static bool _noise(String line) {
    if (RegExp(r'^[-—–]{2,}\s*\d+\s*[-—–]{2,}$').hasMatch(line)) return true;
    if (RegExp(r'^\d{1,3}$').hasMatch(line)) return true;
    if (RegExp(r'^(表|图)\s*\d+').hasMatch(line)) return true;
    for (final header in _tableHeaders) {
      if (line.startsWith(header)) return true;
    }
    return false;
  }

  static const _tableHeaders = [
    '地理板块',
    '境界 阶层定位',
    '代号与姓名',
    '卷次 卷名',
    '卷次 牧天阁',
    '阶段 目标背后',
  ];

  /// 把 PDF 的排版行拼回「逻辑块」：标题/项目符号/编号/表格行各自起块，
  /// 其余行是上一块的换行续写，直接接回去。
  static List<String> _toBlocks(List<String> lines) {
    final blocks = <String>[];
    for (final line in lines) {
      final tableRow = RegExp(r'\S\s{2,}\S').hasMatch(line);
      if (blocks.isEmpty || tableRow || _startsBlock(line)) {
        blocks.add(line);
      } else {
        blocks[blocks.length - 1] = _joinLine(blocks.last, line);
      }
    }
    return blocks;
  }

  static bool _startsBlock(String line) {
    if (RegExp(r'^模块[一二三四五六七八九十]').hasMatch(line)) return true;
    if (RegExp(r'^[一二三四五六七八九十]+、').hasMatch(line)) return true;
    if (line.startsWith('●')) return true;
    if (line.startsWith('【')) return true;
    if (RegExp(r'^\d{1,2}[.、．]').hasMatch(line)) return true;
    if (cnVolumeOrChapterProbePattern.hasMatch(line)) return true;
    if (RegExp(r'^卷[一二三四五六七八九十百零〇\d]+\s*[：:《]').hasMatch(line)) return true;
    if (RegExp(r'^卷[一二三四五六七八九十百零〇\d]+\s').hasMatch(line)) return true;
    if (cnRealmHeadingPattern.hasMatch(line)) return true;
    // 地理板块的表格行：`白骨盐沼与浮萍船城（卷二—卷三主舞台` 这类断行
    if (RegExp(r'（[^）]*(主舞台|底层起点|支线|高阶泽)').hasMatch(line)) return true;
    if (line.startsWith('叙事总引擎')) return true;
    if (line.startsWith('战斗总铁律')) return true;
    if (line.startsWith('设计总纲')) return true;
    return false;
  }

  /// 续写行接回上一块：中英混排时只在「非中文结尾 + 非中文开头」补空格。
  static String _joinLine(String previous, String line) {
    if (previous.isEmpty) return line;
    final last = previous.codeUnitAt(previous.length - 1);
    final first = line.codeUnitAt(0);
    final lastCjk = last >= 0x4e00 && last <= 0x9fff;
    final firstCjk = first >= 0x4e00 && first <= 0x9fff;
    if (!lastCjk && !firstCjk) return '$previous $line';
    return '$previous$line';
  }

  // ---------------------------------------------------------------------------
  // 卷
  // ---------------------------------------------------------------------------

  static _VolumeAcc? _parseVolumeHeading(String block) {
    var match = RegExp(r'^卷([一二三四五六七八九十百零〇\d]+)\s*[：:]').firstMatch(block);
    match ??= RegExp(r'^第([一二三四五六七八九十百零〇\d]+)卷\s*[：:]').firstMatch(block);
    if (match == null) return null;
    final index = _cn(match.group(1)!);
    if (index == null || index <= 0) return null;
    final rest = block.substring(match.end);

    final titleMatch = RegExp(r'《([^》]+)》').firstMatch(rest);
    final title = titleMatch?.group(1)?.trim() ?? '';

    var min = 0;
    var max = 0;
    var realm = '';
    final paren = RegExp(r'[（(]([^）)]*)[）)]').firstMatch(rest);
    final meta = paren?.group(1)?.trim() ?? '';
    if (meta.isNotEmpty) {
      final range = RegExp(r'(\d+)\s*[—\-–~～至到]\s*(\d+)').firstMatch(meta);
      if (range != null) {
        min = int.tryParse(range.group(1)!) ?? 0;
        max = int.tryParse(range.group(2)!) ?? 0;
        // 作者把区间写反（「约50—30章」）时按小—大归一，
        // 否则占位章数会算出负数、卷卡片会显示奇怪区间。
        if (min > 0 && max > 0 && min > max) {
          final swap = min;
          min = max;
          max = swap;
        }
      }
      final parts = meta.split(RegExp(r'[|｜]'));
      if (parts.length > 1) {
        realm = parts.sublist(1).join('|').trim();
        // 「约25—30章 | 蕴灵 → 铭印」→ 取箭头两侧；「归衡巅峰」原样保留
        final arrow = RegExp(
                r'([\u4e00-\u9fff]{2,6})\s*(?:→|->|—>)\s*([\u4e00-\u9fff]{2,6})')
            .firstMatch(realm);
        if (arrow != null) {
          realm = '${arrow.group(1)} → ${arrow.group(2)}';
        }
      }
    }
    return _VolumeAcc(
        index: index, title: title, min: min, max: max, realm: realm);
  }

  static _TableVolumeInfo? _parseVolumeTableRow(String block) {
    // PDF 抽出来的卷表行可能写成「卷一 《沉渊暗渡》 舞台 风味 境界 身份」，
    // 单元格之间不一定有分隔符；只认卷名，能切出 2+ 空格列时再补风味/身份。
    final match = RegExp(r'^卷\s*([一二三四五六七八九十百零〇\d]+)\s*《([^》]+)》\s*(.*)$')
        .firstMatch(block);
    if (match == null) return null;
    final index = _cn(match.group(1)!);
    if (index == null || index <= 0) return null;
    final title = match.group(2)!.trim();
    final rest = match.group(3)!.trim();
    final parts = rest
        .split(RegExp(r'\s{2,}'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    return _TableVolumeInfo(
      index: index,
      title: title,
      stage: parts.isNotEmpty ? parts[0] : '',
      flavor: parts.length > 1 ? parts[1] : '',
      realm: parts.length > 2 ? parts[2] : '',
      identity: parts.length > 3 ? parts[3] : '',
    );
  }

  static String _realmChain(List<_VolumeAcc> volumes) {
    final chain = <String>[];
    for (final volume in volumes) {
      final realm = volume.realm.trim();
      if (realm.isEmpty) continue;
      final parts = realm.split(RegExp(r'\s*(?:→|->|—>)\s*'));
      for (final part in parts) {
        final clean = part.trim().replaceFirst(RegExp(r'巅峰$'), '');
        if (clean.isEmpty) continue;
        if (!chain.contains(clean)) chain.add(clean);
      }
    }
    if (chain.length < 2) return '';
    return '境界跃迁：${chain.join(' → ')}';
  }

  // ---------------------------------------------------------------------------
  // 实体
  // ---------------------------------------------------------------------------

  static _ParsedEntity? _parseBulletEntity(String block,
      {required String section}) {
    var body = block.replaceFirst(RegExp(r'^●\s*'), '').trim();
    if (body.isEmpty) return null;
    // 去掉「1.」这类序号
    body = body.replaceFirst(RegExp(r'^\d{1,2}[.、．]\s*'), '');
    final bracket = RegExp(r'^【([^】]{1,16})】').firstMatch(body);
    String name;
    var rest = body;
    if (bracket != null) {
      name = bracket.group(1)!;
      rest = body.replaceFirst(bracket.group(0)!, '').trim();
    } else {
      final split = RegExp(r'^([^（(：:，,]{2,20})\s*[（(：:]').firstMatch(body);
      if (split == null) return null;
      name = split.group(1)!.trim();
      rest = body.substring(split.end - 1).trim();
    }
    name = _cleanName(name);
    if (name.isEmpty) return null;
    final summary = _cap(
      rest
          .replaceFirst(RegExp(r'^[（(][^）)]*[）)]\s*'), '')
          .replaceFirst(RegExp(r'^[：:]\s*'), '')
          .trim(),
      400,
    );
    final kind = _kindFor(name, body, section);
    return _ParsedEntity(
      name: name,
      kind: kind,
      aliases: const [],
      summary: summary.isEmpty ? _cap(body, 400) : summary,
      importance: _guessImportance(body, section, name: name),
    );
  }

  /// `【借】· 柳三娘 浮萍船城…` / `【曲三江】（…）：…` / `【藏私】：…`
  static _ParsedEntity? _parseBracketRow(String block,
      {required String section}) {
    final match =
        RegExp(r'^【([^】]{1,16})】(?:·\s*([\u4e00-\u9fff·]{2,16}))?(.*)$')
            .firstMatch(block);
    if (match == null) return null;
    final code = match.group(1)!.trim();
    var name = (match.group(2) ?? '').trim();
    final rest = (match.group(3) ?? '').trim();
    final hasDot = name.isNotEmpty;
    final aliases = <String>[];
    if (name.isEmpty) {
      // `【曲三江】（…）：…`：代号位置就是名字
      name = code;
    } else {
      aliases.add(code);
    }
    if (name.isEmpty) return null;
    final summary = rest
        .replaceFirst(RegExp(r'^[（(][^）)]*[）)]\s*'), '')
        .replaceFirst(RegExp(r'^[：:]\s*'), '')
        .trim();
    // 有「· 姓名」的是心斋八子这类人物行；否则是【招法】/【势力】等名称行
    final kind = hasDot
        ? 'character'
        : (section == '修炼' || section == '金手指'
            ? 'concept'
            : _kindFor(name, block, section));
    return _ParsedEntity(
      name: _cleanName(name),
      kind: kind,
      aliases: aliases,
      summary: _cap(summary.isEmpty ? block : summary, 400),
      importance:
          kind == 'concept' ? 3 : _guessImportance(block, section, name: name),
    );
  }

  static String _kindFor(String name, String desc, String section) {
    // 机制/规则/关系类名称优先判为概念（「派系撕裂与博弈」「利益链条」等）
    if (RegExp(r'(博弈|链条|机制|铁律|法则|规则|边界|代表|归口|活路|体系|流程|契约|代价)').hasMatch(name)) {
      return 'concept';
    }
    switch (section) {
      case '天地格局':
        if (desc.contains('天条') ||
            desc.contains('规则') ||
            desc.contains('铁律') ||
            desc.contains('体系')) {
          return 'concept';
        }
        if (desc.contains('衙门') || desc.contains('势力') || desc.contains('系统')) {
          return 'faction';
        }
        return 'location';
      case '地理':
        return 'location';
      case '修炼':
      case '金手指':
        return 'concept';
      case '心斋':
      case '群像':
      case '主角':
      case '高层':
        return 'character';
      case '以乱破制':
        return 'concept';
    }
    if (_factionSuffix.hasMatch(name)) return 'faction';
    if (_locationSuffix.hasMatch(name)) return 'location';
    if (desc.contains('势力') || desc.contains('门派') || desc.contains('宗门')) {
      return 'faction';
    }
    return 'concept';
  }

  static int _guessImportance(String text, String section, {String name = ''}) {
    if (name == '顾识' || name.contains('主角')) return 5;
    if (name.contains('终极') ||
        name.contains('幕后') ||
        name.contains('首席') ||
        text.contains('终极') ||
        text.contains('幕后') ||
        text.contains('劲敌') ||
        text.contains('核心')) {
      return 4;
    }
    if (section == '心斋' || section == '高层' || section == '群像') return 4;
    return 3;
  }

  static List<EntityOutlineDraft> _dedupeEntities(
      List<EntityOutlineDraft> input) {
    final byName = <String, EntityOutlineDraft>{};
    for (final entity in input) {
      final key = entity.name.trim();
      if (key.isEmpty) continue;
      if (RegExp(r'^[\s。，、；：:·\.\-—]+$').hasMatch(key)) continue;
      // 描述以标点开头：表格串行时切出来的残片，丢弃
      if (RegExp(r'^[；;、，,。.·—\-]').hasMatch(entity.summary)) continue;
      // 描述只剩标点（表格串行时常见）的实体直接丢弃
      final meaningful =
          entity.summary.replaceAll(RegExp(r'[\s。，、；：:！？!?…—\-（）()「」『』]'), '');
      if (meaningful.length < 2 && entity.aliases.isEmpty) continue;
      final existing = byName[key];
      if (existing == null) {
        byName[key] = entity;
        continue;
      }
      final betterSummary = entity.summary.length > existing.summary.length
          ? entity.summary
          : existing.summary;
      final kind = existing.kind == 'concept' && entity.kind != 'concept'
          ? entity.kind
          : existing.kind;
      final aliases = {...existing.aliases, ...entity.aliases}.toList();
      byName[key] = EntityOutlineDraft(
        name: key,
        kind: kind,
        aliases: aliases,
        summary: betterSummary,
        importance: existing.importance > entity.importance
            ? existing.importance
            : entity.importance,
      );
    }
    final out = byName.values.toList()
      ..sort((a, b) {
        final byImportance = b.importance.compareTo(a.importance);
        if (byImportance != 0) return byImportance;
        return a.name.compareTo(b.name);
      });
    return out;
  }

  // ---------------------------------------------------------------------------
  // 小工具
  // ---------------------------------------------------------------------------

  static String _sectionKey(String title) {
    if (title.contains('天地格局') || title.contains('历史包浆')) return '天地格局';
    if (title.contains('风土板块') || title.contains('市井')) return '地理';
    if (title.contains('双轨修炼') || title.contains('修炼体系')) return '修炼';
    if (title.contains('金手指')) return '金手指';
    if (title.contains('核心主角')) return '主角';
    if (title.contains('心斋八子')) return '心斋';
    if (title.contains('群像')) return '群像';
    if (title.contains('祀天监高层') || title.contains('域外系统')) return '高层';
    if (title.contains('以乱破制')) return '以乱破制';
    return '';
  }

  static String _labelBase(String label) =>
      label.split(RegExp(r'[（(]')).first.trim();

  static String _cleanName(String raw) {
    var name = raw.trim();
    name = name
        .replaceAll(RegExp(r'^[【\[《]'), '')
        .replaceAll(RegExp(r'[】\]》]$'), '');
    name = name.replaceFirst(RegExp(r'^\d{1,2}[.、．]\s*'), '');
    name = name.replaceFirst(RegExp(r'^[·•\-\s]+'), '');
    name = name.replaceAll(RegExp(r'\s+'), '');
    name = name.replaceAll(RegExp(r'[，,。；;：:、/]'), '');
    return name.trim();
  }

  static int? _cn(String raw) => int.tryParse(raw) ?? chineseToInt(raw);

  static String _cap(String text, int max) {
    final flat = text.replaceAll(RegExp(r'[ \t]+'), ' ').trim();
    if (flat.length <= max) return flat;
    return '${flat.substring(0, max)}…';
  }

  static final _factionSuffix = RegExp(r'(宗|监|阁|帮|门|教|会|盟|斋|局|队|府|堂|殿|司|营|城)$');
  static final _locationSuffix =
      RegExp(r'(泽|原|沼|带|山|谷|渡|关|川|域|骸|雾|宫|塔|楼|岛|海|矿|荒|洲|陵|窟)$');

  static const _genericNames = {
    '主角',
    '心斋',
    '天地',
    '世界',
    '势力',
    '设定',
    '卷一',
    '卷二',
    '卷三',
    '卷四',
    '卷五',
    '卷六',
    '卷七',
  };
}

class _VolumeAcc {
  _VolumeAcc({
    required this.index,
    this.title = '',
    this.min = 0,
    this.max = 0,
    this.realm = '',
  });

  final int index;
  String title;
  int min;
  int max;
  String realm;
  final summaryParts = <String>[];
  final goalParts = <String>[];

  bool get isEmpty =>
      title.trim().isEmpty &&
      realm.trim().isEmpty &&
      min == 0 &&
      max == 0 &&
      summaryParts.isEmpty &&
      goalParts.isEmpty;
}

class _TableVolumeInfo {
  const _TableVolumeInfo({
    required this.index,
    required this.title,
    this.stage = '',
    this.flavor = '',
    this.realm = '',
    this.identity = '',
  });

  final int index;
  final String title;
  final String stage;
  final String flavor;
  final String realm;
  final String identity;
}

class _ParsedEntity {
  const _ParsedEntity({
    required this.name,
    required this.kind,
    this.aliases = const [],
    this.summary = '',
    this.importance = 3,
  });

  final String name;
  final String kind;
  final List<String> aliases;
  final String summary;
  final int importance;
}
