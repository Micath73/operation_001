import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

enum _ToastTone { success, info, error, undo }

/// A compact, premium overlay toast that always renders above sheets and
/// dialogs through the root overlay.
///
/// Only one toast is visible at a time; showing another replaces the current
/// one. Callers pass localized strings so the toast stays language-neutral.
class AppToast {
  AppToast._();

  static OverlayEntry? _entry;

  static void success(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    _show(
      context,
      message,
      _ToastTone.success,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  static void info(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    _show(
      context,
      message,
      _ToastTone.info,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  static void error(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    _show(
      context,
      message,
      _ToastTone.error,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  static void action(
    BuildContext context,
    String message, {
    required String actionLabel,
    required VoidCallback onAction,
    bool isError = false,
  }) {
    _show(
      context,
      message,
      isError ? _ToastTone.error : _ToastTone.info,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  static void undo(
    BuildContext context,
    String message,
    VoidCallback onUndo, {
    required String undoLabel,
  }) {
    _show(
      context,
      message,
      _ToastTone.undo,
      actionLabel: undoLabel,
      onAction: onUndo,
    );
  }

  static void dismiss() {
    final entry = _entry;
    _entry = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
  }

  static void _show(
    BuildContext context,
    String message,
    _ToastTone tone, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final overlay = Overlay.of(context, rootOverlay: true);
    dismiss();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) => _ToastOverlay(
        message: message,
        tone: tone,
        actionLabel: actionLabel,
        onAction: onAction,
        onDismissed: () {
          if (identical(_entry, entry)) {
            _entry = null;
          }
          if (entry.mounted) {
            entry.remove();
          }
        },
      ),
    );
    _entry = entry;
    overlay.insert(entry);
  }
}

class _ToastOverlay extends StatelessWidget {
  const _ToastOverlay({
    required this.message,
    required this.tone,
    required this.actionLabel,
    required this.onAction,
    required this.onDismissed,
  });

  final String message;
  final _ToastTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bottomInset =
        (media.viewPadding.bottom > media.viewInsets.bottom
            ? media.viewPadding.bottom
            : media.viewInsets.bottom) +
        16;

    return Positioned(
      left: 0,
      right: 0,
      bottom: bottomInset,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: _ToastCard(
              message: message,
              tone: tone,
              actionLabel: actionLabel,
              onAction: onAction,
              onDismissed: onDismissed,
            ),
          ),
        ),
      ),
    );
  }
}

class _ToastCard extends StatefulWidget {
  const _ToastCard({
    required this.message,
    required this.tone,
    required this.actionLabel,
    required this.onAction,
    required this.onDismissed,
  });

  final String message;
  final _ToastTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onDismissed;

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _timer;
  DateTime? _timerStartedAt;
  Duration _remaining = const Duration(milliseconds: 2400);
  bool _started = false;
  bool _dismissed = false;
  bool _reduceMotion = false;
  double _dragOffset = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _controller.duration = Duration(milliseconds: _reduceMotion ? 120 : 240);
    _remaining = widget.actionLabel == null
        ? const Duration(milliseconds: 2400)
        : const Duration(milliseconds: 4000);

    _controller.forward();
    _startTimer();
    if (widget.tone == _ToastTone.success) {
      unawaited(HapticFeedback.selectionClick());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    if (_remaining <= Duration.zero) {
      _dismiss();
      return;
    }
    _timerStartedAt = DateTime.now();
    _timer = Timer(_remaining, _dismiss);
  }

  void _pauseTimer() {
    final timer = _timer;
    if (timer == null) return;
    timer.cancel();
    _timer = null;
    final startedAt = _timerStartedAt;
    if (startedAt != null) {
      _remaining -= DateTime.now().difference(startedAt);
      if (_remaining < Duration.zero) {
        _remaining = Duration.zero;
      }
    }
  }

  void _resumeTimer() {
    if (_dismissed || _timer != null) return;
    if (_remaining <= Duration.zero) {
      _dismiss();
      return;
    }
    _startTimer();
  }

  void _dismiss() {
    if (_dismissed) return;
    _dismissed = true;
    _timer?.cancel();
    _timer = null;
    if (!mounted) return;
    _controller.reverse().whenComplete(() {
      if (mounted) {
        widget.onDismissed();
      }
    });
  }

  void _handleAction() {
    final action = widget.onAction;
    _dismiss();
    action?.call();
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    if (details.delta.dy <= 0) return;
    setState(() {
      _dragOffset = (_dragOffset + details.delta.dy).clamp(0, 120).toDouble();
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_dragOffset > 36 || (details.primaryVelocity ?? 0) > 500) {
      _dismiss();
      return;
    }
    setState(() => _dragOffset = 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final ac = AppColors.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final (icon, accent, badge) = switch (widget.tone) {
      _ToastTone.success => (
        Icons.check_rounded,
        ac.goldReadable,
        cs.secondary.withValues(alpha: isDark ? 0.22 : 0.16),
      ),
      _ToastTone.error => (
        Icons.error_outline_rounded,
        cs.error,
        cs.error.withValues(alpha: isDark ? 0.20 : 0.12),
      ),
      _ToastTone.undo => (
        Icons.delete_outline_rounded,
        cs.onSurfaceVariant,
        cs.surfaceContainerHighest,
      ),
      _ToastTone.info => (
        Icons.info_outline_rounded,
        cs.onSurfaceVariant,
        cs.surfaceContainerHighest,
      ),
    };

    final background = Color.alphaBlend(
      cs.secondary.withValues(alpha: isDark ? 0.055 : 0.03),
      isDark ? cs.surfaceContainerHigh : cs.surface,
    );
    final borderColor = cs.secondary.withValues(alpha: isDark ? 0.34 : 0.24);
    final messageStyle = theme.textTheme.bodyMedium?.copyWith(
      color: cs.onSurface,
      fontSize: 14.5,
      fontWeight: FontWeight.w500,
      height: 1.4,
      fontFamilyFallback: const [
        'Noto Sans Ethiopic',
        'Abyssinica SIL',
        'Kefa',
      ],
    );

    final card = Container(
      key: const ValueKey('app-toast'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.10),
            blurRadius: 26,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          container: true,
          liveRegion: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: badge,
                  ),
                  child: Icon(icon, size: 19, color: accent),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: messageStyle,
                  ),
                ),
                if (widget.actionLabel != null) ...[
                  const SizedBox(width: 4),
                  TextButton(
                    key: const ValueKey('app-toast-action'),
                    onPressed: _handleAction,
                    style: TextButton.styleFrom(
                      foregroundColor: ac.goldReadable,
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      widget.actionLabel!,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: ac.goldReadable,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    final Listener listener = Listener(
      onPointerDown: (_) => _pauseTimer(),
      onPointerUp: (_) => _resumeTimer(),
      onPointerCancel: (_) => _resumeTimer(),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragUpdate: _onVerticalDragUpdate,
        onVerticalDragEnd: _onVerticalDragEnd,
        child: card,
      ),
    );

    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    final Widget animated = _reduceMotion
        ? FadeTransition(opacity: curved, child: listener)
        : FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.16),
                end: Offset.zero,
              ).animate(curved),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.98, end: 1).animate(curved),
                child: listener,
              ),
            ),
          );

    return Transform.translate(offset: Offset(0, _dragOffset), child: animated);
  }
}
