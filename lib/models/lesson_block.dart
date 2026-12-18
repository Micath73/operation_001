import '../controllers/language_controller.dart';

/// Helper to pick localized string, falling back to English if Amharic is null/empty.
String localized(String? en, String? am) {
  final isAmharic = LanguageController.instance.isAmharic;
  if (isAmharic && am != null && am.trim().isNotEmpty) {
    return am;
  }
  return en ?? '';
}

/// Base sealed class for all content block types in a lesson.
sealed class LessonBlock {
  const LessonBlock();

  factory LessonBlock.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String?;
    switch (type) {
      case 'heading':
        return HeadingBlock(
          json['text'] as String? ?? '',
          json['textAm'] as String?,
        );
      case 'scripture':
      case 'quote':
        return ScriptureBlock(
          reference:
              json['reference'] as String? ?? json['author'] as String? ?? '',
          referenceAm:
              json['referenceAm'] as String? ?? json['authorAm'] as String?,
          text: json['text'] as String? ?? '',
          textAm: json['textAm'] as String?,
        );
      case 'prayer':
        return PrayerBlock(
          title: json['title'] as String? ?? '',
          titleAm: json['titleAm'] as String?,
          text: json['text'] as String? ?? '',
          textAm: json['textAm'] as String?,
        );
      case 'callout':
        return CalloutBlock(
          title: json['title'] as String?,
          titleAm: json['titleAm'] as String?,
          text: json['text'] as String? ?? '',
          textAm: json['textAm'] as String?,
        );
      case 'paragraph':
      default:
        return ParagraphBlock(
          json['text'] as String? ?? '',
          json['textAm'] as String?,
        );
    }
  }
}

class HeadingBlock extends LessonBlock {
  final String text;
  final String? textAm;
  const HeadingBlock(this.text, [this.textAm]);
}

class ParagraphBlock extends LessonBlock {
  final String text;
  final String? textAm;
  const ParagraphBlock(this.text, [this.textAm]);
}

class ScriptureBlock extends LessonBlock {
  final String reference;
  final String? referenceAm;
  final String text;
  final String? textAm;

  const ScriptureBlock({
    required this.reference,
    this.referenceAm,
    required this.text,
    this.textAm,
  });
}

class PrayerBlock extends LessonBlock {
  final String title;
  final String? titleAm;
  final String text;
  final String? textAm;

  const PrayerBlock({
    required this.title,
    this.titleAm,
    required this.text,
    this.textAm,
  });
}

class CalloutBlock extends LessonBlock {
  final String? title;
  final String? titleAm;
  final String text;
  final String? textAm;

  const CalloutBlock({
    this.title,
    this.titleAm,
    required this.text,
    required this.textAm,
  });
}

/// The localised body copy for a block, without headings or references.
///
/// Used as the context excerpt when a note is attached to a block.
String blockPlainText(LessonBlock block) {
  return switch (block) {
    HeadingBlock(:final text, :final textAm) => localized(text, textAm),
    ParagraphBlock(:final text, :final textAm) => localized(text, textAm),
    ScriptureBlock(:final text, :final textAm) => localized(text, textAm),
    PrayerBlock(:final text, :final textAm) => localized(text, textAm),
    CalloutBlock(:final text, :final textAm) => localized(text, textAm),
  };
}

/// The localised text copied or shared when a reader acts on a whole block.
///
/// Scripture keeps its reference and prayers/callouts keep their headings so
/// the copied excerpt still makes sense outside the lesson.
String blockShareText(LessonBlock block) {
  return switch (block) {
    HeadingBlock(:final text, :final textAm) => localized(text, textAm),
    ParagraphBlock(:final text, :final textAm) => localized(text, textAm),
    ScriptureBlock(
      :final reference,
      :final referenceAm,
      :final text,
      :final textAm,
    ) =>
      '"${localized(text, textAm)}" — ${localized(reference, referenceAm)}',
    PrayerBlock(:final title, :final titleAm, :final text, :final textAm) =>
      '${localized(title, titleAm)}\n\n${localized(text, textAm)}',
    CalloutBlock(:final title, :final titleAm, :final text, :final textAm) => [
      if (localized(title, titleAm).trim().isNotEmpty)
        localized(title, titleAm),
      localized(text, textAm),
    ].join('\n\n'),
  };
}
