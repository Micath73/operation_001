import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:operation_001/bible_db_helper.dart';
import 'package:operation_001/bible_model.dart';
import 'package:operation_001/controllers/bible_navigation_controller.dart';
import 'package:operation_001/db_helper.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/models/lesson_note.dart';
import 'package:operation_001/repositories/lesson_note_repository.dart';
import 'package:operation_001/SavedQuotesScreen.dart';
import 'package:operation_001/screens/notes_screen.dart';
import 'package:operation_001/utils/bible_reference.dart';
import 'package:operation_001/widgets/app_toast.dart';
import 'package:operation_001/widgets/bible_verse_action_panel.dart';
import 'package:operation_001/widgets/lesson_notes_sheet.dart';
import 'package:operation_001/widgets/note_editor_sheet.dart';
import 'package:operation_001/widgets/verse_highlight_palette.dart';
import 'package:share_plus/share_plus.dart';

class BibleVersion {
  final String id;
  final String name;
  final String description;
  final String downloadUrl;
  final String size;
  final bool isModern;
  bool isDownloaded;

  BibleVersion({
    required this.id,
    required this.name,
    required this.description,
    required this.downloadUrl,
    required this.size,
    this.isModern = true,
    this.isDownloaded = false,
  });
}

class UserBible extends StatefulWidget {
  final bool isAmharic;
  const UserBible({super.key, this.isAmharic = false});

  @override
  State<UserBible> createState() => _UserBibleState();
}

class _UserBibleState extends State<UserBible> {
  List<Map<String, dynamic>> _allBooks = [];
  Map<String, dynamic>? _selectedBook;
  int _selectedChapter = 1;
  bool _isLoading = true;
  List<BibleVerse> _verses = [];
  final Set<int> _selectedVerseNumbers = {};
  final ScrollController _verseScrollController = ScrollController();
  final Set<int> _highlightedVerseNumbers = <int>{};
  Set<int> _bookmarkedVerseNumbers = <int>{};
  Map<int, String> _verseHighlights = <int, String>{};
  String _activeVersionId = 'dr';
  Timer? _highlightTimer;

  List<int> get _sortedSelectedVerses => _selectedVerseNumbers.toList()..sort();

  List<String> _compressVerses(List<int> sorted) {
    if (sorted.isEmpty) return [];
    final ranges = <String>[];
    int start = sorted[0];
    int end = sorted[0];

    for (int i = 1; i < sorted.length; i++) {
      if (sorted[i] == end + 1) {
        end = sorted[i];
      } else {
        ranges.add(start == end ? '$start' : '$start-$end');
        start = sorted[i];
        end = sorted[i];
      }
    }
    ranges.add(start == end ? '$start' : '$start-$end');
    return ranges;
  }

  String _buildReferenceLine() {
    final sorted = _sortedSelectedVerses;
    final bookName = widget.isAmharic
        ? (_selectedBook?['am'] ?? _selectedBook?['name'] ?? '')
        : (_selectedBook?['name'] ?? _selectedBook?['en'] ?? '');
    final ranges = _compressVerses(sorted);
    return '$bookName $_selectedChapter:${ranges.join(', ')} ($_translationShortName)';
  }

  String _buildSelectionReference() {
    final sorted = _sortedSelectedVerses;
    final bookName = widget.isAmharic
        ? (_selectedBook?['am'] ?? _selectedBook?['name'] ?? '')
        : (_selectedBook?['name'] ?? _selectedBook?['en'] ?? '');
    final ranges = _compressVerses(sorted);
    return '$bookName $_selectedChapter:${ranges.join(', ')}';
  }

  String _buildExportText() {
    final sorted = _sortedSelectedVerses;
    final textBuffer = StringBuffer();
    for (var vNum in sorted) {
      final vObj = _verses.firstWhere(
        (v) => v.verse == vNum,
        orElse: () =>
            BibleVerse(id: 0, bookId: 0, chapter: 0, verse: vNum, text: ''),
      );
      final rawText = vObj.getText(widget.isAmharic);
      final cleanText = rawText.replaceAll('*', '');
      textBuffer.writeln('$vNum  $cleanText');
    }
    textBuffer.writeln();
    textBuffer.write(_buildReferenceLine());
    return textBuffer.toString();
  }

  Future<void> _copyVerses() async {
    final text = _buildExportText();
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    AppToast.success(context, l10n.bibleCopied);
    setState(() => _selectedVerseNumbers.clear());
  }

  Future<void> _shareVerses() async {
    final text = _buildExportText();
    await Share.share(text);
    if (!mounted) return;
    setState(() => _selectedVerseNumbers.clear());
  }

