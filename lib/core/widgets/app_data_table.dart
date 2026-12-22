import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// Horizontally scrollable [DataTable] with the shared dashboard styling.
class AppDataTable extends StatelessWidget {
  final List<DataColumn> columns;
  final List<DataRow> rows;
  final double columnSpacing;
  final double? headingRowHeight;
  final double? dataRowMinHeight;
  final double? dataRowMaxHeight;

  const AppDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.columnSpacing = 14,
    this.headingRowHeight,
    this.dataRowMinHeight,
    this.dataRowMaxHeight,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(const Color(0xFFF3F4F6)),
              border: TableBorder.all(color: AppColors.border),
              horizontalMargin: 10,
              columnSpacing: columnSpacing,
              headingRowHeight: headingRowHeight,
              dataRowMinHeight: dataRowMinHeight,
              dataRowMaxHeight: dataRowMaxHeight,
              columns: columns,
              rows: rows,
            ),
          ),
        );
      },
    );
  }
}
