import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/language_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/lesson_note.dart';
import '../repositories/lesson_note_repository.dart';
import '../theme.dart';
import '../theme_tokens.dart';
import 'app_toast.dart';

/// Opens the calm, lesson-scoped notes sheet used by the reader.
///
/// The sheet always starts in list mode unless [initialNote] or [startNew] is
/// provided. Editing happens inline at the top of the sheet so the rest of the
/// lesson's notes remain visible below it.
Future<void> showLessonNotesSheet(
  BuildContext context, {
  required LessonNoteRepository repository,
  required String lessonId,
  required String lessonTitle,
  String? lessonTitleAm,
  LessonNote? initialNote,
  bool startNew = false,
  int? draftBlockIndex,
  String? draftQuote,
  bool Function(LessonNote note)? noteFilter,
  String sourceType = NoteSource.lesson,
  String? referenceLabel,
  Future<LessonNote> Function({required String body, String? title})? createNote,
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
      final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          minChildSize: 0.42,
          maxChildSize: 0.92,
          builder: (context, scrollController) {
            return _LessonNotesSheet(
              repository: repository,
              lessonId: lessonId,
              lessonTitle: lessonTitle,
              lessonTitleAm: lessonTitleAm,
              initialNote: initialNote,
              startNew: startNew,
              draftBlockIndex: draftBlockIndex,
              draftQuote: draftQuote,
              noteFilter: noteFilter,
              sourceType: sourceType,
              referenceLabel: referenceLabel,
              createNote: createNote,
              scrollController: scrollController,
            );
          },
        ),
      );
    },
  );
}

class _LessonNotesSheet extends StatefulWidget {
  const _LessonNotesSheet({
    required this.repository,
    required this.lessonId,
    required this.lessonTitle,
    required this.lessonTitleAm,
    required this.initialNote,
    required this.startNew,
    required this.draftBlockIndex,
    required this.draftQuote,
    required this.noteFilter,
    required this.sourceType,
    required this.referenceLabel,
    required this.createNote,
    required this.scrollController,
  });

  final LessonNoteRepository repository;
  final String lessonId;
  final String lessonTitle;
  final String? lessonTitleAm;
  final LessonNote? initialNote;
  final bool startNew;
  final int? draftBlockIndex;
  final String? draftQuote;
  final bool Function(LessonNote note)? noteFilter;
  final String sourceType;
  final String? referenceLabel;
  final Future<LessonNote> Function({required String body, String? title})?
  createNote;
  final ScrollController scrollController;

  @override
  State<_LessonNotesSheet> createState() => _LessonNotesSheetState();
}