  Future<void> _saveVersesToBookmarks() async {
    final referenceLine = _buildReferenceLine();
    // Store the verse text once; the reference lives in the author column so
    // the saved card can show it exactly once.
    final verseText = _buildVerseTextForSaving();
    final legacyText = _buildExportText();

    try {
      final isExisting =
          await DatabaseHelper.instance.isQuoteFavorite(verseText) ||
          await DatabaseHelper.instance.isQuoteFavorite(legacyText);
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      if (isExisting) {
        AppToast.info(context, l10n.bibleAlreadySaved);
      } else {
        await DatabaseHelper.instance.insertFavoriteQuote(
          verseText,
          referenceLine,
        );
        if (mounted) {
          AppToast.success(
            context,
            l10n.bibleSaved,
            actionLabel: l10n.viewAction,
            onAction: () => _openLibrary(segment: 0, highlightText: verseText),
          );
        }
      }
      setState(() => _selectedVerseNumbers.clear());
      await _refreshBookmarkIndicators();
    } catch (e) {
      debugPrint("❌ Save verse bookmark error: $e");
    }
  }

  List<InlineSpan> _buildVerseSpans(String rawText, ThemeData theme) {
    final spans = <InlineSpan>[];
    final parts = rawText.split('*');
    for (int i = 0; i < parts.length; i++) {
      if (i > 0) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.aboveBaseline,
            baseline: TextBaseline.alphabetic,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: Text(
                '*',
                style: TextStyle(
                  fontSize: 9,
                  color: theme.colorScheme.outline,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      }
      if (parts[i].isNotEmpty) {
        spans.add(TextSpan(text: parts[i]));
      }
    }
    return spans;
  }

  String _currentTranslation = 'Douay-Rheims';

  final List<BibleVersion> _availableVersions = [
    BibleVersion(
      id: 'dr',
      name: 'Douay-Rheims (1899)',
      description: 'Traditional Catholic translation from Latin Vulgate',
      downloadUrl: '',
      size: '4.97 MB',
      isModern: false,
      isDownloaded: true,
    ),
    BibleVersion(
      id: 'african_bible',
      name: 'The African Bible (NAB)',
      description:
          'Modern Catholic edition with contextual African commentaries',
      downloadUrl:
          'https://github.com/Micath73/operation_001/releases/download/v1.0.0/african_bible.db',
      size: '5.2 MB',
      isModern: true,
    ),
    BibleVersion(
      id: 'nabre',
      name: 'NABRE (New American Bible)',
      description: 'Modern Catholic standard translation for mass and readings',
      downloadUrl:
          'https://github.com/Micath73/operation_001/releases/download/v1.0.0/nabre.db',
      size: '5.1 MB',
      isModern: true,
    ),
    BibleVersion(
      id: 'rsvce',
      name: 'RSV-CE (Revised Standard)',
      description: 'Classic modern formal equivalence Catholic edition',
      downloadUrl:
          'https://github.com/Micath73/operation_001/releases/download/v1.0.0/rsvce.db',
      size: '4.8 MB',
      isModern: true,
    ),
    BibleVersion(
      id: 'njb',
      name: 'New Jerusalem Bible (NJB)',
      description:
          'Modern dynamic Catholic translation with rich literary quality',
      downloadUrl:
          'https://github.com/Micath73/operation_001/releases/download/v1.0.0/njb.db',
      size: '5.4 MB',
      isModern: true,
    ),
  ];

  final Map<String, double> _downloadProgress = {};

  @override
  void initState() {
    super.initState();
    BibleNavigationController.instance.addListener(_onNavigationRequested);
    LessonNoteRepository.instance.addListener(_onNotesChanged);
    _checkDownloadedFiles();
    _loadInitialData();
  }

  @override
  void dispose() {
    BibleNavigationController.instance.removeListener(_onNavigationRequested);
    LessonNoteRepository.instance.removeListener(_onNotesChanged);
    _highlightTimer?.cancel();
    _verseScrollController.dispose();
    super.dispose();
  }

  void _onNavigationRequested() {
    unawaited(_maybeHandlePendingLocation());
  }

  void _onNotesChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _checkDownloadedFiles() async {
    final dir = await getApplicationDocumentsDirectory();
    for (var ver in _availableVersions) {
      if (ver.id != 'dr') {
        final filePath = p.join(dir.path, '${ver.id}.db');
        if (File(filePath).existsSync()) {
          ver.isDownloaded = true;
        }
      }
    }
    if (mounted) setState(() {});
  }

  Future<void> _loadInitialData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final books = await BibleDatabaseHelper.instance.getBooks();
      if (!mounted) return;
      if (books.isNotEmpty) {
        _allBooks = books;
        _selectedBook = books.first;
        _selectedChapter = 1;
        _selectedVerseNumbers.clear();
        await _loadChapterFromDatabase();
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint("❌ Database Book Load Error: $e");
      if (mounted) setState(() => _isLoading = false);
    }
    await _maybeHandlePendingLocation();
  }

