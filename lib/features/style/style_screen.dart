import 'package:flutter/material.dart';

import 'style_panel.dart';

/// 文风画像页：把 StylePanel 的统计结果挂到独立路由。
class StyleScreen extends StatelessWidget {
  const StyleScreen({super.key, required this.projectId});

  final int projectId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('文风画像')),
      body: StylePanel(projectId: projectId),
    );
  }
}
