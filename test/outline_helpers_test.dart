import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kedao/data/db/app_database.dart';
import 'package:kedao/features/entities/facts_panel.dart';
import 'package:kedao/features/outline/beat_matrix_screen.dart';
import 'package:kedao/features/outline/scene_board_screen.dart';
import 'package:kedao/features/timeline/events_screen.dart';

// 只测纯逻辑：这些函数决定卡板怎么分组、矩阵怎么对齐、文件里存什么格式，
// 一旦写错，界面看起来「有内容」但顺序和校验全是错的，比崩溃更难发现。

Chapter chapter(int id, {int index = 1, String title = ''}) => Chapter(
      id: id,
      projectId: 1,
      index: index,
      title: title,
      body: '',
      status: 'draft',
      wordCount: 0,
      note: '',
      updatedAt: DateTime(2026, 1, 1),
    );

Scene scene(
  int id, {
  int chapterId = 1,
  int index = 0,
  String title = '',
  String goal = '',
  String conflict = '',
  String outcome = '',
  String pov = '',
  String status = 'planned',
  String note = '',
}) =>
    Scene(
      id: id,
      projectId: 1,
      chapterId: chapterId,
      index: index,
      title: title,
      goal: goal,
      conflict: conflict,
      outcome: outcome,
      pov: pov,
      status: status,
      note: note,
    );

Plotline plotline(int id,
        {String title = '', int sort = 0, String color = ''}) =>
    Plotline(id: id, projectId: 1, title: title, color: color, sort: sort);

PlotlineBeat beat(
  int id, {
  required int plotlineId,
  required int chapterId,
  String label = '',
  String kind = 'beat',
  int sort = 0,
}) =>
    PlotlineBeat(
      id: id,
      plotlineId: plotlineId,
      projectId: 1,
      chapterId: chapterId,
      label: label,
      kind: kind,
      sort: sort,
    );

StoryEvent storyEvent(
  int id, {
  int? chapterId,
  String title = '',
  String kind = 'plot',
  int order = 0,
  String participants = '[]',
  String whenText = '',
}) =>
    StoryEvent(
      id: id,
      projectId: 1,
      chapterId: chapterId,
      title: title,
      detail: '',
      participants: participants,
      whenText: whenText,
      kind: kind,
      order: order,
    );

