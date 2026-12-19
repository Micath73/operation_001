import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Catholic Devotional Hub'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @bible.
  ///
  /// In en, this message translates to:
  /// **'Bible'**
  String get bible;

  /// No description provided for @mass.
  ///
  /// In en, this message translates to:
  /// **'Mass'**
  String get mass;

  /// No description provided for @devotions.
  ///
  /// In en, this message translates to:
  /// **'Devotions'**
  String get devotions;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @dailyReflection.
  ///
  /// In en, this message translates to:
  /// **'Daily Reflection'**
  String get dailyReflection;

  /// No description provided for @theHolyGospel.
  ///
  /// In en, this message translates to:
  /// **'The Holy Gospel'**
  String get theHolyGospel;

  /// No description provided for @wordsOfSaints.
  ///
  /// In en, this message translates to:
  /// **'Words of the Saints'**
  String get wordsOfSaints;

  /// No description provided for @savedQuoteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Saved quote to favorites!'**
  String get savedQuoteSuccess;

  /// No description provided for @removedQuoteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Removed quote from favorites.'**
  String get removedQuoteSuccess;

  /// No description provided for @novenaCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Novena Completed!'**
  String get novenaCompletedTitle;

  /// No description provided for @novenaCompletedBody.
  ///
  /// In en, this message translates to:
  /// **'You have already completed the {novenaTitle}. Would you like to clear your previous progress and start a fresh cycle?'**
  String novenaCompletedBody(String novenaTitle);

  /// No description provided for @viewProgress.
  ///
  /// In en, this message translates to:
  /// **'View Progress'**
  String get viewProgress;

  /// No description provided for @restartFresh.
  ///
  /// In en, this message translates to:
  /// **'Restart Fresh'**
  String get restartFresh;

  /// No description provided for @inProgressNovenas.
  ///
  /// In en, this message translates to:
  /// **'In Progress Novenas'**
  String get inProgressNovenas;

  /// No description provided for @completedNovenas.
  ///
  /// In en, this message translates to:
  /// **'Completed Novenas'**
  String get completedNovenas;

  /// No description provided for @gospelOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Gospel Of The Day'**
  String get gospelOfTheDay;

  /// No description provided for @gospelDescription.
  ///
  /// In en, this message translates to:
  /// **'Reflect your day with this Gospel verse'**
  String get gospelDescription;

  /// No description provided for @readFullGospel.
  ///
  /// In en, this message translates to:
  /// **'Read the full Gospel'**
  String get readFullGospel;

  /// No description provided for @openTodaysGospel.
  ///
  /// In en, this message translates to:
  /// **'Open today\'s Gospel'**
  String get openTodaysGospel;

  /// No description provided for @prayTodaysGospel.
  ///
  /// In en, this message translates to:
  /// **'Pray today\'s Gospel'**
  String get prayTodaysGospel;

  /// No description provided for @amharicReadingsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'The Amharic Bible will be included soon. For now, please use the English Bible.'**
  String get amharicReadingsComingSoon;

  /// No description provided for @read.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get read;

  /// No description provided for @prayerAndOurFatherTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer & The Our Father Breakdown'**
  String get prayerAndOurFatherTitle;

  /// No description provided for @ourLadyOfRosaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Our Lady of the Rosary (Pompeii & Lepanto)'**
  String get ourLadyOfRosaryTitle;

  /// No description provided for @catechismCategory.
  ///
  /// In en, this message translates to:
  /// **'Catechism'**
  String get catechismCategory;

  /// No description provided for @apparitionsCategory.
  ///
  /// In en, this message translates to:
  /// **'Apparitions'**
  String get apparitionsCategory;

  /// No description provided for @spiritualBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Spiritual Breakdown'**
  String get spiritualBreakdown;

  /// No description provided for @lineByLineAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Line-by-line spiritual analysis.'**
  String get lineByLineAnalysis;

  /// No description provided for @holyMass.
  ///
  /// In en, this message translates to:
  /// **'Holy Mass'**
  String get holyMass;

  /// No description provided for @dailyReadings.
  ///
  /// In en, this message translates to:
  /// **'Daily Readings'**
  String get dailyReadings;

  /// No description provided for @orderOfMass.
  ///
  /// In en, this message translates to:
  /// **'Order of Mass'**
  String get orderOfMass;

  /// No description provided for @dailyLiturgy.
  ///
  /// In en, this message translates to:
  /// **'DAILY LITURGY'**
  String get dailyLiturgy;

  /// No description provided for @todaysMassReadings.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Mass Readings'**
  String get todaysMassReadings;

  /// No description provided for @dailyLiturgyDescription.
  ///
  /// In en, this message translates to:
  /// **'Listen to the Word of the Lord for today\'s Holy Mass including Gospel, Psalm & Reflections.'**
  String get dailyLiturgyDescription;

  /// No description provided for @openFullReader.
  ///
  /// In en, this message translates to:
  /// **'Open Full Reader'**
  String get openFullReader;

  /// No description provided for @quickNavigation.
  ///
  /// In en, this message translates to:
  /// **'QUICK NAVIGATION'**
  String get quickNavigation;

  /// No description provided for @gospelReading.
  ///
  /// In en, this message translates to:
  /// **'Gospel Reading'**
  String get gospelReading;

  /// No description provided for @todaysGoodNews.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Good News'**
  String get todaysGoodNews;

  /// No description provided for @liturgicalCalendar.
  ///
  /// In en, this message translates to:
  /// **'Liturgical Calendar'**
  String get liturgicalCalendar;

  /// No description provided for @feastsAndSeasons.
  ///
  /// In en, this message translates to:
  /// **'Feasts & Seasons'**
  String get feastsAndSeasons;

  /// No description provided for @firstReading.
  ///
  /// In en, this message translates to:
  /// **'First Reading'**
  String get firstReading;

  /// No description provided for @psalm.
  ///
  /// In en, this message translates to:
  /// **'Psalm'**
  String get psalm;

  /// No description provided for @secondReading.
  ///
  /// In en, this message translates to:
  /// **'Second Reading'**
  String get secondReading;

  /// No description provided for @gospel.
  ///
  /// In en, this message translates to:
  /// **'Gospel'**
  String get gospel;

  /// No description provided for @browseOtherDays.
  ///
  /// In en, this message translates to:
  /// **'Browse other days'**
  String get browseOtherDays;

  /// No description provided for @liturgicalGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get liturgicalGreen;

  /// No description provided for @liturgicalViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get liturgicalViolet;

  /// No description provided for @liturgicalWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get liturgicalWhite;

  /// No description provided for @liturgicalRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get liturgicalRed;

  /// No description provided for @liturgicalRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get liturgicalRose;

  /// No description provided for @introductoryRitesEn.
  ///
  /// In en, this message translates to:
  /// **'The Introductory Rites'**
  String get introductoryRitesEn;

  /// No description provided for @introductoryRitesAm.
  ///
  /// In en, this message translates to:
  /// **'የመግቢያ ሥርዓት'**
  String get introductoryRitesAm;

  /// No description provided for @introductoryRitesDesc.
  ///
  /// In en, this message translates to:
  /// **'From the Entrance Chant through the Collect prayer.'**
  String get introductoryRitesDesc;

  /// No description provided for @liturgyOfTheWordEn.
  ///
  /// In en, this message translates to:
  /// **'The Liturgy of the Word'**
  String get liturgyOfTheWordEn;

  /// No description provided for @liturgyOfTheWordAm.
  ///
  /// In en, this message translates to:
  /// **'የቃል ሥርዓት'**
  String get liturgyOfTheWordAm;

  /// No description provided for @liturgyOfTheWordDesc.
  ///
  /// In en, this message translates to:
  /// **'From the First Reading through the Universal Prayer.'**
  String get liturgyOfTheWordDesc;

  /// No description provided for @liturgyOfTheEucharistEn.
  ///
  /// In en, this message translates to:
  /// **'The Liturgy of the Eucharist'**
  String get liturgyOfTheEucharistEn;

  /// No description provided for @liturgyOfTheEucharistAm.
  ///
  /// In en, this message translates to:
  /// **'የቁርባን ሥርዓት'**
  String get liturgyOfTheEucharistAm;

  /// No description provided for @liturgyOfTheEucharistDesc.
  ///
  /// In en, this message translates to:
  /// **'From the Preparation of the Gifts through the Eucharistic Prayer.'**
  String get liturgyOfTheEucharistDesc;

  /// No description provided for @communionRiteEn.
  ///
  /// In en, this message translates to:
  /// **'The Communion Rite'**
  String get communionRiteEn;

  /// No description provided for @communionRiteAm.
  ///
  /// In en, this message translates to:
  /// **'የቁርባን ተቀብሎ ሥርዓት'**
  String get communionRiteAm;

  /// No description provided for @communionRiteDesc.
  ///
  /// In en, this message translates to:
  /// **'From the Lord\'s Prayer through the Prayer after Communion.'**
  String get communionRiteDesc;

  /// No description provided for @concludingRitesEn.
  ///
  /// In en, this message translates to:
  /// **'The Concluding Rites'**
  String get concludingRitesEn;

  /// No description provided for @concludingRitesAm.
  ///
  /// In en, this message translates to:
  /// **'የመዝጋቢ ሥርዓት'**
  String get concludingRitesAm;

  /// No description provided for @concludingRitesDesc.
  ///
  /// In en, this message translates to:
  /// **'Announcements, the final blessing, and the dismissal.'**
  String get concludingRitesDesc;

  /// No description provided for @angelusHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'THE ANGELUS'**
  String get angelusHeroTitle;

  /// No description provided for @angelusHeroQuote.
  ///
  /// In en, this message translates to:
  /// **'The Angel of the Lord declared unto Mary, and she conceived of the Holy Spirit.'**
  String get angelusHeroQuote;

  /// No description provided for @angelusCitation.
  ///
  /// In en, this message translates to:
  /// **'— Luke 1:38'**
  String get angelusCitation;

  /// No description provided for @angelusLetUsPray.
  ///
  /// In en, this message translates to:
  /// **'LET US PRAY'**
  String get angelusLetUsPray;

  /// No description provided for @angelusTitle.
  ///
  /// In en, this message translates to:
  /// **'The Angelus'**
  String get angelusTitle;

  /// No description provided for @angelusAudioTitle.
  ///
  /// In en, this message translates to:
  /// **'The Angelus Audio'**
  String get angelusAudioTitle;

  /// No description provided for @angelusTextHeading.
  ///
  /// In en, this message translates to:
  /// **'Devotional Text'**
  String get angelusTextHeading;

  /// No description provided for @angelusPrayerText.
  ///
  /// In en, this message translates to:
  /// **'V. The Angel of the Lord declared unto Mary.\nR. And she conceived of the Holy Spirit.\n\nHail Mary, full of grace, the Lord is with you!\nBlessed are you among women, and blessed is the fruit of your womb, Jesus.\nHoly Mary, Mother of God, pray for us sinners, now and at the hour of our death. Amen.\n\nV. Behold the handmaid of the Lord.\nR. Be it done unto me according to your word.\n\nHail Mary, full of grace...\n\nV. And the Word was made Flesh.\nR. And dwelt among us.\n\nHail Mary, full of grace...\n\nV. Pray for us, O holy Mother of God.\nR. That we may be made worthy of the promises of Christ.\n\nLet us pray:\nPour forth we beseech you, O Lord, your grace into our hearts, that we, to whom the incarnation of Christ your Son was made known by the message of an angel, may by his passion and cross be brought to the glory of his resurrection. Through the same Christ Our Lord. Amen.'**
  String get angelusPrayerText;

  /// No description provided for @amenButton.
  ///
  /// In en, this message translates to:
  /// **'AMEN'**
  String get amenButton;

  /// No description provided for @devotionalLabelEn.
  ///
  /// In en, this message translates to:
  /// **'Devotional'**
  String get devotionalLabelEn;

  /// No description provided for @devotionalLabelAm.
  ///
  /// In en, this message translates to:
  /// **'ጸሎት'**
  String get devotionalLabelAm;

  /// No description provided for @angelusCompletedTitleEn.
  ///
  /// In en, this message translates to:
  /// **'Angelus Completed'**
  String get angelusCompletedTitleEn;

  /// No description provided for @angelusCompletedTitleAm.
  ///
  /// In en, this message translates to:
  /// **'የመልአኩ ሰላምታ ተጠናቋል'**
  String get angelusCompletedTitleAm;

  /// No description provided for @angelusCompletedSubtitleEn.
  ///
  /// In en, this message translates to:
  /// **'May the grace of His Incarnation fill your heart'**
  String get angelusCompletedSubtitleEn;

  /// No description provided for @angelusCompletedSubtitleAm.
  ///
  /// In en, this message translates to:
  /// **'የምስራቹ ጸጋ ከእርስዎ ጋር ይሁን'**
  String get angelusCompletedSubtitleAm;

  /// No description provided for @chapletScreenHeading.
  ///
  /// In en, this message translates to:
  /// **'The Divine Mercy Chaplet'**
  String get chapletScreenHeading;

  /// No description provided for @chapletQuote.
  ///
  /// In en, this message translates to:
  /// **'\"My daughter, encourage souls to say the chaplet which I have given you. It pleases Me to grant everything they ask of Me by saying the chaplet.\"'**
  String get chapletQuote;

  /// No description provided for @chapletQuoteCitation.
  ///
  /// In en, this message translates to:
  /// **'— Diary, 1541'**
  String get chapletQuoteCitation;

  /// No description provided for @chapletLetUsPray.
  ///
  /// In en, this message translates to:
  /// **'Let us pray'**
  String get chapletLetUsPray;

  /// No description provided for @chapletTitle.
  ///
  /// In en, this message translates to:
  /// **'Divine Mercy Chaplet'**
  String get chapletTitle;

  /// No description provided for @chapletAudioTitle.
  ///
  /// In en, this message translates to:
  /// **'Divine Mercy Chaplet Audio'**
  String get chapletAudioTitle;

  /// No description provided for @chapletStep1Title.
  ///
  /// In en, this message translates to:
  /// **'1. Opening Prayers'**
  String get chapletStep1Title;

  /// No description provided for @chapletStep1Body.
  ///
  /// In en, this message translates to:
  /// **'In the name of the Father, and of the Son, and of the Holy Spirit. Amen.\n\nYou expired, Jesus, but the source of life gushed forth for souls, and the ocean of mercy opened up for the whole world. O Fount of Life, unfathomable Divine Mercy, enfold the whole world and empty Yourself out upon us.\n\nO Blood and Water, which gushed forth from the Heart of Jesus as a fount of mercy for us, I trust in You! (Repeat 3 times)'**
  String get chapletStep1Body;

  /// No description provided for @chapletStep2Title.
  ///
  /// In en, this message translates to:
  /// **'2. Preparatory Prayers'**
  String get chapletStep2Title;

  /// No description provided for @chapletStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Our Father, Who art in heaven, hallowed be Thy name; Thy kingdom come; Thy will be done on earth as it is in heaven. Give us this day our daily bread; and forgive us our trespasses as we forgive those who trespass against us; and lead us not into temptation, but deliver us from evil. Amen.\n\nHail Mary, full of grace. The Lord is with thee. Blessed art thou among women, and blessed is the fruit of thy womb, Jesus. Holy Mary, Mother of God, pray for us sinners, now and at the hour of our death. Amen.\n\nThe Apostles’ Creed:\nI believe in God, the Father Almighty, Creator of heaven and earth, and in Jesus Christ, His only Son, our Lord, who was conceived by the Holy Spirit, born of the Virgin Mary, suffered under Pontius Pilate, was crucified, died and was buried; He descended into hell; on the third day He rose again from the dead; He ascended into heaven, and is seated at the right hand of God the Father Almighty; from there He will come to judge the living and the dead. I believe in the Holy Spirit, the holy catholic Church, the communion of saints, the forgiveness of sins, the resurrection of the body, and life everlasting. Amen.'**
  String get chapletStep2Body;

  /// No description provided for @chapletStep3Title.
  ///
  /// In en, this message translates to:
  /// **'3. The 5 Decades'**
  String get chapletStep3Title;

  /// No description provided for @chapletStep3Body.
  ///
  /// In en, this message translates to:
  /// **'For each of the 5 Decades, pray the following:\n\nOn the Large Bead (Eternal Father):\n\"Eternal Father, I offer You the Body and Blood, Soul and Divinity of Your Dearly Beloved Son, Our Lord, Jesus Christ, in atonement for our sins and those of the whole world.\"\n\nOn the 10 Small Beads (Sorrowful Passion):\n\"For the sake of His sorrowful Passion, have mercy on us and on the whole world.\"'**
  String get chapletStep3Body;

  /// No description provided for @chapletStep4Title.
  ///
  /// In en, this message translates to:
  /// **'4. Concluding Doxology'**
  String get chapletStep4Title;

  /// No description provided for @chapletStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Holy God, Holy Mighty One, Holy Immortal One, have mercy on us and on the whole world.\n(Repeat 3 times)\n\nClosing Prayer:\nEternal God, in whom mercy is endless and the treasury of compassion — inexhaustible, look kindly upon us and increase Your mercy in us, that in difficult moments we might not despair nor become despondent, but with great confidence submit ourselves to Your holy will, which is Love and Mercy itself. Amen.'**
  String get chapletStep4Body;

  /// No description provided for @chapletAmen.
  ///
  /// In en, this message translates to:
  /// **'Amen'**
  String get chapletAmen;

  /// No description provided for @chapletCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Chaplet Completed'**
  String get chapletCompletedTitle;

  /// No description provided for @chapletCompletedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'May His Divine Mercy shine upon you'**
  String get chapletCompletedSubtitle;

  /// No description provided for @chapletDetailLabel.
  ///
  /// In en, this message translates to:
  /// **'Devotional'**
  String get chapletDetailLabel;

  /// No description provided for @angelus.
  ///
  /// In en, this message translates to:
  /// **'Angelus'**
  String get angelus;

  /// No description provided for @divineMercyChaplet.
  ///
  /// In en, this message translates to:
  /// **'Divine Mercy Chaplet'**
  String get divineMercyChaplet;

  /// No description provided for @rosary.
  ///
  /// In en, this message translates to:
  /// **'Rosary'**
  String get rosary;

  /// No description provided for @holyRosary.
  ///
  /// In en, this message translates to:
  /// **'The Holy Rosary'**
  String get holyRosary;

  /// No description provided for @noLessonsInCategory.
  ///
  /// In en, this message translates to:
  /// **'No lessons in this category yet.'**
  String get noLessonsInCategory;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// No description provided for @bookmarksTab.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get bookmarksTab;

  /// No description provided for @notesTab.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTab;

  /// No description provided for @notesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get notesEmptyTitle;

  /// No description provided for @notesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Open any lesson and tap a paragraph to keep a reflection here.'**
  String get notesEmptyBody;

  /// No description provided for @notesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search title, note or verse'**
  String get notesSearchHint;

  /// No description provided for @notesNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No notes found'**
  String get notesNoResultsTitle;

  /// No description provided for @notesNoResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different word or lesson title.'**
  String get notesNoResultsBody;

  /// No description provided for @notesSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesSheetTitle;

  /// No description provided for @notesSheetNewNote.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get notesSheetNewNote;

  /// No description provided for @notesSheetEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notes for this lesson yet'**
  String get notesSheetEmptyTitle;

  /// No description provided for @notesSheetEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Start a new reflection or tap a paragraph in the lesson to add one.'**
  String get notesSheetEmptyBody;

  /// No description provided for @noteEditorCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get noteEditorCreateTitle;

  /// No description provided for @noteEditorEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get noteEditorEditTitle;

  /// No description provided for @noteEditorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep a short reflection for this lesson.'**
  String get noteEditorSubtitle;

  /// No description provided for @noteEditorHint.
  ///
  /// In en, this message translates to:
  /// **'Write your note...'**
  String get noteEditorHint;

  /// No description provided for @noteSaved.
  ///
  /// In en, this message translates to:
  /// **'Note saved.'**
  String get noteSaved;

  /// No description provided for @noteSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the note.'**
  String get noteSaveFailed;

  /// No description provided for @noteDeleted.
  ///
  /// In en, this message translates to:
  /// **'Note deleted.'**
  String get noteDeleted;

  /// No description provided for @noteSavedAuto.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get noteSavedAuto;

  /// No description provided for @noteSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get noteSaving;

  /// No description provided for @toastNoteSaved.
  ///
  /// In en, this message translates to:
  /// **'Note saved'**
  String get toastNoteSaved;

  /// No description provided for @toastNoteUpdated.
  ///
  /// In en, this message translates to:
  /// **'Note updated'**
  String get toastNoteUpdated;

  /// No description provided for @toastNoteDeleted.
  ///
  /// In en, this message translates to:
  /// **'Note deleted'**
  String get toastNoteDeleted;

  /// No description provided for @toastUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get toastUndo;

  /// No description provided for @toastCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get toastCopied;

  /// No description provided for @toastTextSizeReset.
  ///
  /// In en, this message translates to:
  /// **'Text size reset'**
  String get toastTextSizeReset;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @noteDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete note?'**
  String get noteDeleteTitle;

  /// No description provided for @noteDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This note will be permanently removed.'**
  String get noteDeleteBody;

  /// No description provided for @openLesson.
  ///
  /// In en, this message translates to:
  /// **'Open lesson'**
  String get openLesson;

  /// No description provided for @blockActionNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get blockActionNote;

  /// No description provided for @blockActionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get blockActionCopy;

  /// No description provided for @copyCallout.
  ///
  /// In en, this message translates to:
  /// **'Copy callout'**
  String get copyCallout;

  /// No description provided for @blockActionShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get blockActionShare;

  /// No description provided for @blockCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard.'**
  String get blockCopied;

  /// No description provided for @blockShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share right now.'**
  String get blockShareFailed;

  /// No description provided for @blockNoteIndicator.
  ///
  /// In en, this message translates to:
  /// **'Notes on this passage'**
  String get blockNoteIndicator;

  /// No description provided for @blockNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes on this passage'**
  String get blockNotesTitle;

  /// No description provided for @blockNotesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap a note to edit it.'**
  String get blockNotesSubtitle;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @versionReadyActivated.
  ///
  /// In en, this message translates to:
  /// **'{version} ready & activated!'**
  String versionReadyActivated(String version);

  /// No description provided for @versionDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to download {version}'**
  String versionDownloadFailed(String version);

  /// No description provided for @prayerCopied.
  ///
  /// In en, this message translates to:
  /// **'Prayer copied to clipboard'**
  String get prayerCopied;

  /// No description provided for @fullPrayerCopied.
  ///
  /// In en, this message translates to:
  /// **'Full prayer copied to clipboard'**
  String get fullPrayerCopied;

  /// No description provided for @prayerTextCopied.
  ///
  /// In en, this message translates to:
  /// **'Prayer text copied to clipboard'**
  String get prayerTextCopied;

  /// No description provided for @quoteCopied.
  ///
  /// In en, this message translates to:
  /// **'Quote copied to clipboard!'**
  String get quoteCopied;

  /// No description provided for @novenaProgressReset.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" progress has been reset.'**
  String novenaProgressReset(String title);

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open {name}.'**
  String couldNotOpenLink(String name);

  /// No description provided for @bibleCopied.
  ///
  /// In en, this message translates to:
  /// **'Verses copied to clipboard'**
  String get bibleCopied;

  /// No description provided for @bibleSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to bookmarks'**
  String get bibleSaved;

  /// No description provided for @bibleAlreadySaved.
  ///
  /// In en, this message translates to:
  /// **'Already saved in bookmarks'**
  String get bibleAlreadySaved;

  /// No description provided for @bibleActionsCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get bibleActionsCopy;

  /// No description provided for @bibleActionsShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get bibleActionsShare;

  /// No description provided for @bibleActionsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get bibleActionsSave;

  /// No description provided for @bibleSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 verse selected} other{{count} verses selected}}'**
  String bibleSelectedCount(int count);

  /// No description provided for @notesFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notesFilterAll;

  /// No description provided for @notesFilterLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get notesFilterLessons;

  /// No description provided for @notesFilterBible.
  ///
  /// In en, this message translates to:
  /// **'Bible'**
  String get notesFilterBible;

  /// No description provided for @notesSectionLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get notesSectionLessons;

  /// No description provided for @notesSectionBible.
  ///
  /// In en, this message translates to:
  /// **'Bible'**
  String get notesSectionBible;

  /// No description provided for @notesSortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get notesSortLabel;

  /// No description provided for @notesSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get notesSortNewest;

  /// No description provided for @notesSortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get notesSortOldest;

  /// No description provided for @notesSortTitleAz.
  ///
  /// In en, this message translates to:
  /// **'A-Z by title'**
  String get notesSortTitleAz;

  /// No description provided for @notesResultCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No notes} =1{1 note} other{{count} notes}}'**
  String notesResultCount(int count);

  /// No description provided for @notesEmptyLessonsTitle.
  ///
  /// In en, this message translates to:
  /// **'No lesson notes yet'**
  String get notesEmptyLessonsTitle;

  /// No description provided for @notesEmptyLessonsBody.
  ///
  /// In en, this message translates to:
  /// **'Open a lesson and tap a paragraph to keep a reflection here.'**
  String get notesEmptyLessonsBody;

  /// No description provided for @notesEmptyBibleTitle.
  ///
  /// In en, this message translates to:
  /// **'No Bible notes yet'**
  String get notesEmptyBibleTitle;

  /// No description provided for @notesEmptyBibleBody.
  ///
  /// In en, this message translates to:
  /// **'Select verses in the Bible and keep a reflection here.'**
  String get notesEmptyBibleBody;

  /// No description provided for @noteEditorTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get noteEditorTitleHint;

  /// No description provided for @openVerse.
  ///
  /// In en, this message translates to:
  /// **'Open verse'**
  String get openVerse;

  /// No description provided for @bibleActionsNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get bibleActionsNote;

  /// No description provided for @viewAction.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewAction;

  /// No description provided for @bibleTranslationFallback.
  ///
  /// In en, this message translates to:
  /// **'That translation isn\'t downloaded. Showing Douay-Rheims.'**
  String get bibleTranslationFallback;

  /// No description provided for @bibleBookmarkedVerse.
  ///
  /// In en, this message translates to:
  /// **'Saved in bookmarks'**
  String get bibleBookmarkedVerse;

  /// No description provided for @bibleVerseHasNote.
  ///
  /// In en, this message translates to:
  /// **'Notes on this verse'**
  String get bibleVerseHasNote;

  /// No description provided for @bibleNoteEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Add verse note'**
  String get bibleNoteEditorTitle;

  /// No description provided for @bibleHighlightGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get bibleHighlightGold;

  /// No description provided for @bibleHighlightSage.
  ///
  /// In en, this message translates to:
  /// **'Sage'**
  String get bibleHighlightSage;

  /// No description provided for @bibleHighlightSky.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get bibleHighlightSky;

  /// No description provided for @bibleHighlightRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get bibleHighlightRose;

  /// No description provided for @bibleHighlightLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get bibleHighlightLavender;

  /// No description provided for @bibleHighlightColor.
  ///
  /// In en, this message translates to:
  /// **'Highlight {color}'**
  String bibleHighlightColor(String color);

  /// No description provided for @bibleRemoveHighlight.
  ///
  /// In en, this message translates to:
  /// **'Remove highlight'**
  String get bibleRemoveHighlight;

  /// No description provided for @bibleCloseSelection.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get bibleCloseSelection;

  /// No description provided for @readAction.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get readAction;

  /// No description provided for @tabSpiritual.
  ///
  /// In en, this message translates to:
  /// **'Spiritual'**
  String get tabSpiritual;

  /// No description provided for @tabPrayers.
  ///
  /// In en, this message translates to:
  /// **'Prayers'**
  String get tabPrayers;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
