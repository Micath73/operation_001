CLAUDE_EXACT_SNIPPETS

## 1. lib/context_hero_banner.dart — lines 580-655 verbatim (file ends at line 630)

                        ),
                      ),
                    ),
                  ),
                ],
                if (moment.alternateSuggestions.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    isAmharic ? 'GOODNIGHT_AM' : 'Also fitting now',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimary.withValues(alpha: 0.75),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final alt in moment.alternateSuggestions)