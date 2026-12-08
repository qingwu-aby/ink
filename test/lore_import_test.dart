import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/data/db/app_database.dart';
import 'package:kedao/domain/lore/lore_import.dart';
import 'package:kedao/domain/lore/lore_parser.dart';
import 'package:kedao/domain/taxonomy.dart';

// 「导入设定」这条链的核心承诺是：只动实体 / 关系 / 总纲，不产生任何章节。
// 所以这里把解析（认不认得出）和落库（会不会串、会不会重复）分开钉死。

AppDatabase open() => AppDatabase.forTesting(NativeDatabase.memory());

LoreEntry entry(String name, EntityKind kind,
        {String summary = '', List<String> aliases = const []}) =>
    LoreEntry(name: name, kind: kind, summary: summary, aliases: aliases);

void main() {
  group('LoreParser', () {
    test('Markdown 小标题 + 列表 + 表格 + 两种关系写法', () {
      final doc = LoreParser.parse('''
# 世界观

九州大陆，灵气复苏三百年。北境有妖。

## 力量体系
- 炼气：一至九层，修士入门
- 筑基：丹成入道

## 人物
- 沈砚之（别名：沈捕头）：北镇抚司捕快，二十八岁
- 苏鸢：药铺医女

## 势力
| 名字 | 类型 | 描述 |
| --- | --- | --- |
| 北镇抚司 | 组织 | 朝廷鹰犬 |

## 地点
- 长夜城：北境边城

## 关系
- 沈砚之 → 苏鸢：青梅竹马（friend）
- 苏鸢 是 沈砚之 的师妹
''');

      expect(doc.entries, hasLength(6));
      final shen = doc.entries.firstWhere((e) => e.name == '沈砚之');
      expect(shen.kind, EntityKind.character);
      expect(shen.aliases, contains('沈捕头'));
      expect(shen.summary, contains('北镇抚司'));

      expect(
        doc.entries.firstWhere((e) => e.name == '北镇抚司').kind,
        EntityKind.faction,
      );
      expect(
        doc.entries.firstWhere((e) => e.name == '北镇抚司').summary,
        contains('朝廷鹰犬'),
      );
      expect(
        doc.entries.firstWhere((e) => e.name == '长夜城').kind,
        EntityKind.location,
      );
      expect(
        doc.entries.firstWhere((e) => e.name == '炼气').kind,
        EntityKind.concept,
      );

      expect(doc.relations, hasLength(2));
      final first = doc.relations.first;
      expect(first.from, '沈砚之');
      expect(first.to, '苏鸢');
      expect(first.kind, 'friend');
      expect(first.note, contains('青梅竹马'));

      final second = doc.relations.last;
      expect(second.from, '苏鸢');
      expect(second.to, '沈砚之');
      expect(second.kind, 'peer');

      expect(doc.worldview, contains('九州大陆'));
      expect(doc.worldview, contains('## 力量体系'));
    });

    test('【】/ 一、小标题与「人物：」「人物关系：」', () {
      final doc = LoreParser.parse('''
【世界观】
天玄大陆，以武为尊。

一、人物
沈砚之：北镇抚司捕快
苏鸢：药铺医女

人物关系：
沈砚之 -> 苏鸢：同门
''');

      expect(doc.entries.map((e) => e.name), containsAll(['沈砚之', '苏鸢']));
      expect(
        doc.entries.firstWhere((e) => e.name == '苏鸢').kind,
        EntityKind.character,
      );
      expect(doc.relations, hasLength(1));
      expect(doc.relations.single.kind, 'peer');
      expect(doc.worldview, contains('天玄大陆'));
    });

    test('纯散文：不硬凑条目，整段进世界观', () {
      final doc = LoreParser.parse(
        '沈砚之推开北镇抚司的门，雨声灌进来。他想起苏鸢说过的话，'
        '那年长夜城的雪下得很大。',
      );
      expect(doc.entries, isEmpty);
      expect(doc.relations, isEmpty);
      expect(doc.worldview, contains('北镇抚司'));
      expect(doc.isEmpty, isFalse);
    });

    test('同名条目合并：概要取长的、别名取并集', () {
      final doc = LoreParser.parse('''
## 人物
- 沈砚之：捕快
- 沈砚之（别名：沈捕头）：北镇抚司捕快，二十八岁
''');
      expect(doc.entries, hasLength(1));
      expect(doc.entries.single.summary, contains('二十八岁'));
      expect(doc.entries.single.aliases, contains('沈捕头'));
    });
  });

  group('importLore', () {
    test('只建实体和关系，不建章节；世界观写进总纲核心前提', () async {
      final db = open();
      addTearDown(db.close);
      final projectId = await db.createProject(title: '长夜行');

      final outcome = await importLore(
        db: db,
        projectId: projectId,
        entries: [
          entry('沈砚之', EntityKind.character,
              summary: '北镇抚司捕快', aliases: ['沈捕头']),
          entry('苏鸢', EntityKind.character, summary: '药铺医女'),
        ],
        relations: const [
          LoreEntryRelation(from: '沈砚之', to: '苏鸢', kind: 'friend', note: '青梅竹马'),
        ],
        worldview: '九州大陆，灵气复苏三百年。',
      );

      expect(outcome.createdEntities, 2);
      expect(outcome.mergedEntities, 0);
      expect(outcome.createdRelations, 1);
      expect(outcome.skippedRelations, 0);
      expect(outcome.worldviewWritten, isTrue);

      expect(await db.chaptersOf(projectId), isEmpty);
      final entities = await db.entitiesOf(projectId);
      expect(entities, hasLength(2));
      final shen = entities.firstWhere((e) => e.name == '沈砚之');
      expect(shen.kind, 'character');
      expect(shen.aliases, contains('沈捕头'));
      expect(shen.summary, '北镇抚司捕快');

      final relations = await db.relationsOf(projectId);
      expect(relations, hasLength(1));
      final su = entities.firstWhere((e) => e.name == '苏鸢');
      expect(relations.single.fromId, shen.id);
      expect(relations.single.toId, su.id);
      expect(relations.single.kind, 'friend');

      final plan = await db.bookPlanOf(projectId);
      expect(plan?.premise, contains('九州大陆'));
    });

    test('已有实体按名字 / 别名对上：不重复建，只补空概要与别名', () async {
      final db = open();
      addTearDown(db.close);
      final projectId = await db.createProject(title: '长夜行');
      final existingId = await db.createEntity(
        projectId: projectId,
        name: '沈砚之',
        kind: 'character',
        aliases: const ['沈捕头'],
      );

      final outcome = await importLore(
        db: db,
        projectId: projectId,
        entries: [
          entry('沈砚之', EntityKind.character,
              summary: '北镇抚司捕快', aliases: ['沈大人', '沈捕头']),
          entry('苏鸢', EntityKind.character),
        ],
        relations: const [
          LoreEntryRelation(from: '沈捕头', to: '苏鸢', kind: 'peer'),
        ],
      );

      expect(outcome.createdEntities, 1);
      expect(outcome.mergedEntities, 1);
      expect(await db.entitiesOf(projectId), hasLength(2));

      final shen = (await db.getEntity(existingId))!;
      expect(shen.summary, '北镇抚司捕快');
      expect(shen.aliases, contains('沈大人'));
      // 已有别名不重复追加。
      expect('沈捕头'.allMatches(shen.aliases).length, 1);

      // 关系的一端用的是已有别名，也要能连上。
      final relations = await db.relationsOf(projectId);
      expect(relations, hasLength(1));
      expect(relations.single.fromId, existingId);
    });

    test('关系缺一端就跳过，不瞎建实体', () async {
      final db = open();
      addTearDown(db.close);
      final projectId = await db.createProject(title: '长夜行');

      final outcome = await importLore(
        db: db,
        projectId: projectId,
        entries: [entry('沈砚之', EntityKind.character)],
        relations: const [
          LoreEntryRelation(from: '沈砚之', to: '路人甲', kind: 'enemy'),
        ],
      );

      expect(outcome.createdEntities, 1);
      expect(outcome.createdRelations, 0);
      expect(outcome.skippedRelations, 1);
      expect(await db.relationsOf(projectId), isEmpty);
      expect(await db.entitiesOf(projectId), hasLength(1));
    });

    test('总纲已有核心前提时，世界观追加到备注而不是覆盖', () async {
      final db = open();
      addTearDown(db.close);
      final projectId = await db.createProject(title: '长夜行');
      await db.saveBookPlan(projectId: projectId, premise: '已有的核心前提');

      await importLore(
        db: db,
        projectId: projectId,
        entries: const [],
        relations: const [],
        worldview: '九州大陆，灵气复苏三百年。',
      );

      final plan = await db.bookPlanOf(projectId);
      expect(plan?.premise, '已有的核心前提');
      expect(plan?.notes, contains('世界观（导入）'));
      expect(plan?.notes, contains('九州大陆'));
    });

    test('同一份文档导两次不会长出重复关系', () async {
      final db = open();
      addTearDown(db.close);
      final projectId = await db.createProject(title: '长夜行');
      final entries = [
        entry('沈砚之', EntityKind.character),
        entry('苏鸢', EntityKind.character),
      ];
      const relations = [
        LoreEntryRelation(from: '沈砚之', to: '苏鸢', kind: 'friend'),
      ];

      await importLore(
          db: db, projectId: projectId, entries: entries, relations: relations);
      final second = await importLore(
          db: db, projectId: projectId, entries: entries, relations: relations);

      expect(second.createdEntities, 0);
      expect(second.createdRelations, 0);
      expect(await db.entitiesOf(projectId), hasLength(2));
      expect(await db.relationsOf(projectId), hasLength(1));
    });
  });
}