void main() {
  group('场景卡板：分组与筛选', () {
    test('按章节分组时章按 index 排序，章内按场景 index 排序，空章保留', () {
      final chapters = [chapter(2, index: 2), chapter(1, index: 1)];
      final scenes = [
        scene(11, chapterId: 2, index: 2, title: 'C'),
        scene(12, chapterId: 1, index: 1, title: 'A'),
        scene(13, chapterId: 2, index: 0, title: 'B'),
      ];

      final groups = groupScenesByChapter(scenes, chapters);

      expect(groups.map((group) => group.chapter.id), [1, 2]);
      expect(groups[0].scenes.map((item) => item.id), [12]);
      expect(groups[1].scenes.map((item) => item.id), [13, 11]);
    });

    test('空章也会出现在卡板上，方便直接往里加卡', () {
      final groups = groupScenesByChapter(
        [scene(1, chapterId: 1)],
        [chapter(1), chapter(2, index: 2)],
      );

      expect(groups.length, 2);
      expect(groups[1].scenes, isEmpty);
    });

    test('缺三要素才算「没排明白」', () {
      expect(
        sceneNeedsWork(scene(1, goal: '拿到钥匙', conflict: '守卫', outcome: '')),
        isTrue,
      );
      expect(
        sceneNeedsWork(scene(1, goal: '拿到钥匙', conflict: '守卫', outcome: '逃出')),
        isFalse,
      );
      // 纯空白不算填过
      expect(
          sceneNeedsWork(scene(1, goal: '  ', conflict: '守卫', outcome: '逃出')),
          isTrue);
    });

    test('搜索命中标题/三要素/视角/备注，且可与「只看未填」叠加', () {
      final scenes = [
        scene(1,
            title: '柴房夜谈', goal: '问出密信', conflict: '老周装傻', outcome: '换来一句提示'),
        scene(2, title: '雨夜', goal: '', conflict: '追兵', outcome: ''),
        scene(3, title: '晨起', note: '埋一句关于柴房的伏笔'),
      ];

      expect(filterScenes(scenes, query: '柴房').map((item) => item.id), [1, 3]);
      expect(
        filterScenes(scenes, query: '柴房', onlyNeedingWork: true)
            .map((item) => item.id),
        [3],
      );
      expect(filterScenes(scenes, query: '   ').length, 3);
      expect(filterScenes(scenes, onlyNeedingWork: true).map((item) => item.id),
          [2, 3]);
    });

    test('状态 chip 循环推进，未知状态安全落回「待写」', () {
      expect(nextSceneStatus('planned'), 'written');
      expect(nextSceneStatus('written'), 'done');
      expect(nextSceneStatus('done'), 'planned');
      expect(nextSceneStatus('whatever'), 'planned');
    });
  });

  group('情节矩阵：列对齐与空章', () {
    test('章节列按 index 对齐，节拍落到正确的交叉格', () {
      // chapters 故意乱序传入：矩阵列序必须由 index 决定，而不是到达顺序。
      final chapters = [chapter(20, index: 2), chapter(10, index: 1)];
      final plotlines = [
        plotline(2, title: '感情线', sort: 2),
        plotline(1, title: '主线', sort: 1)
      ];
      final beats = [beat(100, plotlineId: 2, chapterId: 10, label: '初遇')];

      final matrix = buildBeatMatrix(
        plotlines: plotlines,
        chapters: chapters,
        beats: beats,
      );

      expect(matrix.map((row) => row.plotline.id), [1, 2]);
      expect(matrix[0].cells, [null, null]);
      expect(matrix[1].cells[0]?.label, '初遇'); // 第 1 章（id 10）
      expect(matrix[1].cells[1], isNull);
    });

    test('同一格重复节拍只认第一条，避免矩阵上叠字', () {
      final matrix = buildBeatMatrix(
        plotlines: [plotline(1)],
        chapters: [chapter(10, index: 1)],
        beats: [
          beat(1, plotlineId: 1, chapterId: 10, label: '先'),
          beat(2, plotlineId: 1, chapterId: 10, label: '后'),
        ],
      );

      expect(matrix[0].cells.single?.label, '先');
    });

    test('没有节拍的章被识别出来，密度按章算而不是按节拍算', () {
      final chapters = [
        chapter(10, index: 1),
        chapter(20, index: 2),
        chapter(30, index: 3)
      ];
      final beats = [
        beat(1, plotlineId: 1, chapterId: 10),
        beat(2, plotlineId: 1, chapterId: 10),
      ];

      expect(chaptersWithoutBeats(chapters, beats), {20, 30});
      expect(beatDensity(chapters, beats), closeTo(1 / 3, 0.0001));
      expect(beatDensity([], beats), 0);
    });

    test('情节线颜色解析：支持 #RRGGBB / RRGGBB，坏值返回 null', () {
      expect(parsePlotlineColor('#37596B'), isNotNull);
      expect(parsePlotlineColor('37596B'), isNotNull);
      expect(parsePlotlineColor('#37596BFF'), isNotNull);
      expect(parsePlotlineColor(''), isNull);
      expect(parsePlotlineColor('oops'), isNull);
    });
  });

  group('事件时间线：分组与参与者格式', () {
    test('无章节事件单独成组并排在最前，章内按 order 排序', () {
      final chapters = [chapter(20, index: 2), chapter(10, index: 1)];
      final events = [
        storyEvent(1, chapterId: 20, title: '第二章后段', order: 5),
        storyEvent(2, chapterId: 10, title: '第一章', order: 0),
        storyEvent(3, title: '开天辟地', kind: 'backstory', order: 1),
        storyEvent(4, chapterId: 20, title: '第二章前段', order: 0),
      ];

      final groups = groupEventsByChapter(events, chapters);

      expect(groups.length, 3);
      expect(groups.first.isStandalone, isTrue);
      expect(groups.first.events.map((event) => event.id), [3]);
      expect(groups[1].chapter?.id, 10);
      expect(groups[2].chapter?.id, 20);
      expect(groups[2].events.map((event) => event.id), [4, 1]);
    });

    test('所属章已被删除的事件退回「前史 / 设定」，不会凭空消失', () {
      final groups = groupEventsByChapter(
        [storyEvent(1, chapterId: 999)],
        [chapter(10, index: 1)],
      );

      expect(groups.single.isStandalone, isTrue);
    });

    test('参与者文本与 JSON 数组互转，去重且容错多种分隔符', () {
      expect(participantsToText('["沈砚","老周"]'), '沈砚、老周');
      expect(
        jsonDecode(participantsFromText('沈砚，老周、沈砚')) as List,
        ['沈砚', '老周'],
      );
      expect(jsonDecode(participantsFromText('  ')) as List, isEmpty);
      expect(participantsOf('["沈砚"]'), ['沈砚']);
    });
  });

  group('实体数值事实', () {
    test('从自由文本里抠数值，抠不到返回 null', () {
      expect(parseFactNumber('练气三层 / 12'), 12);
      expect(parseFactNumber('23'), 23);
      expect(parseFactNumber('-3.5'), -3.5);
      expect(parseFactNumber(''), isNull);
      expect(parseFactNumber('不详'), isNull);
    });

    test('展示格式：有数值时并列给出原文与数值', () {
      expect(formatFactNumber('练气九层', 12), '练气九层（12）');
      expect(formatFactNumber('', 12.5), '12.5');
      expect(formatFactNumber('十二级', null), '十二级');
      expect(formatFactNumber('', null), '—');
    });
  });
}
