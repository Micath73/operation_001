import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'verse_highlight_palette.dart';

/// Floating panel shown when Bible verses are selected.
///
/// Layout: reference + translation + close, a row of five highlight colors,
/// then four equal action tiles (Note, Save, Copy, Share). The panel enters
/// with a short slide-up + fade and clamps text scale so it never overflows.
class BibleVerseActionPanel extends StatefulWidget {
  const BibleVerseActionPanel({
    super.key,
    required this.reference,
    required this.translation,
    required this.selectedVerses,
    required this.verseHighlights,
    required this.onApplyColor,
    required this.onRemoveColor,
    required this.onClose,
    required this.onNote,
    required this.onSave,
    required this.onCopy,
    required this.onShare,
  });

  final String reference;
  final String translation;
  final Set<int> selectedVerses;

  /// Stored `color_key` per verse number for the current chapter.
  final Map<int, String> verseHighlights;

  final ValueChanged<String> onApplyColor;
  final ValueChanged<String> onRemoveColor;
  final VoidCallback onClose;
  final VoidCallback onNote;
  final VoidCallback onSave;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  /// The single color shared by every selected verse, or null when the
  /// selection is mixed or unhighlighted.
  String? get activeColorKey {
    if (selectedVerses.isEmpty) return null;
    String? common;
    for (final verse in selectedVerses) {
      final color = verseHighlights[verse];
      if (color == null) return null;
      if (common == null) {
        common = color;
      } else if (common != color) {
        return null;
      }
    }
    return common;
  }

  @override
  State<BibleVerseActionPanel> createState() => _BibleVerseActionPanelState();
}

class _BibleVerseActionPanelState extends State<BibleVerseActionPanel>
    with SingleTickerProviderStateMixin {
  static const Duration _animationDuration = Duration(milliseconds: 220);

  late final AnimationController _controller;
  bool _disableAnimations = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _animationDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (_disableAnimations) {
      _controller.value = 1;
    } else if (_controller.status == AnimationStatus.dismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final activeKey = widget.activeColorKey;
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    final content = Container(
      key: const ValueKey('bible-action-panel'),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, left: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.reference,
                        key: const ValueKey('bible-action-panel-reference'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        widget.translation,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('bible-panel-close'),
                tooltip: l10n.bibleCloseSelection,
                onPressed: widget.onClose,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                icon: Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final color in VerseHighlightPalette.all)
                    _ColorCircle(
                      key: ValueKey('bible-highlight-color-${color.key}'),
                      color: color,
                      isActive: activeKey == color.key,
                      onTap: () {
                        if (activeKey == color.key) {
                          widget.onRemoveColor(color.key);
                        } else {
                          widget.onApplyColor(color.key);
                        }
                      },
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < _paletteActions.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(child: _buildActionTile(context, _paletteActions[i])),
              ],
            ],
          ),
        ],
      ),
    );

    if (_disableAnimations) return content;

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.10),
          end: Offset.zero,
        ).animate(curved),
        child: content,
      ),
    );
  }

  Widget _buildActionTile(BuildContext context, _PanelAction action) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Semantics(
      button: true,
      label: action.label(l10n),
      child: Tooltip(
        message: action.label(l10n),
        child: Material(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            key: ValueKey(action.key),
            onTap: action.onTap(widget),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              constraints: const BoxConstraints(minHeight: 62),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.7,
                  ),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    action.icon,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      action.label(l10n),
                      maxLines: 1,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

List<_PanelAction> get _paletteActions => const <_PanelAction>[
  _PanelAction(
    key: 'bible-action-note',
    icon: Icons.edit_note_rounded,
    label: _noteLabel,
    onTap: _onNote,
  ),
  _PanelAction(
    key: 'bible-action-save',
    icon: Icons.bookmark_add_rounded,
    label: _saveLabel,
    onTap: _onSave,
  ),
  _PanelAction(
    key: 'bible-action-copy',
    icon: Icons.copy_rounded,
    label: _copyLabel,
    onTap: _onCopy,
  ),
  _PanelAction(
    key: 'bible-action-share',
    icon: Icons.share_rounded,
    label: _shareLabel,
    onTap: _onShare,
  ),
];

String _noteLabel(AppLocalizations l10n) => l10n.bibleActionsNote;
String _saveLabel(AppLocalizations l10n) => l10n.bibleActionsSave;
String _copyLabel(AppLocalizations l10n) => l10n.bibleActionsCopy;
String _shareLabel(AppLocalizations l10n) => l10n.bibleActionsShare;

VoidCallback _onNote(BibleVerseActionPanel panel) => panel.onNote;
VoidCallback _onSave(BibleVerseActionPanel panel) => panel.onSave;
VoidCallback _onCopy(BibleVerseActionPanel panel) => panel.onCopy;
VoidCallback _onShare(BibleVerseActionPanel panel) => panel.onShare;

class _PanelAction {
  const _PanelAction({
    required this.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final String key;
  final IconData icon;
  final String Function(AppLocalizations l10n) label;
  final VoidCallback Function(BibleVerseActionPanel panel) onTap;
}

class _ColorCircle extends StatelessWidget {
  const _ColorCircle({
    super.key,
    required this.color,
    required this.isActive,
    required this.onTap,
  });

  final VerseHighlightColor color;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final colorName = color.label(l10n);
    final tooltip = isActive
        ? l10n.bibleRemoveHighlight
        : l10n.bibleHighlightColor(colorName);
    final checkColor =
        ThemeData.estimateBrightnessForColor(color.base) == Brightness.dark
            ? Colors.white
            : const Color(0xFF221B10);

    return Semantics(
      button: true,
      selected: isActive,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: InkResponse(
          onTap: onTap,
          radius: 22,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.base,
                  shape: BoxShape.circle,
                  border: isActive
                      ? Border.all(
                          color: theme.colorScheme.onSurface,
                          width: 2.5,
                        )
                      : Border.all(
                          color: theme.colorScheme.outlineVariant
                              .withValues(alpha: 0.6),
                        ),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: color.base.withValues(alpha: 0.45),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: isActive
                    ? Icon(Icons.check_rounded, size: 18, color: checkColor)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
