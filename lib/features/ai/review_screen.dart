import 'package:flutter/material.dart';

import 'review_panel.dart';

/// 全稿一致性报告页。
///
/// 面板本身是「一段可滚动的结果列表」，额外提供入口把它挂到独立路由上，
/// 这样从概览、校对页、编辑器都能一键跳过来看同一份报告。
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key, required this.projectId});

  final int projectId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('一致性报告')),
      body: ReviewPanel(projectId: projectId),
    );
  }
}
