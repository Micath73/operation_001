import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/db_helper.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/quote.dart';
import 'package:operation_001/quote_service.dart';
import 'package:operation_001/screens/notes_screen.dart';
import 'package:operation_001/utils/bible_navigator.dart';
import 'package:operation_001/utils/bible_reference.dart';
import 'package:operation_001/widgets/app_toast.dart';

class SavedQuotesScreen extends StatefulWidget {
  /// 0 = Bookmarks, 1 = Notes.
  final int initialSegment;
  final NotesFilter initialNotesFilter;

  /// Stored quote text to scroll to and briefly highlight.
  final String? highlightText;

  const SavedQuotesScreen({
    super.key,
    this.initialSegment = 0,
    this.initialNotesFilter = NotesFilter.all,
    this.highlightText,
  });

  @override
  State<SavedQuotesScreen> createState() => _SavedQuotesScreenState();
}

class _SavedQuotesScreenState extends State<SavedQuotesScreen> {
  List<Map<String, dynamic>> _savedQuotes = [];
  Map<String, Quote> _quoteLookup = <String, Quote>{};
  bool _isLoading = true;
  late int _segmentIndex;
  late final ScrollController _scrollController;
  final Map<String, GlobalKey> _quoteKeys = <String, GlobalKey>{};
  String? _highlightText;
  Timer? _highlightTimer;

