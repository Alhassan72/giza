import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../shared/entities/corrective_action_entity.dart';

/// Corrective action requests belonging to a user.
class ManagerUserCarsSection extends StatelessWidget {
  final List<CorrectiveActionEntity> cars;

  const ManagerUserCarsSection({super.key, required this.cars});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'طلبات الأعمال التصحيحية الخاصة بالمستخدم',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (cars.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'لا توجد طلبات أعمال تصحيحية لهذا المستخدم.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            for (final car in cars)
              ListTile(
                title: Text(
                  'طلب رقم ${car.requestNumber} — ${car.requestDate}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  car.nonConformityDescription.isEmpty
                      ? '—'
                      : car.nonConformityDescription,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Chip(label: Text(car.isClosed ? 'مغلق' : 'مفتوح')),
              ),
        ],
      ),
    );
  }
}
