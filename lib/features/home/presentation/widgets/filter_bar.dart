import 'package:flutter/material.dart';
import 'package:kanisati/core/constants/app_colors.dart';
import 'package:kanisati/core/localization/app_localizations.dart';

class FilterBar extends StatelessWidget {
  final String current;
  final AppLocalizations l10n;
  final Color primary;
  final Function(String) onChanged;

  const FilterBar({super.key, 
    required this.current,
    required this.l10n,
    required this.primary,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final filters = [
      ('all',         l10n.filterAll),
      ('orthodox',    l10n.filterOrthodox),
      ('catholic',    l10n.filterCatholic),
      ('evangelical', l10n.filterEvang),
      ('historic',    l10n.filterHistoric),
    ];

    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: filters.length,
        itemBuilder: (_, i) {
          final (key, label) = filters[i];
          final selected = current == key;
          return GestureDetector(
            onTap: () => onChanged(key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? primary : Colors.white,
                borderRadius: BorderRadius.circular(50),
                border: Border.all(
                    color: selected ? primary : Colors.grey.shade300),
                boxShadow: selected
                    ? [BoxShadow(
                        color: primary.withOpacity(0.3),
                        blurRadius: 8)]
                    : [],
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textGrey,
                  fontWeight: selected
                      ? FontWeight.bold
                      : FontWeight.normal,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
