import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../models/non_conformity_search_field.dart';

/// Field selector and query input used to filter non-conformity items.
class NonConformitySearchBar extends StatelessWidget {
  final NonConformitySearchField searchField;
  final ValueChanged<NonConformitySearchField> onFieldChanged;
  final ValueChanged<String> onQueryChanged;

  const NonConformitySearchBar({
    super.key,
    required this.searchField,
    required this.onFieldChanged,
    required this.onQueryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 190,
          child: DropdownButtonFormField<NonConformitySearchField>(
            initialValue: searchField,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'البحث بواسطة',
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
            items: NonConformitySearchField.values
                .map((f) => DropdownMenuItem(value: f, child: Text(f.label)))
                .toList(),
            onChanged: (val) {
              if (val != null) onFieldChanged(val);
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            onChanged: onQueryChanged,
            decoration: InputDecoration(
              hintText: searchField == NonConformitySearchField.all
                  ? 'ابحث في جميع الحقول...'
                  : 'أدخل ${searchField.label} للبحث...',
              prefixIcon: const Icon(Icons.search, size: 20),
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
