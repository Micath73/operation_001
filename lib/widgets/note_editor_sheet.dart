import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/language_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/lesson_block.dart';
import '../models/lesson_note.dart';
import '../repositories/lesson_note_repository.dart';
import '../theme.dart';
import '../theme_tokens.dart';
import 'app_toast.dart';

/// Opens the shared note editor used by both the lesson reader and the Notes
/// page. Pass [existing] to edit (and delete) a note, or omit it to create one.
Future<void> showNoteEditorSheet(
  BuildContext context, {
  required LessonNoteRepository repository,
  required String lessonId,
  required String lessonTitle,
  String? lessonTitleAm,
  int? blockIndex,
  String? quotedText,
  String sourceType = NoteSource.lesson,
  String? referenceLabel,
  BibleNoteContext? bibleContext,
  LessonNote? existing,
  VoidCallback? onOpenLesson,
  VoidCallback? onViewNotes,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.of(context).containerHigh,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
    ),
    builder: (sheetContext) {
      return _NoteEditorSheet(
        repository: repository,
        lessonId: lessonId,
        lessonTitle: lessonTitle,
        lessonTitleAm: lessonTitleAm,
        blockIndex: blockIndex,
        quotedText: quotedText,
        sourceType: existing?.sourceType ?? sourceType,
        referenceLabel: existing?.referenceDisplay ?? referenceLabel,
        bibleContext: bibleContext,
        existing: existing,
        onOpenLesson: onOpenLesson,
        onViewNotes: onViewNotes,
      );
    },
  );
}

class _NoteEditorSheet extends StatefulWidget {
  const _NoteEditorSheet({
    required this.repository,
    required this.lessonId,
    required this.lessonTitle,
    required this.lessonTitleAm,
    required this.blockIndex,
    required this.quotedText,
    required this.sourceType,
    required this.referenceLabel,
    required this.bibleContext,
    required this.existing,
    required this.onOpenLesson,
    required this.onViewNotes,
  });

  final LessonNoteRepository repository;
  final String lessonId;
  final String lessonTitle;
  final String? lessonTitleAm;
  final int? blockIndex;
  final String? quotedText;
  final String sourceType;
  final String? referenceLabel;
  final BibleNoteContext? bibleContext;
  final LessonNote? existing;
  final VoidCallback? onOpenLesson;
  final VoidCallback? onViewNotes;

  @override
  State<_NoteEditorSheet> createState() => _NoteEditorSheetState();
}

class _NoteEditorSheetState extends State<_NoteEditorSheet> {
  late final TextEditingController _controller;
  late final TextEditingController _titleController;
  LessonNote? _note;
  Timer? _debounce;
  Future<void>? _activeSave;
  bool _dirty = false;
  bool _saving = false;
  bool _saveErrorShown = false;
  bool _disposed = false;
  bool _discardOnDispose = false;
  bool _didSaveInSession = false;
  String _lastSavedBody = '';
  String _lastSavedTitle = '';

  @override
  void initState() {
    super.initState();
    _note = widget.existing;
    _lastSavedBody = widget.existing?.body.trim() ?? '';
    _lastSavedTitle = widget.existing?.title?.trim() ?? '';
    _controller = TextEditingController(text: widget.existing?.body ?? '');
    _titleController = TextEditingController(
      text: widget.existing?.title ?? '',
    );
    _controller.addListener(_onTextChanged);
    _titleController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    _controller.removeListener(_onTextChanged);
    _titleController.removeListener(_onTextChanged);
    final hasContent =
        _controller.text.trim().isNotEmpty ||
        _titleController.text.trim().isNotEmpty;
    final hasChanges =
        _controller.text.trim() != _lastSavedBody ||
        _titleController.text.trim() != _lastSavedTitle;
    if (!_discardOnDispose && hasContent && hasChanges) {
      unawaited(
        _flushSave().whenComplete(() {
          _controller.dispose();
          _titleController.dispose();
        }),
      );
    } else {
      _controller.dispose();
      _titleController.dispose();
    }
    super.dispose();
  }