  @override
  void initState() {
    super.initState();
    _segmentIndex = widget.initialSegment;
    _highlightText = widget.highlightText;
    _scrollController = ScrollController();
    _loadSavedQuotes();
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedQuotes() async {
    setState(() => _isLoading = true);
    final quotes = await DatabaseHelper.instance.getFavoriteQuotes();
    final allQuotes = await QuoteService.getAllQuotes();
    if (!mounted) return;
    setState(() {
      _savedQuotes = quotes;
      _quoteLookup = {
        for (final quote in allQuotes)
          if (quote.text.isNotEmpty) quote.text: quote,
      };
      _isLoading = false;
    });
    _scrollToHighlight();
  }

  void _scrollToHighlight() {
    final target = _highlightText;
    if (target == null) return;
    final index = _savedQuotes.indexWhere((quote) => quote['text'] == target);
    if (index < 0) return;

    _highlightTimer?.cancel();
    _highlightTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _highlightText = null);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !_scrollController.hasClients) return;
      final estimated = (index * 140.0).clamp(
        0.0,
        _scrollController.position.maxScrollExtent,
      );
      if (estimated > 0) {
        await _scrollController.animateTo(
          estimated,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
      if (!mounted) return;
      final keyContext = _quoteKeys[target]?.currentContext;
      if (keyContext != null && keyContext.mounted) {
        await Scrollable.ensureVisible(
          keyContext,
          duration: const Duration(milliseconds: 260),
          alignment: 0.1,
        );
      }
    });
  }

  String _stringValue(dynamic value) {
    return value is String ? value : '';
  }

  Future<void> _deleteQuote(String text) async {
    await DatabaseHelper.instance.removeFavoriteQuote(text);
    _loadSavedQuotes();
    if (mounted) {
      final l10n = AppLocalizations.of(context);
      AppToast.info(context, l10n.removedQuoteSuccess);
    }
  }

  Future<void> _clearAllQuotes() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Quotes'),
        content: const Text(
          'Are you sure you want to remove all saved quotes?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      for (var quote in _savedQuotes) {
        await DatabaseHelper.instance.removeFavoriteQuote(quote['text']);
      }
      _loadSavedQuotes();
    }
  }

  void _copyToClipboard(String text, String author) {
    Clipboard.setData(ClipboardData(text: '"$text" — $author'));
    final l10n = AppLocalizations.of(context);
    AppToast.success(context, l10n.quoteCopied);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LanguageController.instance,
      builder: (context, _) {
        final theme = Theme.of(context);
        final isAmharic = LanguageController.instance.isAmharic;
        final l10n = AppLocalizations.of(context);

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.libraryTitle),
            actions: [
              if (_segmentIndex == 0 && _savedQuotes.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_sweep_rounded),
                  tooltip: 'Clear All',
                  onPressed: _clearAllQuotes,
                ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: SegmentedButton<int>(
                  segments: [
                    ButtonSegment<int>(
                      value: 0,
                      icon: const Icon(
                        Icons.bookmark_outline_rounded,
                        size: 18,
                      ),
                      label: Text(l10n.bookmarksTab),
                    ),
                    ButtonSegment<int>(
                      value: 1,
                      icon: const Icon(Icons.sticky_note_2_outlined, size: 18),
                      label: Text(l10n.notesTab),
                    ),
                  ],
                  selected: <int>{_segmentIndex},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) {
                    setState(() => _segmentIndex = selection.first);
                  },
                ),
              ),
              Expanded(
                child: IndexedStack(
                  index: _segmentIndex,
                  children: [
                    _buildQuotesBody(theme, isAmharic),
                    NotesView(initialFilter: widget.initialNotesFilter),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuotesBody(ThemeData theme, bool isAmharic) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_savedQuotes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bookmark_outline_rounded,
              size: 72,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No saved quotes yet',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Bookmarked quotes will show up here.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      itemCount: _savedQuotes.length,
      itemBuilder: (context, index) {
        final quote = _savedQuotes[index];
        final String text = _stringValue(quote['text']);
        final String authorValue = _stringValue(quote['author']);
        final String author = authorValue.isEmpty ? 'Unknown' : authorValue;
        final displayQuote =
            _quoteLookup[text] ??
            Quote.fromMap(<String, dynamic>{'text': text, 'author': author});
        // A saved verse keeps its reference in the author column. Stored text
        // from older builds still contains a second copy of that reference and
        // glues the verse number to the text, so it is cleaned for display
        // only (the database row is never rewritten).
        final BibleReference? verseReference = parseBibleReference(authorValue);
        final bool isVerse = verseReference != null;
        final String displayText = isVerse
            ? cleanSavedVerseText(text, authorValue)
            : displayQuote.getText(isAmharic);
        final String displayAuthor = isVerse
            ? authorValue
            : displayQuote.getAuthor(isAmharic);
        final bool highlighted = _highlightText == text;
        final GlobalKey cardKey = _quoteKeys.putIfAbsent(
          text,
          () => GlobalKey(),
        );

        return Dismissible(
          key: Key(text),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20.0),
            margin: const EdgeInsets.only(bottom: 12.0),
            decoration: BoxDecoration(
              color: theme.colorScheme.error,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.delete_outline_rounded,
              color: theme.colorScheme.onError,
              size: 28,
            ),
          ),
          onDismissed: (_) => _deleteQuote(text),
          child: AnimatedContainer(
            key: highlighted ? const ValueKey('saved-quote-highlight') : null,
            duration: const Duration(milliseconds: 280),
            margin: const EdgeInsets.only(bottom: 12.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: highlighted
                  ? theme.colorScheme.secondaryContainer
                  : Colors.transparent,
            ),
            child: Card(
              key: cardKey,
              elevation: 0,
              color: theme.colorScheme.surfaceContainerLow,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.5,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isVerse ? displayText : '"$displayText"',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontStyle: isVerse
                            ? FontStyle.normal
                            : FontStyle.italic,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: isVerse
                              ? InkWell(
                                  key: const ValueKey('saved-verse-reference'),
                                  onTap: () => _openVerse(verseReference),
                                  borderRadius: BorderRadius.circular(6),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.menu_book_outlined,
                                          size: 15,
                                          color: theme.colorScheme.primary,
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            displayAuthor,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  color:
                                                      theme.colorScheme.primary,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : Text(
                                  '— $displayAuthor',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.copy_rounded),
                              iconSize: 20,
                              tooltip: 'Copy',
                              onPressed: () =>
                                  _copyToClipboard(displayText, displayAuthor),
                            ),
                            IconButton(
                              icon: const Icon(Icons.bookmark_remove_rounded),
                              iconSize: 22,
                              color: theme.colorScheme.error,
                              tooltip: 'Remove',
                              onPressed: () => _deleteQuote(text),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _openVerse(BibleReference reference) {
    BibleNavigator.open(
      context,
      bookName: reference.bookName,
      chapter: reference.chapter,
      verseStart: reference.verseStart,
      verseEnd: reference.verseEnd,
      translation: reference.translation,
    );
  }
}