  Future<void> _loadChapterFromDatabase() async {
    if (_selectedBook == null) return;
    if (mounted) {
      setState(() {
        _isLoading = true;
        _verseHighlights = <int, String>{};
      });
    }

    try {
      final versesFromDb = await BibleDatabaseHelper.instance.getChapterVerses(
        _selectedBook!['id'],
        _selectedChapter,
      );

      if (!mounted) return;
      setState(() {
        _verses = versesFromDb;
        _isLoading = false;
      });

      debugPrint(
        "✨ Loaded ${_verses.length} verses for ${_selectedBook?['name']} Ch. $_selectedChapter!",
      );
      unawaited(_refreshBookmarkIndicators());
      unawaited(_loadHighlightsForChapter());
    } catch (e) {
      debugPrint("❌ Database Verse Load Error: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadHighlightsForChapter() async {
    final book = _selectedBook;
    if (book == null) return;
    final bookId = book['id']?.toString() ?? '';
    final chapter = _selectedChapter;
    Map<int, String> loaded;
    try {
      loaded = await DatabaseHelper.instance.getBibleHighlights(
        bookId,
        chapter,
      );
    } catch (_) {
      loaded = <int, String>{};
    }
    if (!mounted) return;
    if ((_selectedBook?['id']?.toString() ?? '') != bookId ||
        _selectedChapter != chapter) {
      return;
    }
    setState(() => _verseHighlights = loaded);
  }

  Future<void> _applyHighlightColor(String colorKey) async {
    final book = _selectedBook;
    if (book == null || _selectedVerseNumbers.isEmpty) return;
    final bookId = book['id']?.toString() ?? '';
    final chapter = _selectedChapter;
    final verses = Set<int>.from(_selectedVerseNumbers);
    setState(() {
      for (final verse in verses) {
        _verseHighlights[verse] = colorKey;
      }
    });
    try {
      await DatabaseHelper.instance.setBibleHighlights(
        bookId: bookId,
        chapter: chapter,
        verses: verses,
        colorKey: colorKey,
      );
    } catch (e) {
      debugPrint("❌ Save verse highlight error: $e");
      if (mounted) unawaited(_loadHighlightsForChapter());
    }
  }

  Future<void> _removeHighlightColor(String colorKey) async {
    final book = _selectedBook;
    if (book == null || _selectedVerseNumbers.isEmpty) return;
    final bookId = book['id']?.toString() ?? '';
    final chapter = _selectedChapter;
    final verses = _selectedVerseNumbers
        .where((verse) => _verseHighlights[verse] == colorKey)
        .toSet();
    if (verses.isEmpty) return;
    setState(() {
      for (final verse in verses) {
        _verseHighlights.remove(verse);
      }
    });
    try {
      await DatabaseHelper.instance.removeBibleHighlights(
        bookId: bookId,
        chapter: chapter,
        verses: verses,
      );
    } catch (e) {
      debugPrint("❌ Remove verse highlight error: $e");
      if (mounted) unawaited(_loadHighlightsForChapter());
    }
  }

  Future<void> _switchVersion(BibleVersion version) async {
    if (mounted) setState(() => _isLoading = true);
    if (version.id == 'dr') {
      await BibleDatabaseHelper.instance.resetToDefaultDatabase();
    } else {
      final dir = await getApplicationDocumentsDirectory();
      final filePath = p.join(dir.path, '${version.id}.db');
      await BibleDatabaseHelper.instance.openDownloadedDatabase(filePath);
    }
    if (!mounted) return;
    setState(() {
      _currentTranslation = version.name;
      _activeVersionId = version.id;
    });
    await _loadInitialData();
  }

  Future<void> _maybeHandlePendingLocation() async {
    final controller = BibleNavigationController.instance;
    final target = controller.pending;
    if (target == null || _allBooks.isEmpty) return;
    controller.consume();
    await _applyBibleLocation(target);
  }

  BibleVersion? _versionForTranslation(String? translation) {
    final raw = translation?.trim().toLowerCase();
    if (raw == null || raw.isEmpty) return null;
    for (final version in _availableVersions) {
      final name = version.name.toLowerCase();
      final short = name.split(' (').first;
      if (name.contains(raw) || raw.contains(short)) return version;
    }
    return null;
  }

  Map<String, dynamic>? _findBook(BibleLocation target) {
    final id = target.bookId?.trim();
    if (id != null && id.isNotEmpty) {
      for (final book in _allBooks) {
        if (book['id'].toString() == id) return book;
      }
    }
    final name = target.bookName?.trim().toLowerCase();
    if (name != null && name.isNotEmpty) {
      for (final book in _allBooks) {
        for (final candidate in [book['name'], book['en'], book['am']]) {
          if (candidate?.toString().trim().toLowerCase() == name) return book;
        }
      }
    }
    return null;
  }

  Future<void> _applyBibleLocation(BibleLocation target) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);

    BibleVersion? switchTo;
    var fallback = false;
    if (target.translation?.trim().isNotEmpty == true) {
      final requested = _versionForTranslation(target.translation);
      if (requested != null && requested.isDownloaded) {
        switchTo = requested;
      } else {
        switchTo = _availableVersions.firstWhere((v) => v.id == 'dr');
        fallback = true;
      }
    }
    if (switchTo != null && switchTo.id != _activeVersionId) {
      await _switchVersion(switchTo);
      if (!mounted) return;
    }
    if (fallback) AppToast.info(context, l10n.bibleTranslationFallback);

    final book = _findBook(target);
    if (book == null) return;
    setState(() {
      _selectedBook = book;
      _selectedChapter = target.chapter;
      _selectedVerseNumbers.clear();
    });
    await _loadChapterFromDatabase();
    _highlightVerses(target.verseStart, target.verseEnd);
    _scrollToVerse(target.verseStart);
  }