  void _onTextChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      unawaited(_flushSave());
    });
  }

  Future<void> _flushSave() {
    _dirty = true;
    final active = _activeSave;
    if (active != null) return active;
    late final Future<void> future;
    future = _runSaveLoop().whenComplete(() {
      if (identical(_activeSave, future)) _activeSave = null;
    });
    _activeSave = future;
    return future;
  }

  Future<void> _runSaveLoop() async {
    if (mounted && !_disposed) setState(() => _saving = true);
    try {
      while (_dirty) {
        _dirty = false;
        final text = _controller.text.trim();
        final title = _titleController.text.trim();
        if (text.isEmpty && title.isEmpty) continue;
        if (_note != null &&
            text == _lastSavedBody &&
            title == _lastSavedTitle) {
          continue;
        }
        try {
          final existing = _note;
          if (existing != null) {
            final updated = await widget.repository.updateNoteContent(
              existing,
              title: title,
              body: text,
            );
            _note =
                updated ??
                existing.copyWith(
                  title: title.isEmpty ? null : title,
                  clearTitle: title.isEmpty,
                  body: text,
                );
          } else {
            _note = await widget.repository.addNote(
              lessonId: widget.lessonId,
              lessonTitle: widget.lessonTitle,
              lessonTitleAm: widget.lessonTitleAm,
              blockIndex: widget.blockIndex,
              quotedText: widget.quotedText,
              body: text,
              title: title,
              sourceType: widget.sourceType,
              referenceLabel: widget.referenceLabel,
              bibleBookId: widget.bibleContext?.bookId,
              bibleBookName: widget.bibleContext?.bookName,
              bibleChapter: widget.bibleContext?.chapter,
              verseStart: widget.bibleContext?.verseStart,
              verseEnd: widget.bibleContext?.verseEnd,
              bibleTranslation: widget.bibleContext?.translation,
            );
          }
          _lastSavedBody = text;
          _lastSavedTitle = title;
          _didSaveInSession = true;
          _saveErrorShown = false;
        } catch (_) {
          if (mounted && !_disposed && !_saveErrorShown) {
            _saveErrorShown = true;
            _showMessage(AppLocalizations.of(context).noteSaveFailed);
          }
        }
      }
    } finally {
      if (mounted && !_disposed) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted || _disposed) return;
    AppToast.error(context, message);
  }

  Future<void> _done() async {
    _debounce?.cancel();
    final wasExisting = widget.existing != null;
    final l10n = AppLocalizations.of(context);
    await _flushSave();
    if (!mounted) return;
    final showSaved = _didSaveInSession && _note != null;
    if (showSaved) {
      final onView = widget.onViewNotes;
      AppToast.success(
        context,
        wasExisting ? l10n.toastNoteUpdated : l10n.toastNoteSaved,
        actionLabel: onView == null ? null : l10n.viewAction,
        onAction: onView,
      );
    }
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final note = _note;
    if (note == null || _saving) return;
    _debounce?.cancel();
    final activeSave = _activeSave;
    if (activeSave != null) {
      await activeSave;
      if (!mounted) return;
    }
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: Text(l10n.noteDeleteTitle),
          content: Text(l10n.noteDeleteBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) {
      if (_controller.text.trim() != _lastSavedBody) {
        unawaited(_flushSave());
      }
      return;
    }
    final repository = widget.repository;
    setState(() => _saving = true);
    try {
      await repository.deleteNote(note.id!);
      _discardOnDispose = true;
      _dirty = false;
      _note = null;
      _lastSavedBody = '';
      _lastSavedTitle = '';
      if (!mounted) return;
      AppToast.undo(
        context,
        l10n.toastNoteDeleted,
        () => unawaited(repository.restoreNote(note)),
        undoLabel: l10n.toastUndo,
      );
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage(l10n.noteSaveFailed);
    }
  }

  Future<void> _openLesson() async {
    _debounce?.cancel();
    await _flushSave();
    if (!mounted) return;
    final callback = widget.onOpenLesson;
    Navigator.of(context).pop();
    if (callback != null) {
      Future<void>.microtask(callback);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);
    final l10n = AppLocalizations.of(context);
    final isAmharic = LanguageController.instance.isAmharic;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final existing = _note;
    final quote = existing?.quotedText?.trim();
    final effectiveQuote = (quote == null || quote.isEmpty)
        ? widget.quotedText?.trim()
        : quote;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.edit_note_rounded, color: scheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        existing == null
                            ? l10n.noteEditorCreateTitle
                            : l10n.noteEditorEditTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.referenceLabel?.trim().isNotEmpty ?? false
                            ? widget.referenceLabel!.trim()
                            : localized(
                                widget.lessonTitle,
                                widget.lessonTitleAm,
                              ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.onOpenLesson != null)
                  TextButton.icon(
                    onPressed: _saving ? null : _openLesson,
                    icon: const Icon(Icons.menu_book_outlined, size: 18),
                    label: Text(
                      widget.sourceType == NoteSource.bible
                          ? l10n.openVerse
                          : l10n.openLesson,
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
              ],
            ),
            if (effectiveQuote != null && effectiveQuote.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Text(
                  '“$effectiveQuote”',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontStyle: isAmharic ? FontStyle.normal : FontStyle.italic,
                    height: 1.45,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('note-title-field'),
              controller: _titleController,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 1,
              decoration: InputDecoration(
                hintText: l10n.noteEditorTitleHint,
                filled: true,
                fillColor: scheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  borderSide: BorderSide(color: colors.textTertiary),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  borderSide: BorderSide(color: colors.textTertiary),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  borderSide: BorderSide(color: scheme.primary, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('note-body-field'),
              controller: _controller,
              autofocus: existing == null,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.noteEditorHint,
                filled: true,
                fillColor: scheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  borderSide: BorderSide(color: colors.textTertiary),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  borderSide: BorderSide(color: colors.textTertiary),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  borderSide: BorderSide(color: scheme.primary, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (existing != null)
                  TextButton.icon(
                    onPressed: _saving ? null : _delete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: scheme.error,
                      size: 18,
                    ),
                    label: Text(
                      l10n.delete,
                      style: TextStyle(color: scheme.error),
                    ),
                  ),
                const Spacer(),
                AnimatedBuilder(
                  animation: Listenable.merge([_controller, _titleController]),
                  builder: (context, _) {
                    final text = _controller.text.trim();
                    final title = _titleController.text.trim();
                    final hasContent = text.isNotEmpty || title.isNotEmpty;
                    final pending =
                        hasContent &&
                        (text != _lastSavedBody || title != _lastSavedTitle);
                    final status = _saving || pending
                        ? l10n.noteSaving
                        : (_note != null ? l10n.noteSavedAuto : '');
                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: Text(
                        status,
                        key: ValueKey(status),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: _done,
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: Text(l10n.done),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
