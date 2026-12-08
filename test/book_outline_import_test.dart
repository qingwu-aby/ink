import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/data/db/app_database.dart';
import 'package:kedao/domain/outline/book_outline_import.dart';
import 'package:kedao/domain/outline/book_outline_parser.dart';

/// 书级总纲（没有「第 N 章」）的导入链路。
///
/// 这里用《长生天》真实文档的**排版骨架**做 fixture：卷表行是单空格、
/// 表格单元格各占一行、心斋八子是「【代号】· 姓名」、落子表是「卷一 …」，
/// 都是最容易把解析带偏的坑。
const _bookDoc = '''
《长生天》全书总纲
模块一：浩瀚天地，风土百艺与七境
一、 天地格局、历史包浆与不可知奇观
长生天笼罩诸界，只求循环不断，天条的征调轻重随天地总亏空动态收紧。
● 长生天（天条）： 笼罩诸界的无形稳态意志，只求循环不断。
● 祀天监（执律衙门）： 掌管定额、调度、清查三职。
二、 四大风土板块、多门派对立与市井烟火
地理板块 地貌气候与自然生态 文明风貌与市井烟火 硬通货与衣食阶级
沉渊矿带（底层起点·擘天宗西矿所在）终年不见天日、地火与黑水交织的苦寒地带。
百工荒原（卷三边缘—卷五支线） 土地贫瘠、风沙如刀，盛产奇金异铁与地火矿脉。
三、 双轨修炼体系：官修七境 vs 民间阴行百艺
1. 官修七境（脆皮高攻 · 体制赋能）
境界 阶层定位与实际战力 致命弱点（如何被以弱胜强） 顾识的破局实招（无雷达·纯规则）
一境：蕴灵 底层劳力。压缩灵气入气海，催动基础符箓与矿镐法器。
二境：铭印 贴标执事（内门/管事）。骨血刻有宗门官印，可调动局部灵脉。
【藏私】： 明面卡死保底线装废柴，将超额修炼产生的灵息异常挪进矿道死阵。
【私印】： 残胚拓印残次官印，白嫖假腰牌合法进出禁地。
四、 金手指"残胚"与六大底层铁律
● 残胚本质（牧天阁系统的无铭核心阀 · 挪劫转嫁）： 只保留最原始的挪劫转嫁属性。
模块二：众生百态、多维群像与社会关系网
一、 核心主角与擘天宗前期支点
1. 顾识（主角）与三段式心境弧光
● 人设底色： 明面胆小老实、循规蹈矩；暗面清醒实用、极度护短。
● 三段式心境蜕变： 前期纯求生，中期见众生，后期定本心。
2. 擘天宗核心搭档与利益网
● 裴照（亦师亦敌的共犯）： 擘天宗巡检使，夹在死数与烂摊子之间的活规矩。
二、 心斋八子：贯通官面与阴行百艺的"八根暗桩"
【借】· 柳三娘 浮萍船城"鬼市"庄家兼典当行大掌柜 洗货造假与黑铁牌庄家。
【观】· 瞎眼周 擘天宗外门修灯匠 物理盲点测绘与驯鼠破阵。
三、 六大"非心斋"核心群像
1. 横向江湖·沉船帮大当家【曲三江】（卷二—卷四核心盟友/对手）： 跑黑水航道的跨泽走私漕帮总把头。
四、 祀天监高层与域外系统势力
1. 祀天监高层（体面克制的"牧羊人"）
● 严恪（高阶泽·大衡官，五境司命，卷四劲敌）： 清瘦儒雅、不贪不腐。
● 文渊（祀天监掌印首辅，六境归衡，卷五劲敌）： 温和慈祥如书院院长。
2. 域外系统势力（跨界抽血产业链）
● 底层探路者·陆沉（卷二劲敌）： 携牧天阁新制系统潜入擘天宗。
3. 牧天阁全书跨界落子阶梯表
卷次 牧天阁的落子 跨界抽血模式 顾识对幕后黑手的认知跃迁
卷一 丹田残胚 + 七日灵脉缺口 低端试水 矿奴耗材
卷二 内供线全面崩盘 中层铺线 认知跃迁
模块三：全书宏观风土画卷、核心冲突与爽点地图（卷一至卷七）
叙事总引擎： 一卷一地理文明、一卷一题材、一卷一境界跃迁。
卷次 卷名 核心舞台与地理文明 差异化题材风味 境界跃迁 身份跃迁
卷一 《沉渊暗渡》 沉渊矿带·擘天宗西矿 + 黑水渡口 矿区生存 + 渡口暗涌与底层暗斗 蕴灵 → 铭印 验砂押车杂役 → 免抽检内供执事
卷二 《内供暗局》 擘天宗内门 + 浮萍船城黑市 坊市阴行 + 悬疑抓内鬼（双向追猎） 铭印 → 筑序 内供执事 → 宗门实权长老
卷一：《沉渊暗渡》（约25—30章 | 蕴灵 → 铭印）
● 舞台与风土： 沉渊矿带擘天宗西矿与黑水渡口交界。
● 核心冲突与失控链： 西矿突降加产翻倍新规，顾识强忍残胚反噬卡住押砂定额。
● 破局与大爽点： 偷走裴照私吞母液，逼得裴照签下共犯契约。
● 伏笔与下卷钩子： 内供灵脉每隔七天凭空蒸发，引出外域窃贼陆沉。
卷二：《内供暗局》（约80—100章 | 铭印 → 筑序）
● 舞台与风土： 大雾弥漫、建在巨兽背甲与连环大船上的浮萍船城。
● 核心冲突与失控链： 顾识攒局围杀天外窃贼陆沉，潮汐剑宗与御兽骨门乱战。
● 破局与大爽点： 当场拆解天外窃贼，踏入三境·筑序。
● 伏笔与下卷钩子： 卷末老郑头惨死，顾识心境出现裂痕。
''';

