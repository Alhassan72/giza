import 'package:flutter/material.dart';

import '../../../../core/sync/review_workflow_models.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../shared/entities/question_item_entity.dart';
import 'question_compact_card.dart';
import 'question_desktop_row.dart';

class QuestionsTableCard extends StatelessWidget {
  final List<QuestionItemEntity> items;
  final VoidCallback onAddItem;
  final void Function(int index, QuestionItemEntity updated) onUpdateItem;
  final ValueChanged<int> onRemoveItem;
  final bool isManager;
  final Map<String, ReviewNote> notes;
  final void Function(String fieldKey, String fieldLabel, String note)?
  onSaveNote;

  const QuestionsTableCard({
    super.key,
    required this.items,
    required this.onAddItem,
    required this.onUpdateItem,
    required this.onRemoveItem,
    this.isManager = false,
    this.notes = const {},
    this.onSaveNote,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 760) return _buildCompactCards();
              return _buildDesktopTable();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Text(
              'جدول بنود المراجعة',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                '${items.length} بنود',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: onAddItem,
          icon: const Icon(Icons.add, size: 18),
          label: const Text('إضافة بند'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopTable() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderStrong),
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: const Color(0xFFF3F4F6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: Row(
              children: const [
                SizedBox(width: 68, child: _ColHeader('رقم البند')),
                Expanded(flex: 4, child: _ColHeader('المتطلبات')),
                SizedBox(width: 225, child: _ColHeader('المطابقة')),
                Expanded(flex: 3, child: _ColHeader('الدليل المادي')),
                SizedBox(width: 64, child: _ColHeader('إجراءات')),
              ],
            ),
          ),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'لا توجد بنود بعد. اضغط على "إضافة بند" لبدء التسجيل.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          for (var i = 0; i < items.length; i++)
            QuestionDesktopRow(
              key: ValueKey('row_${items[i].itemNumber}_${items[i].id ?? i}'),
              item: items[i],
              onUpdate: (updated) => onUpdateItem(i, updated),
              onDelete: () => onRemoveItem(i),
              isManager: isManager,
              notes: notes,
              onSaveNote: onSaveNote,
            ),
        ],
      ),
    );
  }

  Widget _buildCompactCards() {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: Text(
            'لا توجد بنود بعد. اضغط على "إضافة بند" لبدء التسجيل.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          QuestionCompactCard(
            key: ValueKey('card_${items[i].itemNumber}_${items[i].id ?? i}'),
            item: items[i],
            onUpdate: (updated) => onUpdateItem(i, updated),
            onDelete: () => onRemoveItem(i),
            isManager: isManager,
            notes: notes,
            onSaveNote: onSaveNote,
          ),
      ],
    );
  }
}

class _ColHeader extends StatelessWidget {
  final String text;

  const _ColHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 12.5,
        color: AppColors.textPrimary,
      ),
    );
  }
}
