import 'package:flutter/material.dart';

import '../controllers/language_controller.dart';
import '../l10n/app_localizations.dart';
import '../lesson_navigator.dart';
import '../models/lesson_note.dart';
import '../repositories/lesson_note_repository.dart';
import '../theme_tokens.dart';
import '../utils/bible_navigator.dart';
import '../utils/bible_reference.dart';
import '../widgets/app_toast.dart';
import '../widgets/note_editor_sheet.dart';

enum NotesFilter { all, lessons, bible }

enum _NotesSort { newest, oldest, titleAz }

/// Notes library shown alongside the saved-quote bookmarks.
///
/// Notes are grouped by source (lesson or Bible book), filterable, sortable
/// and searchable. Each card opens the shared note editor; swipe left (or the
/// delete button) removes it with an Undo affordance.
class NotesView extends StatefulWidget {
  final LessonNoteRepository? repository;
  final NotesFilter initialFilter;

  const NotesView({
    super.key,
    this.repository,
    this.initialFilter = NotesFilter.all,
  });

  @override
  State<NotesView> createState() => _NotesViewState();
}

class _NotesViewState extends State<NotesView> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _groupOverrides = <String>{};
  final Set<String> _expandedOverrides = <String>{};
  String _query = '';
  late NotesFilter _filter;
  _NotesSort _sort = _NotesSort.newest;

  LessonNoteRepository get _repository =>
      widget.repository ?? LessonNoteRepository.instance;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
    _ensureLoaded();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _ensureLoaded() async {
    try {
      await _repository.load();
    } catch (_) {
      // Leave the empty state visible if the local store is unavailable.
    }
  }

  bool _matches(LessonNote note, String query) {
    if (query.isEmpty) return true;
    final haystack = <String?>[
      note.title,
      note.body,
      note.quotedText,
      note.lessonTitle,
      note.lessonTitleAm,
      note.referenceLabel,
      note.referenceDisplay,
      note.bibleBookName,
    ];
    for (final value in haystack) {
      if (value != null && value.toLowerCase().contains(query)) return true;
    }
    return false;
  }

  int _compare(LessonNote a, LessonNote b) {
    switch (_sort) {
      case _NotesSort.newest:
        return b.updatedAt.compareTo(a.updatedAt);
      case _NotesSort.oldest:
        return a.updatedAt.compareTo(b.updatedAt);
      case _NotesSort.titleAz:
        final byTitle = a.headline.toLowerCase().compareTo(
          b.headline.toLowerCase(),
        );
        return byTitle != 0 ? byTitle : b.updatedAt.compareTo(a.updatedAt);
    }
  }

  bool _isExpanded(String key, int index, {required bool searching}) {
    if (searching) return true;
    if (_groupOverrides.contains(key)) return _expandedOverrides.contains(key);
    return index < 2;
  }

  void _toggleGroup(String key, int index, {required bool searching}) {
    setState(() {
      final expanded = _isExpanded(key, index, searching: searching);
      _groupOverrides.add(key);
      if (expanded) {
        _expandedOverrides.remove(key);
      } else {
        _expandedOverrides.add(key);
      }
    });
  }

  bool _canOpenLesson(LessonNote note) =>
      !note.isBible && LessonNavigator.canOpen(note.lessonId);

  void _openLesson(LessonNote note) {
    LessonNavigator.open(
      context,
      note.lessonId,
      blockIndex: note.blockIndex,
      fallbackTitle: note.lessonTitle,
      fallbackTitleAm: note.lessonTitleAm,
    );
  }

  void _openVerse(LessonNote note) {
    final parsed = parseBibleReference(note.referenceDisplay);
    BibleNavigator.open(
      context,
      bookId: note.bibleBookId ?? parsed?.bookName,
      bookName: note.bibleBookName ?? parsed?.bookName,
      chapter: note.bibleChapter ?? parsed?.chapter ?? 1,
      verseStart: note.verseStart ?? parsed?.verseStart,
      verseEnd: note.verseEnd ?? parsed?.verseEnd,
      translation: note.bibleTranslation ?? parsed?.translation,
    );
  }

  Future<void> _editNote(LessonNote note) async {
    await showNoteEditorSheet(
      context,
      repository: _repository,
      lessonId: note.lessonId,
      lessonTitle: note.lessonTitle,
      lessonTitleAm: note.lessonTitleAm,
      existing: note,
      onOpenLesson: note.isBible
          ? () => _openVerse(note)
          : (_canOpenLesson(note) ? () => _openLesson(note) : null),
    );
  }

  Future<void> _deleteWithUndo(LessonNote note) async {
    final l10n = AppLocalizations.of(context);
    final removed = await _repository.deleteNote(note.id!);
    if (removed == null || !mounted) return;
    AppToast.undo(
      context,
      l10n.noteDeleted,
      () => _repository.restoreNote(removed),
      undoLabel: l10n.undo,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _repository,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final l10n = AppLocalizations.of(context);
        final isAmharic = LanguageController.instance.isAmharic;

        if (!_repository.isLoaded) {
          return const Center(child: CircularProgressIndicator());
        }

        final allNotes = _repository.notes;
        final query = _query.trim().toLowerCase();
        final lessonCount = allNotes.where((note) => !note.isBible).length;
        final bibleCount = allNotes.where((note) => note.isBible).length;

        final byFilter = allNotes.where((note) {
          switch (_filter) {
            case NotesFilter.all:
              return true;
            case NotesFilter.lessons:
              return !note.isBible;
            case NotesFilter.bible:
              return note.isBible;
          }
        }).toList();

        final visible = byFilter
            .where((note) => _matches(note, query))
            .toList()
          ..sort(_compare);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (allNotes.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  key: const ValueKey('notes-search-field'),
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: l10n.notesSearchHint,
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: l10n.cancel,
                            icon: Icon(
                              Icons.close_rounded,
                              color: scheme.onSurfaceVariant,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          ),
                    filled: true,
                    fillColor: scheme.surfaceContainerHigh,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          _filterChip(
                            key: 'notes-filter-all',
                            label: l10n.notesFilterAll,
                            count: allNotes.length,
                            value: NotesFilter.all,
                          ),
                          _filterChip(
                            key: 'notes-filter-lessons',
                            label: l10n.notesFilterLessons,
                            count: lessonCount,
                            value: NotesFilter.lessons,
                          ),
                          _filterChip(
                            key: 'notes-filter-bible',
                            label: l10n.notesFilterBible,
                            count: bibleCount,
                            value: NotesFilter.bible,
                          ),
                        ],
                      ),
                    ),
                    _sortMenu(l10n, scheme),
                  ],
                ),
              ),
              if (query.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                  child: Text(
                    l10n.notesResultCount(visible.length),
                    key: const ValueKey('notes-result-count'),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
            Expanded(
              child: allNotes.isEmpty
                  ? _emptyState(l10n)
                  : visible.isEmpty
                  ? (query.isNotEmpty
                        ? _EmptyState(
                            icon: Icons.search_off_rounded,
                            title: l10n.notesNoResultsTitle,
                            body: l10n.notesNoResultsBody,
                          )
                        : _emptyState(l10n))
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      physics: const BouncingScrollPhysics(),
                      children: _buildList(
                        context,
                        visible,
                        l10n,
                        isAmharic,
                        searching: query.isNotEmpty,
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _filterChip({
    required String key,
    required String label,
    required int count,
    required NotesFilter value,
  }) {
    final selected = _filter == value;
    return ChoiceChip(
      key: ValueKey(key),
      label: Text('$label $count'),
      selected: selected,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      onSelected: (_) {
        setState(() {
          _filter = value;
          _groupOverrides.clear();
          _expandedOverrides.clear();
        });
      },
    );
  }

  Widget _sortMenu(AppLocalizations l10n, ColorScheme scheme) {
    return PopupMenuButton<_NotesSort>(
      key: const ValueKey('notes-sort-menu'),
      tooltip: l10n.notesSortLabel,
      icon: Icon(Icons.sort_rounded, color: scheme.onSurfaceVariant),
      initialValue: _sort,
      onSelected: (value) => setState(() => _sort = value),
      itemBuilder: (context) => [
        _sortItem(_NotesSort.newest, l10n.notesSortNewest),
        _sortItem(_NotesSort.oldest, l10n.notesSortOldest),
        _sortItem(_NotesSort.titleAz, l10n.notesSortTitleAz),
      ],
    );
  }

  PopupMenuItem<_NotesSort> _sortItem(_NotesSort value, String label) {
    return PopupMenuItem<_NotesSort>(
      value: value,
      child: Row(
        children: [
          Icon(
            _sort == value ? Icons.check_rounded : null,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }

  Widget _emptyState(AppLocalizations l10n) {
    switch (_filter) {
      case NotesFilter.all:
        return _EmptyState(
          icon: Icons.sticky_note_2_outlined,
          title: l10n.notesEmptyTitle,
          body: l10n.notesEmptyBody,
        );
      case NotesFilter.lessons:
        return _EmptyState(
          icon: Icons.menu_book_outlined,
          title: l10n.notesEmptyLessonsTitle,
          body: l10n.notesEmptyLessonsBody,
        );
      case NotesFilter.bible:
        return _EmptyState(
          icon: Icons.auto_stories_outlined,
          title: l10n.notesEmptyBibleTitle,
          body: l10n.notesEmptyBibleBody,
        );
    }
  }

  List<Widget> _buildList(
    BuildContext context,
    List<LessonNote> notes,
    AppLocalizations l10n,
    bool isAmharic, {
    required bool searching,
  }) {
    final children = <Widget>[];
    var groupIndex = 0;

    void addGroups(List<_Group> groups) {
      for (final group in groups) {
        final index = groupIndex++;
        final expanded = _isExpanded(
          group.key,
          index,
          searching: searching,
        );
        children.add(
          _groupHeader(
            context,
            group,
            expanded: expanded,
            onTap: () => _toggleGroup(
              group.key,
              index,
              searching: searching,
            ),
          ),
        );
        if (expanded) {
          for (final note in group.notes) {
            children.add(
              _NoteCard(
                note: note,
                onTap: () => _editNote(note),
                onEdit: () => _editNote(note),
                onDelete: () => _deleteWithUndo(note),
                onOpenReference: note.isBible &&
                        note.referenceDisplay.trim().isNotEmpty
                    ? () => _openVerse(note)
                    : null,
              ),
            );
          }
        }
      }
    }

    if (_filter == NotesFilter.all) {
      final lessons = _group(
        notes.where((note) => !note.isBible).toList(),
        bible: false,
        isAmharic: isAmharic,
      );
      final bible = _group(
        notes.where((note) => note.isBible).toList(),
        bible: true,
        isAmharic: isAmharic,
      );
      if (lessons.isNotEmpty) {
        children.add(_sectionLabel(context, l10n.notesSectionLessons));
        addGroups(lessons);
      }
      if (bible.isNotEmpty) {
        children.add(_sectionLabel(context, l10n.notesSectionBible));
        addGroups(bible);
      }
    } else if (_filter == NotesFilter.lessons) {
      addGroups(
        _group(notes, bible: false, isAmharic: isAmharic),
      );
    } else {
      addGroups(
        _group(notes, bible: true, isAmharic: isAmharic),
      );
    }
    return children;
  }

  Widget _sectionLabel(BuildContext context, String label) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 4),
      child: Text(
        label.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  List<_Group> _group(
    List<LessonNote> notes, {
    required bool bible,
    required bool isAmharic,
  }) {
    final map = <String, List<LessonNote>>{};
    for (final note in notes) {
      final rawKey = bible
          ? (note.bibleBookId?.trim().isNotEmpty == true
                ? note.bibleBookId!.trim()
                : (note.bibleBookName?.trim().isNotEmpty == true
                      ? note.bibleBookName!.trim()
                      : note.lessonId))
          : note.lessonId;
      map.putIfAbsent(rawKey, () => <LessonNote>[]).add(note);
    }
    return map.entries.map((entry) {
      final first = entry.value.first;
      final String title;
      if (bible) {
        final book = first.bibleBookName?.trim() ?? '';
        title = book.isNotEmpty
            ? book
            : first.referenceDisplay.split(' ').first;
      } else {
        title = first.titleFor(isAmharic);
      }
      return _Group(
        key: '${bible ? 'b' : 'l'}:${entry.key}',
        title: title,
        notes: entry.value,
        isBible: bible,
      );
    }).toList(growable: false);
  }

  Widget _groupHeader(
    BuildContext context,
    _Group group, {
    required bool expanded,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      key: ValueKey('notes-group-${group.key}'),
      borderRadius: BorderRadius.circular(AppRadii.sm),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
        child: Row(
          children: [
            Icon(
              group.isBible
                  ? Icons.auto_stories_outlined
                  : Icons.menu_book_outlined,
              size: 16,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                group.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${group.notes.length}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              expanded
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _Group {
  const _Group({
    required this.key,
    required this.title,
    required this.notes,
    required this.isBible,
  });

  final String key;
  final String title;
  final List<LessonNote> notes;
  final bool isBible;
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.note,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    this.onOpenReference,
  });

  final LessonNote note;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onOpenReference;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isAmharic = LanguageController.instance.isAmharic;
    final dateText = MaterialLocalizations.of(
      context,
    ).formatShortDate(note.updatedAt.toLocal());
    final quote = note.quotedText?.trim();
    final reference = note.referenceDisplay.trim();
    final cardId = note.id ?? note.createdAt.microsecondsSinceEpoch;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Dismissible(
        key: ValueKey('lesson-note-$cardId'),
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
            size: 26,
          ),
        ),
        onDismissed: (_) => onDelete(),
        child: Material(
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
            side: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          note.headline,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w700,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        dateText,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant.withValues(
                            alpha: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (note.isBible && reference.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    if (onOpenReference != null)
                      InkWell(
                        key: ValueKey('lesson-note-reference-$cardId'),
                        onTap: onOpenReference,
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(
                                Icons.menu_book_outlined,
                                size: 14,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  reference,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Text(
                        reference,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                  ],
                  if (quote != null && quote.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      '“$quote”',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontStyle: isAmharic
                            ? FontStyle.normal
                            : FontStyle.italic,
                        height: 1.4,
                      ),
                    ),
                  ],
                  if (note.bodyBelowHeadline.isNotEmpty) ...[
                    const SizedBox(height: 6),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        key: ValueKey('lesson-note-edit-$cardId'),
                        onPressed: onEdit,
                        tooltip: AppLocalizations.of(context).noteEditorEditTitle,
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        visualDensity: VisualDensity.compact,
                      ),
                      IconButton(
                        key: ValueKey('lesson-note-delete-$cardId'),
                        onPressed: onDelete,
                        tooltip: AppLocalizations.of(context).delete,
                        icon: const Icon(Icons.delete_outline_rounded, size: 20),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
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

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 64,
              color: scheme.primary.withValues(alpha: 0.55),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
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
}