void main() {
  group('BookOutlineParser', () {
    late BookOutlineParseResult parsed;

    setUpAll(() {
      parsed = BookOutlineParser.parse(_bookDoc);
    });

    test('识别书级总纲：卷、区间、境界、总纲', () {
      expect(parsed.hasBookLevel, isTrue);
      expect(parsed.chapters, isEmpty, reason: '没有第 N 章就不该造章节');

      expect(parsed.volumes.length, 2);
      final first = parsed.volumes.first;
      expect(first.index, 1);
      expect(first.title, '沉渊暗渡');
      expect(first.expectedChaptersMin, 25);
      expect(first.expectedChaptersMax, 30);
      expect(first.realmSpan, contains('蕴灵'));
      expect(first.goal, contains('偷走裴照私吞母液'));
      expect(first.summary, contains('舞台：'));

      expect(parsed.plan.premise, contains('长生天'));
      expect(parsed.plan.mainArc, contains('蕴灵 → 铭印 → 筑序'));
    });

    test('占位章数量按区间中点算', () {
      expect(parsed.volumes[0].placeholderCount, 28);
      expect(parsed.volumes[1].placeholderCount, 90);
      expect(parsed.placeholderChapterTotal, 118);
    });

    test('实体分类：主角/心斋/高层/境界/招法', () {
      EntityOutlineDraft? find(String name) {
        for (final entity in parsed.entities) {
          if (entity.name == name) return entity;
        }
        return null;
      }

      final hero = find('顾识');
      expect(hero, isNotNull);
      expect(hero!.kind, 'character');
      expect(hero.importance, 5);
      expect(hero.summary, contains('人设底色'));

      final liu = find('柳三娘');
      expect(liu, isNotNull);
      expect(liu!.kind, 'character');
      expect(liu.aliases, contains('借'));

      final yan = find('严恪');
      expect(yan, isNotNull);
      expect(yan!.kind, 'character');

      final realm = find('蕴灵');
      expect(realm, isNotNull);
      expect(realm!.kind, 'concept');

      final skill = find('藏私');
      expect(skill, isNotNull);
      expect(skill!.kind, 'concept');

      final qu = find('曲三江');
      expect(qu, isNotNull);
      expect(qu!.kind, 'character');
    });

    test('不重建表格：表头/落子表/卷表行都不落成实体', () {
      final names = parsed.entities.map((entity) => entity.name).toList();
      for (final noise in ['地理板块', '卷次', '卷一', '境界', '阶段']) {
        expect(names, isNot(contains(noise)));
      }
      expect(parsed.warnings.join('\n'), contains('没有「第 N 章」'));
      expect(parsed.warnings.join('\n'), contains('跳过了'));
    });
  });

  group('applyBookOutlineImport', () {
    late AppDatabase db;
    late int projectId;
    late BookOutlineParseResult parsed;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      projectId = await db.createProject(title: '长生天');
      parsed = BookOutlineParser.parse(_bookDoc);
    });

    tearDown(() => db.close());

    Future<BookOutlineImportPlan> plan() =>
        planBookOutlineImport(db, projectId: projectId, result: parsed);

    test('默认不建占位章：只写总纲/卷/实体', () async {
      final importPlan = await plan();
      final outcome = await applyBookOutlineImport(
        db,
        projectId: projectId,
        plan: importPlan,
      );

      expect(outcome.createdPlaceholders, 0);
      expect(await db.chaptersOf(projectId), isEmpty);
      expect((await db.volumesOf(projectId)).length, 2);
      expect((await db.entitiesOf(projectId)).length, importPlan.entityRows.length);
      expect((await db.bookPlanOf(projectId))!.premise, contains('长生天'));
    });

    test('打开开关才按中点建占位章，并归到对应卷', () async {
      final importPlan = await plan();
      final outcome = await applyBookOutlineImport(
        db,
        projectId: projectId,
        plan: importPlan,
        createPlaceholderChapters: true,
      );

      expect(outcome.createdPlaceholders, 118);
      final chapters = await db.chaptersOf(projectId);
      expect(chapters.length, 118);
      expect(chapters.every((chapter) => chapter.volumeId != null), isTrue);
      expect(chapters.every((chapter) => chapter.title.isEmpty), isTrue);
      expect(chapters.where((chapter) => chapter.volumeId == 1).length, 28);
      expect(chapters.where((chapter) => chapter.volumeId == 2).length, 90);
    });

    test('重复导入幂等：不重复建卷/实体/占位章', () async {
      final first = await plan();
      await applyBookOutlineImport(
        db,
        projectId: projectId,
        plan: first,
        createPlaceholderChapters: true,
      );
      final second = await applyBookOutlineImport(
        db,
        projectId: projectId,
        plan: await plan(),
        createPlaceholderChapters: true,
      );

      expect(second.createdVolumes, 0);
      expect(second.createdEntities, 0);
      expect(second.createdPlaceholders, 0);
      expect((await db.volumesOf(projectId)).length, 2);
      expect((await db.entitiesOf(projectId)).length, first.entityRows.length);
      expect((await db.chaptersOf(projectId)).length, 118);
    });

    test('已有卷只补空：补上区间与境界，不覆盖已有内容', () async {
      final volumeId = await db.createVolume(
        projectId: projectId,
        title: '沉渊暗渡',
        goal: '手写的卷目标',
      );
      final outcome = await applyBookOutlineImport(
        db,
        projectId: projectId,
        plan: await plan(),
      );

      expect(outcome.createdVolumes, 1);
      expect(outcome.filledVolumes, 1);
      final volumes = await db.volumesOf(projectId);
      final existing = volumes.firstWhere((volume) => volume.id == volumeId);
      expect(existing.goal, '手写的卷目标');
      expect(existing.expectedChaptersMin, 25);
      expect(existing.expectedChaptersMax, 30);
      expect(existing.realmSpan, contains('蕴灵'));
      expect(existing.summary, isNotEmpty);
    });
  });
}
