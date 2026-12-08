import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kedao/core/theme/palette.dart';
import 'package:kedao/domain/llm/llm_client.dart';
import 'package:kedao/features/ai/candidates_screen.dart';
import 'package:kedao/features/ai/review_panel.dart';
import 'package:kedao/features/editor/editor_screen.dart';
import 'package:kedao/features/style/style_panel.dart';

/// 纯逻辑单测：不建 widget、不连库、不联网。
void main() {
  group('CandidatePayload 解析容错', () {
    test('entity 正常解析（名字去空白、别名保留）', () {
      final payload = CandidatePayload.parse(
        'entity',
        '{"name":" 沈砚 ","kind":"character","summary":"主角，落魄书生","aliases":["沈三","砚哥"]}',
      );
      expect(payload.parsed, isTrue);
      expect(payload.isEntity, isTrue);
      expect(payload.name, '沈砚');
      expect(payload.entityKindKey, 'character');
      expect(payload.summary, '主角，落魄书生');
      expect(payload.aliases, ['沈三', '砚哥']);
      expect(payload.title, '沈砚');
    });

    test('kind 缺失或大小写混乱时，实体默认 character', () {
      final missing = CandidatePayload.parse('ENTITY', '{"name":"老周"}');
      expect(missing.parsed, isTrue);
      expect(missing.entityKindKey, 'character');
      expect(missing.title, '老周');

      final abnormal = CandidatePayload.parse(
          'entity', '{"name":"老周","kind":"???","summary":5}');
      expect(abnormal.parsed, isTrue);
      expect(abnormal.entityKindKey, '???');
      expect(abnormal.summary, '');
    });

    test('relation 解析，证据回落到候选行自身的 evidence', () {
      final payload = CandidatePayload.parse(
        'relation',
        '{"from":"沈砚","to":"老周","kind":"mentor"}',
        evidenceFallback: '「你收我为徒吧。」',
      );
      expect(payload.parsed, isTrue);
      expect(payload.isRelation, isTrue);
      expect(payload.from, '沈砚');
      expect(payload.to, '老周');
      expect(payload.relationKind, 'mentor');
      expect(payload.evidence, '「你收我为徒吧。」');
      expect(payload.title, '沈砚 → 老周');
    });

    test('payload 自带的 evidence 优先于回落值', () {
      final payload = CandidatePayload.parse(
        'relation',
        '{"from":"甲","to":"乙","kind":"other","evidence":"原文证据"}',
        evidenceFallback: '回落',
      );
      expect(payload.evidence, '原文证据');
    });

    test('不是 JSON 时降级，原始文本仍可展示', () {
      final payload = CandidatePayload.parse('entity', '不是 JSON');
      expect(payload.parsed, isFalse);
      expect(payload.rawText, '不是 JSON');
      expect(payload.title, '（没有名字的实体）');
      expect(payload.evidence, '');
    });

    test('字段类型不符也算解析失败', () {
      final payload = CandidatePayload.parse('entity', '{"name":123}');
      expect(payload.parsed, isFalse);
      expect(payload.rawText, '{"name":123}');
    });

    test('空 payload 与未知 kind 都降级', () {
      expect(CandidatePayload.parse('entity', '   ').parsed, isFalse);

      final unknown = CandidatePayload.parse('timeline', '{"name":"x"}');
      expect(unknown.parsed, isFalse);
      expect(unknown.isEntity, isFalse);
      expect(unknown.isRelation, isFalse);
      expect(unknown.title, contains('timeline'));
    });

    test('别名里的非字符串条目被忽略', () {
      final payload = CandidatePayload.parse(
        'entity',
        '{"name":"沈砚","aliases":["沈三", 42, null, {"name":"砚"},""]}',
      );
      expect(payload.parsed, isTrue);
      expect(payload.aliases, ['沈三', '砚']);
    });

    test('relation 缺端点解析失败', () {
      final payload =
          CandidatePayload.parse('relation', '{"from":"沈砚","kind":"mentor"}');
      expect(payload.parsed, isFalse);
    });

    test('JSON 顶层是数组时降级', () {
      final payload = CandidatePayload.parse('entity', '["沈砚"]');
      expect(payload.parsed, isFalse);
    });
  });

  group('AiIssue → AiFinding 映射', () {
    test('默认 warning，硬伤关键词升级 high', () {
      expect(
        inferIssueSeverity(
            const AiIssue(title: '称呼不一致', detail: '这里叫少爷，前面叫公子')),
        'warning',
      );
      expect(
        inferIssueSeverity(
            const AiIssue(title: '死人出场', detail: '老周在第 3 章已经身故')),
        'high',
      );
      expect(
        inferIssueSeverity(const AiIssue(title: '关系颠倒', detail: '师徒关系的方向不对')),
        'high',
      );
    });

    test('映射结果：severity / 标题 / 指纹按章区分', () {
      const issues = [
        AiIssue(title: '称呼不一致', detail: '细节'),
        AiIssue(title: '时间线存疑', detail: '三年对不上'),
      ];
      final first = aiFindingsFromIssues(issues, chapterKey: '12');
      final again = aiFindingsFromIssues(issues, chapterKey: '12');
      final otherChapter = aiFindingsFromIssues(issues, chapterKey: '13');

      expect(first, hasLength(2));
      expect(first.first.severity, 'warning');
      expect(first.first.title, '称呼不一致');
      expect(first.first.fingerprint, again.first.fingerprint);
      expect(first.first.fingerprint, isNot(otherChapter.first.fingerprint));
      expect(first.first.fingerprint, startsWith('12-'));
      expect(first.first.fingerprint, isNot(first.last.fingerprint));
    });

    test('同章同标题不同空白视为同一条', () {
      expect(issueFingerprint('称呼  不一致', '7'), issueFingerprint('称呼不一致', '7'));
      expect(
        issueFingerprint('称呼不一致', '7'),
        isNot(issueFingerprint('称呼不一致', '8')),
        reason: '不同章不合并',
      );
    });

    test('空标题兜底成「未命名问题」', () {
      final findings = aiFindingsFromIssues(
        const [AiIssue(title: '  ', detail: '缺名')],
        chapterKey: '1',
      );
      expect(findings.single.title, '未命名问题');
    });
  });

  group('severity 归一化与展示', () {
    test('归一化：兼容数据库旧写法与大小写', () {
      expect(normalizeSeverity('high'), 'high');
      expect(normalizeSeverity('ERROR'), 'high');
      expect(normalizeSeverity('critical'), 'high');
      expect(normalizeSeverity('warning'), 'warning');
      expect(normalizeSeverity('WARN'), 'warning');
      expect(normalizeSeverity('hint'), 'low');
      expect(normalizeSeverity('info'), 'low');
      expect(normalizeSeverity('随便'), 'warning');
    });

    test('文案与图标', () {
      expect(severityLabel('high'), '硬伤');
      expect(severityLabel('warning'), '存疑');
      expect(severityLabel('low'), '轻提示');
      expect(severityLabel('HINT'), '轻提示');

      expect(severityIcon('high'), Icons.error_outline);
      expect(severityIcon('warning'), Icons.warning_amber_rounded);
      expect(severityIcon('low'), Icons.lightbulb_outline);
    });

    test('颜色：浅色用宣纸色板，深色单独提亮', () {
      expect(severityColor('high', Brightness.light), Mo.vermilion);
      expect(severityColor('warning', Brightness.light), Mo.gold);
      expect(severityColor('low', Brightness.light), Mo.jade);
      expect(severityColor('high', Brightness.dark),
          isNot(severityColor('high', Brightness.light)));
      expect(
        severityColor('warning', Brightness.dark),
        isNot(severityColor('warning', Brightness.light)),
      );
      expect(
        severityColor('unknown-value', Brightness.light),
        severityColor('warning', Brightness.light),
        reason: '未知档位按 warning 显示',
      );
    });
  });

  group('自动历史版本节流', () {
    final t0 = DateTime(2026, 1, 1, 12);

    test('没有历史时立即写一份', () {
      expect(shouldRecordAutoVersion(lastAt: null, now: t0), isTrue);
    });

    test('10 分钟内不重复写', () {
      expect(
          shouldRecordAutoVersion(
              lastAt: t0, now: t0.add(const Duration(minutes: 9))),
          isFalse);
      expect(
        shouldRecordAutoVersion(
            lastAt: t0, now: t0.add(const Duration(minutes: 9, seconds: 59))),
        isFalse,
      );
      expect(shouldRecordAutoVersion(lastAt: t0, now: t0), isFalse);
    });

    test('满 10 分钟写一份', () {
      expect(
          shouldRecordAutoVersion(
              lastAt: t0, now: t0.add(const Duration(minutes: 10))),
          isTrue);
      expect(
          shouldRecordAutoVersion(
              lastAt: t0, now: t0.add(const Duration(minutes: 11))),
          isTrue);
    });

    test('时钟回拨 / 未来时间戳不写', () {
      expect(
        shouldRecordAutoVersion(
            lastAt: t0, now: t0.subtract(const Duration(minutes: 5))),
        isFalse,
      );
    });

    test('间隔可配置', () {
      expect(
        shouldRecordAutoVersion(
          lastAt: t0,
          now: t0.add(const Duration(minutes: 2)),
          minInterval: const Duration(minutes: 2),
        ),
        isTrue,
      );
    });
  });

  group('文风面板百分比文案', () {
    test('常规比例', () {
      expect(percentText(0), '0%');
      expect(percentText(0.5), '50%');
      expect(percentText(0.456), '45.6%');
      expect(percentText(1), '100%');
    });

    test('越界与 NaN 被夹住', () {
      expect(percentText(-1), '0%');
      expect(percentText(2), '100%');
      expect(percentText(double.nan), '0%');
    });
  });
}