class _LessonNotesSheetState extends State<_LessonNotesSheet> {
  late final TextEditingController _controller;
  late final TextEditingController _titleController;
  final FocusNode _focusNode = FocusNode();
  LessonNote? _editingNote;
  bool _editingWasNew = false;
  bool _didSaveInSession = false;
  int? _draftBlockIndex;
  String? _draftQuote;
  bool _editorOpen = false;
  bool _saving = false;
  bool _dirty = false;
  bool _saveErrorShown = false;
  bool _suppressAutosave = false;
  bool _disposed = false;
  String _lastSavedBody = '';
  String _lastSavedTitle = '';
  Timer? _debounce;
  Future<void>? _activeSave;
  Timer? _highlightTimer;
  int? _highlightedNoteId;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _titleController = TextEditingController();
    final initial = widget.initialNote;
    _editingWasNew = initial == null;
    if (initial != null) {
      _editingNote = initial;
      _lastSavedBody = initial.body.trim();
      _lastSavedTitle = initial.title?.trim() ?? '';
      _draftBlockIndex = initial.blockIndex;
      _draftQuote = initial.quotedText;
      _controller.text = initial.body;
      _titleController.text = initial.title ?? '';
      _editorOpen = true;
    } else if (widget.startNew) {
      _draftBlockIndex = widget.draftBlockIndex;
      _draftQuote = widget.draftQuote?.trim();
      _editorOpen = true;
      _focusEditorSoon();
    }
    _controller.addListener(_onTextChanged);
    _titleController.addListener(_onTextChanged);
    if (!widget.repository.isLoaded) {
      unawaited(_ensureLoaded());
    }
  }

  Future<void> _ensureLoaded() async {
    try {
      await widget.repository.load();
    } catch (_) {
      // The empty state remains visible if the local store is unavailable.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    _highlightTimer?.cancel();
    _controller.removeListener(_onTextChanged);
    _titleController.removeListener(_onTextChanged);
    _focusNode.dispose();
    if (_editorOpen) {
      unawaited(
        _flushOnDispose().whenComplete(() {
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

  /// A detached final save that never calls setState after the sheet closes.
  Future<void> _flushOnDispose() async {
    final active = _activeSave;
    if (active != null) {
      await active;
    }
    if (!_editorOpen) return;
    final text = _controller.text.trim();
    final title = _titleController.text.trim();
    final note = _editingNote;
    if (text.isEmpty && title.isEmpty) {
      if (note?.id != null) {
        try {
          await widget.repository.deleteNote(note!.id!);
        } catch (_) {}
      }
      return;
    }
    if (note != null &&
        text == _lastSavedBody &&
        title == _lastSavedTitle) {
      return;
    }
    try {
      if (note != null) {
        await widget.repository.updateNoteContent(
          note,
          title: title,
          body: text,
        );
      } else {
        await _createNote(text, title: title);
      }
    } catch (_) {}
  }

  void _focusEditorSoon() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focusNode.requestFocus();
    });
  }

  void _scrollEditorToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.scrollController.hasClients) return;
      widget.scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _onTextChanged() {
    if (_suppressAutosave || !_editorOpen) return;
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
        if (!_editorOpen) continue;
        final text = _controller.text.trim();
        final title = _titleController.text.trim();
        final note = _editingNote;
        if (text.isEmpty && title.isEmpty) {
          if (note?.id != null) {
            try {
              await widget.repository.deleteNote(note!.id!);
              if (identical(_editingNote, note)) {
                _editingNote = null;
              }
              _lastSavedBody = '';
              _lastSavedTitle = '';
              _didSaveInSession = false;
            } catch (_) {
              _showSaveError();
            }
          } else {
            _lastSavedBody = '';
            _lastSavedTitle = '';
          }
          continue;
        }
        if (note != null &&
            text == _lastSavedBody &&
            title == _lastSavedTitle) {
          continue;
        }
        try {
          if (note != null) {
            final updated = await widget.repository.updateNoteContent(
              note,
              title: title,
              body: text,
            );
            _editingNote =
                updated ??
                note.copyWith(
                  title: title.isEmpty ? null : title,
                  clearTitle: title.isEmpty,
                  body: text,
                  updatedAt: DateTime.now(),
                );
          } else {
            _editingNote = await _createNote(text, title: title);
          }
          _lastSavedBody = text;
          _lastSavedTitle = title;
          _didSaveInSession = true;
          _saveErrorShown = false;
        } catch (_) {
          _showSaveError();
        }
      }
    } finally {
      if (mounted && !_disposed) setState(() => _saving = false);
    }
  }

  void _showSaveError() {
    if (!mounted || _disposed || _saveErrorShown) return;
    _saveErrorShown = true;
    final l10n = AppLocalizations.of(context);
    AppToast.error(context, l10n.noteSaveFailed);
  }

  Future<void> _commitPending() async {
    _debounce?.cancel();
    if (_editorOpen &&
        (_controller.text.trim() != _lastSavedBody ||
            _titleController.text.trim() != _lastSavedTitle)) {
      await _flushSave();
      return;
    }
    final active = _activeSave;
    if (active != null) {
      await active;
    }
  }

  Future<void> _startNew() async {
    await _commitPending();
    if (!mounted) return;
    setState(() {
      _suppressAutosave = true;
      _controller.clear();
      _titleController.clear();
      _suppressAutosave = false;
      _editingNote = null;
      _editingWasNew = true;
      _didSaveInSession = false;
      _lastSavedBody = '';
      _lastSavedTitle = '';
      _draftBlockIndex = null;
      _draftQuote = null;
      _editorOpen = true;
      _dirty = false;
      _saveErrorShown = false;
    });
    _scrollEditorToTop();
    _focusEditorSoon();
  }

  Future<void> _startEditing(LessonNote note) async {
    await _commitPending();
    if (!mounted) return;
    setState(() {
      _suppressAutosave = true;
      _controller.text = note.body;
      _titleController.text = note.title ?? '';
      _suppressAutosave = false;
      _editingNote = note;
      _editingWasNew = false;
      _didSaveInSession = false;
      _lastSavedBody = note.body.trim();
      _lastSavedTitle = note.title?.trim() ?? '';
      _draftBlockIndex = note.blockIndex;
      _draftQuote = note.quotedText;
      _editorOpen = true;
      _dirty = false;
      _saveErrorShown = false;
    });
    _scrollEditorToTop();
  }

  Future<void> _done() async {
    _debounce?.cancel();
    await _flushSave();
    if (!mounted) return;
    final savedId = _editingNote?.id;
    final wasNew = _editingWasNew;
    final showSaved = _didSaveInSession && savedId != null;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _resetEditor(highlightId: savedId);
    });
    if (showSaved) {
      AppToast.success(
        context,
        wasNew ? l10n.toastNoteSaved : l10n.toastNoteUpdated,
      );
    }
    _scrollEditorToTop();
  }

  void _resetEditor({int? highlightId}) {
    _suppressAutosave = true;
    _debounce?.cancel();
    _controller.clear();
    _titleController.clear();
    _suppressAutosave = false;
    _editingNote = null;
    _editingWasNew = false;
    _didSaveInSession = false;
    _lastSavedBody = '';
    _lastSavedTitle = '';
    _draftBlockIndex = null;
    _draftQuote = null;
    _editorOpen = false;
    _dirty = false;
    _saveErrorShown = false;
    if (highlightId != null) {
      _flashNote(highlightId);
    }
  }

  Future<void> _deleteFromEditor() async {
    _debounce?.cancel();
    final active = _activeSave;
    if (active != null) {
      await active;
      if (!mounted) return;
    }
    final note = _editingNote;
    if (note?.id == null) {
      setState(() {
        _resetEditor();
      });
      return;
    }
    try {
      final removed = await widget.repository.deleteNote(note!.id!);
      if (!mounted) return;
      setState(() {
        _resetEditor();
      });
      if (removed != null) {
        _showDeletedToast(removed);
      }
    } catch (_) {
      _showSaveError();
    }
  }

  Future<void> _deleteCard(LessonNote note) async {
    final id = note.id;
    if (id == null) return;
    try {
      final removed = await widget.repository.deleteNote(id);
      if (!mounted || removed == null) return;
      if (_editingNote?.id == id) {
        setState(() {
          _resetEditor();
        });
      }
      _showDeletedToast(removed);
    } catch (_) {
      _showSaveError();
    }
  }

  Future<void> _undoDelete(LessonNote note) async {
    try {
      await widget.repository.restoreNote(note);
      if (!mounted) return;
      setState(() {
        _flashNote(note.id);
      });
    } catch (_) {
      _showSaveError();
    }
  }

  void _showDeletedToast(LessonNote removed) {
    final l10n = AppLocalizations.of(context);
    AppToast.undo(
      context,
      l10n.toastNoteDeleted,
      () => unawaited(_undoDelete(removed)),
      undoLabel: l10n.toastUndo,
    );
  }

  void _flashNote(int? id) {
    if (id == null) return;
    _highlightTimer?.cancel();
    _highlightedNoteId = id;
    _highlightTimer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      setState(() => _highlightedNoteId = null);
    });
  }

  List<LessonNote> _lessonNotes() {
    final notes = widget.repository.notes
        .where(
          (note) =>
              widget.noteFilter?.call(note) ?? note.lessonId == widget.lessonId,
        )
        .toList(growable: false);
    return notes..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<LessonNote> _createNote(String text, {String? title}) {
    final factory = widget.createNote;
    if (factory != null) return factory(body: text, title: title);
    return widget.repository.addNote(
      lessonId: widget.lessonId,
      lessonTitle: widget.lessonTitle,
      lessonTitleAm: widget.lessonTitleAm,
      blockIndex: _draftBlockIndex,
      quotedText: _draftQuote,
      body: text,
      title: title,
      sourceType: widget.sourceType,
      referenceLabel: widget.referenceLabel,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.repository,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final l10n = AppLocalizations.of(context);
        final isAmharic = LanguageController.instance.isAmharic;
        final notes = _lessonNotes();
        final editingId = _editingNote?.id;
        final otherNotes = notes
            .where((note) => note.id != editingId)
            .toList(growable: false);

        return CustomScrollView(
          key: const ValueKey('lesson-notes-sheet'),
          controller: widget.scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _buildHeader(context, l10n, notes.length),
            ),
            if (_editorOpen)
              SliverToBoxAdapter(child: _buildEditor(context, l10n, isAmharic)),
            if (otherNotes.isEmpty && !_editorOpen)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildEmptyState(context, l10n),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                sliver: SliverList.builder(
                  itemCount: otherNotes.length,
                  itemBuilder: (context, index) {
                    final note = otherNotes[index];
                    return _buildNoteCard(context, note, l10n, isAmharic);
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n, int count) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.notesSheetTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                key: const ValueKey('lesson-notes-count'),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          FilledButton.tonalIcon(
            key: const ValueKey('lesson-notes-new'),
            onPressed: _startNew,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(l10n.notesSheetNewNote),
            style: FilledButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditor(
    BuildContext context,
    AppLocalizations l10n,
    bool isAmharic,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final quote = _draftQuote?.trim();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
      child: Container(
        key: const ValueKey('lesson-note-editor'),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _editingNote == null
                        ? l10n.noteEditorCreateTitle
                        : l10n.noteEditorEditTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: Listenable.merge([
                    _controller,
                    _titleController,
                  ]),
                  builder: (context, _) {
                    final text = _controller.text.trim();
                    final title = _titleController.text.trim();
                    final pending =
                        (text.isNotEmpty || title.isNotEmpty) &&
                        (text != _lastSavedBody || title != _lastSavedTitle);
                    final status = _saving || pending
                        ? l10n.noteSaving
                        : (_editingNote != null ? l10n.noteSavedAuto : '');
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
              ],
            ),
            if (quote != null && quote.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: Text(
                  '\u201C$quote\u201D',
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
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('lesson-note-title-field'),
              controller: _titleController,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 1,
              decoration: InputDecoration(
                hintText: l10n.noteEditorTitleHint,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                filled: true,
                fillColor: scheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  borderSide: BorderSide(color: scheme.primary, width: 1.3),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('lesson-note-field'),
              controller: _controller,
              focusNode: _focusNode,
              minLines: 3,
              maxLines: 7,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.noteEditorHint,
                filled: true,
                fillColor: scheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  borderSide: BorderSide(color: scheme.primary, width: 1.3),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                TextButton.icon(
                  key: const ValueKey('lesson-note-delete'),
                  onPressed: _deleteFromEditor,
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
                FilledButton.icon(
                  key: const ValueKey('lesson-note-done'),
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

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(36, 8, 36, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.sticky_note_2_outlined,
              size: 56,
              color: scheme.primary.withValues(alpha: 0.55),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.notesSheetEmptyTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.notesSheetEmptyBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardActionButton({
    required Key key,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Semantics(
      label: label,
      button: true,
      onTap: onPressed,
      excludeSemantics: true,
      child: IconButton(
        key: key,
        onPressed: onPressed,
        tooltip: label,
        icon: Icon(icon, size: 20),
        style: IconButton.styleFrom(
          foregroundColor: color,
          fixedSize: const Size(40, 40),
          minimumSize: const Size(40, 40),
          maximumSize: const Size(40, 40),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }

  Widget _buildNoteCard(
    BuildContext context,
    LessonNote note,
    AppLocalizations l10n,
    bool isAmharic,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final quote = note.quotedText?.trim();
    final dateText = MaterialLocalizations.of(
      context,
    ).formatShortDate(note.updatedAt.toLocal());
    final highlighted =
        _highlightedNoteId != null && _highlightedNoteId == note.id;
    final cardId = note.id ?? note.createdAt.microsecondsSinceEpoch;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Dismissible(
        key: ValueKey('lesson-note-dismiss-$cardId'),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: scheme.error,
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          child: Icon(
            Icons.delete_outline_rounded,
            color: scheme.onError,
            size: 24,
          ),
        ),
        onDismissed: (_) => unawaited(_deleteCard(note)),
        child: AnimatedContainer(
          key: ValueKey('lesson-note-card-$cardId'),
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 80),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: highlighted
                ? scheme.secondaryContainer
                : scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => unawaited(_startEditing(note)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (note.isBible && note.referenceDisplay.isNotEmpty) ...[
                      Text(
                        note.referenceDisplay,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                    if (quote != null && quote.isNotEmpty) ...[
                      Text(
                        '\u201C$quote\u201D',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontStyle: isAmharic
                              ? FontStyle.normal
                              : FontStyle.italic,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 9),
                    ],
                    Text(
                      note.headline,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w700,
                        height: 1.45,
                      ),
                    ),
                    if (note.bodyBelowHeadline.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        note.bodyBelowHeadline,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurface.withValues(alpha: 0.86),
                          height: 1.5,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            dateText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant.withValues(
                                alpha: 0.8,
                              ),
                            ),
                          ),
                        ),
                        _buildCardActionButton(
                          key: ValueKey('lesson-note-edit-$cardId'),
                          icon: Icons.edit_outlined,
                          label: l10n.noteEditorEditTitle,
                          color: scheme.onSurfaceVariant,
                          onPressed: () => unawaited(_startEditing(note)),
                        ),
                        _buildCardActionButton(
                          key: ValueKey('lesson-note-delete-$cardId'),
                          icon: Icons.delete_outline_rounded,
                          label: l10n.delete,
                          color: scheme.onSurfaceVariant,
                          onPressed: () => unawaited(_deleteCard(note)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
