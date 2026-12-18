import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import 'app_toast.dart';

class ReferenceBottomSheet extends StatelessWidget {
  final String title;
  final String content;

  const ReferenceBottomSheet({
    super.key,
    required this.title,
    required this.content,
  });

  static void show(BuildContext context, String title, String content) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) =>
          ReferenceBottomSheet(title: title, content: content),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final copyTooltip = l10n.copyCallout;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.onSurfaceVariant.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.auto_stories,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Serif',
                    ),
                    softWrap: true,
                  ),
                ),
                Semantics(
                  label: copyTooltip,
                  button: true,
                  excludeSemantics: true,
                  child: IconButton(
                    key: const ValueKey('reference-copy'),
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.copy_rounded,
                      size: 17,
                      color: cs.onSurfaceVariant,
                    ),
                    tooltip: copyTooltip,
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: '$title\n\n$content'),
                      );
                      AppToast.success(context, l10n.toastCopied);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              content,
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.5,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
