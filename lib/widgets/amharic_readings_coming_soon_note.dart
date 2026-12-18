import 'package:flutter/material.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/theme.dart';

class AmharicReadingsComingSoonNote extends StatelessWidget {
  const AmharicReadingsComingSoonNote({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gold = AppColors.of(context).goldReadable;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        color: gold.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.auto_stories_outlined, size: 16, color: gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              AppLocalizations.of(context).amharicReadingsComingSoon,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
