import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/corrective_actions_log_cubit.dart';

class CorrectiveActionsLogFilters extends StatelessWidget {
  final String statusFilter;

  const CorrectiveActionsLogFilters({super.key, required this.statusFilter});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CorrectiveActionsLogCubit>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cols = width >= 960 ? 4 : (width >= 540 ? 2 : 1);
        const spacing = 10.0;
        final itemWidth = (width - (spacing * (cols - 1))) / cols;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            SizedBox(
              width: itemWidth,
              child: TextField(
                onChanged: (v) => cubit.updateFilters(numberQuery: v),
                style: const TextStyle(fontSize: 12.5),
                decoration: const InputDecoration(
                  hintText: 'ابحث برقم الطلب (مثال: 1001)',
                  isDense: true,
                  prefixIcon: Icon(Icons.search, size: 18),
                ),
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: TextField(
                onChanged: (v) => cubit.updateFilters(responsibleQuery: v),
                style: const TextStyle(fontSize: 12.5),
                decoration: const InputDecoration(
                  hintText: 'البحث حسب مسؤول الحل...',
                  isDense: true,
                  prefixIcon: Icon(Icons.person_search_outlined, size: 18),
                ),
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: TextField(
                onChanged: (v) => cubit.updateFilters(dateQuery: v),
                style: const TextStyle(fontSize: 12.5),
                decoration: const InputDecoration(
                  hintText: 'التصفية حسب تاريخ الطلب...',
                  isDense: true,
                  prefixIcon: Icon(Icons.date_range_outlined, size: 18),
                ),
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: DropdownButtonFormField<String>(
                initialValue: statusFilter,
                isExpanded: true,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Colors.black87,
                  fontFamily: 'Tahoma',
                ),
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'all',
                    child: Text(
                      'جميع الطلبات (المفتوحة والمغلقة)',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'open',
                    child: Text(
                      'الطلبات المفتوحة',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'closed',
                    child: Text(
                      'الطلبات المغلقة',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) cubit.updateFilters(statusFilter: v);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
