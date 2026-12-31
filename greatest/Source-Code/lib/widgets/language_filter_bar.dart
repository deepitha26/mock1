import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/enums.dart';

class LanguageFilterBar extends StatelessWidget {
  const LanguageFilterBar({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final LanguageFilter selected;
  final ValueChanged<LanguageFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in LanguageFilter.values) ...[
            ChoiceChip(
              label: Text(filter.label),
              selected: selected == filter,
              onSelected: (_) => onChanged(filter),
              showCheckmark: false,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              labelStyle: TextStyle(
                fontSize: 15,
                fontWeight: selected == filter ? FontWeight.w800 : FontWeight.w600,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.pillRadius),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