  void _highlightVerses(int? start, int? end) {
    _highlightTimer?.cancel();
    if (start == null) return;
    final upper = end ?? start;
    setState(() {
      _highlightedVerseNumbers
        ..clear()
        ..addAll([for (var verse = start; verse <= upper; verse++) verse]);
    });
    _highlightTimer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      setState(() => _highlightedVerseNumbers.clear());
    });
  }

  void _scrollToVerse(int? verse) {
    if (verse == null) return;
    final index = _verses.indexWhere((item) => item.verse == verse);
    if (index < 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_verseScrollController.hasClients) return;
      final position = _verseScrollController.position;
      final target = (index * 86.0).clamp(0.0, position.maxScrollExtent);
      _verseScrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _refreshBookmarkIndicators() async {
    final book = _selectedBook;
    if (book == null) return;
    final marked = <int>{};
    try {
      final quotes = await DatabaseHelper.instance.getFavoriteQuotes();
      final bookNames = <String>{
        for (final candidate in [book['name'], book['en'], book['am']])
          if (candidate?.toString().trim().isNotEmpty ?? false)
            candidate.toString().trim().toLowerCase(),
      };
      for (final quote in quotes) {
        final reference = parseBibleReference(quote['author'] as String? ?? '');
        if (reference == null) continue;
        if (!bookNames.contains(reference.bookName.trim().toLowerCase())) {
          continue;
        }
        if (reference.chapter != _selectedChapter) continue;
        marked.addAll(reference.verses);
      }
    } catch (_) {
      // Indicators are best-effort; the reader still works without them.
    }
    if (!mounted) return;
    setState(() => _bookmarkedVerseNumbers = marked);
  }

  String _verseText(int number) {
    for (final verse in _verses) {
      if (verse.verse == number) return verse.getText(widget.isAmharic);
    }
    return '';
  }

  String get _bookDisplayName {
    final book = _selectedBook;
    if (book == null) return '';
    if (widget.isAmharic) {
      return (book['am'] ?? book['name'] ?? '').toString();
    }
    return (book['name'] ?? book['en'] ?? '').toString();
  }

  String get _bookEnglishName =>
      (_selectedBook?['name'] ?? _selectedBook?['en'] ?? '').toString();

  String get _translationShortName {
    final name = _currentTranslation;
    final index = name.indexOf(' (');
    return index > 0 ? name.substring(0, index) : name;
  }

  String _buildQuotedVerseText() {
    return _sortedSelectedVerses
        .map(
          (number) =>
              '$number  ${_verseText(number).replaceAll('*', '').trim()}',
        )
        .join('\n');
  }

  String _buildVerseTextForSaving() {
    final sorted = _sortedSelectedVerses;
    return sorted
        .map((number) {
          final text = _verseText(number).replaceAll('*', '').trim();
          return sorted.length > 1 ? '$number  $text' : text;
        })
        .join('\n');
  }

  String _buildBibleReferenceLabel() {
    final sorted = _sortedSelectedVerses;
    if (sorted.isEmpty) return '';
    final range = sorted.length == 1
        ? '${sorted.first}'
        : '${sorted.first}-${sorted.last}';
    return '$_bookDisplayName $_selectedChapter:$range ($_translationShortName)';
  }

  String _noteLessonId(int start, int end) {
    final bookId = _selectedBook?['id']?.toString() ?? '';
    return end == start
        ? 'bible:$bookId:$_selectedChapter:$start'
        : 'bible:$bookId:$_selectedChapter:$start-$end';
  }

  bool _noteTouchesVerse(LessonNote note, int verse) {
    final start = note.verseStart;
    if (start == null) return true;
    final end = note.verseEnd ?? start;
    return start <= verse && end >= verse;
  }

  List<LessonNote> _notesForVerse(int number) {
    final bookId = _selectedBook?['id']?.toString() ?? '';
    return LessonNoteRepository.instance.notes
        .where(
          (note) =>
              note.isBible &&
              note.bibleBookId == bookId &&
              note.bibleChapter == _selectedChapter &&
              _noteTouchesVerse(note, number),
        )
        .toList(growable: false);
  }

  Future<void> _openLibrary({
    required int segment,
    NotesFilter filter = NotesFilter.all,
    String? highlightText,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SavedQuotesScreen(
          initialSegment: segment,
          initialNotesFilter: filter,
          highlightText: highlightText,
        ),
      ),
    );
    if (!mounted) return;
    await _refreshBookmarkIndicators();
    setState(() {});
  }

  Future<void> _openVerseNoteEditor() async {
    if (_selectedVerseNumbers.isEmpty) return;
    final sorted = _sortedSelectedVerses;
    final start = sorted.first;
    final end = sorted.last;
    final repository = LessonNoteRepository.instance;

    await showNoteEditorSheet(
      context,
      repository: repository,
      lessonId: _noteLessonId(start, end),
      lessonTitle: _bookEnglishName,
      quotedText: _buildQuotedVerseText(),
      sourceType: NoteSource.bible,
      referenceLabel: _buildBibleReferenceLabel(),
      bibleContext: BibleNoteContext(
        bookId: _selectedBook?['id']?.toString() ?? '',
        bookName: _bookEnglishName,
        chapter: _selectedChapter,
        verseStart: start,
        verseEnd: end,
        translation: _translationShortName,
        referenceLabel: _buildBibleReferenceLabel(),
      ),
      onViewNotes: () => _openLibrary(segment: 1, filter: NotesFilter.bible),
    );
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _openVerseNotes(BibleVerse verse) async {
    final repository = LessonNoteRepository.instance;
    try {
      await repository.load();
    } catch (_) {}
    if (!mounted) return;

    final bookId = _selectedBook?['id']?.toString() ?? '';
    final bookName = _bookEnglishName;
    final chapterLessonId = 'bible:$bookId:$_selectedChapter';
    final reference =
        '$_bookDisplayName $_selectedChapter:${verse.verse} ($_translationShortName)';
    final verseText =
        '${verse.verse}  ${verse.getText(widget.isAmharic).replaceAll('*', '').trim()}';

    await showLessonNotesSheet(
      context,
      repository: repository,
      lessonId: chapterLessonId,
      lessonTitle: bookName,
      noteFilter: (note) =>
          note.isBible &&
          note.bibleBookId == bookId &&
          note.bibleChapter == _selectedChapter &&
          _noteTouchesVerse(note, verse.verse),
      sourceType: NoteSource.bible,
      referenceLabel: reference,
      draftQuote: verseText,
      createNote: ({required String body, String? title}) => repository.addNote(
        lessonId: chapterLessonId,
        lessonTitle: bookName,
        body: body,
        title: title,
        sourceType: NoteSource.bible,
        bibleBookId: bookId,
        bibleBookName: bookName,
        bibleChapter: _selectedChapter,
        verseStart: verse.verse,
        verseEnd: verse.verse,
        bibleTranslation: _translationShortName,
        referenceLabel: reference,
        quotedText: verseText,
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _downloadAndSwitchBible(
    BibleVersion version,
    StateSetter setModalState,
  ) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final savePath = p.join(dir.path, '${version.id}.db');

      final dio = Dio();
      await dio.download(
        version.downloadUrl,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1 && mounted) {
            setState(() {
              _downloadProgress[version.id] = received / total;
            });
            setModalState(() {});
          }
        },
      );

      if (!mounted) return;

      setState(() {
        version.isDownloaded = true;
        _downloadProgress.remove(version.id);
      });
      setModalState(() {});

      await _switchVersion(version);

      if (mounted) {
        final l10n = AppLocalizations.of(context);
        AppToast.success(context, l10n.versionReadyActivated(version.name));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _downloadProgress.remove(version.id));
        setModalState(() {});
        final l10n = AppLocalizations.of(context);
        AppToast.error(context, l10n.versionDownloadFailed(version.name));
      }
    }
  }

  void _showVersionDownloadPicker() {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(20.0),
              height: MediaQuery.of(context).size.height * 0.65,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Catholic Bible Versions',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          Icons.close,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  Divider(color: theme.colorScheme.outlineVariant),
                  Expanded(
                    child: ListView.separated(
                      itemCount: _availableVersions.length,
                      separatorBuilder: (context, index) => Divider(
                        height: 1,
                        color: theme.colorScheme.outlineVariant,
                      ),
                      itemBuilder: (context, index) {
                        final ver = _availableVersions[index];
                        final isDownloading = _downloadProgress.containsKey(
                          ver.id,
                        );
                        final progress = _downloadProgress[ver.id] ?? 0.0;
                        final isSelected = _currentTranslation == ver.name;

                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 6.0,
                          ),
                          title: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  ver.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              if (ver.isModern) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.tertiaryContainer,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: theme.colorScheme.tertiary
                                          .withAlpha(76),
                                    ),
                                  ),
                                  child: Text(
                                    'Modern',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color:
                                          theme.colorScheme.onTertiaryContainer,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ver.description,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                ver.isDownloaded
                                    ? 'Ready for Offline Use'
                                    : 'Download Size: ${ver.size}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: ver.isDownloaded
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.outline,
                                  fontWeight: ver.isDownloaded
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                          trailing: isDownloading
                              ? SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    value: progress,
                                    strokeWidth: 3,
                                    color: theme.colorScheme.primary,
                                  ),
                                )
                              : ver.isDownloaded
                              ? Icon(
                                  isSelected
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked,
                                  color: theme.colorScheme.primary,
                                )
                              : IconButton(
                                  icon: Icon(
                                    Icons.download_for_offline_outlined,
                                    color: theme.colorScheme.outline,
                                  ),
                                  onPressed: () => _downloadAndSwitchBible(
                                    ver,
                                    setModalState,
                                  ),
                                ),
                          onTap: () async {
                            final navigator = Navigator.of(context);
                            if (ver.isDownloaded) {
                              navigator.pop();
                              await _switchVersion(ver);
                            } else {
                              await _downloadAndSwitchBible(ver, setModalState);
                              navigator.pop();
                            }
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showBookAndChapterPicker() {
    final theme = Theme.of(context);
    final otBooks = _allBooks.where((b) => b['id'] <= 46).toList();
    final ntBooks = _allBooks.where((b) => b['id'] >= 47).toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DefaultTabController(
          length: 2,
          child: Container(
            height: MediaQuery.of(context).size.height * 0.75,
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                TabBar(
                  indicatorColor: theme.colorScheme.primary,
                  labelColor: theme.colorScheme.primary,
                  unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                  tabs: [
                    Tab(text: widget.isAmharic ? 'ብሉይ ኪዳን' : 'Old Testament'),
                    Tab(text: widget.isAmharic ? 'ሐዲስ ኪዳን' : 'New Testament'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildBookList(otBooks),
                      _buildBookList(ntBooks),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBookList(List<Map<String, dynamic>> books) {
    final theme = Theme.of(context);

    return ListView.builder(
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        final isSelected = _selectedBook?['id'] == book['id'];
        final bookTitle = widget.isAmharic
            ? (book['am'] ?? book['name'] ?? 'Book ${book['id']}')
            : (book['name'] ?? book['en'] ?? 'Book ${book['id']}');

        return ListTile(
          title: Text(
            bookTitle,
            style: TextStyle(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          trailing: Icon(Icons.chevron_right, color: theme.colorScheme.outline),
          onTap: () async {
            final navigator = Navigator.of(context);
            final chapters = await BibleDatabaseHelper.instance
                .getChaptersForBook(book['id']);
            if (!mounted) return;
            navigator.pop();
            _showChapterGrid(book, chapters);
          },
        );
      },
    );
  }

  void _showChapterGrid(Map<String, dynamic> book, List<int> chapters) {
    final theme = Theme.of(context);
    final bookTitle = widget.isAmharic
        ? (book['am'] ?? book['name'] ?? 'Book')
        : (book['name'] ?? book['en'] ?? 'Book');

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16.0),
          height: MediaQuery.of(context).size.height * 0.5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$bookTitle - ${widget.isAmharic ? "ምዕራፍ ምረጥ" : "Select Chapter"}',
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: chapters.length,
                  itemBuilder: (context, index) {
                    final ch = chapters[index];
                    final isCurrent =
                        _selectedBook?['id'] == book['id'] &&
                        _selectedChapter == ch;

                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        Navigator.pop(context);
                        setState(() {
                          _selectedBook = book;
                          _selectedChapter = ch;
                          _selectedVerseNumbers.clear();
                        });
                        _loadChapterFromDatabase();
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isCurrent
                              ? theme.colorScheme.primary
                              : theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            '$ch',
                            style: TextStyle(
                              color: isCurrent
                                  ? theme.colorScheme.onPrimary
                                  : theme.colorScheme.onSurface,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: _selectedVerseNumbers.isEmpty,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_selectedVerseNumbers.isNotEmpty) {
          setState(() => _selectedVerseNumbers.clear());
        }
      },
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: SafeArea(
          child: Column(
            children: [
              // Header Bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 12.0,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.menu_book_rounded,
                      color: theme.colorScheme.primary,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    // Left Title
                    Flexible(
                      child: Text(
                        widget.isAmharic ? 'መጽሐፍ ቅዱስ' : 'HOLY BIBLE',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Right Side Version Selector Chip
                    Flexible(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: _showVersionDownloadPicker,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            constraints: const BoxConstraints(maxWidth: 155),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withAlpha(20),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: theme.colorScheme.primary.withAlpha(51),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_awesome,
                                  color: theme.colorScheme.primary,
                                  size: 14,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    _currentTranslation,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    softWrap: false,
                                    style: TextStyle(
                                      color: theme.colorScheme.primary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Icon(
                                  Icons.arrow_drop_down,
                                  color: theme.colorScheme.primary,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Selection Header (Book & Chapter Picker)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 4.0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: _showBookAndChapterPicker,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: theme.colorScheme.shadow.withAlpha(12),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.isAmharic
                                      ? (_selectedBook?['am'] ??
                                            _selectedBook?['name'] ??
                                            'መጽሐፍ ምረጥ')
                                      : (_selectedBook?['name'] ??
                                            _selectedBook?['en'] ??
                                            'Select Book'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: theme.colorScheme.onSurface,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.arrow_drop_down,
                                color: theme.colorScheme.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        if (_selectedBook != null) {
                          BibleDatabaseHelper.instance
                              .getChaptersForBook(_selectedBook!['id'])
                              .then(
                                (chapters) =>
                                    _showChapterGrid(_selectedBook!, chapters),
                              );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(8),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          widget.isAmharic
                              ? 'ምዕራፍ $_selectedChapter'
                              : 'Ch. $_selectedChapter',
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Scripture Reader
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: theme.colorScheme.shadow.withAlpha(12),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onTap: () {
                            if (_selectedVerseNumbers.isNotEmpty) {
                              setState(() => _selectedVerseNumbers.clear());
                            }
                          },
                          child: NotificationListener<ScrollNotification>(
                            onNotification: (notification) {
                              if (notification is ScrollUpdateNotification &&
                                  _selectedVerseNumbers.isNotEmpty &&
                                  _selectedVerseNumbers.length <= 1) {
                                setState(() => _selectedVerseNumbers.clear());
                              }
                              return false;
                            },
                            child: _isLoading
                                ? Center(
                                    child: CircularProgressIndicator(
                                      color: theme.colorScheme.primary,
                                    ),
                                  )
                                : _verses.isEmpty
                                ? Center(
                                    child: Text(
                                      widget.isAmharic
                                          ? 'ምንም ጥቅስ አልተገኘም።'
                                          : 'No verses found in database.',
                                      style: TextStyle(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    controller: _verseScrollController,
                                    padding: EdgeInsets.fromLTRB(
                                      20,
                                      20,
                                      20,
                                      _selectedVerseNumbers.isNotEmpty
                                          ? 240
                                          : 20,
                                    ),
                                    physics: const BouncingScrollPhysics(),
                                    itemCount: _verses.length,
                                    separatorBuilder: (context, index) =>
                                        Divider(
                                          color: theme
                                              .colorScheme
                                              .outlineVariant
                                              .withAlpha(128),
                                          height: 24,
                                        ),
                                    itemBuilder: (context, index) {
                                      final verse = _verses[index];
                                      final isSelected = _selectedVerseNumbers
                                          .contains(verse.verse);
                                      final highlightKey =
                                          _verseHighlights[verse.verse];
                                      final highlightTint =
                                          VerseHighlightPalette.tint(
                                            context,
                                            highlightKey,
                                          );
                                      final isHighlighted =
                                          _highlightedVerseNumbers.contains(
                                            verse.verse,
                                          );
                                      final isBookmarked =
                                          _bookmarkedVerseNumbers.contains(
                                            verse.verse,
                                          );
                                      final verseNotes = _notesForVerse(
                                        verse.verse,
                                      );
                                      final l10n = AppLocalizations.of(context);

                                      return GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            if (_selectedVerseNumbers.contains(
                                              verse.verse,
                                            )) {
                                              _selectedVerseNumbers.remove(
                                                verse.verse,
                                              );
                                            } else {
                                              _selectedVerseNumbers.add(
                                                verse.verse,
                                              );
                                            }
                                          });
                                        },
                                        child: AnimatedContainer(
                                          key: isHighlighted
                                              ? ValueKey(
                                                  'bible-verse-highlight-${verse.verse}',
                                                )
                                              : null,
                                          duration: const Duration(
                                            milliseconds: 280,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isHighlighted
                                                ? theme
                                                      .colorScheme
                                                      .secondaryContainer
                                                : Colors.transparent,
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            border: isSelected
                                                ? Border.all(
                                                    color: theme
                                                        .colorScheme
                                                        .primary
                                                        .withAlpha(120),
                                                    width: 1.5,
                                                  )
                                                : null,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 6,
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 3,
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Text(
                                                      '${verse.verse}',
                                                      style: TextStyle(
                                                        fontFamily: 'Georgia',
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: theme
                                                            .colorScheme
                                                            .secondary,
                                                      ),
                                                    ),
                                                    if (isBookmarked)
                                                      Tooltip(
                                                        message: l10n
                                                            .bibleBookmarkedVerse,
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets.only(
                                                                left: 3,
                                                              ),
                                                          child: Icon(
                                                            Icons
                                                                .bookmark_rounded,
                                                            key: ValueKey(
                                                              'bible-verse-bookmark-${verse.verse}',
                                                            ),
                                                            size: 13,
                                                            color: theme
                                                                .colorScheme
                                                                .secondary
                                                                .withValues(
                                                                  alpha: 0.85,
                                                                ),
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Container(
                                                  key: highlightKey != null
                                                      ? ValueKey(
                                                          'bible-verse-tint-${verse.verse}',
                                                        )
                                                      : null,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 3,
                                                        vertical: 2,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: highlightKey != null
                                                        ? highlightTint
                                                        : null,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                                  child: Text.rich(
                                                    TextSpan(
                                                      children:
                                                          _buildVerseSpans(
                                                            verse.getText(
                                                              widget.isAmharic,
                                                            ),
                                                            theme,
                                                          ),
                                                    ),
                                                    style: TextStyle(
                                                      fontFamily: 'Georgia',
                                                      fontSize: 17,
                                                      height: 1.6,
                                                      color: theme
                                                          .colorScheme
                                                          .onSurface,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              if (verseNotes.isNotEmpty)
                                                Semantics(
                                                  label: l10n.bibleVerseHasNote,
                                                  button: true,
                                                  child: InkWell(
                                                    key: ValueKey(
                                                      'bible-verse-note-${verse.verse}',
                                                    ),
                                                    onTap: () =>
                                                        _openVerseNotes(verse),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 4,
                                                            vertical: 4,
                                                          ),
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Icon(
                                                            Icons
                                                                .sticky_note_2_rounded,
                                                            size: 15,
                                                            color: theme
                                                                .colorScheme
                                                                .primary,
                                                          ),
                                                          const SizedBox(
                                                            width: 3,
                                                          ),
                                                          Text(
                                                            '${verseNotes.length}',
                                                            style: TextStyle(
                                                              fontSize: 11,
                                                              color: theme
                                                                  .colorScheme
                                                                  .primary,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ),
                      ),

                      // Floating Action Panel for Selected Verses
                      if (_selectedVerseNumbers.isNotEmpty)
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: 12,
                          child: SafeArea(
                            top: false,
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 420,
                                ),
                                child: BibleVerseActionPanel(
                                  reference: _buildSelectionReference(),
                                  translation: _currentTranslation,
                                  selectedVerses: _selectedVerseNumbers,
                                  verseHighlights: _verseHighlights,
                                  onApplyColor: _applyHighlightColor,
                                  onRemoveColor: _removeHighlightColor,
                                  onClose: () => setState(
                                    () => _selectedVerseNumbers.clear(),
                                  ),
                                  onNote: _openVerseNoteEditor,
                                  onSave: _saveVersesToBookmarks,
                                  onCopy: _copyVerses,
                                  onShare: _shareVerses,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
