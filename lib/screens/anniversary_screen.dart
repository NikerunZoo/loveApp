import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:love_app/config/app_colors.dart';
import 'package:love_app/models/anniversary.dart';
import 'package:love_app/providers/auth_provider.dart';
import 'package:love_app/services/anniversary_service.dart';

/// 纪念日页面 — 我们在一起（可编辑）+ 自定义纪念日
class AnniversaryScreen extends StatefulWidget {
  const AnniversaryScreen({super.key});

  @override
  State<AnniversaryScreen> createState() => _AnniversaryScreenState();
}

class _AnniversaryScreenState extends State<AnniversaryScreen> {
  final _service = AnniversaryService();
  List<Anniversary> _list = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    final coupleId = auth.couple?.id;
    if (coupleId != null) {
      _list = await _service.getByCouple(coupleId);
    }
    setState(() => _loading = false);
  }

  /// 编辑「我们在一起」的日期
  Future<void> _editStartDate() async {
    final auth = context.read<AuthProvider>();
    final current = auth.couple?.startDate ?? DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      helpText: '选择你们在一起的日子',
    );
    if (picked == null || picked == current) return;

    try {
      await auth.updateStartDate(picked);
      EasyLoading.showSuccess('已更新纪念日');
      _load();
    } catch (e) {
      EasyLoading.showError('更新失败');
    }
  }

  Future<void> _add() async {
    final auth = context.read<AuthProvider>();
    final coupleId = auth.couple?.id;
    if (coupleId == null) return;

    final titleController = TextEditingController();
    DateTime pickedDate = DateTime.now();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('添加纪念日'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  hintText: '纪念日名称',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: pickedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (d != null) setDialogState(() => pickedDate = d);
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        '${pickedDate.year}.${pickedDate.month.toString().padLeft(2, '0')}.${pickedDate.day.toString().padLeft(2, '0')}',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.trim().isEmpty) return;
                Navigator.pop(ctx, true);
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );

    if (result == true) {
      try {
        await _service.add(Anniversary(
          title: titleController.text.trim(),
          date: pickedDate,
          coupleId: coupleId,
        ));
        _load();
      } catch (e) {
        EasyLoading.showError('添加失败');
      }
    }
  }

  Future<void> _deleteAnniversary(Anniversary a) async {
    if (a.id == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除纪念日'),
        content: Text('确定要删除「${a.title}」吗？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
            child: const Text('删除', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await _service.delete(a.id!);
        EasyLoading.showSuccess('已删除');
        _load();
      } catch (e) {
        EasyLoading.showError('删除失败');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final startDate = auth.couple?.startDate ?? DateTime(2025, 7, 20);
    final now = DateTime.now();
    var nextDate = DateTime(now.year, startDate.month, startDate.day);
    if (nextDate.isBefore(now)) {
      nextDate = DateTime(now.year + 1, startDate.month, startDate.day);
    }
    final yearCount = now.year - startDate.year;

    return Scaffold(
      appBar: AppBar(
        title: const Text('纪念日'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: _add),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // 「我们在一起」— 始终置顶，可编辑
                  _buildStartDateCard(startDate, yearCount, nextDate.difference(now).inDays),
                  const SizedBox(height: 12),
                  // 自定义纪念日列表
                  ..._list.map((a) {
                    final n = DateTime.now();
                    var nd = DateTime(n.year, a.date.month, a.date.day);
                    if (nd.isBefore(n)) nd = DateTime(n.year + 1, a.date.month, a.date.day);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GestureDetector(
                        onLongPress: () => _deleteAnniversary(a),
                        child: _buildCard('🎉', a.title,
                          '${a.date.year}.${a.date.month.toString().padLeft(2, '0')}.${a.date.day.toString().padLeft(2, '0')}',
                          n.year - a.date.year > 0 ? '第 ${n.year - a.date.year} 年' : '',
                          nd.difference(n).inDays),
                      ),
                    );
                  }),
                  // 操作提示
                  const Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Center(
                      child: Text('💡 长按纪念日可删除',
                          style: TextStyle(fontSize: 12, color: AppColors.textLight)),
                    ),
                  ),
                  // 底部添加按钮
                  Center(
                    child: TextButton.icon(
                      onPressed: _add,
                      icon: const Icon(Icons.add),
                      label: const Text('添加纪念日'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  /// 「我们在一起」卡片（带编辑按钮）
  Widget _buildStartDateCard(DateTime startDate, int yearCount, int daysLeft) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text('💕', style: TextStyle(fontSize: 32)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('我们在一起',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                    const SizedBox(height: 4),
                    Text(
                      '${startDate.year}.${startDate.month.toString().padLeft(2, '0')}.${startDate.day.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontSize: 13, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              // 编辑按钮
              GestureDetector(
                onTap: _editStartDate,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.edit, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text('修改', style: TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 年份 + 倒计时
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStat('第 $yearCount 年', '在一起'),
              _buildStat('还剩 $daysLeft 天', '纪念日'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _buildCard(String emoji, String title, String dateStr, String subtitle, int daysLeft) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: AppColors.light.withOpacity(0.4), blurRadius: 4),
        ],
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(dateStr,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textLight)),
                    if (subtitle.isNotEmpty) ...[
                      const Text('  ·  ', style: TextStyle(color: AppColors.textLight)),
                      Text(subtitle,
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textLight)),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '还剩 $daysLeft 天',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
